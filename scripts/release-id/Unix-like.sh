#!/bin/sh
set -eu
# One request to GitHub's API can time out, so each lookup is tried five times.
gh_api() {
  for delay in 2 4 8 16; do
    gh api "$@" && return
    sleep $delay
  done
  gh api "$@"
}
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
  release_id=$(gh_api repos/BtbN/FFmpeg-Builds/releases/latest -q .id)
fi
echo release_id=$release_id >> $GITHUB_OUTPUT