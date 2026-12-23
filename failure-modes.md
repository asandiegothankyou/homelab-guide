# Failure modes

All field-tested, none on purpose.

## DNS

| Symptom | Cause | Fix |
|---|---|---|
| No internet when the servers are off | Every DNS server was one of mine | End each chain with a public resolver |
| `*.home` fails on one device after a Pi-hole restart | It asked another resolver and cached "no such name" | Flush its DNS cache or toggle Wi-Fi |
| `*.home` fails for every Tailscale device | A public resolver is listed beside Pi-hole | List only the Pi-holes |
| Pi-hole has no password | `pihole setpassword` with no value removes it | Always give it a value |

## Network

| Symptom | Cause | Fix |
|---|---|---|
| A port is open despite `ufw` | Docker's rules bypass it | Bind to `127.0.0.1` or rely on the app's login |
| The proxy can't reach a host-network app | `ufw` blocks the container's subnet | Allow that subnet (below) |
| Smart devices aren't discovered | `ufw` drops their replies | Check `dmesg` for `UFW BLOCK`, then allow the source port |
| The proxy won't start, and every site is down | Tailscale already holds port 443 | Bind the proxy to the LAN address |

```sh
docker network inspect <network> | grep Subnet
sudo ufw allow from <subnet> to any port <port> proto tcp
```

## Storage

| Symptom | Cause | Fix |
|---|---|---|
| Containers see empty folders after a reboot | The NFS mount failed and Docker started anyway | Mount on demand, then restart the containers |
| Plex says "transcoder crashed" but the file is fine | Same as above. Plex is guessing | Same as above |
| The boot disk fills during playback | One 4K file can cache about 30 GB | Move Plex's transcode folder |
| Services stay broken after freeing space | Some don't recover by themselves | Restart them, and alert at 80–85% full |
| The wrong disk is mounted or mapped | `/dev/sdX` letters changed | Use UUIDs and `/dev/disk/by-id/` |

## Hardware

| Symptom | Cause | Fix |
|---|---|---|
| Plex stops hardware transcoding | A graphics card disabled the iGPU | Remove the card, then turn the setting back on in Plex |
| HTTPS errors during OS install | A dead CMOS battery reset the clock | Replace it and set the time |
| Won't boot after a RAM swap | ECC stick in a board without ECC support | Remove it |
| A 433 MHz sensor vanishes after a battery change | Many pick a new ID when they restart | Point Home Assistant at the new ID |
| Hot drives, quiet fans | The fan follows CPU temperature only | Fix airflow first, then fan control |
