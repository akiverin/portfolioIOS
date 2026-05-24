import Foundation
import Combine

@MainActor
final class SessionViewModel: ObservableObject {
    @Published var user: AppUser?
    @Published var token: String?
    @Published var email = ""
    @Published var password = ""
    @Published var displayName = ""
    @Published var state: LoadingState = .idle

    private let repository: AuthRepository

    init(repository: AuthRepository) {
        self.repository = repository
    }

    var isSignedIn: Bool { user != nil }

    func signIn() {
        state = .loading
        Task {
            do {
                let result = try await repository.signIn(email: email, password: password)
                user = result.0
                token = result.1
                password = ""
                state = .loaded
            } catch {
                state = .failed(error.localizedDescription)
            }
        }
    }

    func signUp() {
        state = .loading
        Task {
            do {
                let result = try await repository.signUp(email: email, password: password, name: displayName)
                user = result.0
                token = result.1
                password = ""
                state = .loaded
            } catch {
                state = .failed(error.localizedDescription)
            }
        }
    }

    func signOut() {
        user = nil
        token = nil
        state = .idle
    }
}
