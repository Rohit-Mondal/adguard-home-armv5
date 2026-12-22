# syntax=docker/dockerfile:1

# Runs natively on the build machine: download, verify, unpack.
FROM --platform=$BUILDPLATFORM alpine:3.22 AS fetch
ARG VERSION
RUN apk add --no-cache ca-certificates curl tzdata
WORKDIR /tmp
RUN set -eu; \
    test -n "$VERSION"; \
    base="https://github.com/AdguardTeam/AdGuardHome/releases/download/$VERSION"; \
    file="AdGuardHome_linux_armv5.tar.gz"; \
    curl -fsSL --retry 3 -O "$base/$file"; \
    curl -fsSL --retry 3 -O "$base/checksums.txt"; \
    grep "$file\$" checksums.txt | awk -v f="$file" '{print $1 "  " f}' | sha256sum -c -; \
    tar -xzf "$file"; \
    mkdir -p /out/conf /out/work; \
    cp AdGuardHome/AdGuardHome /out/; \
    chmod 755 /out/AdGuardHome

# Final ARMv5 image. No RUN here, so nothing is emulated while building.
FROM busybox:stable-glibc
COPY --from=fetch /etc/ssl/certs/ca-certificates.crt /etc/ssl/certs/
COPY --from=fetch /usr/share/zoneinfo /usr/share/zoneinfo
COPY --from=fetch /out /opt/adguardhome
WORKDIR /opt/adguardhome/work

EXPOSE 53/tcp 53/udp 67/udp 68/udp 80/tcp 443/tcp 443/udp \
       853/tcp 853/udp 3000/tcp 3000/udp 5443/tcp 5443/udp 6060/tcp

ENTRYPOINT ["/opt/adguardhome/AdGuardHome"]
CMD ["--no-check-update", \
     "-c", "/opt/adguardhome/conf/AdGuardHome.yaml", \
     "-w", "/opt/adguardhome/work"]