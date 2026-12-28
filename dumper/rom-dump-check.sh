#!/bin/sh
# Checks that the DATA lines of rom-dump.bas are what rom-dump.asm assembles to.
cd "$(dirname "$0")" || exit 2
bin=$(mktemp) || exit 2
trap 'rm -f "$bin"' EXIT
cuasm --raw -o "$bin" rom-dump.asm || exit 2
asm=$(od -An -v -tx1 "$bin" | tr -d ' \n' | tr a-f A-F)
bas=$(sed -n 's/^[0-9]* DATA //p' rom-dump.bas | tr -d '&,\r\n')
[ "$asm" = "$bas" ] && echo "rom-dump.bas matches rom-dump.asm" && exit 0
echo "rom-dump.bas does not match rom-dump.asm:"; echo "asm $asm"; echo "bas $bas"; exit 1
