{
  description = "Installs DLC unlockers into Steam games on Linux";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";
    crane.url = "github:ipetkov/crane";
    rust-overlay = {
      url = "github:oxalica/rust-overlay";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    # Used by path from ../placeholder/piece-native. The release workflow checks out this rev too.
    piece-native = {
      url = "github:smol-org/piece-native";
      flake = false;
    };
  };

  outputs =
    {
      self,
      nixpkgs,
      crane,
      rust-overlay,
      piece-native,
    }:
    let
      inherit (nixpkgs) lib;
      systems = [
        "x86_64-linux"
        "aarch64-linux"
      ];
      forEachSystem = f: lib.genAttrs systems (system: f nixpkgs.legacyPackages.${system});

      # gpui needs the Rust pinned in rust-toolchain.toml, usually newer than nixpkgs' own.
      craneLibFor =
        pkgs:
        (crane.mkLib pkgs).overrideToolchain (
          p: (rust-overlay.lib.mkRustBin { } p).fromRustupToolchainFile ./rust-toolchain.toml
        );
    in
    {
      packages = forEachSystem (pkgs: {
        creamlinux = pkgs.callPackage ./nix/package.nix {
          craneLib = craneLibFor pkgs;
          inherit piece-native;
        };
        default = self.packages.${pkgs.stdenv.hostPlatform.system}.creamlinux;
      });

      checks = forEachSystem (
        pkgs:
        import ./nix/checks.nix {
          craneLib = craneLibFor pkgs;
          inherit (self.packages.${pkgs.stdenv.hostPlatform.system}) creamlinux;
        }
      );

      devShells = forEachSystem (pkgs: {
        default = pkgs.callPackage ./nix/shell.nix {
          craneLib = craneLibFor pkgs;
          inherit (self.packages.${pkgs.stdenv.hostPlatform.system}) creamlinux;
        };
      });

      formatter = forEachSystem (pkgs: pkgs.nixfmt-tree);
    };
}
