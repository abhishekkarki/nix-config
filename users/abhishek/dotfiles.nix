# Editor configs are linked to the repo checkout, not copied into the Nix
# store, so edits apply immediately and lazy.nvim can update lazy-lock.json.
{ config, lib, pkgs, ... }:

let
  dotfiles = "${config.my.repoPath}/users/abhishek/dotfiles";
  link = path: config.lib.file.mkOutOfStoreSymlink "${dotfiles}/${path}";
in
{
  xdg.configFile = {
    "nvim".source = link "nvim";
    "tmux".source = link "tmux";
    "lazygit".source = link "lazygit";
  };

  # lazygit on macOS reads ~/Library/Application Support, not ~/.config.
  home.file = lib.mkIf pkgs.stdenv.isDarwin {
    "Library/Application Support/lazygit".source = link "lazygit";
  };
}
