# Go for Education Chaklala website

This repository contains the Chaklala website, built with [Ignite](https://github.com/Ignite-Swift/Ignite) and Swift 6. Ignite publishes static HTML, the Atom feed, sitemap, and robots.txt.

## Requirements

- Swift 6.0 or newer
- The Ignite CLI for the commands below
- Python 3 and `lsof` for the CLI's local preview server

## Build

```bash
ignite build
```

You can also build directly with SwiftPM:

```bash
swift run Chaklala
```

The generated site is written to `Build/`. The build prepares an isolated content tree under `.build/ignite-source`; authored Markdown files are not rewritten.

## Preview

```bash
ignite run
```

Then open <http://localhost:8000>. Use `ignite run --port 4000` to choose another port. On macOS, `ignite run --preview` also opens the browser. Press Return in the CLI to stop the server.

## Project structure

- `Sources/`: Swift site configuration, layouts, pages, components, and rendering compatibility
- `Content/posts/`: Markdown posts with YAML front matter
- `Data/authors/`: Author profiles
- `Data/carousels/`: Carousel images
- `Assets/`: Public files, copied to the root of the generated site
- `Build/`: Generated output; do not edit

Post URLs retain the original Jekyll format, `/YYYY/MM/DD/slug.html`, derived from each post's front-matter date and filename. An explicit `path` front-matter value can override that default. ISO 8601 dates, excerpts, galleries, authors, and the existing Atom entry IDs are preserved during publishing.

The Decap CMS configuration in `Assets/admin/config.yml` points at the new content directories, so new posts do not need a manually maintained permalink.

## Styling and browser behavior

`Assets/assets/css/style.css` contains the vendored, compiled Minima theme. `styles.css`, `carousel.css`, and `lightbox.css` contain the site-specific presentation. JavaScript for the lightbox, maps, carousel, Netlify identity, and TelemetryDeck remains in the generated pages or under `Assets/assets/js/`.

## Docker deployment

```bash
docker build -t chaklala-website .
docker run --rm -p 8080:80 chaklala-website
```

The multi-stage `Dockerfile` compiles the site with Swift, then serves `Build/` using Caddy. The Forgejo workflow in `.forgejo/workflows/release.yml` installs the signature-verified Swift 6.4.4 toolchain directly on the runner, publishes with Ignite, and uses `Dockerfile.caddy` to package only the generated site. This avoids pulling the much larger Swift compiler base image into the hosted runner. The workflow publishes `codeberg.org/chaklala/website:latest` and a commit-specific image when `main` changes.
