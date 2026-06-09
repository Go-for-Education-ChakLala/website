# Stage 1: Build the Jekyll site
FROM docker.io/library/ruby:3.4.2 AS builder

# Set the working directory in the container
WORKDIR /usr/src/app

# Copy the Gemfile and Gemfile.lock into the container
COPY Gemfile Gemfile.lock ./

# Install the gems specified in the Gemfile
RUN bundle install

# Copy the rest of the application code into the container
COPY . .

ENV JEKYLL_ENV=production

# Build the Jekyll site
RUN bundle exec jekyll build

# Stage 2: Serve the site with Caddy
FROM docker.io/library/caddy:2.9.1

# Copy the built site from the previous stage
COPY --from=builder /usr/src/app/_site /usr/share/caddy

# Copy the Caddyfile
COPY Caddyfile /etc/caddy/Caddyfile

# Expose port 80 to the host
EXPOSE 80

# Start Caddy server
CMD ["caddy", "run", "--config", "/etc/caddy/Caddyfile"]
