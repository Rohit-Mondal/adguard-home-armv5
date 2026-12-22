# AdGuard Home for ARMv5

An unofficial Docker image of [AdGuard Home](https://github.com/AdguardTeam/AdGuardHome) for `linux/arm/v5` devices, built and published by GitHub Actions.

The official Docker image has no ARMv5 variant. This project packages AdGuard’s official ARMv5 release binary; it does not compile from source or modify it.

## How it works

1. Every 1 week the workflow looks up the latest stable AdGuard Home release.
2. If that version is already on Docker Hub, it stops.
3. Otherwise it downloads `AdGuardHome_linux_armv5.tar.gz` and verifies its SHA-256 against the release’s `checksums.txt`.
4. It builds the image and runs `--version` on an emulated ARM926 CPU.
5. If that passes, it pushes the image to Docker Hub.

| Tag | Meaning |
|---|---|
| `latest` | Latest stable release at the time of the build |
| `vX.Y.Z` | That specific release |

## Repository layout

```
.
├── .github/workflows/build.yml   # check, build, test, publish
├── Dockerfile                    # image definition
└── README.md
```

## Publishing your own copy

1. Push these files to a GitHub repository.
2. In Docker Hub, create a personal access token with **Read & Write** access.
3. In GitHub, go to **Settings → Secrets and variables → Actions** and add:

   | Secret | Value |
   |---|---|
   | `DOCKERHUB_USERNAME` | Your Docker Hub username |
   | `DOCKERHUB_TOKEN` | The access token |

4. Open **Actions → Build AdGuard Home ARMv5 → Run workflow**.

The image is published as `<username>/adguardhome-armv5`.

### Manual run options

| Input | Effect |
|---|---|
| `version` | Build a specific release tag. Empty means the latest. |
| `force` | Rebuild and push even if the tag already exists. |

Building an older version does not move `latest`.

## Running the image

Replace `<username>` with the Docker Hub account that published the image.

```sh
docker run -d --name adguardhome --restart unless-stopped \
  -e TZ=Asia/Kolkata \
  -v /opt/adguard/work:/opt/adguardhome/work \
  -v /opt/adguard/conf:/opt/adguardhome/conf \
  -p 53:53/tcp -p 53:53/udp \
  -p 80:80/tcp -p 3000:3000/tcp \
  <username>/adguardhome-armv5:latest
```

Or with Docker Compose:

```yaml
services:
  adguardhome:
    image: <username>/adguardhome-armv5:latest
    container_name: adguardhome
    restart: unless-stopped
    environment:
      TZ: Asia/Kolkata
    volumes:
      - /opt/adguard/work:/opt/adguardhome/work
      - /opt/adguard/conf:/opt/adguardhome/conf
    ports:
      - "53:53/tcp"
      - "53:53/udp"
      - "80:80/tcp"
      - "3000:3000/tcp"
```

Open `http://<device-ip>:3000` to complete the setup wizard, keeping the web interface on port 80. Then point your router or devices at the device’s IP for DNS.

Publish extra ports only for features you enable: `443` (HTTPS / DNS-over-HTTPS), `853` (DNS-over-TLS / DNS-over-QUIC). For the built-in DHCP server, use `--network host` instead of `-p` mappings.

## Updating

In-app updates are disabled, so update by replacing the container. Your settings stay in the mounted folders.

```sh
docker pull <username>/adguardhome-armv5:latest
docker rm -f adguardhome
# then repeat the docker run command above
```

With Compose: `docker compose pull && docker compose up -d`

## Troubleshooting

| Problem | What to check |
|---|---|
| `port 53: address already in use` | Another DNS service is running, often `systemd-resolved` or `dnsmasq`. Disable its listener on port 53. |
| `exec format error` | Confirm the device architecture with `uname -m`. |
| Workflow fails at login | Check both secrets and that the token has write access. |
| Scheduled runs stopped | GitHub disables schedules in public repos after 60 days without activity. Re-enable the workflow in the Actions tab. |
| Container exits | Run `docker logs adguardhome`. |

## License and disclaimer

AdGuard Home is licensed under [GPL-3.0](https://github.com/AdguardTeam/AdGuardHome/blob/master/LICENSE.txt); source for each version is on its [releases page](https://github.com/AdguardTeam/AdGuardHome/releases). This project is not affiliated with or endorsed by AdGuard.
