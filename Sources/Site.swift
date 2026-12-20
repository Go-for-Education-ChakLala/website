import Foundation
import Ignite

#if canImport(Glibc)
import Glibc
#else
import Darwin
#endif

@main
struct Chaklala {
    static func main() async {
        do {
            try await run()
        } catch {
            let message = "Build failed: \(error.localizedDescription)\n"
            FileHandle.standardError.write(Data(message.utf8))
            exit(1)
        }
    }

    private static func run() async throws {
        let projectRoot = Project.root(from: #filePath)
        let authors = try Author.loadAll(
            from: projectRoot.appending(path: "Data/authors")
        )
        let carousels = try Carousel.loadAll(
            from: projectRoot.appending(path: "Data/carousels")
        )
        guard let homeCarousel = carousels.first(where: { $0.name == "home" }) else {
            throw ContentBuildError.missingCarousel("home")
        }

        let sourceDirectory = try ContentCompiler.prepare(projectRoot: projectRoot)
        let posts = try PostMetadata.loadAll(
            from: sourceDirectory.appending(path: "Content/posts")
        )
        let buildDirectory = projectRoot.appending(path: "Build")
        var site = ChaklalaSite(
            authors: authors,
            homeCarousel: homeCarousel,
            posts: posts
        )

        try await site.publish(
            sourceDirectory: sourceDirectory,
            buildDirectory: buildDirectory
        )
        try HTMLPermalinkNormalizer.apply(to: buildDirectory)
        try AtomFeedCompatibility.apply(
            sourceDirectory: sourceDirectory,
            feedURL: buildDirectory.appending(path: "feed.xml"),
            siteURL: SiteConstants.url
        )
    }
}

struct ChaklalaSite: Site {
    let authors: [Author]
    let homeCarousel: Carousel
    let posts: [PostMetadata]

    var name = SiteConstants.name
    var author = SiteConstants.author
    var titleSuffix = " | \(SiteConstants.name)"
    var url = SiteConstants.url
    var timeZone: TimeZone? { SiteConstants.timeZone }

    // The vendored Minima CSS replaces all default Ignite/Bootstrap styling.
    var useDefaultBootstrapURLs: BootstrapOptions { .none }
    var builtInIconsEnabled: BootstrapOptions { .none }
    var lightTheme: (any Theme)? { nil }
    var darkTheme: (any Theme)? { nil }
    var prettifyHTML: Bool { false }

    var feedConfiguration: FeedConfiguration? {
        FeedConfiguration(
            mode: .full,
            contentCount: Int.max,
            path: "/feed.xml",
            image: nil,
            contentTypes: nil,
            formats: [.atom],
            paths: [.atom: "/feed.xml"]
        )
    }

    var articleRenderer: FrontMatterArticleRenderer.Type {
        FrontMatterArticleRenderer.self
    }

    var homePage: HomePage {
        HomePage(carousel: homeCarousel)
    }

    var layout: MainLayout {
        MainLayout(posts: posts)
    }
    var errorPage = NotFoundPage()

    var staticPages: [any StaticPage] {
        var pages: [any StaticPage] = [
            AktuellesPage(),
            ContactPage(),
            PrivacyPage()
        ]
        pages.append(contentsOf: authors.map { AuthorPage(author: $0) as any StaticPage })
        return pages
    }

    var articlePages: [any ArticlePage] {
        PostPage()
    }
}
