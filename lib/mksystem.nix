# Builds one machine from machines/<name>.nix plus the shared user in
# users/abhishek. Same idea as mitchellh/nixos-config, with one extra kind:
#
#   darwin   = true  -> nix-darwin system with Home Manager inside (macOS)
#   homeOnly = true  -> standalone Home Manager (Ubuntu or any non-NixOS Linux)
#   neither          -> NixOS system with Home Manager inside (the UTM VM)
#
# `user` is the login name on that machine. It differs per machine (abhishek at
# home, creavoice at work); the environment in users/abhishek is the same.
{ nixpkgs, inputs }:

name:
{ system, user, darwin ? false, homeOnly ? false }:

let
  homeDirectory = if darwin then "/Users/${user}" else "/home/${user}";
  machine = ../machines/${name}.nix;
  userHome = ../users/abhishek/home.nix;

  # Available as module arguments everywhere.
  specialArgs = {
    inherit inputs user homeDirectory;
    machineName = name;
  };

  # Settings for the embedded Home Manager on nix-darwin and NixOS.
  embeddedHome = {
    home-manager = {
      useGlobalPkgs = true;
      useUserPackages = true;
      # Move pre-existing files such as ~/.zshrc aside instead of failing.
      backupFileExtension = "before-nix";
      extraSpecialArgs = specialArgs;
      users.${user}.imports = [ userHome ];
    };
  };
in
if homeOnly then
  inputs.home-manager.lib.homeManagerConfiguration {
    pkgs = nixpkgs.legacyPackages.${system};
    extraSpecialArgs = specialArgs;
    modules = [
      userHome
      machine
      {
        home.username = user;
        home.homeDirectory = homeDirectory;
      }
    ];
  }
else if darwin then
  inputs.darwin.lib.darwinSystem {
    inherit system specialArgs;
    modules = [
      ../users/abhishek/darwin.nix
      machine
      inputs.home-manager.darwinModules.home-manager
      embeddedHome
      {
        users.users.${user}.home = homeDirectory;
        system.primaryUser = user;
      }
    ];
  }
else
  nixpkgs.lib.nixosSystem {
    inherit system specialArgs;
    modules = [
      ../users/abhishek/nixos.nix
      machine
      inputs.home-manager.nixosModules.home-manager
      embeddedHome
      { networking.hostName = nixpkgs.lib.mkDefault name; }
    ];
  }
