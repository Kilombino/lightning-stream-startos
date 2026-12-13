#!/bin/bash
# extract.sh : rootfs tarballs of the 10 Lightning Stream 0.2.19 images from Lazarus's StartOS s9pk (via our re-signed copy)
set -euo pipefail
W=/mnt/datos5/datos3/reconstruible/store-update-1213/ls-images
cd ~/Projects/startos
declare -A ARCH=([x86_64]=amd64 [aarch64]=arm64)
for a in x86_64 aarch64; do
  F=/mnt/datos2/ls-s9pk/0.2.19/lightning-stream_$a.s9pk
  mkdir -p $W/meta/$a $W/rootfs/${ARCH[$a]}
  for k in connector datum gateway hashlink init mcp signer ui vpn witness; do
    start-cli s9pk inspect $F cat images/$a/$k.json > $W/meta/$a/$k.json 2>/dev/null
    start-cli s9pk inspect $F cat images/$a/$k.env > $W/meta/$a/$k.env 2>/dev/null
    start-cli s9pk inspect $F cat images/$a/$k.squashfs > $W/sq/$a-$k.sq 2>/dev/null
    D=$W/sq/$a-$k.d; sudo rm -rf $D; sudo unsquashfs -q -n -d $D $W/sq/$a-$k.sq >/dev/null
    # drop what `docker export` adds to a running container's filesystem
    sudo rm -rf $D/.dockerenv $D/dev $D/proc $D/sys $D/etc/hostname $D/etc/hosts $D/etc/resolv.conf $D/etc/mtab
    sudo tar --numeric-owner --sort=name -C $D -cf $W/rootfs/${ARCH[$a]}/$k.tar .
    sudo chown start10: $W/rootfs/${ARCH[$a]}/$k.tar; sudo rm -rf $D $W/sq/$a-$k.sq
    echo "$a $k $(stat -c %s $W/rootfs/${ARCH[$a]}/$k.tar)"
  done
done
