{
  lib,
  stdenvNoCC,
  lean4,
  python3,
  sources,
}:
stdenvNoCC.mkDerivation {
  pname = "telegram-lean-sync-core-generated";
  version = lean4.version;

  dontUnpack = true;

  nativeBuildInputs = [
    lean4
    python3
  ];

  buildPhase = ''
    runHook preBuild
    work=$(mktemp -d)

    mkdir -p "$work/repo/submodules/TelegramCore" "$work/repo/build-system" "$work/repo/third-party"
    cp -R ${sources.telegram-ios}/submodules/TelegramCore/SyncCore "$work/repo/submodules/TelegramCore/SyncCore"
    cp -R ${sources.telegram-ios}/build-system/lean "$work/repo/build-system/lean"
    cp -R ${sources.telegram-ios}/third-party/lean-runtime "$work/repo/third-party/lean-runtime"
    chmod -R u+w "$work/repo"

    substituteInPlace "$work/repo/submodules/TelegramCore/SyncCore/generate-swiftpm.sh" \
      --replace-fail '*"version 4.34.1,"*"commit 5045d00"*)' '*)' \
      --replace-fail '$(sysctl -n hw.ncpu)' "$NIX_BUILD_CORES"

    LEAN_TOOLCHAIN="${lean4}" bash "$work/repo/submodules/TelegramCore/SyncCore/generate-swiftpm.sh"

    mkdir -p "$out"
    cp -R "$work/repo/submodules/TelegramCore/SyncCore/SwiftPMGenerated" "$out/SwiftPMGenerated"
    cp "$work/repo/submodules/TelegramCore/Sources/State/Core/SwiftPMGenerated/SyncCoreBindings.swift" "$out/SyncCoreBindings.swift"
    runHook postBuild
  '';

  dontInstall = true;

  meta = {
    description = "Lean 4 SyncCore generated C and Swift sources for Telegram for macOS";
    platforms = lib.platforms.darwin;
  };
}
