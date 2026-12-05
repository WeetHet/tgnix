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
    "submodules/nova"
    "submodules/tinyasr"
    "third-party/twidget"
    "third-party/widget-sandbox"
    "third-party/mtproto-engine"
    "third-party/wallet-engine/wallet-engine"
    "packages/ios/Sources/CQuickJS/quickjs"
    "packages/Loom"
    ":(exclude)submodules/tlottie/tlottie"
  ];

  gitConfig = writeText "telegram-macos-gitconfig" (
    lib.generators.toGitINI (
      {
        url."https://github.com/".insteadOf = "git@github.com:";
        url."https://github.com/TelegramMessenger/Telegram-iOS.git".insteadOf = "git@gitlab.com:peter-iakovlev/telegram-ios.git";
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
    rev = "098396daad7ba81619a4bd64d920c0791a2c7dc3";
    fetchSubmodules = true;
    gitConfigFile = gitConfig;
    hash = "sha256-zt7zBoyGEYIeMQ1FVVK8VbfAv8Oag0ojKPtERr4WN04=";
  };

  telegram-ios = "${telegram-macos}/submodules/telegram-ios";
  libprisma = "${telegram-macos}/submodules/libprisma";
  tlottie = "${telegram-macos}/submodules/tlottie";
  nova = "${telegram-macos}/submodules/nova";
  tinyasr = "${telegram-macos}/submodules/tinyasr";
  litehtml-html5 = "${telegram-macos}/third-party/twidget/litehtml/html5";
  speech-native = "${telegram-macos}/third-party/speech-native";
  mtproto-engine = "${telegram-ios}/third-party/mtproto-engine";
  wallet-engine = "${telegram-ios}/third-party/wallet-engine/wallet-engine";

  tinylid = fetchFromGitHub {
    owner = "dkaraush";
    repo = "tinylid";
    rev = "68b7c9df54c457ace0e001d5edc4e6729984affa";
    hash = "sha256-GSwon6n4GZjJizn17R/P+11YFVdjhQzVBTvjODPmoJg=";
  };

  tg-owt = fetchFromGitHub {
    owner = "macosswift";
    repo = "tg_owt";
    rev = "33fb26b6de0ddebb7d35b16c87865a9470cd2517";
    fetchSubmodules = true;
    hash = "sha256-TfY0kG+B9ylp/yqM7U2EHg48HROo0RO+kyCy9me9hEQ=";
  };
}
