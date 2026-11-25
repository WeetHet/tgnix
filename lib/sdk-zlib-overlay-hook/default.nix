{
  lib,
  makeSetupHook,
  replaceVars,
  zlib,
}:
makeSetupHook {
  name = "sdk-zlib-overlay-hook";
  substitutions = {
    zlibLib = lib.getLib zlib;
    overlay = replaceVars ./overlay.yaml {
      zlibDev = lib.getDev zlib;
      sdkInclude = null;
      developerSdkInclude = null;
    };
  };
} ./hook.sh
