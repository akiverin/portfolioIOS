import Foundation

struct FirebaseConfig {
    let apiKey: String
    let projectId: String

    static func load() -> FirebaseConfig {
        guard
            let url = Bundle.main.url(forResource: "GoogleService-Info", withExtension: "plist"),
            let data = try? Data(contentsOf: url),
            let object = try? PropertyListSerialization.propertyList(from: data, format: nil) as? [String: Any],
            let apiKey = object["API_KEY"] as? String,
            let projectId = object["PROJECT_ID"] as? String
        else {
            return FirebaseConfig(apiKey: "", projectId: "")
        }

        return FirebaseConfig(apiKey: apiKey, projectId: projectId)
    }
}
