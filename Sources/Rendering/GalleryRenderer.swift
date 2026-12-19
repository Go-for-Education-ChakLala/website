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
            let gallery = try render(folder: folder, projectRoot: projectRoot)
            result.replaceSubrange(matchRange, with: gallery)
        }

        return result
    }

    private static func render(folder: String, projectRoot: URL) throws -> String {
        let relativeFolder = folder.hasPrefix("/") ? String(folder.dropFirst()) : folder
        let directory = projectRoot
            .appending(path: "Assets")
            .appending(path: relativeFolder)

        var isDirectory: ObjCBool = false
        guard FileManager.default.fileExists(atPath: directory.path, isDirectory: &isDirectory),
              isDirectory.boolValue
        else {
            throw ContentBuildError.missingGallery(folder)
        }

        let files = try FileManager.default.contentsOfDirectory(
            at: directory,
            includingPropertiesForKeys: nil
        )
        .filter { file in
            ["jpg", "jpeg"].contains(file.pathExtension.lowercased())
        }
        .sorted { $0.lastPathComponent < $1.lastPathComponent }

        let basePath = folder.hasSuffix("/") ? folder : folder + "/"
        let items = files.map { file -> String in
            let filename = file.lastPathComponent
            let title = file.deletingPathExtension().lastPathComponent
            let encodedFilename = filename.addingPercentEncoding(withAllowedCharacters: .urlPathAllowed)
                ?? filename
            let href = basePath + encodedFilename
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
}
