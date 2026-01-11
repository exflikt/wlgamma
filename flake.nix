{
  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixpkgs-unstable";
    # https://github.com/nix-systems/nix-systems
    systems.url = "github:nix-systems/default-linux";
  };

  outputs =
    {
      nixpkgs,
      systems,
      ...
    }:
    let
      perSystem =
        cb:
        nixpkgs.lib.genAttrs (import systems) (
          system:
          cb {
            inherit system;
            pkgs = nixpkgs.legacyPackages.${system};
          }
        );
    in
    {
      devShells = perSystem (
        { pkgs, ... }:
        {
          # default = pkgs.mkShell.override { stdenv = pkgs.clangStdenv; } {
          default = pkgs.mkShellNoCC {
            packages = with pkgs; [
              clang-tools
              clang
              cmake
              pkg-config
              wayland-scanner
              wayland
            ];
          };
        }
      );

      packages = perSystem (
        { pkgs, ... }:
        {
          default = pkgs.stdenv.mkDerivation {
            name = "wlgamma";
            src = ./.;
            nativeBuildInputs = with pkgs; [
              cmake
              pkg-config
              wayland-scanner
            ];
            buildInputs = [
              pkgs.wayland
            ];
          };
        }
      );
    };
}
