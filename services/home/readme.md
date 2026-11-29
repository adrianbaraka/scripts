# My homelab config and setup

- My homelab running a media server (jellyfin) and a couple of tools.
- All of them run via docker containers orchestrated by docker compose.
- For external access I use [tailscale](https://tailscale.com/) and a domain on [Cloudflare](https://www.cloudflare.com/).
- Beszel hub and Kavita live on the lab box (`services/lab`); this box only runs the Beszel agent.

### Prerequisites
- Install [docker](), [docker compose]().
- Optionally setup tailscale and a domain name.

### DNS
- The lab and home boxes share one domain (`DOMAIN=baraka.casa` in both `.env` files). In Cloudflare, all records are **DNS only** (grey cloud):

    | Type | Name | Points to |
    |---|---|---|
    | A | `*` | home Tailscale IP |
    | A | `@` | home Tailscale IP |
    | A | `beszel` | lab Tailscale IP |
    | A | `uptime` | lab Tailscale IP |
    | A | `kavita` | lab Tailscale IP |

- Explicit records override the wildcard, so new home services need no DNS change; a new lab service needs its own A record.
- Caddy gets a wildcard cert through the Cloudflare DNS-01 challenge. The `CF_API_TOKEN` needs `Zone:DNS:Edit` and `Zone:Zone:Read` on the zone.

### Setup

1. Copy the `.env.example` file to `.env` and populate the values.
2. Create the shared Docker network that allows all containers to communicate.
    ````bash
    docker network create home
    ````
3. Run `docker compose -f compose.apps.yaml up -d`. This starts the core apps.
4. Run `docker compose -f compose.utils.yaml up -d`. This starts the utility stack. Uptime Kuma runs on the host network, bound to the Tailscale IP on port 3001.
5. For beszel, add a new system in the beszel hub dashboard (host: the Tailscale IP, port: `BESZEL_LISTEN`). Copy `keys.txt.example` to `keys.txt`, paste the hub's public key (one key per line, so several hubs can connect), and run `docker compose -f compose.beszel.agent.yaml up -d`


### Additional notes
- The caddy image needs to be rebuilt using the [extension](https://caddyserver.com/docs/modules) specific to the DNS provider of choice.
- A dockerfile with the cloudflare module is in the files directory.
    ````bash
    # build the image from the dockerfile
    docker build -t ghcr.io/adrianbaraka/caddy-cloudflare:2.11.9 files
    ````
