#!/bin/sh
set -eu
if [ -z "$version" ]
then
  echo "::error::No FFmpeg version to download for $RUNNER_OS $RUNNER_ARCH."
  exit 1
fi
echo ::group::Downloading FFmpeg $version for $RUNNER_OS $RUNNER_ARCH
mkdir FFmpeg
if [ $RUNNER_OS = macOS ]
then
  if [ $RUNNER_ARCH = ARM64 ]
  then
    build=$("$GITHUB_ACTION_PATH/scripts/build/macOS-ARM64.sh" "$version")
    for tool in ffmpeg ffprobe
    do
      curl -fsSL --retry 5 -o $tool.zip $build/$tool.zip
      echo "$(curl -fsSL --retry 5 $build/$tool.zip.sha256 | cut -d ' ' -f 1)  $tool.zip" | shasum -a 256 -c -
      unzip -oq $tool.zip $tool -d FFmpeg
      rm $tool.zip
      # The checksum comes from the same server as the archive; the signature ties the binary
      # to Martin Riedl's Apple Developer ID.
      codesign --verify --strict -R='anchor apple generic and certificate leaf[subject.OU] = "KU3N25YGLU"' FFmpeg/$tool
    done
  else
    if [ "$version" = master ]
    then
      wget -qO FFmpeg.7z https://evermeet.cx/ffmpeg/get
      wget -qO FFprobe.7z https://evermeet.cx/ffmpeg/get/ffprobe
    else
      wget -qO FFmpeg.7z https://evermeet.cx/ffmpeg/ffmpeg-$version.7z
      wget -qO FFprobe.7z https://evermeet.cx/ffprobe/ffprobe-$version.7z
    fi
    7z e FFmpeg.7z ffmpeg -oFFmpeg
    7z e FFprobe.7z ffprobe -oFFmpeg
    rm FFmpeg.7z FFprobe.7z
  fi
else
  if [ $RUNNER_ARCH = ARM64 ]; then arch=arm64; else arch=64; fi
  if [ "$version" = master ]; then filename=ffmpeg-master-latest-linux$arch-gpl.tar.xz; else filename=ffmpeg-n$version-latest-linux$arch-gpl-$version.tar.xz; fi
  wget -qO- $GITHUB_SERVER_URL/BtbN/FFmpeg-Builds/releases/download/latest/$filename | tar -xJC FFmpeg --strip-components 2 --no-anchored ffmpeg ffprobe
fi
echo ::endgroup::