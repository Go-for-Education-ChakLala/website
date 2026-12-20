# Build the static site with Swift and Ignite.
FROM docker.io/library/swift:6.4.4 AS builder

WORKDIR /usr/src/app
COPY . .
RUN swift run Chaklala

# Serve only the generated files with Caddy.
FROM docker.io/library/caddy:2.9.1

COPY --from=builder /usr/src/app/Build /usr/share/caddy
COPY Caddyfile /etc/caddy/Caddyfile

EXPOSE 80
CMD ["caddy", "run", "--config", "/etc/caddy/Caddyfile"]
