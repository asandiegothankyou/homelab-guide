# Homelab architecture

A two-node home server on retired office PCs, designed around one constraint:
the owner is cheap. Addresses, names and paths are placeholders.

```mermaid
flowchart TB
  lan[LAN clients]
  remote[Remote clients]
  subgraph C[compute]
    ts[Tailscale]
    dns1[Pi-hole + Unbound]
    npm[Nginx Proxy Manager]
    apps[App containers]
    ssd[(240 GB SSD)]
  end
  subgraph S[storage]
    dns2[Pi-hole + Unbound]
    mon[Uptime Kuma, Scrutiny]
    media[(20 TB media)]
    files[(3 TB files)]
    cold[(8 TB cold copy)]
  end
  remote --> ts --> npm
  lan --> npm
  lan -.->|DNS| dns1
  dns1 -.->|hourly config sync| dns2
  npm --> apps
  apps --- ssd
  apps -->|NFS| media
  apps -->|NFS| files
  ssd -->|nightly| files
  files -->|every 4 days| cold
```

| Page | Covers |
|---|---|
| [Architecture](architecture.md) | Layers, request paths, dependencies, conventions |
| [Hardware](hardware.md) | Node specs, limits, buying criteria |
| [Services](services.md) | What runs where, with ports and tiers |
| [Storage](storage.md) | Drives, mounts, backup flow |
| [Build order](build-order.md) | Phases, each with an exit check |
| [Failure modes](failure-modes.md) | Symptom, cause, fix |
| [`compose/`](compose), [`examples/`](examples) | Files to adapt |
