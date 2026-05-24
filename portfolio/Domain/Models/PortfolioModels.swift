import Foundation

protocol PortfolioItem: Identifiable, Hashable {
    var id: String { get }
    var title: String { get }
    var desc: String { get }
    var date: Date? { get }
}

struct Project: PortfolioItem {
    let id: String
    var title: String
    var desc: String
    var date: Date?
    var coverType: String
    var cover: String
    var link: URL?
    var github: URL?
    var behance: URL?
    var disabled: Bool

    var coverURL: URL? {
        if cover.hasPrefix("http") {
            return URL(string: cover)
        }
        guard !cover.isEmpty else { return nil }
        let encoded = cover.addingPercentEncoding(withAllowedCharacters: .urlPathAllowed) ?? cover
        return URL(string: "https://andkiv.com/assets/projects/\(encoded)")
    }

    var isVideoCover: Bool {
        coverType.lowercased().contains("video") || cover.lowercased().hasSuffix(".mp4")
    }
}

struct Achievement: PortfolioItem {
    let id: String
    var title: String
    var desc: String
    var date: Date?
    var cover: String
    var link: URL?
    var badges: [Badge]

    var coverURL: URL? {
        if cover.hasPrefix("http") {
            return URL(string: cover)
        }
        guard !cover.isEmpty else { return nil }
        let encoded = cover.addingPercentEncoding(withAllowedCharacters: .urlPathAllowed) ?? cover
        return URL(string: "https://andkiv.com/assets/achievements/\(encoded)")
    }

    var isVideoCover: Bool {
        cover.lowercased().hasSuffix(".mp4")
    }
}

struct Badge: Identifiable, Hashable {
    let id: String
    var title: String
    var color: String?
    var icon: String?
}

struct Grant: Identifiable, Hashable {
    let id: String
    var title: String
    var desc: String
    var sum: Int
    var startDate: Date?
    var endDate: Date?
    var icon: String?
}

struct ContactMessage {
    var name: String
    var email: String
    var message: String
}

struct AppUser: Identifiable, Hashable {
    let id: String
    var email: String
    var displayName: String
    var photoURL: URL?
    var role: String
    var createdAt: Date?

    var isAdmin: Bool { role.lowercased() == "admin" }
}

struct AdminDocument: Identifiable, Hashable {
    let id: String
    var fields: [String: AdminValue]
}

enum AdminValue: Hashable {
    case string(String)
    case number(Double)
    case bool(Bool)
    case date(Date)
    case empty

    var display: String {
        switch self {
        case .string(let value):
            return value
        case .number(let value):
            return value.truncatingRemainder(dividingBy: 1) == 0 ? String(Int(value)) : String(value)
        case .bool(let value):
            return value ? "Да" : "Нет"
        case .date(let value):
            return value.formatted(date: .abbreviated, time: .omitted)
        case .empty:
            return ""
        }
    }
}
