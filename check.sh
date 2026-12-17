#!/usr/bin/env bash
set -euo pipefail
export PATH="${NIX_DEV_TOOLS:?Run ./dev check}"
export GOTOOLCHAIN=local
for cmd in git jq go python3 uv kind helm; do
  command -v "$cmd" || { echo "Missing tool: $cmd" >&2; exit 1; }
done
git --version
jq --version
go version
python3 --version
uv --version
kind version
helm version --short
echo 'All seven tools passed.'

