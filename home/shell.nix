{ config, pkgs, ... }:

{
  xdg.configFile."nix-config/session.bash".source =
    ./session.bash;
}
