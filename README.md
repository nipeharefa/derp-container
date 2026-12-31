# derp-container

Tailscale DERP relay (`tailscale.com/cmd/derper`) built as a container image for
the `jkt-sumopod-tencent` cluster. The image is published to GHCR by
`.github/workflows/build.yml`:

```
ghcr.io/nipeharefa/derp-container:latest
ghcr.io/nipeharefa/derp-container:sha-<commit>
```

The container runs derper as a **plain HTTP** upstream on `:8080`:

- TLS is terminated by Kong (Gateway API `HTTPRoute` on `kong-gateway`,
  hostname `derp.catetin.id`, cert `derp-catetin-tls` = leaf-only Cloudflare
  Origin CA cert; the DERP map pins it with `CertName: "sha256-raw:<hash>"`).
- STUN is disabled (`-stun=false`): the Tencent VM only exposes TCP 80/443, so
  DERP works over TCP 443 only. Clients use `STUNPort: -1` in the DERP map.
- The server key lives at `/var/lib/derper/derper.key` on a PVC; it must
  persist across pod restarts, otherwise clients see a changed `ServerKey`.

Build args: `DERP_VERSION` (default `v1.106.8`), `GO_VERSION`, `ALPINE_VERSION`.
