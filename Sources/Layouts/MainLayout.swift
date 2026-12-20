import Ignite

struct MainLayout: Layout {
    let posts: [PostMetadata]

    var body: some Document {
        Head {
            SiteHead(posts: posts)
        }
        .standardHeadersDisabled()

        Body {
            Tag("header") {
                SiteHeader()
            }
            .class("site-header")

            Tag("main") {
                Tag("div") {
                    content
                }
                .class("wrapper")
            }
            .class("page-content")
            .attribute("aria-label", "Content")

            SiteFooter()
        }
        .ignorePageGutters()
    }
}
