#!/bin/sh
set -eu
DIR=/var/lib/prometheus/node-exporter
OUT=$(zpool list -Hp -o name,size,alloc,free)
TMP=$(mktemp "$DIR/.zfs_pool.XXXXXX")
trap 'rm -f "$TMP"' EXIT
printf '%s\n' "$OUT" | awk '
NF { s[$1]=$2; a[$1]=$3; f[$1]=$4 }
END {
  print "# TYPE zfs_pool_size_bytes gauge";      for (p in s) printf "zfs_pool_size_bytes{pool=\"%s\"} %s\n", p, s[p]
  print "# TYPE zfs_pool_allocated_bytes gauge"; for (p in a) printf "zfs_pool_allocated_bytes{pool=\"%s\"} %s\n", p, a[p]
  print "# TYPE zfs_pool_free_bytes gauge";      for (p in f) printf "zfs_pool_free_bytes{pool=\"%s\"} %s\n", p, f[p]
}' > "$TMP"
chmod 644 "$TMP"
mv "$TMP" "$DIR/zfs_pool.prom"

