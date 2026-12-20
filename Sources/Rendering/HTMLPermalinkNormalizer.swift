import Foundation

/// Ignite writes every page as `path/index.html`. The existing site uses literal
/// `.html` files, so flatten only those directories after Ignite has rendered.
enum HTMLPermalinkNormalizer {
    static func apply(to buildDirectory: URL) throws {
        let fileManager = FileManager.default
        guard let enumerator = fileManager.enumerator(
            at: buildDirectory,
            includingPropertiesForKeys: nil
        ) else {
            return
        }

        var directories: [URL] = []
        for case let url as URL in enumerator {
            var isDirectory: ObjCBool = false
            guard fileManager.fileExists(atPath: url.path, isDirectory: &isDirectory),
                  isDirectory.boolValue,
                  url.pathExtension == "html"
            else {
                continue
            }

            let index = url.appending(path: "index.html")
            if fileManager.fileExists(atPath: index.path) {
                directories.append(url)
            }
        }

        for directory in directories {
            let index = directory.appending(path: "index.html")
            let temporary = directory.deletingLastPathComponent().appending(
                path: ".\(directory.lastPathComponent).\(UUID().uuidString).tmp"
            )

            try fileManager.moveItem(at: index, to: temporary)
            try fileManager.removeItem(at: directory)
            try fileManager.moveItem(at: temporary, to: directory)
        }

        let sitemap = buildDirectory.appending(path: "sitemap.xml")
        if fileManager.fileExists(atPath: sitemap.path) {
            let xml = try String(contentsOf: sitemap, encoding: .utf8)
                .replacingOccurrences(of: ".html/</loc>", with: ".html</loc>")
            try Data(xml.utf8).write(to: sitemap)
        }
    }
}
