//
//  ConnectionManager.swift
//  Dapp
//
//  Created by Liliya Uzunova on 25/10/2025.
//

import Foundation
import MultipeerConnectivity
import Combine

class ConnectionManager: NSObject, ObservableObject {
    @Published var connectedPeers: [MCPeerID] = []
    @Published var nearbyPlayers: [String] = []
    @Published var isHosting = false
    @Published var connectionStatus = "Disconnected"
    
    private let serviceType = "dapp-vibe"
    private var peerID: MCPeerID!
    private var session: MCSession!
    private var advertiser: MCNearbyServiceAdvertiser?
    private var browser: MCNearbyServiceBrowser?
    
    var localPlayerName: String = "Player"
    
    override init() {
        super.init()
        setupPeerConnection()
    }
    
    func setupPeerConnection() {
        peerID = MCPeerID(displayName: localPlayerName)
        session = MCSession(peer: peerID, securityIdentity: nil, encryptionPreference: .required)
        session.delegate = self
    }
    
    // MARK: - Host Game (Advertise)
    func startHosting() {
        advertiser = MCNearbyServiceAdvertiser(peer: peerID, discoveryInfo: nil, serviceType: serviceType)
        advertiser?.delegate = self
        advertiser?.startAdvertisingPeer()
        isHosting = true
        connectionStatus = "Hosting..."
        print("Started hosting as \(localPlayerName)")
    }
    
    func stopHosting() {
        advertiser?.stopAdvertisingPeer()
        advertiser = nil
        isHosting = false
        connectionStatus = "Disconnected"
    }
    
    // MARK: - Join Game (Browse)
    func startBrowsing() {
        browser = MCNearbyServiceBrowser(peer: peerID, serviceType: serviceType)
        browser?.delegate = self
        browser?.startBrowsingForPeers()
        connectionStatus = "Searching..."
        print("Started browsing for peers")
    }
    
    func stopBrowsing() {
        browser?.stopBrowsingForPeers()
        browser = nil
        connectionStatus = "Disconnected"
    }
    
    // MARK: - Send Data
    func sendVibeTransfer(to peerID: MCPeerID, from senderName: String) {
        let message = ["type": "vibeTransfer", "from": senderName]
        
        guard let data = try? JSONSerialization.data(withJSONObject: message) else {
            print("Failed to encode message")
            return
        }
        
        do {
            try session.send(data, toPeers: [peerID], with: .reliable)
            print("Sent vibe to \(peerID.displayName)")
        } catch {
            print("Error sending vibe: \(error.localizedDescription)")
        }
    }
    
    func sendProximityData(temperature: String) {
        let message = ["type": "proximity", "temperature": temperature]
        
        guard let data = try? JSONSerialization.data(withJSONObject: message) else { return }
        
        do {
            try session.send(data, toPeers: connectedPeers, with: .reliable)
        } catch {
            print("Error sending proximity: \(error.localizedDescription)")
        }
    }
    
    // MARK: - Disconnect
    func disconnectAll() {
        session.disconnect()
        stopHosting()
        stopBrowsing()
        connectedPeers.removeAll()
        nearbyPlayers.removeAll()
        connectionStatus = "Disconnected"
    }
}

// MARK: - MCSessionDelegate
extension ConnectionManager: MCSessionDelegate {
    func session(_ session: MCSession, peer peerID: MCPeerID, didChange state: MCSessionState) {
        DispatchQueue.main.async {
            switch state {
            case .connected:
                print("Connected to: \(peerID.displayName)")
                if !self.connectedPeers.contains(peerID) {
                    self.connectedPeers.append(peerID)
                }
                self.connectionStatus = "Connected"
                
            case .connecting:
                print("Connecting to: \(peerID.displayName)")
                self.connectionStatus = "Connecting..."
                
            case .notConnected:
                print("Disconnected from: \(peerID.displayName)")
                self.connectedPeers.removeAll { $0 == peerID }
                if self.connectedPeers.isEmpty {
                    self.connectionStatus = "Disconnected"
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
            case "vibeTransfer":
                if let from = message["from"] {
                    print("Received vibe from: \(from)")
                    NotificationCenter.default.post(name: NSNotification.Name("VibeReceived"), object: from)
                }
                
            case "proximity":
                if let temp = message["temperature"] {
                    print("Proximity: \(temp)")
                    NotificationCenter.default.post(name: NSNotification.Name("ProximityUpdate"), object: temp)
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
extension ConnectionManager: MCNearbyServiceAdvertiserDelegate {
    func advertiser(_ advertiser: MCNearbyServiceAdvertiser, didReceiveInvitationFromPeer peerID: MCPeerID, withContext context: Data?, invitationHandler: @escaping (Bool, MCSession?) -> Void) {
        print("Received invitation from: \(peerID.displayName)")
        invitationHandler(true, session)
    }
}

// MARK: - MCNearbyServiceBrowserDelegate
extension ConnectionManager: MCNearbyServiceBrowserDelegate {
    func browser(_ browser: MCNearbyServiceBrowser, lostPeer peerID: MCPeerID) {
        print("Lost peer: \(peerID.displayName)")
        DispatchQueue.main.async {
            self.nearbyPlayers.removeAll { $0 == peerID.displayName }
        }
    }
    
    func browser(_ browser: MCNearbyServiceBrowser, foundPeer peerID: MCPeerID, withDiscoveryInfo info: [String : String]?) {
        print("Found peer: \(peerID.displayName)")
        
        DispatchQueue.main.async {
            if !self.nearbyPlayers.contains(peerID.displayName) {
                self.nearbyPlayers.append(peerID.displayName)
            }
        }
        
        // Auto-invite to session
        browser.invitePeer(peerID, to: session, withContext: nil, timeout: 30)
    }
}
