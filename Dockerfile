# The official image is distroless (no shell), so the config generator
# cannot run in it; copy the same binary + geo data into Alpine instead.
ARG XRAY_IMAGE=ghcr.io/xtls/xray-core:latest

FROM ${XRAY_IMAGE} AS xray

FROM alpine:3

RUN apk add --no-cache ca-certificates tzdata iptables \
    && update-ca-certificates

COPY --from=xray /usr/local/bin/xray /usr/local/bin/xray
COPY --from=xray /usr/local/share/xray/geoip.dat /usr/local/share/xray/geoip.dat
COPY --from=xray /usr/local/share/xray/geosite.dat /usr/local/share/xray/geosite.dat

COPY docker/entrypoint.sh /usr/local/bin/entrypoint.sh
RUN chmod 0755 /usr/local/bin/entrypoint.sh

ENV XRAY_LOCATION_ASSET=/usr/local/share/xray

VOLUME ["/data"]
EXPOSE 443/tcp 443/udp
STOPSIGNAL SIGTERM

ENTRYPOINT ["/usr/local/bin/entrypoint.sh"]
