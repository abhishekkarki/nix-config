# Aliases are defined once here and reach both shells:
#   zsh       -> Home Manager writes them into ~/.zshrc
#   bash-hook -> appended to the generated session.bash
{ config, lib, ... }:

let
  cfg = config.my;

  aliasLines = lib.concatStringsSep "\n" (lib.mapAttrsToList
    (name: value: "    alias ${name}=${lib.escapeShellArg value}")
    config.home.shellAliases);
in
{
  home.shellAliases = {
    # Development environment
    dev = "${cfg.repoPath}/dev";
    devcheck = "${cfg.repoPath}/dev check";

    # Directory navigation
    personal = "cd ~/code/personal";
    work = "cd ~/code/work";
    nixconfig = "cd ${cfg.repoPath}";
    dots = "cd ${cfg.repoPath}/users/abhishek/dotfiles";

    # Development utilities
    v = "nvim";
    lg = "lazygit";
    ll = "eza -lah";
    lt = "eza --tree --level=2";
    k = "kubectl";
  } // lib.optionalAttrs (cfg.shell == "bash-hook") {
    # Standalone Home Manager only; nix-darwin and NixOS track generations themselves.
    hmgen = "home-manager generations";
  };

  # Per-project environments: put `use flake` in a project's .envrc.
  programs.direnv = {
    enable = true;
    nix-direnv.enable = true;
    # Print "loading .envrc" but not the long list of exported variables.
    config.global.hide_env_diff = true;
  };

  programs.zoxide.enable = true;
  programs.fzf.enable = true;

  programs.zsh = lib.mkIf (cfg.shell == "zsh") {
    enable = true;

    # ~/.zprofile (Homebrew's shellenv) runs after Nix sets PATH, so Homebrew
    # copies of nvim, tmux, ... would win. Put the Nix profile back in front,
    # unless a project shell or virtualenv is active, and drop duplicates.
    initContent = lib.mkAfter ''
      if [[ -z "''${IN_NIX_SHELL:-}" && -z "''${VIRTUAL_ENV:-}" ]]; then
        path=("${config.home.profileDirectory}/bin" $path)
      fi
      typeset -U path
    '';

    autosuggestion.enable = true;
    syntaxHighlighting.enable = true;

    # Keep zsh's classic locations. With xdg.enable, Home Manager would move
    # them to ~/.config/zsh, which skips ~/.zprofile and orphans the history.
    dotDir = config.home.homeDirectory;

    history = {
      path = "${config.home.homeDirectory}/.zsh_history";
      size = 50000;
      save = 50000;
      ignoreDups = true;
      share = true;
    };
  };

  xdg.configFile."nix-config/session.bash" = lib.mkIf (cfg.shell == "bash-hook") {
    text = ''
      ${builtins.replaceStrings [ "@profileDirectory@" ] [ config.home.profileDirectory ]
        (builtins.readFile ./session.bash)}
      # Aliases (users/abhishek/shell.nix)
      if [[ $- == *i* ]]; then
      ${aliasLines}
      fi
    '';
  };
}
