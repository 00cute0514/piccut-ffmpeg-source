# Rebuilds the slim FFmpeg into this directory. Needs MSYS2 (default A:\tools\msys64) and
# MSVC Build Tools (lib.exe, for the import libraries).
param([string]$Msys = "A:\tools\msys64")
$ErrorActionPreference = "Stop"
$pkgs = "make diffutils tar patch mingw-w64-ucrt-x86_64-gcc mingw-w64-ucrt-x86_64-nasm mingw-w64-ucrt-x86_64-pkgconf mingw-w64-ucrt-x86_64-dav1d mingw-w64-ucrt-x86_64-opus mingw-w64-ucrt-x86_64-libvpl mingw-w64-ucrt-x86_64-amf-headers mingw-w64-ucrt-x86_64-ffnvcodec-headers mingw-w64-ucrt-x86_64-zlib"
$lib = Get-ChildItem "C:\Program Files (x86)\Microsoft Visual Studio\2022\*\VC\Tools\MSVC\*\bin\Hostx64\x64\lib.exe" | Select-Object -Last 1
$env:MSYSTEM = "UCRT64"
$env:CHERE_INVOKING = "1"
$here = (& "$Msys\usr\bin\cygpath.exe" -u $PSScriptRoot)
$libDir = (& "$Msys\usr\bin\cygpath.exe" -u $lib.DirectoryName)
& "$Msys\usr\bin\bash.exe" -lc "pacman --noconfirm --needed -S $pkgs && PATH='$libDir':`$PATH bash $here/build.sh"
if ($LASTEXITCODE -ne 0) { exit $LASTEXITCODE }
