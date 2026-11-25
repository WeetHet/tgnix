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
  xpcEntitlements = "${sources.telegram-macos}/Telegram-Mac/WidgetEngineService/WidgetEngineService.entitlements";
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
    inherit app;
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
      PRODUCT_BUNDLE_IDENTIFIER = bundleIdentifier;
      MARKETING_VERSION = version;
      MACOSX_DEPLOYMENT_TARGET = deploymentTarget;
      SOURCE = "STABLE";
      SFEED_URL = "https://mac-updates.telegram.org/updates/versions.xml";
      DSA_PEM_FILE = "dsa_pub_prod.pem";
    };
    xpcServices = [
      {
        name = "WidgetEngineService";
        executable = "${telegram-swift}/bin/WidgetEngineService";
        infoPlist = "Telegram-Mac/WidgetEngineService/Info.plist";
        variables = {
          EXECUTABLE_NAME = "WidgetEngineService";
          PRODUCT_NAME = "WidgetEngineService";
          PRODUCT_BUNDLE_IDENTIFIER = "${bundleIdentifier}.WidgetEngine";
          MACOSX_DEPLOYMENT_TARGET = deploymentTarget;
        };
      }
    ];
  };

  dontBuild = true;

  installPhase = ''
    runHook preInstall
    assemble-app "$assembleConfigPath"
    mkdir -p "$out/bin"
    ln -s "${app}/Contents/MacOS/Telegram" "$out/bin/telegram"
    runHook postInstall
  '';

  postFixup = ''
    rcodesign sign \
      --entitlements-xml-file ${appEntitlements} \
      --entitlements-xml-file "Contents/XPCServices/WidgetEngineService.xpc:${xpcEntitlements}" \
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
