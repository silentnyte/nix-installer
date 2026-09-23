{
  description = "Bootable NixOS ISO installer with pre-baked admin SSH keys for nixos-anywhere";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-25.11";
  };

  outputs = {
    self,
    nixpkgs,
    ...
  } @ inputs: let
    forAllSystems = nixpkgs.lib.genAttrs [
      "x86_64-linux"
      "aarch64-linux"
    ];

    mkIso = system:
      nixpkgs.lib.nixosSystem {
        inherit system;
        specialArgs = {
          inherit inputs self;
        };
        modules = [
          ./configuration.nix
        ];
      };
  in {
    nixosConfigurations = {
      iso-x86_64 = mkIso "x86_64-linux";
      iso-aarch64 = mkIso "aarch64-linux";
    };

    packages = forAllSystems (
      system: let
        isoConfig =
          if system == "aarch64-linux"
          then self.nixosConfigurations.iso-aarch64
          else self.nixosConfigurations.iso-x86_64;
      in {
        iso = isoConfig.config.system.build.isoImage;
        default = isoConfig.config.system.build.isoImage;
      }
    );

    devShells = forAllSystems (
      system: let
        pkgs = nixpkgs.legacyPackages.${system};
      in {
        default = pkgs.mkShell {
          packages = [
            pkgs.nix
            pkgs.git
          ];
        };
      }
    );

    formatter = forAllSystems (system: nixpkgs.legacyPackages.${system}.alejandra);
  };
}
