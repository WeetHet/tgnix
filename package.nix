{
  lib,
  newScope,
  ibtool,
  actool,
  flatbuffers,
  fetchFromGitHub,
  telegram-desktop,
  bundleIdentifier ? "org.nixos.telegram-macos",
}:
let
  scope = lib.makeScope newScope (
    self:
    let
      inherit (self) callPackage;
    in
    {
      version = "13.4.0";
      build = "283641";
      inherit bundleIdentifier;

      sources = callPackage ./sources.nix { };

      sdkZlibOverlayHook = callPackage ./lib/sdk-zlib-overlay-hook { };
      developerToolsHook = callPackage ./lib/developer-tools-hook { };

      pngdefry = callPackage ./tools/pngdefry.nix { };
      assemble-app = callPackage ./tools/assemble-app { };

      ibtool = ibtool.overrideAttrs (old: {
        patches = (old.patches or [ ]) ++ [
          ./patches/ibtool/0001-decode-custom-menus-and-windows.patch
          ./patches/ibtool/0002-archive-menu-identifiers.patch
        ];
      });

      actool = actool.overrideAttrs (old: {
        patches = (old.patches or [ ]) ++ [
          ./patches/actool/0001-bom-internal-node-layout.patch
          ./patches/actool/0002-generate-swift-asset-symbols.patch
          ./patches/actool/0003-reproducible-pdf-renditions.patch
          ./patches/actool/0004-icon-bundles-and-multi-catalog.patch
        ];
      });

      flatc = flatbuffers.overrideAttrs (old: rec {
        version = "24.12.23";
        src = fetchFromGitHub {
          owner = "google";
          repo = "flatbuffers";
          tag = "v${version}";
          hash = "sha256-6L6Eb+2xGXEqLYITWsNNPW4FTvfPFSmChK4hLusk5gU=";
        };
      });

      tg-owt = callPackage ./native/tg-owt { };
      mtproto-engine = callPackage ./native/mtproto-engine { };
      wallet-engine = callPackage ./native/wallet-engine { };
      nova-engine = callPackage ./native/nova-engine { };
      litehtml-parser = callPackage ./native/litehtml-parser { };
      tinyasr = callPackage ./native/tinyasr { };
      telegram-speech = callPackage ./native/telegram-speech { };
      tlottie = callPackage ./native/tlottie { };
      codesyntax = callPackage ./native/codesyntax { };

      swifttl = callPackage ./codegen/swifttl.nix { };
      telegram-api-generated = callPackage ./codegen/telegram-api.nix { };
      flat-serialization-generated = callPackage ./codegen/flat-serialization.nix { };
      lean-sync-core-generated = callPackage ./codegen/lean-sync-core.nix { };

      telegram-assets = callPackage ./assets.nix { };
      telegram-swift = callPackage ./swift.nix { };
      telegram = callPackage ./app { };
    }
  );
in
scope.telegram.overrideAttrs (old: {
  passthru = (old.passthru or { }) // {
    inherit (scope)
      sources
      pngdefry
      assemble-app
      ibtool
      actool
      flatc
      tg-owt
      mtproto-engine
      wallet-engine
      nova-engine
      litehtml-parser
      tinyasr
      telegram-speech
      tlottie
      codesyntax
      swifttl
      telegram-api-generated
      flat-serialization-generated
      lean-sync-core-generated
      telegram-assets
      telegram-swift
      ;
  };
})
