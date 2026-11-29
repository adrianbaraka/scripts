FROM caddy:2.11.9-builder AS builder

# build with the cloudflare dns provider
RUN xcaddy build --with github.com/caddy-dns/cloudflare


FROM caddy:2.11.9

COPY --from=builder /usr/bin/caddy /usr/bin/caddy
