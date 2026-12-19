#!/usr/bin/env bash
# Check the applied configuration from a fresh login shell, the way you use it.
set -euo pipefail
cd "$(dirname -- "${BASH_SOURCE[0]}")"

case "$(uname -s)" in
  Darwin) shell=zsh profile="/etc/profiles/per-user/$(id -un)" ;;
  *) if [[ -e /etc/NIXOS ]]; then shell=zsh profile="/etc/profiles/per-user/$(id -un)"
     else shell=bash profile="$HOME/.nix-profile"; fi ;;
esac
export NIX_CONFIG_PROFILE=$profile NIX_CONFIG_REPO=$PWD

# Runs in both bash and zsh, so it sticks to syntax they share.
"$shell" -lic '
  set -e
  for name in dev devcheck lg ll v; do alias "$name" >/dev/null || { echo "Missing alias $name"; exit 1; }; done
  if [ -n "${BASH_VERSION:-}" ]; then
    [ "$(type -t git)" = function ] && echo "Git wrapper present" || echo "No Git wrapper detected. Check CreaGit on work hosts."
  fi
  dup=$(printf "%s\n" "$PATH" | tr : "\n" | sort | uniq -d)
  if [ -n "$dup" ]; then printf "Duplicate PATH entries\n%s\n" "$dup"; exit 1; fi
  for app in nvim tmux lazygit fd rg fzf bat eza btop tree zoxide direnv gopls claude; do
    found=$(command -v "$app") || { echo "Missing $app"; exit 1; }
    [[ "$found" -ef "$NIX_CONFIG_PROFILE/bin/$app" ]] || { echo "Shadowed: $app resolves to $found"; exit 1; }
    echo "$found"
  done
  for app in nvim tmux lazygit; do
    [[ "$HOME/.config/$app" -ef "$NIX_CONFIG_REPO/users/abhishek/dotfiles/$app" ]] ||
      { echo "Check ~/.config/$app link"; exit 1; }
  done
  [ "${NVIM_TOOLS_FROM_NIX:-}" = 1 ] || { echo "NVIM_TOOLS_FROM_NIX not set"; exit 1; }
  cd "$HOME"
  "$NIX_CONFIG_REPO/dev" check
'
echo 'Login shell and development checks passed.'
