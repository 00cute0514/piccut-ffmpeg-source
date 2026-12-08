#!/usr/bin/env bash
# Builds the minimal LGPL FFmpeg that PicCut ships. Run inside an MSYS2 UCRT64 shell
# (see BUILD.md; build.ps1 sets everything up and calls this).
#
#   bin/*.dll  lib/*.lib (MSVC import libs)  include/   ->  this directory
set -euo pipefail

VER=8.1.3
SHA256=7138d28c96d9d3e3af4ee3d8cad72741f8ffb40da90c1112235dea3ecd3178a3
HERE=$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)
WORK=${WORK:-/a/tools/ffbuild}
JOBS=${JOBS:-12}

mkdir -p "$WORK"
cd "$WORK"
if [ ! -f "ffmpeg-$VER.tar.xz" ]; then
  curl -L --fail -o "ffmpeg-$VER.tar.xz" "https://ffmpeg.org/releases/ffmpeg-$VER.tar.xz"
fi
echo "$SHA256 *ffmpeg-$VER.tar.xz" | sha256sum -c -
rm -rf "src-$VER" "build-$VER"
mkdir "src-$VER" "build-$VER"
tar xf "ffmpeg-$VER.tar.xz" -C "src-$VER" --strip-components=1

csv() { local IFS=,; echo "$*"; }

DEMUXERS=(
  mov matroska avi mp3 wav aac flac ogg image2 asf mpegts mpegps flv gif ac3 eac3 dts amr
  aiff caf w64 ivf h264 hevc m4v mpegvideo obu vc1 apng truehd mlp
  image_jpeg_pipe image_png_pipe image_webp_pipe image_bmp_pipe image_gif_pipe image_tiff_pipe
  image_j2k_pipe image_pam_pipe image_psd_pipe
)
MUXERS=(mp4 mov matroska avi webm ipod mp3 wav flac gif)
PARSERS=(
  aac aac_latm ac3 av1 bmp dca dnxhd flac gif h263 h264 hevc jpeg2000 mjpeg mlp mpeg4video
  mpegaudio mpegvideo opus png vorbis vp3 vp8 vp9 vc1 webp amr cavsvideo tak
)
VIDEO_DECODERS=(
  h264 hevc vp8 vp9 av1 libdav1d mpeg4 msmpeg4v1 msmpeg4v2 msmpeg4v3 mpeg1video mpeg2video
  h263 h263i h263p mjpeg png apng bmp gif tiff webp jpeg2000 jpegls prores dnxhd wmv1 wmv2
  wmv3 vc1 theora rawvideo
)
AUDIO_DECODERS=(
  aac aac_latm mp3 mp3float mp2 mp2float flac opus vorbis alac ac3 eac3 dca truehd mlp
  wmav1 wmav2 wmapro wmalossless amrnb amrwb
  pcm_s8 pcm_u8 pcm_s16le pcm_s16be pcm_u16le pcm_u16be pcm_s24le pcm_s24be pcm_u24le
  pcm_u24be pcm_s32le pcm_s32be pcm_u32le pcm_u32be pcm_f32le pcm_f32be pcm_f64le pcm_f64be
  pcm_alaw pcm_mulaw pcm_s16le_planar pcm_s24daud pcm_s8_planar pcm_s64le pcm_s64be
  adpcm_ima_wav adpcm_ima_qt adpcm_ms adpcm_swf adpcm_yamaha adpcm_g722 adpcm_g726
)
ENCODERS=(
  h264_amf h264_nvenc h264_qsv h264_mf
  hevc_amf hevc_nvenc hevc_qsv hevc_mf
  av1_amf av1_nvenc av1_qsv av1_mf
  aac mp3_mf flac pcm_s16le libopus gif
)
BSFS=(
  aac_adtstoasc h264_mp4toannexb hevc_mp4toannexb extract_extradata dump_extra null
  vp9_superframe_split vp9_superframe av1_frame_split av1_frame_merge av1_metadata
)
# Only the audio tempo graph in core/src/ff/decode.rs plus the auto-inserted converters.
FILTERS=(abuffer abuffersink atempo aformat aresample anull buffer buffersink format null)
HWACCELS=(
  h264_d3d11va h264_d3d11va2 h264_dxva2 hevc_d3d11va hevc_d3d11va2 hevc_dxva2
  vp9_d3d11va vp9_d3d11va2 vp9_dxva2 av1_d3d11va av1_d3d11va2 av1_dxva2
  mpeg2_d3d11va mpeg2_d3d11va2 mpeg2_dxva2 vc1_d3d11va vc1_d3d11va2 vc1_dxva2
  wmv3_d3d11va wmv3_d3d11va2 wmv3_dxva2
)

cd "build-$VER"
"../src-$VER/configure" \
  --prefix="$HERE" --arch=x86_64 --target-os=mingw32 \
  --enable-shared --disable-static --enable-small \
  --disable-programs --disable-doc --disable-debug --disable-autodetect --disable-network \
  --disable-avdevice --disable-everything \
  --enable-zlib --enable-d3d11va --enable-dxva2 --enable-mediafoundation \
  --enable-amf --enable-ffnvcodec --enable-nvenc --enable-libvpl \
  --enable-libdav1d --enable-libopus \
  --enable-protocol=file \
  --enable-demuxer="$(csv "${DEMUXERS[@]}")" \
  --enable-muxer="$(csv "${MUXERS[@]}")" \
  --enable-parser="$(csv "${PARSERS[@]}")" \
  --enable-decoder="$(csv "${VIDEO_DECODERS[@]}" "${AUDIO_DECODERS[@]}")" \
  --enable-encoder="$(csv "${ENCODERS[@]}")" \
  --enable-bsf="$(csv "${BSFS[@]}")" \
  --enable-filter="$(csv "${FILTERS[@]}")" \
  --enable-hwaccel="$(csv "${HWACCELS[@]}")" \
  --pkg-config-flags=--static \
  --extra-ldflags="-static" --extra-libs="-lstdc++" \
  ${EXTRA_CONFIGURE:-}

make -j"$JOBS"
make install-libs install-headers
strip --strip-unneeded "$HERE"/bin/*.dll

# Rust links with the MSVC toolchain; FFmpeg's install already produced MSVC import libs
# (lib.exe on PATH, see build.ps1) next to the DLLs. Keep them in lib/ where build.rs looks.
mkdir -p "$HERE/lib"
mv "$HERE"/bin/*.lib "$HERE/lib/"
cp config.h "$HERE/config.h"
grep -m1 'FFMPEG_CONFIGURATION' config.h > "$HERE/configuration.txt"
ls -l "$HERE/bin"
