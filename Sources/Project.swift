import Foundation

enum Project {
    /// Locates the package root so publishing works from any working directory.
    static func root(from file: StaticString) -> URL {
        var directory = URL(fileURLWithPath: String(describing: file))
            .deletingLastPathComponent()

        while true {
            let package = directory.appending(path: "Package.swift")
            if FileManager.default.fileExists(atPath: package.path) {
                return directory
            }

            let parent = directory.deletingLastPathComponent()
            if parent.path == directory.path {
                fatalError("Unable to locate Package.swift above \(file)")
            }
            directory = parent
        }
    }
}
