#!/bin/bash
# 2026-12-17 telemetry-off rebuild driver: start the detached build container, wait for it, always remove it.
set -uo pipefail
cd "$(dirname "$0")"
export LOG=build-telemetry-off.log JOBS=6 MEM=16g
trap 'docker stop -t 10 ort-jetson-xbuild >/dev/null 2>&1; docker rm -f ort-jetson-xbuild >/dev/null 2>&1' EXIT
t0=$(date +%s)
./build.sh start || exit 1
rc=$(timeout -k 10 7000 docker wait ort-jetson-xbuild) || rc=timeout
echo "container rc=$rc host_wall=$(( $(date +%s) - t0 ))s"
tail -25 "$LOG"
[ "$rc" = 0 ]
