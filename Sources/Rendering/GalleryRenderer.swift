import Foundation

/// Expands the legacy Jekyll gallery include while preparing content for Ignite.
enum GalleryRenderer {
    private static let includePattern = #"\{%\s*include\s+image-gallery\.html\s+folder="([^"]+)"\s*%\}"#

    static func replacingIncludes(in source: String, projectRoot: URL) throws -> String {
        let expression = try NSRegularExpression(pattern: includePattern)
        let matches = expression.matches(
            in: source,
            range: NSRange(source.startIndex..., in: source)
        )
        var result = source

        for match in matches.reversed() {
            guard let matchRange = Range(match.range, in: result),
                  let folderRange = Range(match.range(at: 1), in: result)
            else {
                continue
            }
            let folder = String(result[folderRange])
            let gallery = render(folder: folder, projectRoot: projectRoot)
            result.replaceSubrange(matchRange, with: gallery)
        }

        return result
    }

    private static func render(folder: String, projectRoot: URL) -> String {
        let fileManager = FileManager.default
        let relativeFolder = folder.hasPrefix("/") ? String(folder.dropFirst()) : folder
        let directory = projectRoot
            .appending(path: "Assets")
            .appending(path: relativeFolder)

        var files: [URL] = []
        var isDirectory: ObjCBool = false
        if fileManager.fileExists(atPath: directory.path, isDirectory: &isDirectory),
           isDirectory.boolValue,
           let enumerator = fileManager.enumerator(
               at: directory,
               includingPropertiesForKeys: nil
           ) {
            for case let file as URL in enumerator {
                var fileIsDirectory: ObjCBool = false
                guard fileManager.fileExists(atPath: file.path, isDirectory: &fileIsDirectory),
                      !fileIsDirectory.boolValue,
                      ["jpg", "jpeg"].contains(file.pathExtension.lowercased())
                else {
                    continue
                }
                files.append(file)
            }
        } else {
            // Jekyll rendered an empty gallery for a missing folder.
            FileHandle.standardError.write(
                Data("Warning: gallery directory does not exist: \(folder)\n".utf8)
            )
        }

        let basePath = folder.hasSuffix("/") ? folder : folder + "/"
        let items = files
            .sorted { relativePath(for: $0, in: directory) < relativePath(for: $1, in: directory) }
            .map { file -> String in
                let title = file.deletingPathExtension().lastPathComponent
                let relativePath = relativePath(for: file, in: directory)
                let encodedPath = relativePath
                    .split(separator: "/", omittingEmptySubsequences: false)
                    .map { component in
                        let component = String(component)
                        return component.addingPercentEncoding(withAllowedCharacters: .urlPathAllowed)
                            ?? component
                    }
                    .joined(separator: "/")
                let href = basePath + encodedPath
                let thumbnail = "https://images.weserv.nl/?url=gfe-chaklala.org\(href)&w=400&h=400&output=jpg&q=50&t=square"

                return """
                <li>
                  <a href="\(href.htmlEscaped)" title="\(title.htmlEscaped)">
                    <img src="\(thumbnail.htmlEscaped)" alt="\(title.htmlEscaped)" title="\(title.htmlEscaped)" />
                  </a>
                </li>
                """
            }.joined(separator: "\n")

        return """
        <style>
        .image-gallery {overflow: auto; margin-left: -1%!important;}
        .image-gallery li {float: left; display: block; margin: 0 0 1% 1%; width: 30%;}
        .image-gallery li a {text-align: center; text-decoration: none!important; color: #777;}
        .image-gallery li a span {display: block; text-overflow: ellipsis; overflow: hidden; white-space: nowrap; padding: 3px 0;}
        .image-gallery li a img {width: 100%; display: block;}
        </style>
        <ul class="image-gallery">
        \(items)
        </ul>
        """
    }

    private static func relativePath(for file: URL, in directory: URL) -> String {
        let directoryPath = directory.standardizedFileURL.path
        let prefix = directoryPath.hasSuffix("/") ? directoryPath : directoryPath + "/"
        let filePath = file.standardizedFileURL.path
        return filePath.hasPrefix(prefix)
            ? String(filePath.dropFirst(prefix.count))
            : file.lastPathComponent
    }
}
