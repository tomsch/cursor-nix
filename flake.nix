{
  description = "Grok Build (formerly Cursor) desktop editor and Cursor Agent CLI";

  inputs.nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";

  outputs = { self, nixpkgs }:
    let
      system = "x86_64-linux";
      packagesFor = pkgs: rec {
        grok-build = pkgs.callPackage ./package.nix {};
        grok-build-cli = pkgs.callPackage ./package-cli.nix {};
        # Keep existing flake inputs and overlays working.
        cursor = grok-build;
        cursor-cli = grok-build-cli;
      };
      pkgs = import nixpkgs {
        inherit system;
        config.allowUnfree = true;
      };
    in {
      packages.${system} = packagesFor pkgs // {
        default = self.packages.${system}.grok-build;
      };

      overlays.default = final: _prev: packagesFor final;

      checks.${system} = {
        inherit (self.packages.${system}) grok-build grok-build-cli;
      };
    };
}
