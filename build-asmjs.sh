#!/bin/bash
# Chromium 56 (Tizen 4.0) icin fceumm + RetroArch asm.js derlemesi.
# Gerekli: emsdk 3.1.58 aktif, git, npx. Bos bir klasorde calistirin.
set -euo pipefail
[ -d ra ] || git clone --depth 1 https://github.com/libretro/RetroArch.git ra
[ -d fceumm ] || git clone --depth 1 https://github.com/libretro/libretro-fceumm.git fceumm
(cd fceumm && emmake make -f Makefile.libretro platform=emscripten -j"$(nproc)")
cp fceumm/fceumm_libretro_emscripten.bc ra/libretro_emscripten.bc
(cd ra && EMCC_CFLAGS="-sWASM=0 -sLEGACY_VM_SUPPORT=1 -sMIN_CHROME_VERSION=56 -sWASM_BIGINT=0 -sEXPORT_ES6=0" \
  emmake make -f Makefile.emscripten LIBRETRO=fceumm -j"$(nproc)")
npx -y esbuild@0.24.0 ra/fceumm_libretro.js --target=chrome56 --minify --outfile=fceumm_libretro.js
