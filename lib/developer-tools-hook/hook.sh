# shellcheck shell=bash

developerToolsHook() {
    local sdkDeveloperDir="${DEVELOPER_DIR:?DEVELOPER_DIR is not set}"
    local developerDir="$NIX_BUILD_TOP/developer"
    local entry
    mkdir -p "$developerDir/usr/bin"
    for entry in "$sdkDeveloperDir"/*; do
        [ "${entry##*/}" = usr ] || ln -s "$entry" "$developerDir/"
    done
    for entry in "$sdkDeveloperDir"/usr/bin/*; do
        ln -s "$entry" "$developerDir/usr/bin/"
    done
    ln -s @actool@ "$developerDir/usr/bin/"
    export DEVELOPER_DIR="$developerDir"
}

preConfigureHooks+=(developerToolsHook)
