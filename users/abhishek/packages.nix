{ pkgs, lib, ... }:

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
    jq
    curl
    unzip

    # Editor and terminal workflow
    neovim
    tmux
    lazygit
    tree-sitter

    # Language servers and formatters used by the Neovim config. Installed by
    # Nix instead of Mason because Mason's prebuilt binaries do not run on
    # NixOS, and pinning them here keeps every machine on the same versions.
    lua-language-server
    stylua
    gopls
    golangci-lint
    golangci-lint-langserver
    pyright
    ruff
    terraform-ls
    dockerfile-language-server
    docker-compose-language-service
  ]
  # nvim-treesitter compiles parsers locally; macOS uses Xcode's clang.
  ++ lib.optionals pkgs.stdenv.isLinux [ gcc gnumake ];

  # Tells the Neovim config that the tools above come from Nix.
  home.sessionVariables.NVIM_TOOLS_FROM_NIX = "1";
}
