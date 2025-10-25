//
//  NearbyConnectionManager.swift
//  Dapp
//
//  Created by Ivaila Yacheva on 23.10.25.
//


import Foundation
import MultipeerConnectivity

class NearbyConnectionManager: NSObject, ObservableObject {
    static let shared = NearbyConnectionManager()
    
    @Published var nearbyPeersFound = 0
    @Published var connectedPeers: [String] = []
    
    private let serviceType = "dapp-vibe"
    private var peerID: MCPeerID!
    private var session: MCSession!
    private var advertiser: MCNearbyServiceAdvertiser?
    private var browser: MCNearbyServiceBrowser?
    
    override init() {
        super.init()
        setupPeerID()
        setupSession()
    }
    
    private func setupPeerID() {
        let username = UserDefaults.standard.string(forKey: "currentUsername") ?? UIDevice.current.name
        peerID = MCPeerID(displayName: username)
    }
    
    private func setupSession() {
        session = MCSession(peer: peerID, securityIdentity: nil, encryptionPreference: .none)
        session.delegate = self
    }
    
    func startAdvertising() {
        advertiser = MCNearbyServiceAdvertiser(peer: peerID, discoveryInfo: nil, serviceType: serviceType)
        advertiser?.delegate = self
        advertiser?.startAdvertisingPeer()
        print("Started advertising as \(peerID.displayName)")
    }
    
    func startBrowsing() {
        browser = MCNearbyServiceBrowser(peer: peerID, serviceType: serviceType)
        browser?.delegate = self
        browser?.startBrowsingForPeers()
        print("Started browsing for peers")
    }
    
    func stopAdvertising() {
        advertiser?.stopAdvertisingPeer()
    }
    
    func stopBrowsing() {
        browser?.stopBrowsingForPeers()
    }
    
    func sendDapUp() {
        guard !session.connectedPeers.isEmpty else { return }
        
        let connectionData: [String: String] = [
            "action": "dapup",
            "username": peerID.displayName,
            "timestamp": "\(Date().timeIntervalSince1970)"
        ]
        
        if let data = try? JSONEncoder().encode(connectionData) {
            try? session.send(data, toPeers: session.connectedPeers, with: .reliable)
            print("Sent dap up to \(session.connectedPeers.count) peers")
        }
        
        saveConnection(peerID.displayName)
    }
    
    private func saveConnection(_ username: String) {
        print("Connection saved with \(username)")
        
        MockGameData.shared.addConnection(username: username)
        
        if !connectedPeers.contains(username) {
            connectedPeers.append(username)
        }
    }
}

extension NearbyConnectionManager: MCSessionDelegate {
    func session(_ session: MCSession, peer peerID: MCPeerID, didChange state: MCSessionState) {
        DispatchQueue.main.async {
            switch state {
            case .connected:
                print("Connected to \(peerID.displayName)")
                self.nearbyPeersFound += 1
            case .notConnected:
                print("Not connected to \(peerID.displayName)")
                self.nearbyPeersFound = max(0, self.nearbyPeersFound - 1)
            case .connecting:
                print("Connecting to \(peerID.displayName)")
            @unknown default:
                break
            }
        }
    }
    
    func session(_ session: MCSession, didReceive data: Data, fromPeer peerID: MCPeerID) {
        if let connectionData = try? JSONDecoder().decode([String: String].self, from: data) {
            if connectionData["action"] == "dapup" {
                DispatchQueue.main.async {
                    self.saveConnection(peerID.displayName)
                }
            }
        }
    }
    
    func session(_ session: MCSession, didReceive stream: InputStream, withName streamName: String, fromPeer peerID: MCPeerID) {}
    
    func session(_ session: MCSession, didStartReceivingResourceWithName resourceName: String, fromPeer peerID: MCPeerID, with progress: Progress) {}
    
    func session(_ session: MCSession, didFinishReceivingResourceWithName resourceName: String, fromPeer peerID: MCPeerID, at localURL: URL?, withError error: Error?) {}
}

extension NearbyConnectionManager: MCNearbyServiceAdvertiserDelegate {
    func advertiser(_ advertiser: MCNearbyServiceAdvertiser, didReceiveInvitationFromPeer peerID: MCPeerID, withContext context: Data?, invitationHandler: @escaping (Bool, MCSession?) -> Void) {
        invitationHandler(true, session)
    }
}

extension NearbyConnectionManager: MCNearbyServiceBrowserDelegate {
    func browser(_ browser: MCNearbyServiceBrowser, foundPeer peerID: MCPeerID, withDiscoveryInfo info: [String : String]?) {
        browser.invitePeer(peerID, to: session, withContext: nil, timeout: 10)
    }
    
    func browser(_ browser: MCNearbyServiceBrowser, lostPeer peerID: MCPeerID) {
        print("Lost peer: \(peerID.displayName)")
    }
}
