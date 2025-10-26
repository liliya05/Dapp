import Foundation
import FirebaseFirestore
import FirebaseAuth

struct GameSession: Codable {
    let id: String
    let totalPlayers: Int
    let vibeBearerHint: String
    let endTime: Date
    let vibeBearerUID: String?
    var players: [GamePlayer]
    
    enum CodingKeys: String, CodingKey {
        case id, totalPlayers, vibeBearerHint, endTime, vibeBearerUID, players
    }
}

struct GamePlayer: Codable, Identifiable {
    let id: String // firebaseUID
    let username: String
    let firstName: String
    let lastName: String
    let joinedAt: Date
    let role: String // "bearer" or "seeker"
    
    var fullName: String {
        return "\(firstName) \(lastName)"
    }
}

class GameData: ObservableObject {
    @Published var currentGame: GameSession?
    @Published var isInGame = false
    @Published var myRole: PlayerRole = .seeker
    @Published var playersInGame: [GamePlayer] = []
    @Published var connections: [String] = []

    private var db = Firestore.firestore()
    private var gameListener: ListenerRegistration?

    static let shared = GameData()

    init() {
        startListeningToGame()
    }
    
    deinit {
        gameListener?.remove()
    }
    
    // MARK: - Real-time game listener
    func startListeningToGame() {
        let gameId = "currentGameId"
        gameListener = db.collection("games").document(gameId).addSnapshotListener { [weak self] snapshot, error in
            guard let self = self else { return }
            
            if let error = error {
                print("Error listening to game: \(error.localizedDescription)")
                return
            }
            
            guard let snapshot = snapshot, snapshot.exists, let data = snapshot.data() else {
                print("No game data found")
                return
            }
            
            // Parse game data
            guard let endTimeTimestamp = data["endTime"] as? Timestamp else { return }
            let endTimeDate = endTimeTimestamp.dateValue()
            
            // Parse players array
            var players: [GamePlayer] = []
            if let playersData = data["players"] as? [[String: Any]] {
                for playerDict in playersData {
                    if let uid = playerDict["id"] as? String,
                       let username = playerDict["username"] as? String,
                       let firstName = playerDict["firstName"] as? String,
                       let lastName = playerDict["lastName"] as? String,
                       let role = playerDict["role"] as? String,
                       let joinedAtTimestamp = playerDict["joinedAt"] as? Timestamp {
                        
                        let player = GamePlayer(
                            id: uid,
                            username: username,
                            firstName: firstName,
                            lastName: lastName,
                            joinedAt: joinedAtTimestamp.dateValue(),
                            role: role
                        )
                        players.append(player)
                    }
                }
            }
            
            DispatchQueue.main.async {
                self.currentGame = GameSession(
                    id: snapshot.documentID,
                    totalPlayers: players.count,
                    vibeBearerHint: data["vibeBearerHint"] as? String ?? "",
                    endTime: endTimeDate,
                    vibeBearerUID: data["vibeBearerUID"] as? String,
                    players: players
                )
                self.playersInGame = players
                
                // Check if current user is in game
                if let currentUID = Auth.auth().currentUser?.uid {
                    self.isInGame = players.contains(where: { $0.id == currentUID })
                    
                    // Set role if in game
                    if let myPlayer = players.first(where: { $0.id == currentUID }) {
                        self.myRole = myPlayer.role == "bearer" ? .bearer : .seeker
                    }
                }
            }
        }
    }
    
    // MARK: - Join game
    func joinGame(completion: ((Bool) -> Void)? = nil) {
        guard let currentUser = Auth.auth().currentUser else {
            completion?(false)
            return
        }
        
        let uid = currentUser.uid
        
        // First fetch user details
        db.collection("users").document(uid).getDocument { [weak self] snapshot, error in
            guard let self = self,
                  let snapshot = snapshot,
                  snapshot.exists,
                  let data = snapshot.data() else {
                print("Error fetching user data: \(error?.localizedDescription ?? "Unknown")")
                completion?(false)
                return
            }
            
            let username = data["username"] as? String ?? ""
            let firstName = data["firstName"] as? String ?? ""
            let lastName = data["lastName"] as? String ?? ""
            
            // Randomly assign role (or use your logic)
            let assignedRole: PlayerRole = Bool.random() ? .bearer : .seeker
            self.myRole = assignedRole
            
            let gameRef = self.db.collection("games").document("currentGameId")
            
            // Use transaction to add player
            self.db.runTransaction({ (transaction, errorPointer) -> Any? in
                let snapshot: DocumentSnapshot
                do {
                    try snapshot = transaction.getDocument(gameRef)
                } catch let fetchError {
                    errorPointer?.pointee = fetchError as NSError
                    return nil
                }
                
                var playersData = snapshot.data()?["players"] as? [[String: Any]] ?? []
                
                // Check if already in game
                let alreadyInGame = playersData.contains(where: { ($0["id"] as? String) == uid })
                if alreadyInGame {
                    return nil
                }
                
                // Add new player
                let newPlayer: [String: Any] = [
                    "id": uid,
                    "username": username,
                    "firstName": firstName,
                    "lastName": lastName,
                    "joinedAt": Timestamp(date: Date()),
                    "role": assignedRole == .bearer ? "bearer" : "seeker"
                ]
                
                playersData.append(newPlayer)
                
                var updates: [String: Any] = [
                    "players": playersData,
                    "totalPlayers": playersData.count
                ]
                
                // If assigned bearer, update hint
                if assignedRole == .bearer {
                    updates["vibeBearerUID"] = uid
                }
                
                transaction.updateData(updates, forDocument: gameRef)
                return nil
            }) { (result, error) in
                if let error = error {
                    print("Failed to join game: \(error.localizedDescription)")
                    completion?(false)
                } else {
                    print("Successfully joined game as \(assignedRole)")
                    DispatchQueue.main.async {
                        self.isInGame = true
                    }
                    completion?(true)
                }
            }
        }
    }

    // MARK: - Leave game
    func leaveGame(username: String) {
        guard let currentUID = Auth.auth().currentUser?.uid else { return }
        
        let gameRef = db.collection("games").document("currentGameId")

        db.runTransaction({ (transaction, errorPointer) -> Any? in
            let snapshot: DocumentSnapshot
            do {
                try snapshot = transaction.getDocument(gameRef)
            } catch let fetchError {
                errorPointer?.pointee = fetchError as NSError
                return nil
            }
            
            var playersData = snapshot.data()?["players"] as? [[String: Any]] ?? []
            
            // Remove player
            playersData.removeAll(where: { ($0["id"] as? String) == currentUID })
            
            transaction.updateData([
                "players": playersData,
                "totalPlayers": playersData.count
            ], forDocument: gameRef)
            
            return nil
        }) { [weak self] (result, error) in
            if let error = error {
                print("Error leaving game: \(error.localizedDescription)")
            } else {
                print("Successfully left the game")
                DispatchQueue.main.async {
                    self?.isInGame = false
                }
            }
        }
    }
    
    // MARK: - Save connection after dap up
    func saveConnection(withUserUID: String, completion: ((Bool) -> Void)? = nil) {
        guard let myUID = Auth.auth().currentUser?.uid else {
            completion?(false)
            return
        }
        
        // Don't connect with yourself
        guard myUID != withUserUID else {
            completion?(false)
            return
        }
        
        let batch = db.batch()
        
        // Add to my connections
        let myConnectionRef = db.collection("connections")
            .document(myUID)
            .collection("myConnections")
            .document(withUserUID)
        
        batch.setData([
            "connectedAt": Timestamp(date: Date()),
            "uid": withUserUID
        ], forDocument: myConnectionRef)
        
        // Add to their connections
        let theirConnectionRef = db.collection("connections")
            .document(withUserUID)
            .collection("myConnections")
            .document(myUID)
        
        batch.setData([
            "connectedAt": Timestamp(date: Date()),
            "uid": myUID
        ], forDocument: theirConnectionRef)
        
        batch.commit { error in
            if let error = error {
                print("Error saving connection: \(error.localizedDescription)")
                completion?(false)
            } else {
                print("✅ Connection saved with \(withUserUID)")
                DispatchQueue.main.async {
                    if !self.connections.contains(withUserUID) {
                        self.connections.append(withUserUID)
                    }
                }
                completion?(true)
            }
        }
    }
    
    func addConnection(username: String) {
        if !connections.contains(username) {
            connections.append(username)
        }
    }
    
    // Computed property for formatted time remaining
    var timeRemainingFormatted: String {
        guard let game = currentGame else { return "0:00" }
        let remaining = game.endTime.timeIntervalSinceNow
        if remaining <= 0 { return "0:00" }
        let minutes = Int(remaining) / 60
        let seconds = Int(remaining) % 60
        return String(format: "%d:%02d", minutes, seconds)
    }
}
