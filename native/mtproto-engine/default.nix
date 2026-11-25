{
  lib,
  stdenv,
  rustPlatform,
  sources,
}:
rustPlatform.buildRustPackage {
  pname = "telegram-mtproto-engine";
  version = "0-unstable-2026-11-18";

  src = sources.mtproto-engine;

  cargoHash = "sha256-6/kw1CoguvTr6gSxNV3MYTw4GE/r6557FbvPC8MGTVM=";

  cargoBuildFlags = [
    "--package"
    "mtproto-ffi"
  ];

  env.MACOSX_DEPLOYMENT_TARGET = stdenv.hostPlatform.darwinMinVersion;

  doCheck = false;

  installPhase = ''
    runHook preInstall
    install -Dm644 target/${stdenv.hostPlatform.rust.cargoShortTarget}/release/libmtproto_engine_ffi.a "$out/lib/libmtproto_engine_ffi.a"
    install -Dm644 -t "$out/include/MTProtoEngineFFI" crates/mtproto-ffi/include/mtproto_engine.h
    install -Dm644 ${./module.modulemap} "$out/include/MTProtoEngineFFI/module.modulemap"
    runHook postInstall
  '';

  meta = {
    description = "MTProto engine static library for Telegram for macOS";
    homepage = "https://github.com/TelegramMessenger/mtproto-engine";
    platforms = lib.platforms.darwin;
  };
}
