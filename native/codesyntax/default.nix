{
  lib,
  stdenv,
  sources,
  boost,
  version,
}:
stdenv.mkDerivation {
  pname = "telegram-codesyntax";
  inherit version;

  dontUnpack = true;

  env = {
    codeSyntax = "${sources.telegram-macos}/submodules/CodeSyntax/CodeSyntax/CodeSyntax";
    libprisma = "${sources.libprisma}/libprisma";
  };

  buildPhase = ''
    runHook preBuild

    for source in "$libprisma"/*.cpp; do
      $CXX -std=c++20 -O2 -I${lib.getDev boost}/include -I"$libprisma" \
        -c "$source" -o "$(basename "$source" .cpp).o"
    done

    $CXX -x objective-c++ -fobjc-arc -std=c++20 -O2 \
      -I"$codeSyntax" -I"$libprisma" -I${lib.getDev boost}/include \
      -c "$codeSyntax/Syntaxer.mm" -o Syntaxer.o
    $AR rcs libCodeSyntax.a ./*.o

    runHook postBuild
  '';

  installPhase = ''
    runHook preInstall
    install -Dm644 libCodeSyntax.a "$out/lib/libCodeSyntax.a"
    install -Dm644 -t "$out/include/CodeSyntax" "$codeSyntax/CodeSyntax.h" "$codeSyntax/Syntaxer.h"
    install -Dm644 ${./module.modulemap} "$out/include/CodeSyntax/module.modulemap"
    runHook postInstall
  '';

  meta = {
    description = "libprisma-based code syntax highlighter used by Telegram for macOS";
    platforms = lib.platforms.darwin;
  };
}
