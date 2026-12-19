#!/usr/bin/env bash
# Apply the checked-out configuration to this machine.
# Never pulls, upgrades inputs or overwrites unmanaged files.
#
#   ./update.sh                    machine picked from OS and user (see below)
#   NIXNAME=ubuntu-work ./update.sh
set -euo pipefail
cd "$(dirname -- "${BASH_SOURCE[0]}")"
fail() { echo "$*" >&2; exit 1; }
nixf() { nix --extra-experimental-features 'nix-command flakes' "$@"; }

name=${NIXNAME:-}
if [[ -z $name ]]; then
  case "$(uname -s)/$(id -un)" in
    Darwin/abhishek) name=macbook ;;
    Linux/creavoice) name=ubuntu-work ;;
    Linux/abhishek) [[ -e /etc/NIXOS ]] && name=vm-utm ;;
  esac
  [[ -n $name ]] || fail 'Set NIXNAME to one of the files in machines/.'
fi
[[ -f "machines/$name.nix" ]] || fail "No machines/$name.nix"

# Editor configs link into this checkout (users/abhishek/home.nix: my.repoPath).
[[ "$PWD" -ef "$HOME/code/personal/nix-config" ]] ||
  fail 'Clone this repo to ~/code/personal/nix-config; editor configs link there.'

case "$(uname -s)" in
  Darwin)
    system=$(nixf build ".#darwinConfigurations.$name.system" \
      --no-update-lock-file --no-link --print-out-paths)
    sudo "$system/sw/bin/darwin-rebuild" switch --flake ".#$name"
    ;;
  Linux)
    if [[ -e /etc/NIXOS ]]; then
      sudo nixos-rebuild switch --flake ".#$name" --no-update-lock-file
      echo "$name updated. Run ./verify.sh in a new terminal."
      exit
    fi
    gen=$(nixf build ".#homeConfigurations.$name.activationPackage" \
      --no-update-lock-file --no-link --print-out-paths)
    for app in nvim tmux lazygit; do
      [[ "$gen/home-files/.config/$app" -ef "users/abhishek/dotfiles/$app" ]] ||
        fail "Unexpected generated target for $app"
    done
    "$gen/activate"
    ;;
  *) fail "Unsupported OS: $(uname -s)" ;;
esac

echo "$name updated. Run ./verify.sh in a new terminal."
