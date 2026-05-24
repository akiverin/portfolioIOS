import Foundation

enum NetworkError: LocalizedError {
    case invalidURL
    case invalidResponse
    case firestore(String)

    var errorDescription: String? {
        switch self {
        case .invalidURL:
            return "Некорректный URL запроса."
        case .invalidResponse:
            return "Сервер вернул неожиданный ответ."
        case .firestore(let message):
            return message
        }
    }
}

final class FirestoreRESTClient {
    private let config: FirebaseConfig
    private let session: URLSession
    private let decoder = FirestoreDecoder()

    init(config: FirebaseConfig, session: URLSession = .shared) {
        self.config = config
        self.session = session
    }

    func fetchDocuments(collection: String, orderBy: String? = nil, descending: Bool = true, token: String? = nil) async throws -> [FirestoreDocument] {
        var components = baseComponents(collection: collection)
        if let orderBy {
            components.queryItems?.append(URLQueryItem(name: "orderBy", value: "\(orderBy) \(descending ? "desc" : "asc")"))
        }
        let response = try await request(components: components, method: "GET", body: nil, token: token)
        guard let documents = response["documents"] as? [[String: Any]] else { return [] }
        return documents.map(decoder.document)
    }

    func addDocument(collection: String, fields: [String: FirestoreValue], token: String? = nil) async throws {
        let body = ["fields": fields.mapValues(\.json)]
        _ = try await request(components: baseComponents(collection: collection), method: "POST", body: body, token: token)
    }

    func updateDocument(collection: String, id: String, fields: [String: FirestoreValue], token: String) async throws {
        var components = baseComponents(collection: "\(collection)/\(id)")
        components.queryItems?.append(contentsOf: fields.keys.map { URLQueryItem(name: "updateMask.fieldPaths", value: $0) })
        let body = ["fields": fields.mapValues(\.json)]
        _ = try await request(components: components, method: "PATCH", body: body, token: token)
    }

    func deleteDocument(collection: String, id: String, token: String) async throws {
        _ = try await request(components: baseComponents(collection: "\(collection)/\(id)"), method: "DELETE", body: nil, token: token)
    }

    private func baseComponents(collection: String) -> URLComponents {
        var components = URLComponents()
        components.scheme = "https"
        components.host = "firestore.googleapis.com"
        components.path = "/v1/projects/\(config.projectId)/databases/(default)/documents/\(collection)"
        components.queryItems = [URLQueryItem(name: "key", value: config.apiKey)]
        return components
    }

    private func request(components: URLComponents, method: String, body: Any?, token: String?) async throws -> [String: Any] {
        guard let url = components.url else { throw NetworkError.invalidURL }
        var request = URLRequest(url: url)
        request.httpMethod = method
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        if let token {
            request.setValue("Bearer \(token)", forHTTPHeaderField: "Authorization")
        }
        if let body {
            request.httpBody = try JSONSerialization.data(withJSONObject: body)
        }

        let (data, response) = try await session.data(for: request)
        guard let http = response as? HTTPURLResponse else { throw NetworkError.invalidResponse }
        if !(200...299).contains(http.statusCode) {
            let message = (try? JSONSerialization.jsonObject(with: data) as? [String: Any])
                .flatMap { $0["error"] as? [String: Any] }?["message"] as? String
            throw NetworkError.firestore(message ?? "Firestore вернул код \(http.statusCode).")
        }
        guard !data.isEmpty else { return [:] }
        return (try? JSONSerialization.jsonObject(with: data) as? [String: Any]) ?? [:]
    }
}

struct FirestoreDocument: Hashable {
    let id: String
    let fields: [String: AdminValue]
    let raw: [String: Any]

    static func == (lhs: FirestoreDocument, rhs: FirestoreDocument) -> Bool { lhs.id == rhs.id && lhs.fields == rhs.fields }
    func hash(into hasher: inout Hasher) { hasher.combine(id) }
}

enum FirestoreValue {
    case string(String)
    case int(Int)
    case double(Double)
    case bool(Bool)
    case timestamp(Date)

    var json: [String: Any] {
        switch self {
        case .string(let value):
            return ["stringValue": value]
        case .int(let value):
            return ["integerValue": String(value)]
        case .double(let value):
            return ["doubleValue": value]
        case .bool(let value):
            return ["booleanValue": value]
        case .timestamp(let value):
            return ["timestampValue": ISO8601DateFormatter().string(from: value)]
        }
    }
}

final class FirestoreDecoder {
    private let iso = ISO8601DateFormatter()

    func document(_ json: [String: Any]) -> FirestoreDocument {
        let name = json["name"] as? String ?? UUID().uuidString
        let id = name.components(separatedBy: "/").last ?? name
        let rawFields = json["fields"] as? [String: Any] ?? [:]
        let adminFields = rawFields.mapValues(adminValue)
        return FirestoreDocument(id: id, fields: adminFields, raw: rawFields)
    }

    func string(_ fields: [String: Any], _ key: String) -> String {
        (fields[key] as? [String: Any]).flatMap { $0["stringValue"] as? String } ?? ""
    }

    func optionalString(_ fields: [String: Any], _ key: String) -> String? {
        let value = string(fields, key)
        return value.isEmpty ? nil : value
    }

    func int(_ fields: [String: Any], _ key: String) -> Int {
        let field = fields[key] as? [String: Any]
        if let integer = field?["integerValue"] as? String { return Int(integer) ?? 0 }
        if let double = field?["doubleValue"] as? Double { return Int(double) }
        return 0
    }

    func bool(_ fields: [String: Any], _ key: String) -> Bool {
        (fields[key] as? [String: Any])?["booleanValue"] as? Bool ?? false
    }

    func date(_ fields: [String: Any], _ key: String) -> Date? {
        ((fields[key] as? [String: Any])?["timestampValue"] as? String).flatMap(iso.date)
    }

    private func adminValue(_ json: Any) -> AdminValue {
        guard let field = json as? [String: Any] else { return .empty }
        if let value = field["stringValue"] as? String { return .string(value) }
        if let value = field["integerValue"] as? String { return .number(Double(value) ?? 0) }
        if let value = field["doubleValue"] as? Double { return .number(value) }
        if let value = field["booleanValue"] as? Bool { return .bool(value) }
        if let value = field["timestampValue"] as? String, let date = iso.date(from: value) { return .date(date) }
        return .string("Сложное поле")
    }
}
