{ pkgs, ... }:

{
  home.packages = with pkgs; [
    ripgrep
    fd
    fzf
    bat
    eza
    tree
    btop
    zoxide
  ];
}
