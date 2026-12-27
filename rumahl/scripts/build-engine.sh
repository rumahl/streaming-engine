#!/usr/bin/env bash
# Build the rumahl Display Engine base and desktop images from this Selkies fork.
#
# The rumahl patches are kept under rumahl/patches/ and applied idempotently to
# the source tree when their marker is absent. Build the guest runtime image on
# top of rumahl/streaming-desktop:dev in rumahl/linux-runtime.
set -euo pipefail

rumahl_root="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
repo_root="$(cd "$rumahl_root/.." && pwd)"
SELKIES_SRC="${SELKIES_SRC:-$repo_root}"
BASE_TAG="${BASE_TAG:-rumahl/streaming-engine-base:dev}"
DESKTOP_TAG="${DESKTOP_TAG:-rumahl/streaming-desktop:dev}"

if [[ ! -f "$SELKIES_SRC/addons/base/Dockerfile" ]]; then
  echo "build-engine: SELKIES_SRC is not a Selkies checkout: $SELKIES_SRC" >&2
  exit 1
fi

if ! grep -q "scripts/ci/fetch.sh ./scripts/ci/" "$SELKIES_SRC/addons/base/Dockerfile"; then
  patch -d "$SELKIES_SRC" -p1 --forward < "$rumahl_root/patches/base/rumahl-base.patch"
fi

if [[ -f "$SELKIES_SRC/crates/selkies/src/display/mod.rs" ]] && ! grep -q "display_number, wayland_output_id" "$SELKIES_SRC/crates/selkies/src/display/mod.rs"; then
  patch -d "$SELKIES_SRC" -p1 --forward < "$rumahl_root/patches/selkies/rumahl-multidisplay.patch"
fi

docker build \
  -f "$SELKIES_SRC/addons/base/Dockerfile" \
  -t "$BASE_TAG" \
  ${SELKIES_BUILD_ARGS:-} \
  "$SELKIES_SRC"

docker build \
  -f "$SELKIES_SRC/addons/desktop/Dockerfile" \
  -t "$DESKTOP_TAG" \
  --build-arg BASE_IMAGE="$BASE_TAG" \
  ${DESKTOP_BUILD_ARGS:-} \
  "$SELKIES_SRC"

printf 'Built %s and %s from %s\n' "$BASE_TAG" "$DESKTOP_TAG" "$SELKIES_SRC"
