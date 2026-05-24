import Foundation

protocol AuthRepository {
    func signIn(email: String, password: String) async throws -> (AppUser, String)
    func signUp(email: String, password: String, name: String) async throws -> (AppUser, String)
}

final class FirebaseAuthRepository: AuthRepository {
    private let authClient: FirebaseAuthRESTClient
    private let firestoreClient: FirestoreRESTClient
    private let decoder = FirestoreDecoder()

    init(authClient: FirebaseAuthRESTClient, firestoreClient: FirestoreRESTClient) {
        self.authClient = authClient
        self.firestoreClient = firestoreClient
    }

    func signIn(email: String, password: String) async throws -> (AppUser, String) {
        let payload = try await authClient.signIn(email: email, password: password)
        let user = try await loadUser(payload: payload, fallbackName: email.components(separatedBy: "@").first ?? "Пользователь")
        return (user, payload.idToken)
    }

    func signUp(email: String, password: String, name: String) async throws -> (AppUser, String) {
        let payload = try await authClient.signUp(email: email, password: password)
        try await firestoreClient.addDocument(collection: "users", fields: [
            "email": .string(email),
            "displayName": .string(name),
            "role": .string("user"),
            "createdAt": .timestamp(Date())
        ], token: payload.idToken)
        return (AppUser(id: payload.localId, email: email, displayName: name, photoURL: nil, role: "user", createdAt: Date()), payload.idToken)
    }

    private func loadUser(payload: AuthPayload, fallbackName: String) async throws -> AppUser {
        let users = try await firestoreClient.fetchDocuments(collection: "users", token: payload.idToken)
        let document = users.first { $0.id == payload.localId || decoder.string($0.raw, "email") == payload.email }
        guard let document else {
            return AppUser(id: payload.localId, email: payload.email, displayName: fallbackName, photoURL: nil, role: "user", createdAt: nil)
        }
        let fields = document.raw
        return AppUser(
            id: document.id,
            email: decoder.string(fields, "email").isEmpty ? payload.email : decoder.string(fields, "email"),
            displayName: decoder.string(fields, "displayName").isEmpty ? fallbackName : decoder.string(fields, "displayName"),
            photoURL: decoder.optionalString(fields, "photoURL").flatMap(URL.init(string:)),
            role: decoder.optionalString(fields, "role") ?? "user",
            createdAt: decoder.date(fields, "createdAt")
        )
    }
}
