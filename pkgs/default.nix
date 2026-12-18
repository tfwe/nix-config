# Custom packages, that can be defined similarly to ones from nixpkgs
# You can build them using 'nix build .#example'
pkgs: {
  # example = pkgs.callPackage ./example { };
  QuarksSplashDarker = pkgs.callPackage ./QuarksSplashDarker.nix { };
  sweet-mars = pkgs.callPackage ./sweet-mars.nix { };
}
