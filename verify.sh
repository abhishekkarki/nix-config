#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname -- "${BASH_SOURCE[0]}")"
# Start an independent interactive login shell. Do not source session.bash manually.
bash -lic '
  set -e
  for name in dev devcheck lg ll hmgen; do alias "$name"; done
  [[ "$(type -t git)" == function ]] && echo "Git wrapper present" || echo "No Git wrapper detected. Check CreaGit on work hosts."
  dup=$(printf "%s\n" "$PATH" | tr : "\n" | sort | uniq -d)
  if [[ -n "$dup" ]]; then printf "Duplicate PATH entries\n%s\n" "$dup"; exit 1; fi
  for app in nvim tmux lazygit fd rg fzf bat eza btop tree zoxide; do
    path=$(type -P "$app") || { echo "Missing $app"; exit 1; }
    [[ "$path" -ef "$HOME/.nix-profile/bin/$app" ]] || { echo "Shadowed executable $path"; exit 1; }
    echo "$path"
  done
  for app in nvim tmux lazygit; do
    [[ -L "$HOME/.config/$app" && "$HOME/.config/$app" -ef "$HOME/dotfiles/$app" ]] ||
      { echo "Check $app symlink"; exit 1; }
  done
  home-manager generations | head -n 2
  cd "$HOME"
  devcheck
'
echo 'Login shell and development checks passed.'
