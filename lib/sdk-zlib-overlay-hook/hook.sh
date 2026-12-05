# shellcheck shell=bash

sdkZlibOverlayHook() {
    local overlay="$NIX_BUILD_TOP/sdk-zlib-overlay.yaml"
    substitute @overlay@ "$overlay" \
        --subst-var-by sdkInclude "${SDKROOT:?SDKROOT is not set}/usr/include" \
        --subst-var-by developerSdkInclude "${DEVELOPER_DIR:?DEVELOPER_DIR is not set}/Platforms/MacOSX.platform/Developer/SDKs/MacOSX.sdk/usr/include"
    appendToVar swiftpmFlags -Xswiftc -Xcc -Xswiftc -ivfsoverlay -Xswiftc -Xcc -Xswiftc "$overlay"
    appendToVar swiftpmFlags -Xcc -ivfsoverlay -Xcc "$overlay"
    appendToVar swiftpmFlags -Xlinker -L@zlibLib@/lib
    appendToVar swiftpmFlags -Xlinker -L@sqliteLib@/lib
}

preBuildHooks+=(sdkZlibOverlayHook)
