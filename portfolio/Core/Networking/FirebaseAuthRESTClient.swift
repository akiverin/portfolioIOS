import Foundation

struct AuthPayload {
    let localId: String
    let email: String
    let idToken: String
}

final class FirebaseAuthRESTClient {
    private let config: FirebaseConfig
    private let session: URLSession

    init(config: FirebaseConfig, session: URLSession = .shared) {
        self.config = config
        self.session = session
    }

    func signIn(email: String, password: String) async throws -> AuthPayload {
        try await auth(path: "accounts:signInWithPassword", email: email, password: password)
    }

    func signUp(email: String, password: String) async throws -> AuthPayload {
        try await auth(path: "accounts:signUp", email: email, password: password)
    }

    private func auth(path: String, email: String, password: String) async throws -> AuthPayload {
        var components = URLComponents(string: "https://identitytoolkit.googleapis.com/v1/\(path)")!
        components.queryItems = [URLQueryItem(name: "key", value: config.apiKey)]
        var request = URLRequest(url: components.url!)
        request.httpMethod = "POST"
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        request.httpBody = try JSONSerialization.data(withJSONObject: [
            "email": email,
            "password": password,
            "returnSecureToken": true
        ])

        let (data, response) = try await session.data(for: request)
        guard let http = response as? HTTPURLResponse, (200...299).contains(http.statusCode) else {
            let message = (try? JSONSerialization.jsonObject(with: data) as? [String: Any])
                .flatMap { $0["error"] as? [String: Any] }?["message"] as? String
            throw NetworkError.firestore(message ?? "Ошибка авторизации Firebase.")
        }
        guard
            let json = try JSONSerialization.jsonObject(with: data) as? [String: Any],
            let localId = json["localId"] as? String,
            let email = json["email"] as? String,
            let token = json["idToken"] as? String
        else {
            throw NetworkError.invalidResponse
        }
        return AuthPayload(localId: localId, email: email, idToken: token)
    }
}
