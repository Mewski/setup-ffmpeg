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
if [ "$version" = release ]
then
  if [ $RUNNER_OS = macOS ]
  then
    if [ $RUNNER_ARCH = ARM64 ]
    then
      latest_release=$("$GITHUB_ACTION_PATH/scripts/build/macOS-ARM64.sh" release | sed 's/.*_//')
    else
      latest_release=$(curl -s https://evermeet.cx/ffmpeg/info/ffmpeg/release | jq -r .version)
    fi
  else
    latest_release_linux=$(gh_api repos/BtbN/FFmpeg-Builds/releases/latest -q '[.assets[].name | capture("^ffmpeg-n(?<v>[0-9]+(?:\\.[0-9]+)+)-latest-") | .v] | unique | max_by(split(".") | map(tonumber))')
    if [ -z $latest_release_linux ]
    then
      latest_release_linux=$(curl -s https://endoflife.date/api/ffmpeg.json | jq -r .[0].cycle)
    fi
    latest_release=$latest_release_linux
  fi
  if [ -z "$latest_release" ]
  then
    echo "::error::Could not find the latest FFmpeg release for $RUNNER_OS $RUNNER_ARCH."
    exit 1
  fi
  echo "version=$latest_release" >> $GITHUB_OUTPUT
else
  echo "version=$version" >> $GITHUB_OUTPUT
fi