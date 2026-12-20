import Ignite

struct PostPage: ArticlePage {
    private var authorBlock: String {
        guard let author = article.author else { return "" }
        return """
        <div class="force-inline post-authors">
          <span itemprop="author" itemscope itemtype="http://schema.org/Person">
            <span class="p-author h-card" itemprop="name">\(author.htmlEscaped)</span>
          </span>
        </div>
        """
    }

    var body: some HTML {
        Group("""
        <article class="post h-entry" itemscope itemtype="http://schema.org/BlogPosting">
          <header class="post-header">
            <h1 class="post-title p-name" itemprop="name headline">\(article.title.htmlEscaped)</h1>
            <div class="post-meta">
              <time class="dt-published" datetime="\(article.iso8601Date)" itemprop="datePublished">
                \(article.formattedDate)
              </time>
              \(authorBlock)
            </div>
          </header>
          <div class="post-content e-content" itemprop="articleBody">
            \(article.text)
          </div>
          <a class="u-url" href="\(article.path.htmlEscaped)" hidden></a>
        </article>
        """)
    }
}
