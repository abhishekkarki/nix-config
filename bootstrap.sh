#!/usr/bin/env bash
# Ubuntu host bootstrap. Run as the target user, never with sudo.
set -euo pipefail
cd "$(dirname -- "${BASH_SOURCE[0]}")"
fail() { echo "$*" >&2; exit 1; }
[[ $(id -un) == creavoice && $HOME == /home/creavoice && $(uname -m) == x86_64 ]] ||
  fail 'This flake targets creavoice on x86_64 Linux with HOME=/home/creavoice.'
[[ "$PWD" -ef "$HOME/code/personal/nix-config" ]] || fail 'The dev aliases require ~/code/personal/nix-config.'
[[ -x dev && -f flake.lock && -f home/session.bash ]] || fail 'Check out feat/home-manager with executable dev and flake.lock.'
command -v git >/dev/null || fail 'Install Git first.'
command -v nix >/dev/null || fail 'Install multi-user Nix from https://nixos.org/download/ and reconnect over SSH. Then rerun this script.'
for file in ~/.bashrc ~/.profile; do
  [[ -f "$file" && ! -L "$file" && -w "$file" ]] || fail "Inspect $file first. Expected a writable, regular startup file."
  bash -n "$file"
done
for file in ~/.bash_profile ~/.bash_login; do
  [[ ! -r "$file" ]] || fail "$file may override ~/.profile. Review login startup before continuing."
done
bash -n home/session.bash
dots="$HOME/dotfiles"
if [[ ! -e "$dots" && ! -L "$dots" ]]; then
  git clone "${DOTFILES_URL:-github-personal:abhishekkarki/dotfiles.git}" "$dots"
  if [[ -s dotfiles.rev ]]; then
    git -C "$dots" switch --detach "$(cat dotfiles.rev)"
  fi
fi
git -C "$dots" rev-parse --show-toplevel | grep -Fxq "$dots" || fail 'Expected ~/dotfiles to be its own Git checkout.'
for item in nvim/init.lua tmux/tmux.conf lazygit/config.yml; do
  [[ -f "$dots/$item" ]] || fail "Missing $dots/$item"
done
if [[ -s dotfiles.rev && $(git -C "$dots" rev-parse HEAD) != "$(cat dotfiles.rev)" ]]; then
  fail 'Existing dotfiles differ from dotfiles.rev. Review manually. No checkout was changed.'
fi
if [[ -n $(git -C "$dots" status --porcelain) ]]; then
  echo 'Local dotfiles changes preserved. A new clone will not include them.' >&2
fi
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
exec ./verify.sh
