# Storage

## Drives

| Node | Drive | Mount | Holds | Backup |
|---|---|---|---|---|
| Compute | 240 GB SSD | `/` | OS, `/opt/appdata` | App data nightly, to the 3 TB |
| Compute | 180 GB SSD | `/mnt/scratch` | Plex transcoding | Not needed |
| Storage | 20 TB | `/mnt/media` | Media library | **None.** The spare drive for it is on a shelf, helping |
| Storage | 3 TB | `/mnt/files` | Files, photos, Mac and app backups | Every 4 days, to the 8 TB |
| Storage | 8 TB | Unmounted when idle | Cold copy of the 3 TB | n/a |

## Backup flow

```mermaid
flowchart LR
  db[(Live databases)] -->|dump| dumps[db-dumps/]
  dumps --> rsync
  cfg[App configs] --> rsync
  rsync -->|nightly, NFS| files[(3 TB)]
  macs[Macs] -->|Time Machine| files
  files -->|every 4 days| cold[(8 TB cold)]
  cold -.->|not built| offsite[Offsite copy]
```

| Threat | Covered? |
|---|---|
| Compute SSD dies | Yes |
| 3 TB drive dies | Yes, losing up to 4 days |
| Media drive dies | No |
| Fire or theft | No. Add an offsite copy for anything irreplaceable. My [offsite facility](https://en.wikipedia.org/wiki/Data_center) is still in the "looking at pictures of one" phase |

Dump databases before copying them, because a copy of a live database may not
restore. Script: [`examples/appdata-backup.sh`](examples/appdata-backup.sh).

## Mounts

| Setting | Value | Why | Example |
|---|---|---|---|
| NFS mount type | `x-systemd.automount` | Survives the storage node booting late | [fstab](examples/fstab.example) |
| Readahead on the 20 TB | 4096 KB, up from 128 | Uncached NFS reads went from about 40 to 113 MB/s | [udev rule](examples/60-readahead.rules) |
| Container user | Normal user ID | NFS blocks writes from root by default | n/a |

## Drive sleep

| Drive | Policy | Tool |
|---|---|---|
| 20 TB | Always on, constantly in use | n/a |
| 8 TB | Sleeps when idle | [`hd-idle`](examples/hd-idle.example) |
| 3 TB | Sleeps after a longer wait, because it's old | `hd-idle` |

`hdparm -S` had no effect on either drive I tried it on. Check a drive's state with
`hdparm -C`, since SMART tools can wake it.
