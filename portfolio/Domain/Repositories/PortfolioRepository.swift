import Foundation

protocol PortfolioRepository {
    func fetchProjects() async throws -> [Project]
    func fetchAchievements() async throws -> [Achievement]
    func fetchGrants() async throws -> [Grant]
    func sendContact(_ message: ContactMessage) async throws
    func fetchAdminDocuments(collection: String, token: String) async throws -> [AdminDocument]
    func addAdminDocument(collection: String, fields: [String: FirestoreValue], token: String) async throws
    func updateAdminDocument(collection: String, id: String, fields: [String: FirestoreValue], token: String) async throws
    func deleteAdminDocument(collection: String, id: String, token: String) async throws
}

final class FirebasePortfolioRepository: PortfolioRepository {
    private let client: FirestoreRESTClient
    private let decoder = FirestoreDecoder()

    init(client: FirestoreRESTClient) {
        self.client = client
    }

    func fetchProjects() async throws -> [Project] {
        try await client.fetchDocuments(collection: "projects", orderBy: "date").map { document in
            let fields = document.raw
            return Project(
                id: document.id,
                title: decoder.string(fields, "title"),
                desc: decoder.string(fields, "desc"),
                date: decoder.date(fields, "date"),
                coverType: decoder.string(fields, "coverType"),
                cover: decoder.string(fields, "cover"),
                link: decoder.optionalString(fields, "link").flatMap(URL.init(string:)),
                github: decoder.optionalString(fields, "github").flatMap(URL.init(string:)),
                behance: decoder.optionalString(fields, "behance").flatMap(URL.init(string:)),
                disabled: decoder.bool(fields, "disabled")
            )
        }
    }

    func fetchAchievements() async throws -> [Achievement] {
        try await client.fetchDocuments(collection: "achievements", orderBy: "date").map { document in
            let fields = document.raw
            return Achievement(
                id: document.id,
                title: decoder.string(fields, "title"),
                desc: decoder.string(fields, "desc"),
                date: decoder.date(fields, "date"),
                cover: decoder.string(fields, "cover"),
                link: decoder.optionalString(fields, "link").flatMap(URL.init(string:)),
                badges: []
            )
        }
    }

    func fetchGrants() async throws -> [Grant] {
        try await client.fetchDocuments(collection: "grants", orderBy: "startDate").map { document in
            let fields = document.raw
            return Grant(
                id: document.id,
                title: decoder.string(fields, "title"),
                desc: decoder.string(fields, "desc"),
                sum: decoder.int(fields, "sum"),
                startDate: decoder.date(fields, "startDate"),
                endDate: decoder.date(fields, "endDate"),
                icon: decoder.optionalString(fields, "icon")
            )
        }
    }

    func sendContact(_ message: ContactMessage) async throws {
        try await client.addDocument(collection: "messages", fields: [
            "name": .string(message.name),
            "email": .string(message.email),
            "message": .string(message.message),
            "createdAt": .timestamp(Date())
        ])
    }

    func fetchAdminDocuments(collection: String, token: String) async throws -> [AdminDocument] {
        try await client.fetchDocuments(collection: collection, token: token).map {
            AdminDocument(id: $0.id, fields: $0.fields)
        }
    }

    func addAdminDocument(collection: String, fields: [String: FirestoreValue], token: String) async throws {
        try await client.addDocument(collection: collection, fields: fields, token: token)
    }

    func updateAdminDocument(collection: String, id: String, fields: [String: FirestoreValue], token: String) async throws {
        try await client.updateDocument(collection: collection, id: id, fields: fields, token: token)
    }

    func deleteAdminDocument(collection: String, id: String, token: String) async throws {
        try await client.deleteDocument(collection: collection, id: id, token: token)
    }
}

final class PreviewPortfolioRepository: PortfolioRepository {
    func fetchProjects() async throws -> [Project] { Project.preview }
    func fetchAchievements() async throws -> [Achievement] { Achievement.preview }
    func fetchGrants() async throws -> [Grant] { Grant.preview }
    func sendContact(_ message: ContactMessage) async throws {}
    func fetchAdminDocuments(collection: String, token: String) async throws -> [AdminDocument] { [] }
    func addAdminDocument(collection: String, fields: [String: FirestoreValue], token: String) async throws {}
    func updateAdminDocument(collection: String, id: String, fields: [String: FirestoreValue], token: String) async throws {}
    func deleteAdminDocument(collection: String, id: String, token: String) async throws {}
}

extension Project {
    static let preview = [
        Project(id: "1", title: "Portfolio 26", desc: "Современный сайт-портфолио с Firebase, админ-панелью и продуманной дизайн-системой.", date: Date(), coverType: "image", cover: "", link: URL(string: "https://andkiv.com"), github: nil, behance: nil, disabled: false),
        Project(id: "2", title: "Mobile Portfolio", desc: "Нативное iOS-приложение, повторяющее ключевые сценарии портфолио.", date: Date(), coverType: "image", cover: "", link: nil, github: nil, behance: nil, disabled: false)
    ]
}

extension Achievement {
    static let preview = [
        Achievement(id: "1", title: "Красный диплом бакалавриата", desc: "Завершение программы с отличием и проектной специализацией.", date: Date(), cover: "", link: nil, badges: []),
        Achievement(id: "2", title: "Научные публикации", desc: "Участие в конференциях и исследовательских проектах.", date: Date(), cover: "", link: nil, badges: [])
    ]
}

extension Grant {
    static let preview = [
        Grant(id: "1", title: "Стипендия Правительства Москвы", desc: "Поддержка образовательных и исследовательских результатов.", sum: 6500, startDate: Date(), endDate: Date(), icon: "moscow")
    ]
}
