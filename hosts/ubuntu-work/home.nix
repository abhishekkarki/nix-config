{ config, pkgs, ... }:

{
  home.username = "creavoice";
  home.homeDirectory = "/home/creavoice";

  home.stateVersion = "26.05";

  imports = [
    ../../home/packages.nix
  ];

  programs.home-manager.enable = true;
}
