{
  description = "Telegram for macOS built from source with nixpkgs Swift";

  nixConfig = {
    extra-substituters = [ "https://weethet-darwin.cachix.org" ];
    extra-trusted-public-keys = [
      "weethet-darwin.cachix.org-1:aQj4hT4zZRgw1eAOzFIg8/fnpqAlUTvy5fS4eqdPkP4="
    ];
  };

  inputs.nixpkgs.url = "flake:nixpkgs/nixpkgs-unstable";

  outputs =
    { nixpkgs, ... }:
    let
      forAllSystems = nixpkgs.lib.genAttrs [
        "aarch64-darwin"
        "x86_64-darwin"
      ];
    in
    {
      packages = forAllSystems (system: rec {
        telegram-macos = import ./. {
          inherit system;
          pkgs = import nixpkgs { inherit system; };
        };
        default = telegram-macos;
      });
    };
}
