import Foundation
import Ignite

extension Article {
    /// The rendered content before Jekyll's excerpt separator. Falling back to
    /// the first paragraph also supports posts that predate the separator.
    var excerptHTML: String {
        if let separator = text.range(of: "<!--more-->") {
            return text[..<separator.lowerBound]
                .trimmingCharacters(in: .whitespacesAndNewlines)
        }

        guard let start = text.range(of: "<p>"),
              let end = text.range(of: "</p>", range: start.upperBound..<text.endIndex)
        else {
            return "<p>\(description.htmlEscaped)</p>"
        }
        return String(text[start.lowerBound..<end.upperBound])
    }

    var formattedDate: String {
        ContentDate.displayString(from: date)
    }

    var iso8601Date: String {
        ContentDate.iso8601String(from: date)
    }
}
