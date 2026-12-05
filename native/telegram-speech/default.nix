{
  lib,
  stdenv,
  cargo,
  rustc,
  sources,
}:
stdenv.mkDerivation {
  pname = "telegram-speech";
  version = "0.1.0";

  src = sources.speech-native;

  nativeBuildInputs = [
    cargo
    rustc
  ];

  env.MACOSX_DEPLOYMENT_TARGET = stdenv.hostPlatform.darwinMinVersion;

  postUnpack = ''
    mkdir -p "$sourceRoot/upstream"
    cp -R ${sources.tinyasr} "$sourceRoot/upstream/tinyasr"
    cp -R ${sources.tinylid} "$sourceRoot/upstream/tinylid"
    chmod -R u+w "$sourceRoot/upstream"
  '';

  buildPhase = ''
    runHook preBuild
    cargo build \
      --release \
      --offline \
      --target ${stdenv.hostPlatform.rust.rustcTargetSpec} \
      -j "$NIX_BUILD_CORES"
    runHook postBuild
  '';

  installPhase = ''
    runHook preInstall
    install -Dm644 target/${stdenv.hostPlatform.rust.cargoShortTarget}/release/libtelegram_speech.a "$out/lib/libtelegram_speech.a"
    runHook postInstall
  '';

  meta = {
    description = "On-device speech recognition static library for Telegram for macOS";
    platforms = lib.platforms.darwin;
  };
}
