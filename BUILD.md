# Slim FFmpeg for PicCut

Minimal LGPL-2.1+ shared FFmpeg (no `--enable-gpl`, no `--enable-nonfree`), replacing the 157 MB
BtbN full build in `../ffmpeg` for linking and shipping. The full build stays only because the
tests need `ffmpeg.exe`/`ffprobe.exe` to generate fixtures (`PICCUT_FFMPEG_TOOLS`, default
`../ffmpeg/bin`); it is never linked or shipped.

- Source: FFmpeg 8.1.3, https://ffmpeg.org/releases/ffmpeg-8.1.3.tar.xz,
  sha256 `7138d28c96d9d3e3af4ee3d8cad72741f8ffb40da90c1112235dea3ecd3178a3` (unmodified)
- DLLs: avcodec-62, avformat-62, avutil-60, avfilter-11, swscale-9, swresample-6
  (same majors as `core/src/ff/sys.rs`; avfilter is used for the audio tempo graph in `decode.rs`)
- Toolchain: MSYS2 UCRT64 (gcc 16.2, nasm) at `A:\tools\msys64`; DLLs are fully static apart from
  UCRT/system libraries. MSVC import libs come from FFmpeg's own install step (MSVC `lib.exe`).
- Rebuild: `powershell -File build.ps1` (installs pacman packages, runs `build.sh`).
- Exact configure line: `configuration.txt` (also embedded in the DLLs; `config.h` kept too).
  The lists of demuxers, decoders, parsers, bsfs, filters and hwaccels are at the top of `build.sh`.

Enabled externals: zlib, dav1d (AV1 decode, BSD), libvpl (QSV),
AMF, ffnvcodec/NVENC headers, D3D11VA, DXVA2, Media Foundation (`h264_mf`).
Encoders: `h264_amf h264_nvenc h264_qsv h264_mf aac`; muxers: `mp4 mov`.
