import Foundation

/// Article metadata needed by the document head, loaded from the normalized
/// staging content so it exactly matches the URLs and dates Ignite renders.
struct PostMetadata: Sendable {
    let path: String
    let author: String?
    let published: Date
    let modified: Date

    var url: String {
        SiteConstants.url.appending(path: path).absoluteString
    }

    static func loadAll(from directory: URL) throws -> [PostMetadata] {
        try FileManager.default.contentsOfDirectory(
            at: directory,
            includingPropertiesForKeys: nil
        )
        .filter { $0.pathExtension == "md" }
        .sorted { $0.lastPathComponent < $1.lastPathComponent }
        .map { file in
            let source = try String(contentsOf: file, encoding: .utf8)
            let document = try FrontMatterDocument(parsing: source, path: file.path)
            guard let path = document["path"], let date = document["date"] else {
                throw ContentBuildError.missingMetadata(file.path)
            }
            let published = try ContentDate.parse(date)
            let modified = try document["lastModified"].map(ContentDate.parse) ?? published
            return PostMetadata(
                path: path,
                author: document["author"],
                published: published,
                modified: modified
            )
        }
    }
}
