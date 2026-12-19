import Foundation

/// Restores the feed identities and timestamp formatting used by jekyll-feed.
enum AtomFeedCompatibility {
    private struct EntryMetadata {
        let path: String
        let published: Date
        let updated: Date
    }

    static func apply(
        sourceDirectory: URL,
        feedURL: URL,
        siteURL: URL,
        buildDate: Date = .now
    ) throws {
        let metadata = try loadMetadata(
            sourceDirectory: sourceDirectory,
            siteURL: siteURL
        )
        var feed = try String(contentsOf: feedURL, encoding: .utf8)
        guard feed.contains("<feed") else {
            throw ContentBuildError.invalidFeed("missing feed element")
        }

        let entryRegex = try NSRegularExpression(
            pattern: "<entry>.*?</entry>",
            options: [.dotMatchesLineSeparators]
        )
        let matches = entryRegex.matches(
            in: feed,
            range: NSRange(feed.startIndex..., in: feed)
        )

        for match in matches.reversed() {
            guard let range = Range(match.range, in: feed) else { continue }
            var entry = String(feed[range])
            guard let href = firstCapture(
                pattern: "<link\\b[^>]*?href=\"([^\"]+)\"[^>]*>",
                in: entry
            ) else {
                throw ContentBuildError.invalidFeed("entry link is missing")
            }
            guard let article = metadata[href] else {
                throw ContentBuildError.invalidFeed("no metadata matches \(href)")
            }

            var idPath = article.path
            if idPath.hasSuffix(".html") {
                idPath = String(idPath.dropLast(5))
            }
            if idPath.hasSuffix("/") {
                idPath = String(idPath.dropLast())
            }

            entry = try replaceElement(
                named: "id",
                with: siteURL.appending(path: idPath).absoluteString,
                in: entry
            )
            entry = try replaceElement(
                named: "published",
                with: ContentDate.iso8601String(from: article.published),
                in: entry
            )
            entry = try replaceElement(
                named: "updated",
                with: ContentDate.iso8601String(from: article.updated),
                in: entry
            )
            feed.replaceSubrange(range, with: entry)
        }

        feed = try replaceElement(
            named: "id",
            with: siteURL.appending(path: "feed.xml").absoluteString,
            in: feed
        )
        feed = try replaceElement(
            named: "updated",
            with: ContentDate.iso8601String(from: buildDate),
            in: feed
        )

        // Ignite 0.7.2 currently reports an older framework version here.
        let generatorRegex = try NSRegularExpression(
            pattern: "<generator\\b[^>]*>.*?</generator>",
            options: [.dotMatchesLineSeparators]
        )
        feed = generatorRegex.stringByReplacingMatches(
            in: feed,
            range: NSRange(feed.startIndex..., in: feed),
            withTemplate: "<generator uri=\"https://github.com/Ignite-Swift/Ignite\" version=\"0.7.2\">Ignite</generator>"
        )
        feed = feed.replacingOccurrences(
            of: "href=\"https://gfe-chaklala.org\" rel=\"alternate\"",
            with: "href=\"https://gfe-chaklala.org/\" rel=\"alternate\""
        )
        feed = feed.replacingOccurrences(
            of: "<author><name>\(SiteConstants.author.xmlEscaped)</name></author>",
            with: "<author><name>\(SiteConstants.author.xmlEscaped)</name><email>\(SiteConstants.email.xmlEscaped)</email></author>"
        )

        try Data(feed.utf8).write(to: feedURL)
    }

    private static func loadMetadata(
        sourceDirectory: URL,
        siteURL: URL
    ) throws -> [String: EntryMetadata] {
        let directory = sourceDirectory
            .appending(path: "Content")
            .appending(path: "posts")
        var result: [String: EntryMetadata] = [:]

        for file in try FileManager.default.contentsOfDirectory(
            at: directory,
            includingPropertiesForKeys: nil
        ) where file.pathExtension == "md" {
            let source = try String(contentsOf: file, encoding: .utf8)
            let document = try FrontMatterDocument(parsing: source, path: file.path)
            guard let path = document["path"], let date = document["date"] else {
                throw ContentBuildError.missingMetadata(file.path)
            }

            let published = try ContentDate.parse(date)
            let updated = try document["lastModified"].map(ContentDate.parse) ?? published
            let article = EntryMetadata(path: path, published: published, updated: updated)
            result[siteURL.appending(path: path).absoluteString] = article
        }

        return result
    }

    private static func replaceElement(
        named name: String,
        with value: String,
        in source: String
    ) throws -> String {
        let expression = try NSRegularExpression(
            pattern: "(<\(name)\\b[^>]*>)(.*?)(</\(name)>)",
            options: [.dotMatchesLineSeparators]
        )
        guard let match = expression.firstMatch(
            in: source,
            range: NSRange(source.startIndex..., in: source)
        ), let contentRange = Range(match.range(at: 2), in: source)
        else {
            throw ContentBuildError.invalidFeed("missing \(name) element")
        }

        var result = source
        result.replaceSubrange(contentRange, with: value.xmlEscaped)
        return result
    }

    private static func firstCapture(pattern: String, in source: String) -> String? {
        guard let expression = try? NSRegularExpression(pattern: pattern),
              let match = expression.firstMatch(
                  in: source,
                  range: NSRange(source.startIndex..., in: source)
              ),
              let range = Range(match.range(at: 1), in: source)
        else {
            return nil
        }
        return String(source[range])
    }
}
