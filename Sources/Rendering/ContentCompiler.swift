import Foundation

/// Prepares an isolated Ignite source tree without rewriting the authored files.
/// This derives legacy permalinks and normalizes ISO dates for Ignite 0.7.2.
enum ContentCompiler {
    static func prepare(projectRoot: URL) throws -> URL {
        let fileManager = FileManager.default
        let staging = projectRoot
            .appending(path: ".build")
            .appending(path: "ignite-source")

        if fileManager.fileExists(atPath: staging.path) {
            try fileManager.removeItem(at: staging)
        }

        let postsDirectory = staging
            .appending(path: "Content")
            .appending(path: "posts")
        try fileManager.createDirectory(at: postsDirectory, withIntermediateDirectories: true)

        let sourceDirectory = projectRoot
            .appending(path: "Content")
            .appending(path: "posts")
        let files = try fileManager.contentsOfDirectory(
            at: sourceDirectory,
            includingPropertiesForKeys: nil
        )
        .filter { $0.pathExtension == "md" }
        .sorted { $0.lastPathComponent < $1.lastPathComponent }

        let buildDate = Date.now
        for file in files {
            let source = try String(contentsOf: file, encoding: .utf8)
            var document = try FrontMatterDocument(parsing: source, path: file.path)
            var dateValue = document["date"]
            if dateValue == nil || dateValue?.isEmpty == true {
                dateValue = filenameParts(for: file)?.date
            }
            guard document["title"]?.isEmpty == false,
                  let dateValue
            else {
                throw ContentBuildError.missingMetadata(file.path)
            }

            let published = try ContentDate.parse(dateValue)
            guard published <= buildDate else {
                // Jekyll's default `future: false` behavior: scheduled posts
                // remain unpublished until a build at or after their date.
                FileHandle.standardError.write(
                    Data("Warning: skipping future-dated post \(file.lastPathComponent)\n".utf8)
                )
                continue
            }
            let updated = try document["lastModified"].map(ContentDate.parse) ?? published
            let path = document["path"] ?? legacyPath(for: file, published: published)

            document["date"] = ContentDate.igniteString(from: published)
            document["lastModified"] = ContentDate.igniteString(from: updated)
            document["path"] = path
            document["layout"] = "PostPage"
            document.body = try GalleryRenderer.replacingIncludes(
                in: document.body,
                projectRoot: projectRoot
            )
            // Ignite 0.7.2 mistakes protocol-relative URLs for local paths when
            // producing absolute feed links. HTTPS is equivalent on this site.
            document.body = document.body
                .replacingOccurrences(of: "src=\"//", with: "src=\"https://")
                .replacingOccurrences(of: "href=\"//", with: "href=\"https://")
                .replacingOccurrences(of: "src='//", with: "src='https://")
                .replacingOccurrences(of: "href='//", with: "href='https://")
                .replacingOccurrences(of: "](//", with: "](https://")
                .replacingOccurrences(of: "]: //", with: "]: https://")

            try Data(document.serialized().utf8).write(
                to: postsDirectory.appending(path: file.lastPathComponent)
            )
        }

        // Ignite 0.7.2 does not follow a top-level Assets symlink reliably.
        // Copy the read-only public files into the isolated source tree instead.
        try fileManager.copyItem(
            at: projectRoot.appending(path: "Assets"),
            to: staging.appending(path: "Assets")
        )

        let includes = projectRoot.appending(path: "Includes")
        if fileManager.fileExists(atPath: includes.path) {
            try fileManager.copyItem(
                at: includes,
                to: staging.appending(path: "Includes")
            )
        }

        return staging
    }

    private static func legacyPath(for file: URL, published: Date) -> String {
        let filename = file.deletingPathExtension().lastPathComponent
        let slug = filenameParts(for: file)?.slug ?? filename
        return "/\(ContentDate.pathString(from: published))/\(slug).html"
    }

    private struct FilenameParts {
        let date: String
        let slug: String
    }

    private static func filenameParts(for file: URL) -> FilenameParts? {
        let filename = file.deletingPathExtension().lastPathComponent
        let components = filename.split(
            separator: "-",
            maxSplits: 3,
            omittingEmptySubsequences: false
        )
        guard components.count == 4,
              components[0].count == 4,
              components[1].count == 2,
              components[2].count == 2,
              Int(components[0]) != nil,
              Int(components[1]) != nil,
              Int(components[2]) != nil
        else {
            return nil
        }

        return FilenameParts(
            date: "\(components[0])-\(components[1])-\(components[2])",
            slug: String(components[3])
        )
    }
}
