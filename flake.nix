{
  description = "One development environment for macOS, NixOS and Ubuntu";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-26.05";
    # Only for packages that must stay current, such as Claude Code.
    nixpkgs-unstable.url = "github:NixOS/nixpkgs/nixos-unstable";

    home-manager = {
      url = "github:nix-community/home-manager/release-26.05";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    darwin = {
      url = "github:nix-darwin/nix-darwin/nix-darwin-26.05";
      inputs.nixpkgs.follows = "nixpkgs";
    };
  };

  outputs = inputs@{ nixpkgs, ... }:
    let
      mkSystem = import ./lib/mksystem.nix { inherit nixpkgs inputs; };
      systems = [ "x86_64-linux" "aarch64-linux" "aarch64-darwin" ];
    in
    {
      # Project shells: `dev`, `dev go`, `dev python`, ... on every platform.
      devShells = nixpkgs.lib.genAttrs systems (system:
        import ./shells/profiles.nix {
          pkgs = nixpkgs.legacyPackages.${system};
        });

      # Home: MacBook (Apple Silicon).
      darwinConfigurations.macbook = mkSystem "macbook" {
        system = "aarch64-darwin";
        user = "abhishek";
        darwin = true;
      };

      # Home: NixOS VM in UTM on the MacBook. `make vm/install` installs it.
      nixosConfigurations.vm-utm = mkSystem "vm-utm" {
        system = "aarch64-linux";
        user = "abhishek";
      };

      # Work: Ubuntu x86_64. Home Manager only; Ubuntu owns the system.
      homeConfigurations.ubuntu-work = mkSystem "ubuntu-work" {
        system = "x86_64-linux";
        user = "creavoice";
        homeOnly = true;
      };
    };
}
