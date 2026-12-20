import Ignite

struct AuthorPage: StaticPage {
    let author: Author

    @Environment(\.articles) private var articles

    var title: String { author.displayName }
    var path: String { "/authors/\(author.slug).html" }

    private var content: String {
        guard !author.body.isEmpty else { return "" }
        return MarkdownToHTML(
            markdown: author.body,
            removeTitleFromBody: false
        ).body
    }

    private var posts: String {
        articles.all
            .filter { author.writes($0.author) }
            .map { article in
                "<li><a href=\"\(article.path.htmlEscaped)\">\(article.title.htmlEscaped)</a></li>"
            }
            .joined(separator: "\n")
    }

    var body: some HTML {
        Group("""
        <h1>\(author.displayName.htmlEscaped)</h1>
        <h2>\(author.position.htmlEscaped)</h2>
        \(content)
        <h2>Posts</h2>
        <ul>
        \(posts)
        </ul>
        """)
    }
}
