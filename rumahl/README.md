# rumahl Display Engine patches

This directory carries the rumahl OS integration patches for the Selkies
Streaming Engine fork and the script that builds the base and desktop images.

- `patches/base/rumahl-base.patch` — lets the upstream base image build its web
  bundle from source by copying `scripts/ci/fetch.sh`.
- `patches/selkies/rumahl-multidisplay.patch` — per-window capture support:
  `display2..displayN` outputs, no one-secondary takeover and per-display
  reconnects. It is written against the pinned Selkies commit `bfc7d88`.
- `scripts/build-engine.sh` — applies any missing patch and builds
  `rumahl/streaming-engine-base:dev` and `rumahl/streaming-desktop:dev`.

The guest compositor and runtime image live in
[rumahl/linux-runtime](https://github.com/rumahl/linux-runtime); the rumahl OS
supervisor, gateway, Shell renderer and protocol contract remain in the main
rumahl monorepo.
