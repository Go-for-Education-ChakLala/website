import Ignite

struct SiteFooter: HTML {
    var body: some HTML {
        Group("""
        <footer class="site-footer h-card">
          <data class="u-url" value="/"></data>
          <div class="wrapper">
            <div class="footer-col-wrapper">
              <div class="footer-col">
                <ul class="contact-list">
                  <li class="p-name">Go for Education ChakLala e.V.</li>
                  <li><a class="u-email" href="mailto:info@gfe-chaklala.org">info@gfe-chaklala.org</a></li>
                </ul>
              </div>
              <div class="footer-col"><p></p></div>
            </div>
            <div class="social-links">
              <ul class="social-media-list">
                <li>
                  <a rel="me" href="https://facebook.com/GfEChakLala" target="_blank" title="GfE ChakLala on Facebook">
                    <span class="grey fa-brands fa-facebook fa-lg"></span>
                  </a>
                </li>
                <li>
                  <a rel="me" href="/datenschutz.html" target="_blank" title="Datenschutz">
                    <span class="grey fa-solid fa-shield-halved fa-lg"></span>
                  </a>
                </li>
                <li>
                  <a href="https://gfe-chaklala.org/feed.xml" target="_blank" title="Subscribe to syndication feed">
                    <svg class="svg-icon grey" viewBox="0 0 16 16" aria-hidden="true">
                      <path d="M12.8 16C12.8 8.978 7.022 3.2 0 3.2V0c8.777 0 16 7.223 16 16h-3.2zM2.194 11.61c1.21 0 2.195.985 2.195 2.196 0 1.21-.99 2.194-2.2 2.194C.98 16 0 15.017 0 13.806c0-1.21.983-2.195 2.194-2.195zM10.606 16h-3.11c0-4.113-3.383-7.497-7.496-7.497v-3.11c5.818 0 10.606 4.79 10.606 10.607z" />
                    </svg>
                  </a>
                </li>
              </ul>
            </div>
          </div>
        </footer>
        """)
    }
}
