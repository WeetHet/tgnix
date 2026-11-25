{
  lib,
  makeSetupHook,
  actool,
}:
makeSetupHook {
  name = "developer-tools-hook";
  substitutions = {
    actool = lib.getExe actool;
  };
} ./hook.sh
