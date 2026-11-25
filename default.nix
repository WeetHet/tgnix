{
  system ? builtins.currentSystem,
  pkgs ? import <nixpkgs> { inherit system; },
}:
let
  credentials = builtins.fromJSON (builtins.readFile ./api-credentials.json);
in
assert pkgs.lib.assertMsg (
  credentials == { } || credentials ? apiId && credentials ? apiHash
) "api-credentials.json must set both apiId and apiHash, or neither";
pkgs.callPackage ./package.nix credentials
