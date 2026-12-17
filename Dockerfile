# georgeveras.com origin: Caddy serving the static portfolio site.
# The repo root is the site, so the build context is the checkout itself.
# The Fly Proxy terminates TLS in front of this container, so Caddy
# listens on plain HTTP port 8080 inside.
FROM caddy:2.8.4-alpine

# Caddy configuration: file server plus structured JSON access log to /data.
COPY Caddyfile /etc/caddy/Caddyfile

# Static site content: this repo, minus the deploy machinery itself.
# The manual package this replaces rsynced the repo without .git, and the
# .dockerignore keeps .git out of the context here too. The deploy files
# and .github are public in the repo, but they are not site pages, so the
# image does not serve them.
COPY . /srv/
RUN rm -rf /srv/.github /srv/.dockerignore /srv/Caddyfile /srv/Dockerfile /srv/fly.toml

# /data is the Fly volume mount point (volume georgeveras_data). Creating it
# in the image keeps local runs working; in production the volume shadows it.
RUN mkdir -p /data

EXPOSE 8080

# The base image's default CMD already runs:
#   caddy run --config /etc/caddy/Caddyfile --adapter caddyfile
