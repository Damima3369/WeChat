{
  description = "WeChat 4.x for Linux (official AppImage with locale/SVG icon fix).";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";
  };

  outputs =
    { self, nixpkgs }:
    let
      systems = [ "x86_64-linux" ];
      forAllSystems = nixpkgs.lib.genAttrs systems;
    in
    {
      overlays.default = final: prev: {
        wechat = final.callPackage ./package.nix { };
      };

      packages = forAllSystems (
        system:
        let
          pkgs = import nixpkgs { inherit system; };
        in
        {
          wechat = pkgs.callPackage ./package.nix { };
          default = self.packages.${system}.wechat;
        }
      );
    };
}
