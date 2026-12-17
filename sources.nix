{
  lib,
  config,
  applyPatches,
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
    "third-party/twidget"
    "third-party/widget-sandbox"
    "third-party/wallet-engine/wallet-engine"
    "packages/ios/Sources/CQuickJS/quickjs"
    "packages/Loom"
    "tools/agent-harness"
    ":(exclude)submodules/tlottie/tlottie"
  ];

  gitConfig = writeText "telegram-macos-gitconfig" (
    lib.generators.toGitINI (
      {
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
    rev = "46a3378ec05122a2adddd6ba32e0419f6c770a26";
    fetchSubmodules = true;
    gitConfigFile = gitConfig;
    hash = "sha256-WjLxVhkwCA7IQOOeQGRP9c9Bf61kJEImLKmTvqMZHn0=";
  };

  telegram-ios = applyPatches {
    name = "telegram-ios-source";
    src = "${telegram-macos}/submodules/telegram-ios";
    patches = [ "${telegram-macos}/scripts/telegram-ios-macos.patch" ];
  };
  libprisma = "${telegram-macos}/submodules/libprisma";
  tlottie = "${telegram-macos}/submodules/tlottie";
  nova = "${telegram-macos}/submodules/nova";
  litehtml-html5 = "${telegram-macos}/third-party/twidget/litehtml/html5";
  speech-native = "${telegram-macos}/third-party/speech-native";
  wallet-engine = "${telegram-ios}/third-party/wallet-engine/wallet-engine";

  mtproto-engine = fetchFromGitHub {
    owner = "TelegramMessenger";
    repo = "mtproto-engine";
    rev = "f2807beb89bc0d33dd4613a1d6297fa1096f7362";
    hash = "sha256-gb6dEYrA51zbX2q8p1C59rFhvw4AdmEvDA3pl5wUBtY=";
  };

  tinyasr = fetchFromGitHub {
    owner = "dkaraush";
    repo = "tinyasr";
    rev = "58079749c5b6b7a42b5fba3a7d14f9e65af2baa1";
    hash = "sha256-9UQ/0piC7yLVqaIu959UOy0S2nuFvxUPKUNCuwEDuFk=";
  };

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
