{
  description = "nix config";

  # nixConfig = {
  #   extra-substituters = "https://cachix.cachix.org";
  #   extra-trusted-public-keys = "cachix.cachix.org-1:eWNHQldwUO7G2VkjpnjDbWwy4KQ/HNxht7H4SSoMckM=";
  # };

  inputs = {
    nixpkgs.url = "github:nixos/nixpkgs/nixos-26.11";
    nixpkgs-unstable.url = "github:nixos/nixpkgs/nixos-unstable";
    home-manager.url = "github:nix-community/home-manager/release-26.11";
    home-manager.inputs.nixpkgs.follows = "nixpkgs";
    firefox-addons.url = "git+https://gitlab.com/rycee/nur-expressions.git?dir=/pkgs/firefox-addons";
    firefox-addons.inputs.nixpkgs.follows = "nixpkgs";
    nix-flatpak.url = "github:gmodena/nix-flatpak";
    nixos-hardware.url = "github:NixOS/nixos-hardware";
    nixos-hardware.inputs.nixpkgs.follows = "nixpkgs";
  };

  outputs =
    {
      self,
      nixpkgs,
      nixpkgs-unstable,
      home-manager,
      nixos-hardware,
      ...
    }@inputs:
    let
      inherit (self) outputs;
      system = "x86_64-linux";
    in
    {
      formatter = nixpkgs.legacyPackages.${system}.nixpkgs-fmt;

      # NixOS configuration entrypoint
      # Available through 'nixos-rebuild --flake .#your-hostname'
      nixosConfigurations = {
        "strawberry" = nixpkgs.lib.nixosSystem {
          specialArgs = {
            inherit inputs outputs;
            username = "strawberry";
          };

          modules = [
            nixos-hardware.nixosModules.raspberry-pi-4
            ./nixos/systems/base/server.nix
            ./nixos/systems/strawberry
          ];
        };
        "banana" = nixpkgs.lib.nixosSystem {
          specialArgs = {
            inherit inputs outputs;
            username = "banana";
          };
          modules = [
            ./nixos/systems/base/server.nix
            ./nixos/systems/banana
          ];
        };
        "highwind" = nixpkgs.lib.nixosSystem {
          specialArgs = {
            inherit inputs outputs;
          };
          modules = [
            {
              networking.hostName = "highwind";
              nixpkgs.config.permittedInsecurePackages = [
                "ventoy-gtk3-1.1.12"
                "electron-39.8.10"
                "nexusmods-app-unfree-0.21.1"
              ];
              nixpkgs.overlays = [
                (final: prev: { unstable = nixpkgs-unstable.legacyPackages.${system}; })
              ];
            }
            ./nixos/systems/base/desktop.nix
            ./nixos/systems/highwind
            ./nixos/systems/highwind/duck-dns.nix
            ./packages/foundryvtt
            home-manager.nixosModules.home-manager {
              home-manager.extraSpecialArgs = {
                inherit inputs system;
              };
              home-manager.useGlobalPkgs = true;
              home-manager.useUserPackages = true;
              home-manager.users.jonathan = {pkgs, ...}: {
                imports = [
                  inputs.nix-flatpak.homeManagerModules.nix-flatpak
                  ./home-manager/users/base
                  ./home-manager/users/jonathan
                ];
                home.packages = [
                  pkgs.foundryvtt-wrapper
                ];
              };
            }
          ];
        };
        "excalibur" = nixpkgs.lib.nixosSystem {
          specialArgs = {
            inherit inputs outputs;
          };
          modules = [
            {
              networking.hostName = "excalibur";           
              nixpkgs.config.permittedInsecurePackages = [
                "ventoy-gtk3-1.1.12"
                "electron-39.8.10"
              ];
            }
            ./nixos/systems/base/desktop.nix
            ./nixos/systems/excalibur
            home-manager.nixosModules.home-manager {
              home-manager.extraSpecialArgs = {
                inherit inputs system;
              };
              home-manager.useGlobalPkgs = true;
              home-manager.useUserPackages = true;
              home-manager.users.jonathan = {
                imports = [
                  inputs.nix-flatpak.homeManagerModules.nix-flatpak
                  ./home-manager/users/base
                  ./home-manager/users/jonathan
                ];
              };
            }
          ];
        };
        "coffee2" = nixpkgs.lib.nixosSystem {
          specialArgs = {
            inherit inputs outputs;
          };
          modules = [
            ./nixos/systems/base/desktop.nix
            ./nixos/systems/coffee
            { networking.hostName = "coffee"; }
            home-manager.nixosModules.home-manager {
              home-manager.extraSpecialArgs = {
                inherit inputs system;
              };
              home-manager.useGlobalPkgs = true;
              home-manager.useUserPackages = true;
              home-manager.users.claudia = {
                imports = [
                  inputs.nix-flatpak.homeManagerModules.nix-flatpak
                  ./home-manager/users/base
                  ./home-manager/users/claudia
                ];
              };
            }
          ];
        };

        radiant-garden = nixpkgs.lib.nixosSystem {
          system = "x86_64-linux";
          modules = [
            { networking.hostName = "radiant-garden"; }
            ./nixos/systems/radiant-garden
          ];
        };
      };

      isoImages = {
        "bootstrap-arm" = nixpkgs.lib.nixosSystem {
          specialArgs = {
            inherit inputs outputs;
          };
          modules = [
            ./nixos/systems/base/bootstrap.nix
            {
              nixpkgs.hostPlatform = "aarch64-linux";
            }
          ];
        };
        "bootstrap-x86" = nixpkgs.lib.nixosSystem {
          specialArgs = {
            inherit inputs outputs;
          };
          modules = [
            ./nixos/systems/base/bootstrap.nix
          ];
        };
        radiant-garden-installer = nixpkgs.lib.nixosSystem {
          system = "x86_64-linux";
          modules = [
            { networking.hostName = "radiant-garden-installer"; }
            ({ modulesPath, ... }: {
              imports = [ (modulesPath + "/installer/cd-dvd/installation-cd-minimal.nix") ];
            })
            {
              system.autoUpgrade = {
                enable = true;
                flake = "github:cowlingj/nix-config#radiant-garden";
                allowReboot = true;
                dates = "05:00";
                runGarbageCollection = true;
              };

              system.stateVersion = "24.11";
            }
          ];
        };
      };

    };
}
