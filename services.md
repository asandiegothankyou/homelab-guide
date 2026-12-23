# Services

Tier 1 is the base, tier 2 is the reason to have a server, and tier 3 is a
hobby that got out of hand. Ports are the ones I use on the host.

## Compute node

| Tier | Service | Port | Network | Data | Purpose |
|---|---|---|---|---|---|
| 1 | [Pi-hole + Unbound](compose/pihole) | 53, 8081 | Bridge | SSD | DNS, ad blocking, `*.home` names |
| 1 | [Nginx Proxy Manager](compose/nginx-proxy-manager) | 80, 443, 81 | Bridge | SSD | Reverse proxy |
| 1 | [Uptime Kuma](compose/uptime-kuma) | 3001 | Bridge | SSD | Monitoring and alerts |
| 1 | Tailscale | n/a | On the host | n/a | Remote access, HTTPS certificates |
| 2 | [Plex](compose/plex) | 32400 | Host | SSD + NFS | Movies, shows, music |
| 2 | [Home Assistant](compose/home-assistant) | 8123 | Host | SSD | Smart home |
| 2 | [Immich](https://immich.app/docs/install/docker-compose) | 2283 | Bridge | SSD + NFS | Photos |
| 2 | [Vaultwarden](compose/vaultwarden) | 8087 | Bridge | SSD | Passwords. Needs HTTPS |
| 2 | Mealie | 9925 | Bridge | SSD | Recipes |
| 2 | Karakeep | 3020 | Bridge | SSD | Bookmarks and saved pages |
| 2 | Audiobookshelf | 13378 | Bridge | n/a | Audiobooks |
| 3 | Glance | 8098 | Bridge | SSD | Dashboard |
| 3 | InfluxDB | 8086 | Bridge | SSD | Long-term sensor history |
| 3 | Grafana | 3000 | Bridge | SSD | Graphs from InfluxDB |
| 3 | Mosquitto | 1883 | Bridge | SSD | Sensor messages for Home Assistant |
| 3 | rtl_433 | none | On the host | n/a | Reads 433 MHz sensors from the [SDR](hardware.md#radio-sdr) |
| 3 | Forgejo | 3030, 2222 | Bridge | SSD | Private Git |
| 3 | Homebox | 3100 | Bridge | SSD | Home inventory |
| 3 | changedetection.io | 5000 | Bridge | SSD | Watches web pages |
| 3 | Tautulli | 8181 | Bridge | SSD | Plex statistics |
| 3 | Portainer | 9443 | Bridge | SSD | Container admin |
| 3 | nebula-sync | none | Bridge | n/a | Copies Pi-hole settings to the second one |

## Storage node

| Tier | Service | Port | Purpose |
|---|---|---|---|
| 1 | NFS server | 2049 | Shares for the compute node |
| 2 | SMB server | 445 | Mac file shares and Time Machine |
| 3 | Second Pi-hole + Unbound | 53, 8081 | Backup DNS |
| 3 | Second Uptime Kuma | 3001 | Notices when the compute node dies |
| 3 | Scrutiny | 8085 | Drive health for both nodes |

Cockpit (9090) runs on both nodes for host admin.

## Service dependencies

| Service | Needs |
|---|---|
| All `*.home` names | Pi-hole and the proxy |
| Plex, Immich | NFS mounts |
| Immich | Postgres, Valkey |
| Grafana | InfluxDB |
| 433 MHz sensors in Home Assistant | SDR, rtl_433, Mosquitto |
| Vaultwarden | HTTPS from Tailscale |
