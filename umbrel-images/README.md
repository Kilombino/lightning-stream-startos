# Lightning Stream images for Kilombino's Umbrel store

Lightning Stream is made by **Lazarus** (https://git.lazarus-xbt.xyz/AwokenLazarus/Lightning-Stream, MIT OR Apache-2.0).
Its Umbrel images (`ghcr.io/awokenlazarus/*:0.1.0-580735448807`) are no longer published, so the
`kilombino-lightning-stream` app in https://github.com/Kilombino/umbrel-store pulls these instead:
`ghcr.io/kilombino/lightning-stream-<image>:0.2.19`, for linux/amd64 and linux/arm64 (`images.lock`).

How they are made, without rebuilding anything:

- `extract.sh` takes Lazarus's signed StartOS package 0.2.19 (`lightning-stream_{x86_64,aarch64}.s9pk`,
  checked against Lazarus's SHA256SUMS when it was mirrored), which carries each image Lazarus published,
  and turns each one into a tarball of its files with their owners and modes, leaving out only what
  `docker export` adds to a running container (`/.dockerenv`, `/dev`, `/proc`, `/sys`, `/etc/hostname`,
  `/etc/hosts`, `/etc/resolv.conf`, `/etc/mtab`).
- `Dockerfile.<image>` is `FROM scratch` plus that tarball, with the user, entrypoint, command and
  environment the package records for the image, and the HEALTHCHECK/EXPOSE lines of Lazarus's
  `container/Dockerfile` at commit 580735448807 (the commit the images were built from).
- `build.sh` builds and pushes them.

| StartOS image | Lazarus's image | here |
|---|---|---|
| connector | lightning-stream | lightning-stream-connector |
| datum | xbt-datum-gateway | lightning-stream-datum |
| gateway | xbt-gateway | lightning-stream-gateway |
| hashlink | xbt-hashlink | lightning-stream-hashlink |
| init | xbt-init | lightning-stream-init |
| mcp | xbt-wallet-mcp | lightning-stream-mcp |
| signer | xbt-signer | lightning-stream-signer |
| ui | xbt-wallet-ui | lightning-stream-ui |
| vpn | xbt-vpn | lightning-stream-vpn |
| witness | xbt-anchor-witness | lightning-stream-witness |
