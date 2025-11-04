#!/bin/bash

set -euo pipefail

LZ4BCAT="target/riscv32gc-unknown-linux-gnu/release/lz4bcat"

function test() {
    ./lz4b.sh "$tmp"
    qemu-riscv32 "$LZ4BCAT" <"$tmp.lz4b" >"$tmp.dec"
    cmp -s "$tmp" "$tmp.dec" || { printf -- 'x\n' ; exit 1 ; }
    printf -- '.'
}

tmp=`mktemp`
printf -- ' zeros: '
for i in {1,16,256,1024,4096,65536,262144,1048576} ; do
    dd if=/dev/zero "of=$tmp" bs=1 count=$i status=none
    test
done
printf -- '\n alice: '
for i in {1,16,256,1024,4096,65536,262144} ; do
    dd if=alice "of=$tmp" bs=1 count=$i status=none
    test
done
printf -- '\n   gpl: '
for i in {1,16,256,1024,4096,65536} ; do
    dd if=COPYING "of=$tmp" bs=1 count=$i status=none
    test
done
printf -- '\n  self: '
for i in {1,16,256,1024,4096,262144,1048576} ; do
    dd "if=$LZ4BCAT" "of=$tmp" bs=1 count=$i status=none
    test
done
for i in {1..128} ; do
    dd "if=$LZ4BCAT" "of=$tmp" skip=$i bs=64K count=1 status=none
    test
done
printf -- '\nrandom: '
for i in {1..32} ; do
    dd if=/dev/random "of=$tmp" bs=1K count=256 status=none
    test
done
printf -- '\n   hex: '
for i in {1..32} ; do
    openssl rand -hex 256K >"$tmp"
    test
done
printf -- '\nbase64: '
for i in {1..32} ; do
    openssl rand -base64 256K >"$tmp"
    test
done
printf -- '\n'
