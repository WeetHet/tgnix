{
  lib,
  stdenvNoCC,
  pngdefry,
  sources,
  version,
}:
stdenvNoCC.mkDerivation {
  pname = "telegram-macos-assets";
  inherit version;

  src = "${sources.telegram-macos}/Telegram-Mac/Assets.xcassets";

  nativeBuildInputs = [ pngdefry ];

  buildPhase = ''
    runHook preBuild
    defried=$(mktemp -d)
    find . -name '*.png' -print0 | while IFS= read -r -d "" png; do
      [ "$(head -c 16 "$png" | tail -c 4)" = CgBI ] || continue
      pngdefry -o "$defried" "$png" >/dev/null
      mv "$defried/$(basename "$png")" "$png"
    done
    runHook postBuild
  '';

  installPhase = ''
    runHook preInstall
    cp -R . "$out"
    runHook postInstall
  '';

  meta = {
    description = "Telegram for macOS asset catalog with standard PNGs";
    platforms = lib.platforms.darwin;
  };
}
