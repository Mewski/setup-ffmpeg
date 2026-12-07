#!/bin/sh
set -eu
if [ $RUNNER_OS = macOS ]
then
  if [ $RUNNER_ARCH = ARM64 ]
  then
    build=$("$GITHUB_ACTION_PATH/scripts/build/macOS-ARM64.sh" "$version")
    release_id=$(echo "$build" | sed 's/.*\///; s/_.*//')
  else
    if [ $version = master ]
    then
      release_id=$(curl -s https://evermeet.cx/ffmpeg/info/ffmpeg/snapshot | jq -r .size)
    else
      release_id=$(curl -s https://evermeet.cx/ffmpeg/info/ffmpeg/$version | jq -r .size)
    fi
  fi
else
  release_id=$(gh api repos/BtbN/FFmpeg-Builds/releases/latest -q .id)
fi
echo release_id=$release_id >> $GITHUB_OUTPUT