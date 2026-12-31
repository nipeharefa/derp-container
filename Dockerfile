# Tailscale DERP relay (cmd/derper), run behind Kong as a plain HTTP upstream.
# Kong terminates TLS on :443 (Cloudflare Origin CA cert, pinned by the DERP map
# via CertName sha256-raw:...), so derper listens on :8080 with no TLS and no
# STUN (only TCP 80/443 are exposed on the relay host).
ARG DERP_VERSION=v1.106.8
ARG GO_VERSION=1.27.5
ARG ALPINE_VERSION=3.24

FROM golang:${GO_VERSION}-alpine${ALPINE_VERSION} AS build
ARG DERP_VERSION
RUN CGO_ENABLED=0 go install -trimpath -ldflags="-s -w" tailscale.com/cmd/derper@${DERP_VERSION}

FROM alpine:${ALPINE_VERSION}
RUN apk add --no-cache ca-certificates \
    && adduser -D -u 1000 derper \
    && mkdir -p /var/lib/derper \
    && chown derper:derper /var/lib/derper
COPY --from=build /go/bin/derper /usr/local/bin/derper
USER 1000:1000
VOLUME /var/lib/derper
EXPOSE 8080

# -a :8080        plain HTTP (TLS is terminated by Kong)
# -http-port -1   no port-80 ACME/redirect listener
# -stun=false     UDP 3478 is not reachable from the relay host
# -c ...          persistent server key (PVC)
ENTRYPOINT ["/usr/local/bin/derper"]
CMD ["-a", ":8080", "-http-port=-1", "-stun=false", "-c", "/var/lib/derper/derper.key"]
