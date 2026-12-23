# Hardware

## Nodes

| | Compute | Storage |
|---|---|---|
| Model | Dell OptiPlex 9020 | Dell OptiPlex 790 mini tower |
| CPU | i7-4790 (4 cores, 8 threads) | i7-2600 (4 cores, 8 threads) |
| RAM | 28 GB DDR3 | 20 GB DDR3 |
| Boot | 240 GB SATA SSD | 120 GB SATA SSD |
| Data | 180 GB scratch SSD | 20 TB, 8 TB, 3 TB hard drives |
| Network | Gigabit | Gigabit |
| Role | Containers | Files, second DNS, monitoring |

RAM in both is whatever sticks would boot. The 790 was listed at $60, which
explains the rest of this document.

## Limits

| Component | Limit | Effect |
|---|---|---|
| Compute iGPU (HD 4600) | Encodes H.264, can't decode HEVC | One 4K HDR transcode uses about 5 of 8 threads. Direct play is fine |
| Network | About 113 MB/s | Enough for streaming |
| Compute boot SSD | About 85% full | Images, databases and app data |
| Storage SATA | 4 onboard ports, all used | No room for another drive |

## What to buy instead

| Part | Look for | Why |
|---|---|---|
| CPU | Intel with graphics, 7th generation or later | Decodes 10-bit HEVC in hardware, for Plex |
| RAM | 16 GB to start | Media apps used under 4 GB. Photos and databases raised it |
| Boot drive | SSD, 500 GB or larger | 240 GB fills up |
| Case | Enough 3.5" bays for one box | Avoids a second node |
| SATA | Count data ports *and* power leads | Either can run out first |
| Graphics card | None | An old one can disable the iGPU. Mine did. I added a graphics card and got less graphics |

## Used hardware checklist

- [ ] Boot a live USB and compare the real specs to the listing
- [ ] `smartctl -a`: zero reallocated, pending and uncorrectable sectors
- [ ] New CMOS battery (CR2032), then set the clock and confirm SATA is on AHCI
- [ ] No ECC RAM unless the board supports it. The 9020 won't boot with it
- [ ] Fans blow front to back. Mine were both blowing in, arguing

## Cooling

On the 790, the BIOS sets fan speed from CPU temperature and ignores the drives.
A service adjusts the fan from drive temperature instead, using the
`dell_smm_hwmon` driver. Fixing the airflow helped more than the software did.

## Radio (SDR)

Optional. A USB software-defined radio on the compute node picks up cheap
wireless temperature and humidity sensors, with no hub or vendor app.

```mermaid
flowchart LR
  sensors[433 MHz sensors] -.->|radio| sdr[USB SDR] --> rtl[rtl_433] --> mqtt[Mosquitto] --> ha[Home Assistant]
```

| Item | Detail |
|---|---|
| Dongle | Nooelec NESDR SMArt v5 (RTL2838, R820T tuner). Expect $20–30 |
| Antenna | Telescoping whip, 15–20 cm for 433 MHz |
| Limit | One program and one band at a time. A second job needs a second dongle |
