import Ignite

struct SiteHeader: HTML {
    var body: some HTML {
        Tag("div") {
            Group("""
            <a class="site-title" rel="author" href="/">Go for Education Chaklala</a>
            <nav class="site-nav">
              <input type="checkbox" id="nav-trigger" />
              <label for="nav-trigger">
                <span class="menu-icon"></span>
              </label>
              <div class="nav-items">
                <a class="nav-item" href="/aktuelles.html">Aktuelles</a>
                <a class="nav-item" href="/kontakt.html">Kontakt</a>
              </div>
            </nav>
            """)
        }
        .class("wrapper")
    }
}
