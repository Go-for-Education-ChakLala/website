import Foundation

struct Carousel: Sendable {
    let name: String
    let images: [String]

    static func loadAll(from directory: URL) throws -> [Carousel] {
        try FileManager.default.contentsOfDirectory(
            at: directory,
            includingPropertiesForKeys: nil
        )
        .filter { $0.pathExtension == "md" }
        .sorted { $0.lastPathComponent < $1.lastPathComponent }
        .map { file in
            let source = try String(contentsOf: file, encoding: .utf8)
            var name = ""
            var images: [String] = []

            for line in source.split(whereSeparator: \.isNewline) {
                let line = line.trimmingCharacters(in: .whitespaces)
                if line.hasPrefix("name:") {
                    name = FrontMatterDocument.cleanValue(line.dropFirst(5))
                } else if line.hasPrefix("- image:") {
                    images.append(FrontMatterDocument.cleanValue(line.dropFirst(8)))
                }
            }

            guard !name.isEmpty, !images.isEmpty else {
                throw ContentBuildError.invalidFrontMatter(file.path)
            }
            return Carousel(name: name, images: images)
        }
    }
}
