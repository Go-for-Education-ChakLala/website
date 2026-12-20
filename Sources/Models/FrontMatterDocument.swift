import Foundation

/// The deliberately small, flat front-matter subset used by posts and authors.
/// Ignite 0.7.2 uses the same simple key-value model rather than full YAML.
struct FrontMatterDocument {
    struct Field: Sendable {
        var key: String
        var value: String
    }

    private(set) var fields: [Field]
    var body: String

    init(parsing source: String, path: String) throws {
        let lines = source.split(omittingEmptySubsequences: false, whereSeparator: \.isNewline)
        guard lines.first?.trimmingCharacters(in: .whitespaces) == "---",
              let closingIndex = lines.dropFirst().firstIndex(where: {
                  $0.trimmingCharacters(in: .whitespaces) == "---"
              })
        else {
            throw ContentBuildError.invalidFrontMatter(path)
        }

        var fields: [Field] = []
        for line in lines[1..<closingIndex] {
            let parts = line.split(separator: ":", maxSplits: 1, omittingEmptySubsequences: true)
            guard parts.count == 2 else { continue }
            fields.append(Field(
                key: parts[0].trimmingCharacters(in: .whitespaces),
                value: Self.cleanValue(parts[1])
            ))
        }

        self.fields = fields
        if closingIndex + 1 < lines.count {
            body = lines[(closingIndex + 1)...]
                .joined(separator: "\n")
                .trimmingCharacters(in: .whitespacesAndNewlines)
        } else {
            body = ""
        }
    }

    subscript(key: String) -> String? {
        get {
            fields.first { $0.key == key }?.value
        }
        set {
            if let index = fields.firstIndex(where: { $0.key == key }) {
                if let newValue {
                    fields[index].value = newValue
                } else {
                    fields.remove(at: index)
                }
            } else if let newValue {
                fields.append(Field(key: key, value: newValue))
            }
        }
    }

    /// Serializes for Ignite's flat staging parser, not for a full YAML parser.
    /// Quotes must remain removed because Ignite treats them as literal characters.
    /// The authored source file is never rewritten.
    func serialized() -> String {
        let frontMatter = fields.map { "\($0.key): \($0.value)" }.joined(separator: "\n")
        return "---\n\(frontMatter)\n---\n\n\(body)\n"
    }

    static func cleanValue(_ value: some StringProtocol) -> String {
        let value = value.trimmingCharacters(in: .whitespaces)
        guard value.count >= 2, let first = value.first, first == value.last,
              first == "\"" || first == "'"
        else {
            return value
        }
        return String(value.dropFirst().dropLast())
    }
}
