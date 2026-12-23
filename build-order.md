# Build order

Each phase works by itself. Don't start one until the last one passes its check.

| Phase | Build | Done when |
|---|---|---|
| 1. Host | Ubuntu Server, SSH keys, DHCP reservation, `ufw` | You can log in with a key, and password login is off |
| 2. Platform | [Docker from Docker's repository](https://docs.docker.com/engine/install/ubuntu/), `/opt/appdata`, Tailscale | You can SSH in from outside the house |
| 3. Names | Pi-hole, tested on one laptop before the router | The internet still works with the server off |
| 4. Routing | Nginx Proxy Manager | An app opens at its `*.home` name |
| 5. Monitoring | Uptime Kuma with phone alerts | Stopping a container alerts your phone |
| 6. First app | Plex or Home Assistant | Someone other than you uses it |
| 7. Backups | Nightly dump and copy | You have restored something from it |
| 8. Irreplaceable data | Immich, Vaultwarden | They're in the backup, with an offsite copy |
| 9. Second node | Only if you run out of bays | You've admitted it's a hobby |

## Adding an app

| Step | Action |
|---|---|
| 1 | Create `/opt/appdata/<app>/docker-compose.yml` |
| 2 | `docker compose up -d`, then test by IP and port |
| 3 | Pi-hole DNS record pointing at the proxy |
| 4 | Proxy host pointing at the app's port |
| 5 | Monitor that checks page content, not only the port |
| 6 | Confirm the backup covers it, with a dump if it has a database |

## Using the Compose files

```sh
sudo mkdir -p /opt/appdata && sudo chown "$USER" /opt/appdata
cp -r compose/pihole /opt/appdata/
cd /opt/appdata/pihole
cp .env.example .env   # if there is one, then edit it
docker compose up -d
```
