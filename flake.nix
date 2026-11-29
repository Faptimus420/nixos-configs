# Flakes

{
  description = "Extra system flakes";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-26.05";
    nixpkgs-unstable.url = "github:NixOS/nixpkgs/nixos-unstable";

    home-manager = {
      url = "github:nix-community/home-manager/release-26.05";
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

    verimarkDriver = {
      url = "github:visorcraft/Kensington_VeriMark_06cb-0088";
      flake = false;
    };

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

    noctalia = {
      url = "github:noctalia-dev/noctalia";
      inputs.nixpkgs.follows = "nixpkgs-unstable";
    };
    noctalia-plugins-official = {
      url = "github:noctalia-dev/official-plugins";
      flake = false;
    };
    noctalia-plugins-community = {
      url = "github:noctalia-dev/community-plugins";
      flake = false;
    };
    umbriel = {
      url = "github:noctalia-dev/umbriel";
      inputs.nixpkgs.follows = "nixpkgs-unstable";
    };
    luciole = {
      url = "github:noctalia-dev/luciole";
      inputs.nixpkgs.follows = "nixpkgs-unstable";
    };
    greeter = {
      url = "github:noctalia-dev/noctalia-greeter";
      inputs.nixpkgs.follows = "nixpkgs-unstable";
    };
  };

  outputs = inputs@{ ... }: {
    nixosConfigurations.SERENDIPITY =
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
            verimarkDriver = inputs.verimarkDriver;
            noctalia-plugins-official = inputs.noctalia-plugins-official;
            noctalia-plugins-community = inputs.noctalia-plugins-community;
            sidra = inputs.sidra.packages.${system}.sidra;
          };

          modules = [
            ./configuration.nix
            inputs.lanzaboote.nixosModules.lanzaboote
            inputs.impermanence.nixosModules.impermanence
            inputs.noctalia.nixosModules.default
            inputs.umbriel.nixosModules.default
            inputs.luciole.nixosModules.default
            inputs.greeter.nixosModules.default

            inputs.home-manager.nixosModules.home-manager {
              home-manager.sharedModules = [
                inputs.flatpaks.homeModules.default
                inputs.noctalia.homeModules.default
                inputs.umbriel.homeModules.default
                inputs.luciole.homeModules.default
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