#!/usr/bin/env bash
# Apply the checked-out configuration. Never pull, upgrade inputs or force links.
set -euo pipefail
cd "$(dirname -- "${BASH_SOURCE[0]}")"
[[ $(id -un) == creavoice && $HOME == /home/creavoice && $(uname -m) == x86_64 ]] ||
  { echo 'Wrong user, home or architecture for ubuntu-work.' >&2; exit 1; }
for item in nvim/init.lua tmux/tmux.conf lazygit/config.yml; do
  [[ -f "$HOME/dotfiles/$item" ]] || { echo "Missing ~/dotfiles/$item" >&2; exit 1; }
done
bash -n home/session.bash
gen=$(nix --extra-experimental-features 'nix-command flakes' build \
  '.#homeConfigurations."creavoice@ubuntu-work".activationPackage' \
  --no-update-lock-file --no-link --print-out-paths)
for app in nvim tmux lazygit; do
  [[ "$gen/home-files/.config/$app" -ef "$HOME/dotfiles/$app" ]] ||
    { echo "Unexpected generated target for $app" >&2; exit 1; }
done
"$gen/activate"
