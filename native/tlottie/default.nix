{
  lib,
  stdenv,
  rustPlatform,
  sources,
}:
rustPlatform.buildRustPackage {
  pname = "telegram-tlottie";
  version = "1.0.6";

  src = sources.tlottie;

  cargoHash = "sha256-ZICtOSL3BxNSrgHYir+GGb8vCEYCHZhZAjZMOIwQYE0=";

  buildFeatures = [ "c-api" ];

  env.MACOSX_DEPLOYMENT_TARGET = stdenv.hostPlatform.darwinMinVersion;

  buildPhase = ''
    runHook preBuild
    cargo rustc \
      --lib \
      --release \
      --frozen \
      --features c-api \
      --crate-type staticlib \
      --target ${stdenv.hostPlatform.rust.rustcTargetSpec} \
      --config 'profile.release.lto=false' \
      -j "$NIX_BUILD_CORES"
    runHook postBuild
  '';

  doCheck = false;

  installPhase = ''
    runHook preInstall
    install -Dm644 target/${stdenv.hostPlatform.rust.cargoShortTarget}/release/libtlottie.a "$out/lib/libtlottie.a"
    mkdir -p "$out/include"
    cp -R include/. "$out/include/"
    runHook postInstall
  '';

  meta = {
    description = "Lottie renderer static library for Telegram for macOS";
    homepage = "https://github.com/dkaraush/tlottie";
    license = lib.licenses.mit;
    platforms = lib.platforms.darwin;
  };
}
