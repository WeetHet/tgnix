{
  lib,
  stdenvNoCC,
  assemble-app,
  rcodesign,
  sources,
  version,
  bundleIdentifier,
  telegram-swift,
  telegram-assets,
  actool,
  ibtool,
}:
let
  deploymentTarget = stdenvNoCC.hostPlatform.darwinMinVersion;
  app = "${placeholder "out"}/Applications/Telegram.app";

  appEntitlements = ./Telegram.entitlements;

  xpcSpecs = [
    { name = "LottieRenderService"; idSuffix = "LottieRender"; }
    { name = "LiveCaptionsService"; idSuffix = "LiveCaptions"; }
    { name = "LoomCompileService"; idSuffix = "LoomCompile"; }
    { name = "CodeHighlightService"; idSuffix = "CodeHighlight"; }
    { name = "DocumentService"; idSuffix = "Document"; }
    { name = "DocumentFastService"; executable = "DocumentService"; infoPlist = "Telegram-Mac/DocumentService/Info.plist"; idSuffix = "DocumentFast"; }
    { name = "DocumentRecognitionService"; executable = "DocumentService"; infoPlist = "Telegram-Mac/DocumentService/Info.plist"; idSuffix = "DocumentRecognition"; }
    { name = "ImageDecodeService"; idSuffix = "ImageDecode"; }
    { name = "MediaDecodeService"; idSuffix = "MediaDecode"; }
    { name = "MediaDecodeStandbyService"; executable = "MediaDecodeService"; infoPlist = "Telegram-Mac/MediaDecodeService/Info.plist"; idSuffix = "MediaDecodeStandby"; }
    { name = "WidgetService"; idSuffix = "WidgetService"; }
    { name = "ModelPreviewService"; idSuffix = "ModelPreviewService"; }
    { name = "LoomAssetService"; idSuffix = "LoomAssetService"; }
    { name = "LoomCMSVerifier"; idSuffix = "LoomCMSVerifier"; }
    { name = "AudioDecodeService"; idSuffix = "AudioDecodeService"; }
  ];

  xpcServices = map (
    svc:
    let
      exe = svc.executable or svc.name;
      plist = svc.infoPlist or "Telegram-Mac/${svc.name}/Info.plist";
    in
    {
      inherit (svc) name;
      executable = "${telegram-swift}/bin/${exe}";
      infoPlist = plist;
      variables = {
        EXECUTABLE_NAME = svc.name;
        PRODUCT_NAME = svc.name;
        PRODUCT_BUNDLE_IDENTIFIER = "${bundleIdentifier}.${svc.idSuffix}";
        MACOSX_DEPLOYMENT_TARGET = deploymentTarget;
      };
    }
  ) xpcSpecs;

  xpcEntitlementFlags = lib.concatMapStringsSep " \\\n      " (
    svc:
    ''--entitlements-xml-file "Contents/XPCServices/${svc.name}.xpc:${sources.telegram-macos}/Telegram-Mac/${svc.name}/${svc.name}.entitlements"''
  ) xpcSpecs;
in
stdenvNoCC.mkDerivation {
  pname = "telegram-macos";
  inherit version;

  dontUnpack = true;

  nativeBuildInputs = [
    assemble-app
    rcodesign
  ];

  passAsFile = [ "assembleConfig" ];
  assembleConfig = builtins.toJSON {
    project = "${sources.telegram-macos}/Telegram.xcodeproj/project.pbxproj";
    sourceRoot = "${sources.telegram-macos}";
    inherit app xpcServices;
    target = "Telegram";
    module = "Telegram";
    executable = "${telegram-swift}/bin/Telegram";
    packageBundles = "${telegram-swift}/resources";
    infoPlist = "Telegram-Mac/Info.plist";
    assetCatalogs."Telegram-Mac/Assets.xcassets" = "${telegram-assets}";
    appIconName = "AppIcon";
    inherit deploymentTarget;
    actool = lib.getExe actool;
    ibtool = lib.getExe ibtool;
    variables = {
      EXECUTABLE_NAME = "Telegram";
      PRODUCT_NAME = "Telegram";
      ASSETCATALOG_COMPILER_APPICON_NAME = "AppIcon";
      PRODUCT_BUNDLE_IDENTIFIER = bundleIdentifier;
      MARKETING_VERSION = version;
      MACOSX_DEPLOYMENT_TARGET = deploymentTarget;
      SOURCE = "STABLE";
      LOOM_PLUGIN_REPOSITORY_URL = "";
      LOOM_PLUGIN_PUBLISHER_KEY = "";
      SFEED_URL = "https://mac-updates.telegram.org/updates/versions.xml";
      DSA_PEM_FILE = "dsa_pub_prod.pem";
    };
  };

  dontBuild = true;

  installPhase = ''
    runHook preInstall
    assemble-app "$assembleConfigPath"
    install -Dm755 "${telegram-swift}/lib/libSharedCore.dylib" "${app}/Contents/Frameworks/libSharedCore.dylib"
    install -Dm644 "${sources.libprisma}/libprisma/grammars.dat" \
      "${app}/Contents/XPCServices/CodeHighlightService.xpc/Contents/Resources/grammars.dat"

    mkdir -p "$out/bin"
    ln -s "${app}/Contents/MacOS/Telegram" "$out/bin/telegram"
    runHook postInstall
  '';

  postFixup = ''
    rcodesign sign \
      --entitlements-xml-file ${appEntitlements} \
      ${xpcEntitlementFlags} \
      "${app}"
  '';

  meta = {
    description = "Telegram for macOS";
    homepage = "https://github.com/TelegramMessenger/telegram-macos";
    license = lib.licenses.gpl2Only;
    mainProgram = "telegram";
    platforms = lib.platforms.darwin;
  };
}
