#!/bin/zsh
set -eu
LAB="${RESPONDUS_VM_LAB:-$HOME/Library/Application Support/Respondus VM Lab}"
export TART_HOME="$LAB/state"
export TART_NO_AUTO_PRUNE=1
exec "$LAB/tools/tart.app/Contents/MacOS/tart" run respondus-lab --no-clipboard --no-audio --no-usb-accessories
