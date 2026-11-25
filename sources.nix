{
  lib,
  config,
  fetchFromGitHub,
  writeText,
}:
let
  activeSubmodules = [
    "submodules/telegram-ios"
    "submodules/tgcalls"
    "submodules/libprisma"
    "submodules/tlottie"
    "third-party/twidget"
    "third-party/widget-sandbox"
    "third-party/mtproto-engine"
    "third-party/wallet-engine/wallet-engine"
    "packages/ios/Sources/CQuickJS/quickjs"
    ":(exclude)submodules/tlottie/tlottie"
  ];

  gitConfig = writeText "telegram-macos-gitconfig" (
    lib.generators.toGitINI (
      {
        url."https://github.com/".insteadOf = "git@github.com:";
        submodule.active = activeSubmodules;
      }
      // lib.optionalAttrs (config.gitConfigFile != null) {
        include.path = "${config.gitConfigFile}";
      }
    )
  );
in
rec {
  telegram-macos = fetchFromGitHub {
    owner = "TelegramMessenger";
    repo = "telegram-macos";
    rev = "38309ec95e59be3958d1e6fe9be331d72527a38d";
    fetchSubmodules = true;
    gitConfigFile = gitConfig;
    hash = "sha256-ncbP+IU3Gb4zKGlB9actN0ZZ6wOn85DOffiqZQ4NXaw=";
  };

  telegram-ios = "${telegram-macos}/submodules/telegram-ios";
  libprisma = "${telegram-macos}/submodules/libprisma";
  tlottie = "${telegram-macos}/submodules/tlottie";
  mtproto-engine = "${telegram-ios}/third-party/mtproto-engine";
  wallet-engine = "${telegram-ios}/third-party/wallet-engine/wallet-engine";
}
