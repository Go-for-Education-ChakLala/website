import Foundation
import Ignite

/// Recreates the existing Minima metadata and third-party integrations without
/// loading Ignite's default Bootstrap theme.
struct SiteHead: HeadElement {
    var attributes = Head().attributes

    @Environment(\.page) private var page
    @Environment(\.site) private var site
    @Environment(\.author) private var author

    func markup() -> Markup {
        let title = "\(page.title) | \(site.name)".htmlEscaped
        let url = page.url.absoluteString.htmlEscaped
        let description = page.description.isEmpty
            ? ""
            : "<meta name=\"description\" content=\"\(page.description.htmlEscaped)\">"

        return Markup("""
        <meta charset="utf-8">
        <meta http-equiv="X-UA-Compatible" content="IE=edge">
        <meta name="viewport" content="width=device-width, initial-scale=1">
        <title>\(title)</title>
        <meta name="generator" content="Ignite 0.7.2">
        <meta name="author" content="\(author.htmlEscaped)">
        \(description)
        <meta property="og:title" content="\(page.title.htmlEscaped)">
        <meta property="og:site_name" content="\(site.name.htmlEscaped)">
        <meta property="og:url" content="\(url)">
        <meta property="og:type" content="website">
        <meta name="twitter:card" content="summary">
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
