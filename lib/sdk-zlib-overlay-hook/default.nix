{
  lib,
  makeSetupHook,
  replaceVars,
  zlib,
  sqlite,
}:
makeSetupHook {
  name = "sdk-zlib-overlay-hook";
  substitutions = {
    zlibLib = lib.getLib zlib;
    sqliteLib = lib.getLib sqlite;
    overlay = replaceVars ./overlay.yaml {
      zlibDev = lib.getDev zlib;
      sqliteDev = lib.getDev sqlite;
      sdkInclude = null;
      developerSdkInclude = null;
    };
  };
} ./hook.sh
