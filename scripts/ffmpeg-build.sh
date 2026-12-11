#!/usr/bin/env bash
# Builds the FFmpeg that triib's Linux packages carry for the video
# preview: its LGPL libraries alone, shared, with H.264's and MJPEG's
# decoders and nothing else, from SOURCE, which is cloned from FFmpeg's
# tag when it is not there:
#
#   scripts/ffmpeg-build.sh SOURCE PREFIX [TARGET]
#
# TARGET, a GNU triple such as riscv64-linux-gnu, cross-compiles with its
# GCC. PREFIX is then the FFMPEG_DIR that ffmpeg-sys-next and
# scripts/dist-install.sh take.
set -euo pipefail

version=9.1
source=${1:?usage: ffmpeg-build.sh SOURCE PREFIX [TARGET]}
prefix=${2:?usage: ffmpeg-build.sh SOURCE PREFIX [TARGET]}
target=${3:-}

if [ ! -d "$source" ]; then
  git -c advice.detachedHead=false clone -q --depth 1 --branch "n$version" https://github.com/FFmpeg/FFmpeg.git "$source"
fi
source=$(cd "$source" && pwd)
mkdir -p "$prefix"
prefix=$(cd "$prefix" && pwd)

# shellcheck disable=SC2054
options=(
  --enable-shared
  --disable-static
  --disable-programs
  --disable-doc
  --disable-debug
  --disable-everything
  --enable-decoder=h264,mjpeg
  --enable-parser=h264,mjpeg
  --disable-avdevice
  --disable-avfilter
  --disable-swresample
  --disable-network
  --disable-autodetect
)
cross=()
if [ -n "$target" ]; then
  cross=(--enable-cross-compile --cross-prefix="$target-" --arch="${target%%-*}" --target-os=linux)
fi

build=$(mktemp -d)
(cd "$build" && "$source/configure" --prefix="$prefix" "${options[@]}" "${cross[@]}" && make -j"$(nproc)" && make install)
rm -rf "$build"

# Each library finds the others beside it in /usr/lib/triib.
for library in "$prefix"/lib/lib*.so.*; do
  # shellcheck disable=SC2016
  [ -L "$library" ] || patchelf --set-rpath '$ORIGIN' "$library"
done

licenses=$prefix/share/licenses/ffmpeg
install -Dm644 "$source/COPYING.LGPLv2.1" "$licenses/COPYING.LGPLv2.1"
install -Dm644 "$source/LICENSE.md" "$licenses/LICENSE.md"
{
  echo "FFmpeg $(cat "$source/RELEASE"), from https://github.com/FFmpeg/FFmpeg"
  echo "(its source is beside triib's packages in each release), built by"
  echo "triib's scripts/ffmpeg-build.sh with:"
  echo
  printf '  %s\n' "${options[@]}"
} >"$licenses/SOURCE"
