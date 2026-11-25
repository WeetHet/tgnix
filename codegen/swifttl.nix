{
  lib,
  stdenv,
  swift,
  swiftpm,
  sdkZlibOverlayHook,
  sources,
}:
stdenv.mkDerivation {
  pname = "swifttl";
  version = "0-unstable-2026-11-18";

  src = "${sources.telegram-ios}/build-system/SwiftTL";

  nativeBuildInputs = [
    swift
    swiftpm
    sdkZlibOverlayHook
  ];

  installPhase = ''
    runHook preInstall
    install -Dm755 "$(swiftpmBinPath)/SwiftTL" "$out/bin/SwiftTL"
    runHook postInstall
  '';

  meta = {
    description = "Telegram TL schema to Swift/Objective-C code generator";
    mainProgram = "SwiftTL";
    platforms = lib.platforms.darwin;
  };
}
