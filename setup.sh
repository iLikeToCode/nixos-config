#!/usr/bin/env bash
set -euo pipefail
work=$(mktemp -d)
trap 'rm -rf -- "$work"' EXIT
curl -fsSL --retry 3 -o "$work/setuppt2.sh" \
  https://raw.githubusercontent.com/iLikeToCode/nixos-config/master/setuppt2.sh
bash "$work/setuppt2.sh"
