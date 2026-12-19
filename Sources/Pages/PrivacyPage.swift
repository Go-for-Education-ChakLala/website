import Ignite

struct PrivacyPage: StaticPage {
    var title = "Datenschutz"
    var path = "/datenschutz.html"

    var body: some HTML {
        Group("""
        <article class="post h-entry" itemscope itemtype="http://schema.org/BlogPosting">
          <header class="post-header">
            <h1 class="post-title p-name" itemprop="name headline">Datenschutz</h1>
          </header>
          <div class="post-content e-content" itemprop="articleBody">
            <p>We use TelemetryDeck to collect anonymized usage data. This helps us understand how our users are using our app and how we can improve it. TelemetryDeck does not collect any personally identifiable information. You can read more about TelemetryDeck’s privacy policy at <a href="https://telemetrydeck.com/privacy">https://telemetrydeck.com/privacy</a>.</p>
          </div>
          <a class="u-url" href="/datenschutz.html" hidden></a>
        </article>
        """)
    }
}
