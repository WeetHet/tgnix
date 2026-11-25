{
  lib,
  stdenv,
  fetchFromGitHub,
  installShellFiles,
}:
stdenv.mkDerivation {
  pname = "pngdefry";
  version = "1.2";

  src = fetchFromGitHub {
    owner = "Tatsh";
    repo = "pngdefry";
    rev = "3d93d437991c5b5555502410a5cba2818102ca3a";
    hash = "sha256-64yBkk/9jdvbgWV94laahh7Zjr2mKjS8mkXUiTHMFa8=";
  };

  nativeBuildInputs = [ installShellFiles ];

  buildPhase = ''
    runHook preBuild
    $CC -O2 -o pngdefry source/pngdefry.c
    runHook postBuild
  '';

  installPhase = ''
    runHook preInstall
    install -Dm755 pngdefry $out/bin/pngdefry
    installManPage man/pngdefry.1
    runHook postInstall
  '';

  meta = {
    description = "Converts Apple CgBI-optimized PNG files back to standard PNG";
    homepage = "https://github.com/Tatsh/pngdefry";
    license = lib.licenses.unlicense;
    mainProgram = "pngdefry";
    platforms = lib.platforms.unix;
  };
}
