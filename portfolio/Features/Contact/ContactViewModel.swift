import Foundation
import Combine

@MainActor
final class ContactViewModel: ObservableObject {
    @Published var name = ""
    @Published var email = ""
    @Published var message = ""
    @Published var state: LoadingState = .idle
    @Published var sent = false

    private var repository: PortfolioRepository

    init(repository: PortfolioRepository) {
        self.repository = repository
    }

    func configure(repository: PortfolioRepository) {
        self.repository = repository
    }

    var canSubmit: Bool {
        !name.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty &&
        email.contains("@") &&
        message.trimmingCharacters(in: .whitespacesAndNewlines).count >= 10
    }

    func submit() {
        guard canSubmit else { return }
        state = .loading
        Task {
            do {
                try await repository.sendContact(ContactMessage(name: name, email: email, message: message))
                sent = true
                state = .loaded
                message = ""
            } catch {
                state = .failed(error.localizedDescription)
            }
        }
    }
}
