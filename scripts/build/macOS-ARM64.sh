#!/bin/sh
# Prints the URL of Martin Riedl's newest macOS ARM64 build of FFmpeg $1, where `release` is the
# latest release and `master` the latest snapshot, such as
# https://ffmpeg.martin-riedl.de/download/macos/arm64/1795207104_9.1.
set -eu
site=https://ffmpeg.martin-riedl.de
case $1 in
  release|master)
    if [ "$1" = release ]; then channel=release; else channel=snapshot; fi
    # The latest-build link redirects to the build's ffmpeg.zip.
    url=$(curl -fsS --retry 5 -o /dev/null -w '%{redirect_url}' $site/redirect/latest/macos/arm64/$channel/ffmpeg.zip)
    build=${url%/ffmpeg.zip}
    ;;
  *)
    pattern="download/macos/arm64/[0-9]+_$(printf %s "$1" | sed 's/\./\\./g')/ffmpeg\.zip"
    path=$(curl -fsSL --retry 5 $site/ | grep -oE "$pattern" | sort -t / -k 4 -n | tail -n 1)
    build=${path:+$site/${path%/ffmpeg.zip}}
    ;;
esac
if [ -z "$build" ]
then
  echo "::error::Martin Riedl has no macOS ARM64 build of FFmpeg $1." >&2
  exit 1
fi
echo "$build"
