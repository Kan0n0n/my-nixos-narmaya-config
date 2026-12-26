{
  description = "I'm on NixOS but with snowflake xD";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";
    antigravity-nix = {
      url = "github:jacopone/antigravity-nix";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    helium-nix = {
      url = "github:oxcl/nix-flake-helium-browser";
      inputs.nixpkgs.follows = "nixpkgs";
    };
  };

  outputs =
    {
      nixpkgs,
      antigravity-nix,
      helium-nix,
      ...
    }:
    let
      system = "x86_64-linux";
      antigravityPackages = antigravity-nix.packages.${system};
    in
    {
      nixosConfigurations.philine-on-nixos = nixpkgs.lib.nixosSystem {
        inherit system;
        modules = [
          ./configuration.nix
          (
            { pkgs, ... }:
            {
              nixpkgs.overlays = [ helium-nix.overlays.default ];
              environment.systemPackages = [
                pkgs.helium
                antigravityPackages.default
                antigravityPackages.google-antigravity-ide
                antigravityPackages.google-antigravity-cli
              ];
            }
          )
        ];
      };
    };
}
