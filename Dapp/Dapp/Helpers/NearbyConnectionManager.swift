//
//  NearbyConnectionManager.swift
//  Dapp
//
//  Created by Liliya Uzunova on 25/10/2025.
//

import Foundation
import MultipeerConnectivity
import Combine
import FirebaseAuth

class NearbyConnectionManager: NSObject, ObservableObject {
    @Published var connectedPeers: [MCPeerID] = []
    @Published var nearbyPeersFound = 0
    @Published var isAdvertising = false
    @Published var isBrowsing = false
    @Published var connectionStatus = "Disconnected"
    @Published var lastDapUpUserUID: String?
    
    private let serviceType = "dapp-vibe"
    private var peerID: MCPeerID!
    private var session: MCSession!
    private var advertiser: MCNearbyServiceAdvertiser?
    private var browser: MCNearbyServiceBrowser?
    
    static let shared = NearbyConnectionManager()
    
    private var myUID: String {
        return Auth.auth().currentUser?.uid ?? "unknown"
    }
    
    override init() {
        super.init()
        setupPeerConnection()
    }
    
    func setupPeerConnection() {
        // Use Firebase UID as peer ID for identification
        peerID = MCPeerID(displayName: myUID)
        session = MCSession(peer: peerID, securityIdentity: nil, encryptionPreference: .required)
        session.delegate = self
    }
    
    // MARK: - Advertise (Vibe Bearer)
    func startAdvertising() {
        guard !isAdvertising else { return }
        
        advertiser = MCNearbyServiceAdvertiser(
            peer: peerID,
            discoveryInfo: ["uid": myUID],
            serviceType: serviceType
        )
        advertiser?.delegate = self
        advertiser?.startAdvertisingPeer()
        isAdvertising = true
        connectionStatus = "Advertising..."
        print("🔵 Started advertising as \(myUID)")
    }
    
    func stopAdvertising() {
        advertiser?.stopAdvertisingPeer()
        advertiser = nil
        isAdvertising = false
        connectionStatus = "Stopped"
    }
    
    // MARK: - Browse (Vibe Seeker)
    func startBrowsing() {
        guard !isBrowsing else { return }
        
        browser = MCNearbyServiceBrowser(peer: peerID, serviceType: serviceType)
        browser?.delegate = self
        browser?.startBrowsingForPeers()
        isBrowsing = true
        connectionStatus = "Searching..."
        print("🔍 Started browsing for peers")
    }
    
    func stopBrowsing() {
        browser?.stopBrowsingForPeers()
        browser = nil
        isBrowsing = false
        nearbyPeersFound = 0
        connectionStatus = "Stopped"
    }
    
    // MARK: - Send Dap Up
    func sendDapUp() {
        guard !connectedPeers.isEmpty else {
            print("❌ No peers to dap up with")
            return
        }
        
        let message: [String: String] = [
            "type": "dapUp",
            "fromUID": myUID
        ]
        
        guard let data = try? JSONSerialization.data(withJSONObject: message) else {
            print("Failed to encode dap up message")
            return
        }
        
        do {
            try session.send(data, toPeers: connectedPeers, with: .reliable)
            print("✅ Sent dap up to \(connectedPeers.count) peer(s)")
            
            // Save connection to Firebase for each peer
            for peer in connectedPeers {
                let theirUID = peer.displayName
                GameData.shared.saveConnection(withUserUID: theirUID) { success in
                    if success {
                        print("✅ Connection saved in Firebase with \(theirUID)")
                    }
                }
            }
        } catch {
            print("Error sending dap up: \(error.localizedDescription)")
        }
    }
    
    // MARK: - Disconnect
    func disconnectAll() {
        session.disconnect()
        stopAdvertising()
        stopBrowsing()
        connectedPeers.removeAll()
        nearbyPeersFound = 0
        connectionStatus = "Disconnected"
    }
}

// MARK: - MCSessionDelegate
extension NearbyConnectionManager: MCSessionDelegate {
    func session(_ session: MCSession, peer peerID: MCPeerID, didChange state: MCSessionState) {
        DispatchQueue.main.async {
            switch state {
            case .connected:
                print("✅ Connected to: \(peerID.displayName)")
                if !self.connectedPeers.contains(peerID) {
                    self.connectedPeers.append(peerID)
                }
                self.nearbyPeersFound = self.connectedPeers.count
                self.connectionStatus = "Connected"
                
            case .connecting:
                print("🔄 Connecting to: \(peerID.displayName)")
                self.connectionStatus = "Connecting..."
                
            case .notConnected:
                print("❌ Disconnected from: \(peerID.displayName)")
                self.connectedPeers.removeAll { $0 == peerID }
                self.nearbyPeersFound = self.connectedPeers.count
                if self.connectedPeers.isEmpty {
                    self.connectionStatus = self.isBrowsing ? "Searching..." : "Disconnected"
                }
                
            @unknown default:
                break
            }
        }
    }
    
    func session(_ session: MCSession, didReceive data: Data, fromPeer peerID: MCPeerID) {
        guard let message = try? JSONSerialization.jsonObject(with: data) as? [String: String],
              let type = message["type"] else {
            return
        }
        
        DispatchQueue.main.async {
            switch type {
            case "dapUp":
                if let fromUID = message["fromUID"] {
                    print("👋 Received dap up from: \(fromUID)")
                    self.lastDapUpUserUID = fromUID
                    
                    // Save connection to Firebase
                    GameData.shared.saveConnection(withUserUID: fromUID) { success in
                        if success {
                            print("✅ Connection saved in Firebase with \(fromUID)")
                            
                            // Notify UI
                            NotificationCenter.default.post(
                                name: NSNotification.Name("ConnectionMade"),
                                object: fromUID
                            )
                        }
                    }
                }
                
            default:
                break
            }
        }
    }
    
    func session(_ session: MCSession, didReceive stream: InputStream, withName streamName: String, fromPeer peerID: MCPeerID) {}
    
    func session(_ session: MCSession, didStartReceivingResourceWithName resourceName: String, fromPeer peerID: MCPeerID, with progress: Progress) {}
    
    func session(_ session: MCSession, didFinishReceivingResourceWithName resourceName: String, fromPeer peerID: MCPeerID, at localURL: URL?, withError error: Error?) {}
}

// MARK: - MCNearbyServiceAdvertiserDelegate
extension NearbyConnectionManager: MCNearbyServiceAdvertiserDelegate {
    func advertiser(_ advertiser: MCNearbyServiceAdvertiser, didReceiveInvitationFromPeer peerID: MCPeerID, withContext context: Data?, invitationHandler: @escaping (Bool, MCSession?) -> Void) {
        print("📩 Received invitation from: \(peerID.displayName)")
        invitationHandler(true, session)
    }
    
    func advertiser(_ advertiser: MCNearbyServiceAdvertiser, didNotStartAdvertisingPeer error: Error) {
        print("❌ Failed to advertise: \(error.localizedDescription)")
    }
}

// MARK: - MCNearbyServiceBrowserDelegate
extension NearbyConnectionManager: MCNearbyServiceBrowserDelegate {
    func browser(_ browser: MCNearbyServiceBrowser, foundPeer peerID: MCPeerID, withDiscoveryInfo info: [String : String]?) {
        print("👀 Found peer: \(peerID.displayName)")
        
        DispatchQueue.main.async {
            self.nearbyPeersFound += 1
        }
        
        // Auto-invite to session
        browser.invitePeer(peerID, to: session, withContext: nil, timeout: 30)
    }
    
    func browser(_ browser: MCNearbyServiceBrowser, lostPeer peerID: MCPeerID) {
        print("👋 Lost peer: \(peerID.displayName)")
        
        DispatchQueue.main.async {
            self.nearbyPeersFound = max(0, self.nearbyPeersFound - 1)
        }
    }
    
    func browser(_ browser: MCNearbyServiceBrowser, didNotStartBrowsingForPeers error: Error) {
        print("❌ Failed to browse: \(error.localizedDescription)")
    }
}
