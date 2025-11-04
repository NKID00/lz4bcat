#!/bin/bash

set -euo pipefail

len=`wc -c --total=only "$1"`
test $len -gt 4194304 && { echo 'Input file must not be larger than 4MiB' ; exit 1 ; }
test $len -lt 15 && {  # emit literal if input file is too small
  printf -- `printf -- '\\\\x%x0' $len` >"$1.lz4b"
  cat <"$1" >>"$1.lz4b"
  exit 0
}
lz4 -q --best -f -B7 -BI --no-crc --no-content-size --no-sparse "$1" "$1.lz4"
test `od -An -j 10 -N 1 -t u1 "$1.lz4"` -gt 127 && {  # emit literal if block is uncompressed
  printf -- "\\xf0" >"$1.lz4b"
  let "len -= 15"
  while test $len -gt 255 ; do
    printf -- "\\xff" >>"$1.lz4b"
    let "len -= 255"
  done
  printf -- `printf -- '\\\\x%02x' $len` >>"$1.lz4b"
  cat <"$1" >>"$1.lz4b"
  exit 0
}
len=`wc -c --total=only "$1.lz4"`
let "len -= 15"
dd "if=$1.lz4" "of=$1.lz4b" bs=1 skip=11 count=$len status=none
