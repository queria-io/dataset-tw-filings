#!/usr/bin/env bash
# 月次売上の元のファイルは同じ URL で上書きされるので、data/assets に置いて公開先に残す
mkdir -p data/assets
export FDL_ASSETS="${FDL_ASSETS:-$PWD/data/assets}"
exec "$(dirname "$0")/../shared/scripts/build-fdl.sh" "$@"
