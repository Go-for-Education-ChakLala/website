import Foundation

enum ContentBuildError: LocalizedError {
    case invalidFrontMatter(String)
    case invalidDate(String)
    case missingMetadata(String)
    case missingGallery(String)
    case missingCarousel(String)
    case invalidFeed(String)

    var errorDescription: String? {
        switch self {
        case .invalidFrontMatter(let path):
            "Invalid or missing front matter in \(path)."
        case .invalidDate(let value):
            "Unsupported content date: \(value)."
        case .missingMetadata(let path):
            "Missing title, date, or other required metadata in \(path)."
        case .missingGallery(let path):
            "Gallery directory does not exist: \(path)."
        case .missingCarousel(let name):
            "Required carousel does not exist: \(name)."
        case .invalidFeed(let message):
            "Unable to preserve the Atom feed: \(message)."
        }
    }
}
