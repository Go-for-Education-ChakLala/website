import Ignite

struct HomePage: StaticPage {
    let carousel: Carousel

    var title = "Home"
    var path = "/"

    @Environment(\.articles) private var articles

    private var postList: String {
        let items = articles.all.map { article in
            """
            <li>
              <span class="post-meta">\(article.formattedDate)</span>
              <h3>
                <a class="post-link" href="\(article.path.htmlEscaped)">
                  \(article.title.htmlEscaped)
                </a>
              </h3>
            </li>
            """
        }.joined(separator: "\n")
        return "<ul class=\"post-list\">\(items)</ul>"
    }

    var body: some HTML {
        Group("""
        <div class="home">
          <h1 class="page-heading">Home</h1>
          \(CarouselRenderer.render(carousel))

          <h2 id="was-ist-gfe-chaklala">Was ist GfE-Chaklala?</h2>
          <p>GfE-Chaklala ist eine Organisation mit drei Zielen:</p>
          <ol>
            <li>Förderung und Unterstützung der Christian Cambridge School in Chaklala</li>
            <li>Förderung von Frauen in der Nähe von Toba Tek Singh in Basismedizin</li>
            <li>Schulung von örtlichen Pastoren verschiedener christlicher Denominationen</li>
          </ol>

          <h2 id="wo-arbeiten-wir">Wo arbeiten wir?</h2>
          <p>Christliche Kirchen mit denen wir Kontakt haben sind in <strong>Chaklala, Barakao, Rawat</strong> sowie auf den Dörfern in der Nähe von <strong>Toba Tek Singh.</strong> Dort bieten wir Weiterbildung für Pastoren an.</p>

          <div class="grid-card">
            <div class="card">
              <div id="mapSchool"></div>
              <script>
                const mapSchool = new maplibregl.Map({
                  container: 'mapSchool',
                  style: 'https://tiles.stadiamaps.com/styles/osm_bright.json',
                  center: [73.11538565889549, 33.59703148873081],
                  zoom: 13
                });
                maplibregl.setRTLTextPlugin('https://unpkg.com/@mapbox/mapbox-gl-rtl-text@0.2.3/mapbox-gl-rtl-text.min.js');
                mapSchool.addControl(new maplibregl.NavigationControl());
                const markerCollectionSchool = {
                  type: 'FeatureCollection',
                  features: [{
                    type: 'Feature',
                    geometry: {type: 'Point', coordinates: [73.11538565889549, 33.59703148873081]},
                    properties: {title: 'Christian Cambridge School'}
                  }]
                };
                markerCollectionSchool.features.forEach((point) => {
                  const elem = document.createElement('div');
                  elem.className = 'marker';
                  const marker = new maplibregl.Marker(elem);
                  marker.setLngLat(point.geometry.coordinates);
                  const popup = new maplibregl.Popup({offset: 24, closeButton: false});
                  popup.setHTML('<div>' + point.properties.title + '</div>');
                  marker.setPopup(popup);
                  marker.addTo(mapSchool);
                });
              </script>
              <p>Die Christian Cambridge School ist in <strong>Chaklala</strong>, einer Stadt im Grossraum <strong>Rawalpindi.</strong></p>
            </div>
            <div class="card">
              <div id="mapVillage"></div>
              <script>
                const mapVillage = new maplibregl.Map({
                  container: 'mapVillage',
                  style: 'https://tiles.stadiamaps.com/styles/osm_bright.json',
                  center: [72.52149251829657, 31.021326843562978],
                  zoom: 13
                });
                mapVillage.addControl(new maplibregl.NavigationControl());
                const markerCollectionVillage = {
                  type: 'FeatureCollection',
                  features: [{
                    type: 'Feature',
                    geometry: {type: 'Point', coordinates: [72.52149251829657, 31.021326843562978]},
                    properties: {title: 'Toba Tek Singh'}
                  }]
                };
                markerCollectionVillage.features.forEach((point) => {
                  const elem = document.createElement('div');
                  elem.className = 'marker';
                  const marker = new maplibregl.Marker(elem);
                  marker.setLngLat(point.geometry.coordinates);
                  const popup = new maplibregl.Popup({offset: 24, closeButton: false});
                  popup.setHTML('<div>' + point.properties.title + '</div>');
                  marker.setPopup(popup);
                  marker.addTo(mapVillage);
                });
              </script>
              <p>Dr. Claire Ebeling arbeitet mit Frauen in einem Dorf in der Nähe von <strong>Toba Tek Singh</strong> im <strong>Punjab.</strong></p>
            </div>
          </div>
          <p><br /></p>
          <h2 id="wie-kann-ich-helfen">Wie kann ich helfen?</h2>
          <div class="grid-card">
            <div class="card">
              <img class="card-image" src="/assets/images/kontakt.png" alt="Kontakt" />
              <h3>Kontakt</h3>
              <p>Lindenweg 10<br>CH-8599 Salmsach<br>info@gfe-chaklala.org</p>
            </div>
            <div class="card">
              <img class="card-image" src="/assets/images/give-love.png" alt="Spenden" />
              <h3>Spenden</h3>
              <p>
                GFE-ChakLala (Go for Education ChakLala)<br><br>
                Raiffeisenbank Neukirch-Romanshorn
                IBAN: CH38 8080 8004 8798 7299 5<br><br>
                oder:<br>
                Volksbank Mittelhessen e.G.
                IBAN: DE87513900000028717105<br><br>
                Vermerk: GfE
              </p>
            </div>
          </div>
          <p><br /></p>

        <script>
          if (window.netlifyIdentity) {
            window.netlifyIdentity.on('init', user => {
              if (!user) {
                window.netlifyIdentity.on('login', () => {
                  document.location.href = '/admin/';
                });
              }
            });
          }
        </script>
        \(postList)
        </div>
        """)
    }
}
