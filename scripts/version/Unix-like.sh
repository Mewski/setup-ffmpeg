#!/bin/sh
set -eu
if [ "$version" = release ]
then
  if [ $RUNNER_OS = macOS ]
  then
    if [ $RUNNER_ARCH = ARM64 ]
    then
      # OSXExperts.NET answers 429 to non-browser user agents under load, and links each
      # build more than once.
      latest_release=$(curl -fsSL --retry 5 -A 'Mozilla/5.0 (compatible; setup-ffmpeg; +https://github.com/Mewski/setup-ffmpeg)' https://www.osxexperts.net | grep -o 'https://www.osxexperts.net/ffmpeg[0-9.]*arm.zip' | head -n 1 | awk -F 'ffmpeg|arm.zip' '{print $2}')
    else
      latest_release=$(curl -s https://evermeet.cx/ffmpeg/info/ffmpeg/release | jq -r .version)
    fi
  else
    latest_release_linux=$(gh api repos/BtbN/FFmpeg-Builds/releases/latest -q '[.assets[].name | capture("^ffmpeg-n(?<v>[0-9]+(?:\\.[0-9]+)+)-latest-") | .v] | unique | max_by(split(".") | map(tonumber))')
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