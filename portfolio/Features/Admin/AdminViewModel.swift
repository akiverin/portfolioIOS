import Foundation
import Combine

struct AdminSection: Identifiable, Hashable {
    let id: String
    let title: String
    let icon: String
    let fields: [String]

    static let all = [
        AdminSection(id: "projects", title: "Проекты", icon: "folder", fields: ["title", "desc", "cover", "coverType", "link", "github", "date", "disabled"]),
        AdminSection(id: "achievements", title: "Достижения", icon: "trophy", fields: ["title", "desc", "cover", "link", "date"]),
        AdminSection(id: "grants", title: "Гранты", icon: "wallet.pass", fields: ["title", "desc", "sum", "icon", "startDate", "endDate"]),
        AdminSection(id: "messages", title: "Сообщения", icon: "envelope", fields: ["name", "email", "message", "createdAt"]),
        AdminSection(id: "users", title: "Пользователи", icon: "person.2", fields: ["displayName", "email", "role", "photoURL", "createdAt"]),
        AdminSection(id: "badges", title: "Бейджи", icon: "tag", fields: ["title", "color", "icon"])
    ]
}

@MainActor
final class AdminViewModel: ObservableObject {
    @Published var selected = AdminSection.all[0]
    @Published var documents: [AdminDocument] = []
    @Published var state: LoadingState = .idle
    @Published var draft: [String: String] = [:]
    @Published var editingDocument: AdminDocument?
    @Published var editDraft: [String: String] = [:]

    private let repository: PortfolioRepository
    private let token: String

    init(repository: PortfolioRepository, token: String) {
        self.repository = repository
        self.token = token
    }

    func select(_ section: AdminSection) {
        selected = section
        draft = [:]
        cancelEditing()
        load()
    }

    func load() {
        state = .loading
        Task {
            do {
                documents = try await repository.fetchAdminDocuments(collection: selected.id, token: token)
                state = documents.isEmpty ? .empty : .loaded
            } catch {
                state = .failed(error.localizedDescription)
            }
        }
    }

    func saveDraft() {
        let fields = firestoreFields(from: draft)
        state = .loading
        Task {
            do {
                try await repository.addAdminDocument(collection: selected.id, fields: fields, token: token)
                draft = [:]
                load()
            } catch {
                state = .failed(error.localizedDescription)
            }
        }
    }

    func beginEditing(_ document: AdminDocument) {
        editingDocument = document
        editDraft = selected.fields.reduce(into: [String: String]()) { result, field in
            result[field] = document.fields[field]?.display ?? ""
        }
    }

    func cancelEditing() {
        editingDocument = nil
        editDraft = [:]
    }

    func updateEditingDocument() {
        guard let editingDocument else { return }
        let fields = firestoreFields(from: editDraft)
        guard !fields.isEmpty else { return }
        state = .loading
        Task {
            do {
                try await repository.updateAdminDocument(collection: selected.id, id: editingDocument.id, fields: fields, token: token)
                cancelEditing()
                load()
            } catch {
                state = .failed(error.localizedDescription)
            }
        }
    }

    func delete(_ document: AdminDocument) {
        Task {
            do {
                try await repository.deleteAdminDocument(collection: selected.id, id: document.id, token: token)
                load()
            } catch {
                state = .failed(error.localizedDescription)
            }
        }
    }

    private func firestoreFields(from values: [String: String]) -> [String: FirestoreValue] {
        values.reduce(into: [String: FirestoreValue]()) { result, pair in
            let value = pair.value.trimmingCharacters(in: .whitespacesAndNewlines)
            guard !value.isEmpty else { return }
            if pair.key.lowercased().contains("date") {
                result[pair.key] = .timestamp(Date())
            } else if let int = Int(value) {
                result[pair.key] = .int(int)
            } else if let double = Double(value.replacingOccurrences(of: ",", with: ".")) {
                result[pair.key] = .double(double)
            } else if value == "true" || value == "false" {
                result[pair.key] = .bool(value == "true")
            } else {
                result[pair.key] = .string(value)
            }
        }
    }
}
