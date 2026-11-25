{
  lib,
  stdenv,
  rustPlatform,
  sources,
}:
let
  bindgen = rustPlatform.buildRustPackage {
    pname = "wallet-engine-apple-bindgen";
    version = "0.1.0";

    src = "${sources.wallet-engine}/bindgen/apple";

    cargoHash = "sha256-1GaRVeWcZK4dj03KUsuKcB1qPnkEXzQGTcEvaOjoPBs=";

    doCheck = false;

    meta.mainProgram = "wallet-engine-apple-bindgen";
  };
in
rustPlatform.buildRustPackage {
  pname = "telegram-wallet-engine";
  version = "0.0.7-unstable-2026-11-10";

  src = sources.wallet-engine;

  cargoHash = "sha256-b9LErZRUgVa/bHjmbN3ltW8vUoF9UhCjMAfFPSbpzbY=";

  cargoBuildFlags = [
    "--package"
    "wallet-engine"
  ];

  env.MACOSX_DEPLOYMENT_TARGET = stdenv.hostPlatform.darwinMinVersion;

  doCheck = false;

  installPhase = ''
    runHook preInstall
    release="target/${stdenv.hostPlatform.rust.cargoShortTarget}/release"
    generated="$NIX_BUILD_TOP/generated"
    ${lib.getExe bindgen} \
      --headers \
      --module-name wallet_engineFFI \
      "$release/libwallet_engine.dylib" "$generated"
    install -Dm644 "$release/libwallet_engine.a" "$out/lib/libwallet_engine.a"
    install -Dm644 -t "$out/include/wallet_engineFFI" "$generated/wallet_engineFFI.h"
    install -Dm644 ${./module.modulemap} "$out/include/wallet_engineFFI/module.modulemap"
    runHook postInstall
  '';

  passthru = { inherit bindgen; };

  meta = {
    description = "TON wallet engine static library for Telegram for macOS";
    homepage = "https://github.com/i582/wallet-engine";
    license = with lib.licenses; [
      mit
      asl20
    ];
    platforms = lib.platforms.darwin;
  };
}
