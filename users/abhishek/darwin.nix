# macOS system settings shared by every Mac. Kept deliberately small, like
# mitchellh/nixos-config: Nix settings, shells and Homebrew casks for GUI apps.
{ pkgs, ... }:

{
  # Nix is installed by the Determinate installer, which manages the daemon.
  # Set this to true if you use the upstream installer instead.
  nix.enable = false;

  programs.zsh.enable = true;

  homebrew = {
    enable = true;
    # Never remove packages that were installed by hand.
    onActivation.cleanup = "none";
    casks = [
      "ghostty"
      "utm"
      "font-jetbrains-mono-nerd-font"
    ];
  };

  system.stateVersion = 6;
}
