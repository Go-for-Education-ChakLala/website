import Ignite

struct AktuellesPage: StaticPage {
    @Environment(\.articles) private var articles

    var title = "Aktuelles"
    var path = "/aktuelles.html"

    private var items: String {
        articles.all.map { article in
            """
            <li>
              <h2><a href="\(article.path.htmlEscaped)">\(article.title.htmlEscaped)</a></h2>
              \(article.excerptHTML)
            </li>
            """
        }.joined(separator: "\n")
    }

    var body: some HTML {
        Group("""
        <ul>
        \(items)
        </ul>
        """)
    }
}
