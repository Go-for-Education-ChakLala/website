import Foundation

struct Author: Sendable {
    let slug: String
    let shortName: String
    let name: String
    let displayName: String
    let position: String
    let body: String

    static func loadAll(from directory: URL) throws -> [Author] {
        try FileManager.default.contentsOfDirectory(
            at: directory,
            includingPropertiesForKeys: nil
        )
        .filter { $0.pathExtension == "md" }
        .sorted { $0.lastPathComponent < $1.lastPathComponent }
        .map { file in
            let source = try String(contentsOf: file, encoding: .utf8)
            let document = try FrontMatterDocument(parsing: source, path: file.path)
            let slug = file.deletingPathExtension().lastPathComponent
            let shortName = document["short_name"] ?? document["name"] ?? slug
            let name = document["name"] ?? shortName

            return Author(
                slug: slug,
                shortName: shortName,
                name: name,
                displayName: document["display_name"] ?? name,
                position: document["position"] ?? "",
                body: document.body
            )
        }
    }

    func writes(_ articleAuthor: String?) -> Bool {
        guard let articleAuthor else { return false }
        return [shortName, name, displayName].contains(articleAuthor)
    }
}
