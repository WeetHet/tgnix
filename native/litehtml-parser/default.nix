{
  lib,
  stdenv,
  cargo,
  rustc,
  sources,
}:
stdenv.mkDerivation {
  pname = "telegram-litehtml-parser";
  version = "0.1.0";

  src = sources.litehtml-html5;

  nativeBuildInputs = [
    cargo
    rustc
  ];

  env.MACOSX_DEPLOYMENT_TARGET = stdenv.hostPlatform.darwinMinVersion;

  buildPhase = ''
    runHook preBuild
    cargo build \
      --package lh-html5-ffi \
      --release \
      --locked \
      --offline \
      --target ${stdenv.hostPlatform.rust.rustcTargetSpec} \
      -j "$NIX_BUILD_CORES"
    runHook postBuild
  '';

  installPhase = ''
    runHook preInstall
    install -Dm644 target/${stdenv.hostPlatform.rust.cargoShortTarget}/release/liblh_html5_ffi.a "$out/lib/liblh_html5.a"
    install -Dm644 compat/lh_html5.h "$out/include/LiteHTMLParser/lh_html5.h"
    install -Dm644 ${./module.modulemap} "$out/include/LiteHTMLParser/module.modulemap"
    runHook postInstall
  '';

  meta = {
    description = "html5ever static library for twidget LiteHTML";
    platforms = lib.platforms.darwin;
  };
}
