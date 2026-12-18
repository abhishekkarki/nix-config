{ config, ... }:

let
  dotfiles = "${config.home.homeDirectory}/dotfiles";
  mkSymlink = config.lib.file.mkOutOfStoreSymlink;
in
{
  xdg.configFile = {
    "nvim".source = mkSymlink "${dotfiles}/nvim";
    "tmux".source = mkSymlink "${dotfiles}/tmux";
    "lazygit".source = mkSymlink "${dotfiles}/lazygit";
  };
}
