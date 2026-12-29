#!/bin/bash
# sudo [MODE=purge] [GREETER=x11] bash build.sh PROJE HARDEN_KLASÖRÜ [gui|tui|rootfs|all]
set -euo pipefail
SRC=$(realpath "$1"); HARD=$(realpath "$2"); V=${3:-gui}; HERE=$(dirname "$(realpath "$0")")
[ -f "$HARD/install.sh" ] || { echo "install.sh yok: $HARD"; exit 1; }
(cd "$SRC/packages" && sha256sum -c PACKAGES-SHA256SUMS)
[ "$V" = all ] && V="gui tui rootfs"; mkdir -p "$HERE/out"
docker image inspect jubatus-builder >/dev/null 2>&1 || docker build -t jubatus-builder "$HERE/builder-image"
for v in $V; do
 [ "${MODE:-}" = purge ] && docker volume rm -f jubatus-work-$v >/dev/null
 docker run --rm --privileged -e V=$v -e GREETER=${GREETER:-wayland} -e DESKTOPS=${DESKTOPS:-1} -e QUICK=${QUICK:-0} -e FAST=${FAST:-0} -e XYRONIX_URL=${XYRONIX_URL:-} -v jubatus-work-$v:/work -v "$SRC:/src:ro" -v "$HARD:/harden:ro" -v "$HERE:/builder:ro" -v "$HERE/out:/out" jubatus-builder bash /builder/inside.sh
done
