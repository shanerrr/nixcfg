{
  description = "NixOS + niri (flakes, home-manager)";

  inputs = {
    nixpkgs.url = "github:nixos/nixpkgs/nixos-unstable";

    home-manager = {
      url = "github:nix-community/home-manager/master";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    niri = {
      url = "github:sodiboo/niri-flake";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    zen-browser = {
      url = "github:0xc000022070/zen-browser-flake";
      inputs = {
        nixpkgs.follows = "nixpkgs";
        home-manager.follows = "home-manager";
      };
    };

    rex = {
      url = "https://pkgs.superlogical.com/rex/nix/stable.tar.gz";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    nvim-config = {
      url = "github:shanerrr/nvim";
      flake = false;
    };
  };

  outputs = inputs@{ nixpkgs, home-manager, niri, ... }:
  let
    mkHost = hostPath: nixpkgs.lib.nixosSystem {
      system = "x86_64-linux";
      modules = [
        hostPath
        {
          # Newer than nixpkgs: release manifests vendored in ./pkgs, refresh with pkgs/update.sh
          nixpkgs.overlays = [ (_final: prev: {
            bun = prev.bun.overrideAttrs (_old:
              let release = nixpkgs.lib.importJSON ./pkgs/bun.json; in {
                inherit (release) version;
                src = prev.fetchurl { inherit (release) url hash; };
              });
            claude-code = prev.claude-code.override {
              manifest = nixpkgs.lib.importJSON ./pkgs/claude-code.json;
            };
            antigravity-cli = prev.antigravity-cli.overrideAttrs (old: {
              passthru = old.passthru // { sources = nixpkgs.lib.importJSON ./pkgs/antigravity-cli.json; };
            });
          }) ];
        }
        niri.nixosModules.niri
        home-manager.nixosModules.home-manager
        {
          home-manager = {
            useGlobalPkgs = true;
            useUserPackages = true;
            extraSpecialArgs = { inherit inputs; };
            users.shaner = import ./home;
            backupFileExtension = "backup";
          };
        }
      ];
    };
  in {
    # Build with:  sudo nixos-rebuild switch --flake .#<host>
    nixosConfigurations.nixxy = mkHost ./hosts/nixxy;
    nixosConfigurations.nyx   = mkHost ./hosts/nyx;
  };
}
