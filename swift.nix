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
  apiId,
  apiHash,
  telegram-api-generated,
  flat-serialization-generated,
  telegram-assets,
  mtproto-engine,
  wallet-engine,
  codesyntax,
  tlottie,
  tg-owt,
  tdlib,
  abseil-cpp,
  crc32c,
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
let
  tgOwtAbseilModules = [
    "absl_algorithm_container"
    "absl_bind_front"
    "absl_config"
    "absl_core_headers"
    "absl_flat_hash_map"
    "absl_inlined_vector"
    "absl_flags"
    "absl_flags_parse"
    "absl_flags_usage"
    "absl_memory"
    "absl_optional"
    "absl_strings"
    "absl_synchronization"
    "absl_type_traits"
    "absl_variant"
  ];
in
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
    (lib.getLib tg-owt)
    abseil-cpp
    crc32c
    tlottie
    mtproto-engine
    wallet-engine
    codesyntax
    zlib
    bzip2
  ];

  postUnpack = ''
    chmod -R u+w "$sourceRoot"
  '';

  patches = [
    (replaceVars ./patches/0001-use-nixpkgs-libraries.patch {
      webrtcInclude = "${lib.getDev tg-owt}/include/tg_owt";
      tde2eInclude = "${tdlib.src}/tde2e";
    })
    ./patches/0002-disable-sparkle-updater.patch
    ./patches/0003-compile-metal-shaders-at-runtime.patch
    ./patches/0004-fix-local-package-paths.patch
    ./patches/0005-link-rust-engines-without-xcframeworks.patch
    (replaceVars ./patches/0006-configurable-identity.patch {
      inherit bundleIdentifier apiHash;
      apiId = toString apiId;
    })
    ./patches/0007-store-data-in-application-support.patch
  ];

  postPatch = ''
    ios=submodules/telegram-ios

    patch -p1 -d "$ios" < scripts/telegram-ios-macos.patch

    substituteInPlace "$ios/submodules/TelegramCore/Package.swift" \
      --replace-fail 'swiftSettings: [.unsafeFlags(["-warnings-as-errors"])]' 'swiftSettings: []'

    rm -r Telegram-Mac/Assets.xcassets
    cp -r ${telegram-assets} Telegram-Mac/Assets.xcassets
    chmod -R u+w Telegram-Mac/Assets.xcassets

    cp -r ${telegram-api-generated}/. "$ios/submodules/TelegramApi/"
    mkdir -p "$ios/submodules/TelegramCore/FlatSerialization/Sources"
    cp ${flat-serialization-generated}/*.swift "$ios/submodules/TelegramCore/FlatSerialization/Sources/"

    abseilLibraries=$(
      for flag in $(pkg-config --libs-only-l ${lib.escapeShellArgs tgOwtAbseilModules}); do
        printf '"%s", ' "''${flag#-l}"
      done
    )
    substitute ${./Package.swift.in} Package.swift \
      --subst-var abseilLibraries \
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
    mkdir -p "$out/bin" "$out/resources"
    install -m755 "$products/Telegram" "$products/WidgetEngineService" "$out/bin/"
    find "$products" -maxdepth 1 \( -name '*.bundle' -o -name '*.resources' \) -exec cp -R {} "$out/resources/" \;
    runHook postInstall
  '';

  meta = {
    description = "Telegram for macOS Swift executables and package resource bundles";
    platforms = lib.platforms.darwin;
  };
}
