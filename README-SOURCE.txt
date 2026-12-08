Corresponding source for the FFmpeg libraries shipped with PicCut
==================================================================

The shipped DLLs (avcodec-62, avformat-62, avutil-60, avfilter-11, swscale-9,
swresample-6) are an UNMODIFIED build of FFmpeg 8.1.3, licensed under the
GNU LGPL version 2.1 or later (no --enable-gpl, no --enable-nonfree).

Corresponding source download (a GitHub repository holding the files listed below,
each downloadable on its own or all together with git clone):
SOURCE_URL: https://github.com/00cute0514/piccut-ffmpeg-source

Contents of the repository
  ffmpeg-8.1.3.tar.xz   official release tarball, unmodified
                        https://ffmpeg.org/releases/ffmpeg-8.1.3.tar.xz
                        sha256 7138d28c96d9d3e3af4ee3d8cad72741f8ffb40da90c1112235dea3ecd3178a3
  build.sh              the build script (extracts the tarball, runs configure + make)
  build.ps1             Windows driver: installs the MSYS2 packages and runs build.sh
  BUILD.md              build notes
  configuration.txt     the exact configure line (also embedded in the DLLs)
  config.h              the generated FFmpeg configuration of the shipped build
  README-SOURCE.txt     this file

Toolchain (MSYS2 UCRT64): mingw-w64-ucrt-x86_64-gcc 16.2.0-6, nasm, pkgconf, make.
Statically linked external libraries (MSYS2 UCRT64 packages, built from their
upstream sources, which are not part of this repository; all permissively licensed):
  dav1d 1.5.4 (BSD-2-Clause), opus 1.6.1 (BSD-3-Clause), libvpl 2.17.0 (MIT), zlib 1.3.2 (zlib), winpthreads
  (MIT/ZPL/public domain), GCC runtime libgcc/libstdc++ 16.2.0 (GPL-3.0 with GCC
  Runtime Library Exception).
  Header-only: AMF headers 1.5.3 (MIT), ffnvcodec headers 13.0.19.0 (MIT).

Rebuilding / replacing the DLLs
  1. Install MSYS2 and Visual Studio Build Tools (for lib.exe) and put the repository's
     files in one folder (git clone https://github.com/00cute0514/piccut-ffmpeg-source).
  2. Run: powershell -File build.ps1   (set -Msys if MSYS2 is not at A:\tools\msys64)
  3. The result is in bin\ (DLLs) and lib\ (MSVC import libraries). Copy the DLLs next
     to PicCut.exe, replacing the shipped ones; PicCut.exe loads them dynamically
     (same major versions: avcodec-62, avformat-62, avutil-60, avfilter-11,
     swscale-9, swresample-6).
You may modify FFmpeg and rebuild; the LGPL-2.1 (licenses\ffmpeg\COPYING.LGPLv2.1)
and licenses\THIRD_PARTY_NOTICES.txt apply.
