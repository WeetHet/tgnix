{
  lib,
  stdenv,
  swift,
}:
stdenv.mkDerivation {
  name = "assemble-app";

  src = ./assemble-app.swift;
  dontUnpack = true;

  nativeBuildInputs = [ swift ];

  buildPhase = ''
    runHook preBuild
    swiftc -O -swift-version 6 "$src" -o assemble-app
    runHook postBuild
  '';

  installPhase = ''
    runHook preInstall
    install -Dm755 assemble-app "$out/bin/assemble-app"
    runHook postInstall
  '';

  meta = {
    description = "Assembles Telegram.app from the Swift build products and the Xcode project's resources";
    mainProgram = "assemble-app";
    platforms = lib.platforms.darwin;
  };
}
