#!/usr/bin/env bash
set -euo pipefail
profile=${1:-default}
echo "Checking $profile"
if [[ $profile == default ]]; then
  tools='git jq go python3 uv kind helm'
else
  [[ ${NIX_DEV_PROFILE:-} == "$profile" ]] || { echo 'Unexpected profile' >&2; exit 1; }
  tools=${NIX_DEV_COMMANDS:?Missing tool manifest}
fi
# Check host dependencies separately so they cannot mask a missing Nix tool.
if [[ $profile == infra ]]; then
  tf=$(type -P terraform) || { echo 'Missing host Terraform on PATH' >&2; exit 1; }
  echo "Host Terraform: $tf"
  CHECKPOINT_DISABLE=1 "$tf" version
fi
if [[ $profile == kubernetes || $profile == ai ]]; then
  for host in kubectl docker; do
    command -v "$host" || echo "Host dependency missing: $host (needed for live cluster work)"
  done
fi
export PATH="${NIX_DEV_TOOLS:?Run ./dev check}"
export GOTOOLCHAIN=local CHECKPOINT_DISABLE=1
read -r -a commands <<< "$tools"
for cmd in "${commands[@]}"; do
  type -P "$cmd" || { echo "Missing tool: $cmd" >&2; exit 1; }
  case "$cmd" in
    go|kind|dlv|gopls) "$cmd" version ;;
    helm) helm version --short ;;
    *) "$cmd" --version ;;
  esac
done
if [[ $profile == default ]]; then
  echo 'All seven tools passed.'
else
  echo "$profile passed (${#commands[@]} tools)."
fi
