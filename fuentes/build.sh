#!/bin/sh
# uso: DASM=/ruta/dasm ./build.sh     (sin DASM, busca ../ext/dasm: carpeta dentro del banco)
cd "$(dirname "$0")"
[ -z "$DASM" ] && [ -d ../ext/dasm ] && DASM=$(pwd)/../ext/dasm
D=${DASM:?indica la carpeta de dasm: DASM=/ruta/dasm}
python3 tools/gen_gfx.py && python3 tools/gen_text.py && python3 tools/gen_kernel.py && python3 tools/gen_comun.py && \
$D/bin/dasm espacio.asm -I. -I$D/machines/atari2600 -f3 -oESPACIO.bin -sespacio.sym -lespacio.lst
