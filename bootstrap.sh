#!/usr/bin/env bash
# First-time setup of a non-NixOS Linux host (standalone Home Manager), for
# machines with my.shell = "bash-hook" such as ubuntu-work. Run as the target
# user, never with sudo. Safe to rerun. On macOS just run ./update.sh.
set -euo pipefail
cd "$(dirname -- "${BASH_SOURCE[0]}")"
fail() { echo "$*" >&2; exit 1; }
[[ $(uname -s) == Linux && ! -e /etc/NIXOS ]] || fail 'bootstrap.sh is for non-NixOS Linux. On macOS run ./update.sh.'
(( EUID != 0 )) || fail 'Run as your normal user, not root.'
[[ "$PWD" -ef "$HOME/code/personal/nix-config" ]] || fail 'Clone this repo to ~/code/personal/nix-config first.'
[[ -x dev && -f flake.lock && -f users/abhishek/session.bash ]] || fail 'Incomplete checkout.'
command -v git >/dev/null || fail 'Install Git first.'
command -v nix >/dev/null || fail 'Install multi-user Nix from https://nixos.org/download/ and reconnect. Then rerun this script.'
for file in ~/.bashrc ~/.profile; do
  [[ -f "$file" && ! -L "$file" && -w "$file" ]] || fail "Inspect $file first. Expected a writable, regular startup file."
  bash -n "$file"
done
for file in ~/.bash_profile ~/.bash_login; do
  [[ ! -r "$file" ]] || fail "$file may override ~/.profile. Review login startup before continuing."
done
bash -n users/abhishek/session.bash

cfg="${XDG_CONFIG_HOME:-$HOME/.config}/nix/nix.conf"
features=$(nix --extra-experimental-features nix-command config show experimental-features)
if [[ " $features " != *" flakes "* ]] || ! nix config show experimental-features >/dev/null 2>&1; then
  [[ ! -L "$cfg" ]] || fail "Inspect symlink $cfg before editing."
  mkdir -p "$(dirname "$cfg")"
  if ! grep -Fqx 'extra-experimental-features = nix-command flakes' "$cfg" 2>/dev/null; then
    printf '\nextra-experimental-features = nix-command flakes\n' >> "$cfg"
  fi
fi
nix config show experimental-features | grep -qw flakes || fail 'Enable nix-command and flakes in nix.conf.'

./update.sh

for file in ~/.bashrc ~/.profile; do
  if ! grep -Eq '^[[:space:]]*(source|\.)[[:space:]].*nix-config/session\.bash' "$file"; then
    backup=$(mktemp "$file.before-nix.XXXXXX")
    cp -p "$file" "$backup"
    echo "Saved $backup"
    cat >> "$file" <<'HOOK'

# Load personal Home Manager configuration
if [ -n "${BASH_VERSION:-}" ] && [ -r "$HOME/.config/nix-config/session.bash" ]; then
    . "$HOME/.config/nix-config/session.bash"
fi
HOOK
  fi
done

if [[ ! -e ~/.config/git/identity ]]; then
  echo 'Set your default Git identity once on this machine:'
  echo '  git config --file ~/.config/git/identity user.email <email>'
  echo 'and for ~/code/work repositories:'
  echo '  git config --file ~/.config/git/identity-work user.email <work email>'
fi
exec ./verify.sh
