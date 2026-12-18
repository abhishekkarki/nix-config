{ pkgs, ... }:

{
  home.packages = with pkgs; [

    # Command-line utilities
    ripgrep
    fd
    fzf
    bat
    eza
    tree
    btop
    zoxide

    # Development applications
    neovim
    tmux
    lazygit

  ];
}
