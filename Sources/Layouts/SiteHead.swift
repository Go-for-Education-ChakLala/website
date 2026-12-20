import Foundation
import Ignite

/// Recreates the existing Minima metadata and third-party integrations without
/// loading Ignite's default Bootstrap theme.
struct SiteHead: HeadElement {
    let posts: [PostMetadata]

    var attributes = Head().attributes

    @Environment(\.page) private var page
    @Environment(\.site) private var site
    @Environment(\.author) private var author

    private var currentPost: PostMetadata? {
        let url = page.url.absoluteString
        return posts.first { $0.url == url }
    }

    func markup() -> Markup {
        let title = page.title.isEmpty
            ? site.name.htmlEscaped
            : "\(page.title) | \(site.name)".htmlEscaped
        let pageURL = page.title.isEmpty
            ? site.url.appending(path: "404.html")
            : page.url
        let url = pageURL.absoluteString.htmlEscaped
        let metadataTitle = page.title.isEmpty ? site.name : page.title
        let metaAuthor = currentPost?.author ?? author
        let post = currentPost
        let ogType = post == nil ? "website" : "article"

        let description = page.description.isEmpty ? "" : """
        <meta name="description" content="\(page.description.htmlEscaped)">
        <meta property="og:description" content="\(page.description.htmlEscaped)">
        <meta name="twitter:description" content="\(page.description.htmlEscaped)">
        """

        let articleMetadata: String
        let jsonLD: String
        if let post {
            articleMetadata = """
            <meta property="article:published_time" content="\(ContentDate.iso8601String(from: post.published))">
            <meta property="article:modified_time" content="\(ContentDate.iso8601String(from: post.modified))">
            """

            let object: [String: Any] = [
                "@context": "https://schema.org",
                "@type": "BlogPosting",
                "author": ["@type": "Person", "name": post.author ?? author],
                "dateModified": ContentDate.iso8601String(from: post.modified),
                "datePublished": ContentDate.iso8601String(from: post.published),
                "description": page.description,
                "headline": page.title,
                "mainEntityOfPage": ["@type": "WebPage", "@id": page.url.absoluteString],
                "url": page.url.absoluteString
            ]
            if let data = try? JSONSerialization.data(withJSONObject: object, options: [.sortedKeys, .withoutEscapingSlashes]),
               let json = String(data: data, encoding: .utf8) {
                let safeJSON = json
                    .replacingOccurrences(of: "&", with: "\\u0026")
                    .replacingOccurrences(of: "<", with: "\\u003c")
                    .replacingOccurrences(of: ">", with: "\\u003e")
                jsonLD = "<script type=\"application/ld+json\">\(safeJSON)</script>"
            } else {
                jsonLD = ""
            }
        } else {
            articleMetadata = ""
            jsonLD = ""
        }

        return Markup("""
        <meta charset="utf-8">
        <meta http-equiv="X-UA-Compatible" content="IE=edge">
        <meta name="viewport" content="width=device-width, initial-scale=1">
        <title>\(title)</title>
        <meta name="generator" content="Ignite 0.7.2">
        <meta name="author" content="\(metaAuthor.htmlEscaped)">
        \(description)
        <meta property="og:title" content="\(metadataTitle.htmlEscaped)">
        <meta property="og:locale" content="en_US">
        <meta property="og:site_name" content="\(site.name.htmlEscaped)">
        <meta property="og:url" content="\(url)">
        <meta property="og:type" content="\(ogType)">
        \(articleMetadata)
        <meta name="twitter:card" content="summary">
        <meta name="twitter:title" content="\(metadataTitle.htmlEscaped)">
        \(jsonLD)
        <link rel="canonical" href="\(url)">
        <link rel="icon" href="/favicon.ico">
        <link id="main-stylesheet" rel="stylesheet" href="/assets/css/style.css">
        <link type="application/atom+xml" rel="alternate" href="https://gfe-chaklala.org/feed.xml" title="\(site.name.htmlEscaped)">
        <link rel="stylesheet" href="/assets/css/lightbox.css">
        <link rel="stylesheet" href="/assets/css/styles.css">
        <link rel="stylesheet" href="/assets/css/carousel.css">
        <link id="fa-stylesheet" rel="stylesheet" href="https://cdn.jsdelivr.net/npm/@fortawesome/fontawesome-free@7.0.0/css/all.min.css">
        <script src="https://identity.netlify.com/v1/netlify-identity-widget.js"></script>
        <script src="/assets/js/lightbox.js"></script>
        <script src="https://cdn.telemetrydeck.com/websdk/telemetrydeck.min.js" data-app-id="23F292B7-54B4-4B4B-AA74-975728DE3D8D"></script>
        <script src="https://unpkg.com/maplibre-gl@5.0.1/dist/maplibre-gl.js"></script>
        <link href="https://unpkg.com/maplibre-gl@5.0.1/dist/maplibre-gl.css" rel="stylesheet">
        """)
    }
}
