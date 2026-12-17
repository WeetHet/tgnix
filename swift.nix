{
  lib,
  stdenv,
  swift,
  swiftpm,
  pkg-config,
  replaceVars,
  sdkZlibOverlayHook,
  developerToolsHook,
  sources,
  version,
  bundleIdentifier,
  telegram-api-generated,
  flat-serialization-generated,
  lean-sync-core-generated,
  telegram-assets,
  mtproto-engine,
  wallet-engine,
  nova-engine,
  litehtml-parser,
  tinyasr,
  telegram-speech,
  codesyntax,
  tlottie,
  tg-owt,
  tdlib,
  boost,
  lean4,
  gmp,
  libuv,
  ffmpeg,
  openssl,
  libopus,
  openh264,
  libvpx,
  dav1d,
  mozjpeg,
  libwebp,
  zlib,
  bzip2,
}:
stdenv.mkDerivation {
  pname = "telegram-macos-swift";
  inherit version;

  src = sources.telegram-macos;

  nativeBuildInputs = [
    swift
    swiftpm
    pkg-config
    sdkZlibOverlayHook
    developerToolsHook
  ];

  buildInputs = [
    ffmpeg
    openssl
    libopus
    openh264
    libvpx
    dav1d
    mozjpeg
    libwebp
    tdlib
    boost
    lean4
    gmp
    libuv
    (lib.getLib tg-owt)
    tlottie
    mtproto-engine
    wallet-engine
    nova-engine
    litehtml-parser
    tinyasr
    telegram-speech
    codesyntax
    zlib
    bzip2
  ];

  postUnpack = ''
    chmod -R u+w "$sourceRoot"
    rm -r "$sourceRoot/submodules/telegram-ios"
    cp -R ${sources.telegram-ios} "$sourceRoot/submodules/telegram-ios"
    chmod -R u+w "$sourceRoot/submodules/telegram-ios"
  '';

  patches = [
    (replaceVars ./patches/0001-use-nixpkgs-libraries.patch {
      webrtcInclude = "${lib.getDev tg-owt}/include/tg_owt";
      tde2eInclude = "${tdlib.src}/tde2e";
      lean4Lib = "${lean4}/lib/lean";
    })
    ./patches/0002-disable-sparkle-updater.patch
    ./patches/0003-compile-metal-shaders-at-runtime.patch
    ./patches/0004-fix-local-package-paths.patch
    ./patches/0005-link-rust-engines-without-xcframeworks.patch
    (replaceVars ./patches/0006-configurable-identity.patch { inherit bundleIdentifier; })
    ./patches/0007-store-data-in-application-support.patch
    ./patches/0008-read-api-credentials-at-runtime.patch
    ./patches/0009-remove-dictator.patch
    ./patches/0010-remove-loom-editor.patch
    ./patches/0012-instant-text-selection.patch
  ];

  postPatch = ''
    ios=submodules/telegram-ios

    substituteInPlace "$ios/submodules/TelegramCore/Package.swift" \
      --replace-fail '.unsafeFlags(["-warnings-as-errors"]),' ""

    rm -r Telegram-Mac/Assets.xcassets
    cp -r ${telegram-assets} Telegram-Mac/Assets.xcassets
    chmod -R u+w Telegram-Mac/Assets.xcassets

    cp -r ${telegram-api-generated}/. "$ios/submodules/TelegramApi/"
    mkdir -p "$ios/submodules/TelegramCore/FlatSerialization/Sources"

    cp ${flat-serialization-generated}/*.swift "$ios/submodules/TelegramCore/FlatSerialization/Sources/"
    rm -rf "$ios/submodules/TelegramCore/SyncCore/SwiftPMGenerated"

    cp -r ${lean-sync-core-generated}/SwiftPMGenerated "$ios/submodules/TelegramCore/SyncCore/SwiftPMGenerated"
    mkdir -p "$ios/submodules/TelegramCore/Sources/State/Core/SwiftPMGenerated"

    cp ${lean-sync-core-generated}/SyncCoreBindings.swift "$ios/submodules/TelegramCore/Sources/State/Core/SwiftPMGenerated/"
    rm -rf "$ios/third-party/lean-runtime/lean/include"

    cp -r ${lean4}/include "$ios/third-party/lean-runtime/lean/include"
    chmod -R u+w "$ios/third-party/lean-runtime/lean/include"

    ln -sf ${sources.tinyasr}/include/tinyasr.h packages/TinyASR/Sources/TinyASR/include/TinyASRLibrary.h

    substitute ${./Package.swift.in} Package.swift \
      --subst-var-by deploymentTarget ${stdenv.hostPlatform.darwinMinVersion}
  '';

  swiftpmFlags = [
    "--triple"
    "${stdenv.hostPlatform.darwinArch}-apple-macosx${stdenv.hostPlatform.darwinMinVersion}"
    "-Xswiftc"
    "-DSTABLE"
    "-Xcxx"
    "-U__STRICT_ANSI__"
  ];

  installPhase = ''
    runHook preInstall
    products="$(swiftpmBinPath)"
    mkdir -p "$out/bin" "$out/lib" "$out/resources"
    install -m755 \
      "$products/Telegram" \
      "$products/LottieRenderService" \
      "$products/LiveCaptionsService" \
      "$products/LoomCompileService" \
      "$products/CodeHighlightService" \
      "$products/DocumentService" \
      "$products/ImageDecodeService" \
      "$products/MediaDecodeService" \
      "$products/WidgetService" \
      "$products/ModelPreviewService" \
      "$products/LoomAssetService" \
      "$products/LoomCMSVerifier" \
      "$products/AudioDecodeService" \
      "$out/bin/"
    install -m755 "$products/libSharedCore.dylib" "$out/lib/"
    find "$products" -maxdepth 1 \( -name '*.bundle' -o -name '*.resources' \) -exec cp -R {} "$out/resources/" \;
    runHook postInstall
  '';

  meta = {
    description = "Telegram for macOS Swift executables and package resource bundles";
    platforms = lib.platforms.darwin;
  };
}
