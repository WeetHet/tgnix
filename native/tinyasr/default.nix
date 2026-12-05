{
  lib,
  stdenv,
  cargo,
  rustc,
  sources,
}:
stdenv.mkDerivation {
  pname = "telegram-tinyasr";
  version = "0-unstable-2026-12-01";

  src = sources.tinyasr;

  nativeBuildInputs = [
    cargo
    rustc
  ];

  env.MACOSX_DEPLOYMENT_TARGET = stdenv.hostPlatform.darwinMinVersion;

  buildPhase = ''
    runHook preBuild
    cargo rustc \
      --lib \
      --release \
      --offline \
      --features c-api \
      --crate-type staticlib \
      --target ${stdenv.hostPlatform.rust.rustcTargetSpec} \
      --config 'profile.release.lto=false' \
      -j "$NIX_BUILD_CORES"
    runHook postBuild
  '';

  installPhase = ''
    runHook preInstall
    install -Dm644 target/${stdenv.hostPlatform.rust.cargoShortTarget}/release/libtinyasr.a "$out/lib/libtinyasr.a"
    runHook postInstall
  '';

  meta = {
    description = "TinyASR static library for Telegram for macOS";
    homepage = "https://github.com/dkaraush/tinyasr";
    platforms = lib.platforms.darwin;
  };
}
