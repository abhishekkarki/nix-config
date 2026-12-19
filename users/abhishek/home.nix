# The shared environment. Every machine imports this file, so shell, editor,
# git and CLI tools behave the same at home, at work and in the VM.
# Per-machine differences go in machines/<name>.nix through the `my` options.
{ config, lib, homeDirectory, ... }:

{
  options.my = {
    shell = lib.mkOption {
      type = lib.types.enum [ "zsh" "bash-hook" ];
      default = "zsh";
      description = ''
        zsh: Home Manager owns ~/.zshrc.
        bash-hook: leave ~/.bashrc to the host (employer setup) and only
        source a generated session file from it. See bootstrap.sh.
      '';
    };

    repoPath = lib.mkOption {
      type = lib.types.str;
      default = "${homeDirectory}/code/personal/nix-config";
      description = "Checkout of this repo. Editor configs link into it so edits are live.";
    };
  };

  imports = [
    ./packages.nix
    ./shell.nix
    ./git.nix
    ./dotfiles.nix
    ./claude.nix
  ];

  config = {
    home.stateVersion = "26.05";
    programs.home-manager.enable = true;
    xdg.enable = true;
  };
}
