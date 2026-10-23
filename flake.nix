# Flakes

{
  description = "Extra system flakes";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-26.05";
    nixpkgs-unstable.url = "github:NixOS/nixpkgs/nixos-unstable";

    lanzaboote = {
      url = "github:nix-community/lanzaboote/v1.2.0";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    plasma-theme-master = {
      url = "github:SonOfMithras/plasma-theme-master";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    nixos-splash-plasma6 = {
      url = "github:nimrodium/nixos-splash-plasma6";
      inputs.nixpkgs.follows = "nixpkgs";
    };
  };

  outputs = { self, nixpkgs, nixpkgs-unstable, lanzaboote, plasma-theme-master, nixos-splash-plasma6, ... }: {
    # System-level
    nixosConfigurations.SERENDIPITY =
      nixpkgs.lib.nixosSystem {
        system = "x86_64-linux";

        specialArgs = {
          unstable = import nixpkgs-unstable {
            system = "x86_64-linux";
          };  # Declaring "unstable" as a special argument, in case I need it to install specific packages from unstable.
          plasma-theme-master = plasma-theme-master;
          nixos-splash-plasma6 = nixos-splash-plasma6;
        };

        modules = [
          ./configuration.nix
          lanzaboote.nixosModules.lanzaboote
        ];
      };

    # Home Manager
    # TBD
  };
}