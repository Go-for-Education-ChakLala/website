import Ignite

/// Keeps body headings when the title is supplied through front matter.
struct FrontMatterArticleRenderer: ArticleRenderer {
    private let parser: MarkdownToHTML

    var title: String { parser.title }
    var description: String { parser.description }
    var body: String { parser.body }
    var removeTitleFromBody: Bool { false }

    init(markdown: String, removeTitleFromBody _: Bool) throws {
        parser = MarkdownToHTML(markdown: markdown, removeTitleFromBody: false)
    }
}
