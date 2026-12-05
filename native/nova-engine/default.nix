{
  lib,
  stdenv,
  rustPlatform,
  sources,
}:
rustPlatform.buildRustPackage {
  pname = "telegram-nova-engine";
  version = "0-unstable-2026-12-01";

  src = sources.nova;

  cargoHash = "sha256-+7uN/stP1VRqAgezfYUkT+qrYBUtDPuIsomc7t0WuJg=";

  cargoBuildFlags = [
    "--package"
    "nova_embed_ffi"
  ];

  env.MACOSX_DEPLOYMENT_TARGET = stdenv.hostPlatform.darwinMinVersion;

  doCheck = false;

  installPhase = ''
    runHook preInstall
    install -Dm644 target/${stdenv.hostPlatform.rust.cargoShortTarget}/release/libnova_embed_ffi.a "$out/lib/libnova_embed_ffi.a"
    install -Dm644 nova_embed_ffi/include/nova_engine.h "$out/include/NovaEngineFFI/nova_engine.h"
    install -Dm644 ${./module.modulemap} "$out/include/NovaEngineFFI/module.modulemap"
    runHook postInstall
  '';

  meta = {
    description = "Nova JavaScript engine static library for Telegram for macOS";
    homepage = "https://github.com/TelegramMessenger/nova-safe";
    platforms = lib.platforms.darwin;
  };
}
