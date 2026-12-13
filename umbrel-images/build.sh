#!/bin/bash
set -u
W=/mnt/datos5/datos3/reconstruible/store-update-1213/ls-images; cd $W
source ~/.config/github/tokens.env
echo "$GITHUB_TOKEN_CLASSIC" | docker login ghcr.io -u Kilombino --password-stdin >/dev/null 2>&1 || { echo login failed; exit 1; }
for k in connector datum gateway hashlink init mcp signer ui vpn witness; do
  nice -n 15 ionice -c3 docker buildx build --builder limited2 --platform linux/amd64,linux/arm64 -f Dockerfile.$k \
    -t ghcr.io/kilombino/lightning-stream-$k:0.2.19 --push \
    --label org.opencontainers.image.source=https://github.com/Kilombino/lightning-stream-startos \
    --label "org.opencontainers.image.description=Lightning Stream 0.2.19 by Lazarus ($k), repackaged by Kilombino from Lazarus's StartOS package" \
    --label "org.opencontainers.image.licenses=MIT OR Apache-2.0" \
    --metadata-file $W/push-$k.json . > $W/build-$k.log 2>&1 || { echo "FAIL $k"; tail -5 $W/build-$k.log; exit 1; }
  echo "$k $(jq -r '."containerimage.digest"' $W/push-$k.json)"
done
docker logout ghcr.io >/dev/null 2>&1
