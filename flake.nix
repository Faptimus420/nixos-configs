# Flakes

{
  description = "Extra system flakes";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-26.11";
    nixpkgs-unstable.url = "github:NixOS/nixpkgs/nixos-unstable";

    home-manager = {
      url = "github:nix-community/home-manager/release-26.11";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    lanzaboote = {
      url = "github:nix-community/lanzaboote/v1.2.0";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    nix-vscode-extensions = {
      url = "github:nix-community/nix-vscode-extensions";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    flatpaks.url = "github:in-a-dil-emma/declarative-flatpak/latest";

    impermanence = {
      url = "github:nix-community/impermanence";
      inputs = {
        nixpkgs.follows = "nixpkgs";
        home-manager.follows = "home-manager";
      };
    };

    sidra = {
      url = "github:wimpysworld/sidra/latest";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    noctalia-plugins-official = {
      url = "github:noctalia-dev/official-plugins";
      flake = false;
    };
    noctalia-plugins-community = {
      url = "github:noctalia-dev/community-plugins";
      flake = false;
    };
    luciole = {
      url = "github:noctalia-dev/luciole";
      inputs.nixpkgs.follows = "nixpkgs-unstable";
    };

    sops-nix = {
      url = "github:Mic92/sops-nix";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    gaze = {
      url = "github:GunduLabs/gaze/v0.6.2";
      inputs.nixpkgs.follows = "nixpkgs-unstable";
    };

    nixos-hardware = {
      url = "github:NixOS/nixos-hardware";
      inputs.nixpkgs.follows = "nixpkgs";
    };
  };

  outputs = inputs@{ ... }: {
    nixosConfigurations.HALCYON =
      let
        system = "x86_64-linux";
        unstable = import inputs.nixpkgs-unstable {
          inherit system;
        };
      in
        inputs.nixpkgs.lib.nixosSystem {
          inherit system;
          specialArgs = {
            inherit unstable;  # Declaring "unstable" as a special argument, in case I need it to install specific packages from unstable.
            noctalia-plugins-official = inputs.noctalia-plugins-official;
            noctalia-plugins-community = inputs.noctalia-plugins-community;
            sidra = inputs.sidra.packages.${system}.sidra;
          };

          modules = with inputs; [
            ./configuration.nix
            lanzaboote.nixosModules.lanzaboote
            impermanence.nixosModules.impermanence
            luciole.nixosModules.default
            sops-nix.nixosModules.sops
            gaze.nixosModules.default
            nixos-hardware.nixosModules.microsoft-surface-laptop-amd

            home-manager.nixosModules.home-manager {
              home-manager.sharedModules = with inputs; [
                flatpaks.homeModules.default
                luciole.homeModules.default
              ]; # Modules declared here available to Home-Manager, e.g. lanzaboote.nixosModules.lanzaboote

              home-manager.extraSpecialArgs = {
                vscode-extensions = (import inputs.nixpkgs {
                  inherit system;
                  config.allowUnfree = true;
                  overlays = [ inputs.nix-vscode-extensions.overlays.default ];
                }).nix-vscode-extensions;
                inherit unstable;
              }; # Declare any extra arguments that need to be available to modules imported in home.nix (managed by Home Manager, rather than system-wide)
            }
          ];
        };
  };
}