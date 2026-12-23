# Architecture

## Design decisions

| Decision | Chosen | Instead of | Reason |
|---|---|---|---|
| Nodes | Compute and storage split | One box | Ran out of drive bays. With enough bays, use one box |
| OS | Ubuntu Server 24.04 on both | Unraid, TrueNAS | Mismatched drive sizes, one way to manage both, free |
| Apps | Docker Compose, one file per app | One large file, Kubernetes | Apps can be changed or removed one at a time |
| Disks | Separate ext4 disks | RAID, SnapRAID + mergerfs | Simpler, and one dead disk loses only its own data |
| Between nodes | NFS | SMB | Native to Linux, keeps hardlinks and permissions |
| Remote access | Tailscale | Open router ports | Private by default, no router setup |

## Layers

| Layer | Component | Node |
|---|---|---|
| Alerts | Uptime Kuma, sending to ntfy | Both |
| Apps | Docker containers | Compute |
| Routing | Nginx Proxy Manager | Compute |
| Names | Pi-hole for ads and `*.home`, Unbound for lookups | Both |
| Remote access | Tailscale | Both |
| Firewall | `ufw`, deny incoming by default | Both |
| File sharing | NFS for Linux, SMB for Macs | Storage |
| Host admin | SSH, Cockpit | Both |

## Request path

```mermaid
sequenceDiagram
  participant B as Browser
  participant P as Pi-hole
  participant N as Proxy
  participant A as App
  B->>P: photos.home?
  P-->>B: 192.168.1.10 (compute)
  B->>N: GET photos.home
  N->>A: forward to 192.168.1.10:2283
  A-->>B: response, via proxy
```

Every `*.home` name points at the proxy, which picks the app by hostname.

## DNS

| Order | Resolver | Role |
|---|---|---|
| 1 | Pi-hole on compute | Primary |
| 2 | Pi-hole on storage | Secondary, synced hourly by nebula-sync |
| Last | Public resolver | Keeps the internet up when both nodes are down |

- The servers use all three. My router has only two DNS slots, so other devices
  get the primary and the public resolver.
- Devices may use the public resolver at any time. Those lookups skip ad
  blocking and don't know `*.home` names.
- On Tailscale, list only the Pi-holes.

## Container networking

| Mode | Used for | Firewall behavior |
|---|---|---|
| Bridge, published port | Most apps | **Bypasses `ufw`.** The app's login is the gate |
| Bridge, `127.0.0.1` port | Apps behind `tailscale serve` | Not reachable from the LAN |
| Bridge, no port | Databases, helpers | Reachable only by containers on the same network |
| Host | Plex, Home Assistant | `ufw` applies, including to other containers |

## Boot dependencies

```mermaid
flowchart LR
  storage[Storage node up] --> nfs[NFS mounts] --> data[Plex, Immich]
  ssd[Local SSD] --> docker[Docker] --> data
  docker --> core[DNS, proxy, other apps]
```

DNS, the proxy and most apps don't need the storage node. Apps with data on NFS
do, so those mounts are made [on demand](storage.md#mounts).

## Conventions

- Each app lives in `/opt/appdata/<app>/`: Compose file, `.env` and data together.
- Databases stay on the local SSD, never on NFS.
- Secrets go in `.env` and the password manager, never in Git.
- Address disks by UUID or `/dev/disk/by-id/`, never `/dev/sdX`.
- Bind ports 80 and 443 to a specific address, never to all of them.
- An app is finished when it has a DNS name, a proxy host, a monitor and a backup.
