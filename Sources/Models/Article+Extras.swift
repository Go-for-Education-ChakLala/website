import Foundation
import Ignite

extension Article {
    /// The rendered content before Jekyll's excerpt separator. Jekyll uses the
    /// entire rendered post when no separator is present.
    var excerptHTML: String {
        if let separator = text.range(of: "<!--more-->") {
            return text[..<separator.lowerBound]
                .trimmingCharacters(in: .whitespacesAndNewlines)
        }
        return text
    }

    var formattedDate: String {
        ContentDate.displayString(from: date)
    }

    var iso8601Date: String {
        ContentDate.iso8601String(from: date)
    }
}
