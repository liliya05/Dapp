//
//  FirebaseConnectionManager.swift
//  Dapp
//
//  Created by Liliya Uzunova on 25/10/2025.
//

import Foundation
import FirebaseFirestore

class FirebaseConnectionManager: ObservableObject {
    @Published var connectedUsers: [User] = []
    @Published var isLoading = false
    
    private var db = Firestore.firestore()
    private var listener: ListenerRegistration?
    
    // MARK: - Fetch connections from Firestore
    func fetchConnectedUsersDetails(myUID: String, completion: @escaping (Error?) -> Void) {
        isLoading = true
        
        db.collection("connections")
            .document(myUID)
            .collection("myConnections")
            .getDocuments { snapshot, error in
                if let error = error {
                    completion(error)
                    self.isLoading = false
                    return
                }
                
                let uids = snapshot?.documents.map { $0.documentID } ?? []
                guard !uids.isEmpty else {
                    self.connectedUsers = []
                    self.isLoading = false
                    completion(nil)
                    return
                }
                
                self.db.collection("users")
                    .whereField("firebaseUID", in: uids)
                    .getDocuments { snap, err in
                        if let err = err {
                            completion(err)
                        } else {
                            self.connectedUsers = snap?.documents.compactMap { doc in
                                try? doc.data(as: User.self)
                            } ?? []
                            completion(nil)
                        }
                        self.isLoading = false
                    }
            }
    }
    
    // MARK: - Real-time listener
    func startListeningToConnections(myUID: String) {
        listener = db.collection("connections")
            .document(myUID)
            .collection("myConnections")
            .addSnapshotListener { snapshot, _ in
                guard snapshot != nil else { return }
                self.fetchConnectedUsersDetails(myUID: myUID) { _ in }
            }
    }
    
    func stopListening() {
        listener?.remove()
        listener = nil
    }
}
