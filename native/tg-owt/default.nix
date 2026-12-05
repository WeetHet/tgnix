{
  lib,
  stdenv,
  cmake,
  ninja,
  pkg-config,
  python3,
  rsync,
  mozjpeg,
  openssl,
  libopus,
  ffmpeg,
  openh264,
  libvpx,
  dav1d,
  sources,
}:
stdenv.mkDerivation {
  pname = "telegram-tg_owt";
  version = "0-unstable-2026-12-01";

  src = sources.tg-owt;

  postPatch = ''
    substituteInPlace src/third_party/sframe/src/src/crypto_openssl11.cpp \
      --replace-fail 'FIPS_mode()' 'EVP_default_properties_is_fips_enabled(nullptr)'
  '';

  outputs = [
    "out"
    "dev"
  ];

  nativeBuildInputs = [
    cmake
    ninja
    pkg-config
    python3
    rsync
  ];

  buildInputs = [
    mozjpeg
    openssl
    libopus
    ffmpeg
    openh264
    libvpx
    dav1d
  ];

  cmakeFlags = [
    "-DCMAKE_OSX_ARCHITECTURES=${stdenv.hostPlatform.darwinArch}"
    "-DTG_OWT_SPECIAL_TARGET=macstore"
    "-DCMAKE_BUILD_TYPE=Release"
    "-DTG_OWT_BUILD_AUDIO_BACKENDS=ON"
    "-DTG_OWT_LIBJPEG_INCLUDE_PATH=${lib.getDev mozjpeg}/include"
    "-DTG_OWT_OPENSSL_INCLUDE_PATH=${lib.getDev openssl}/include"
    "-DTG_OWT_OPUS_INCLUDE_PATH=${lib.getDev libopus}/include/opus"
    "-DTG_OWT_LIBVPX_INCLUDE_PATH=${lib.getDev libvpx}/include"
    "-DTG_OWT_OPENH264_INCLUDE_PATH=${lib.getDev openh264}/include"
    "-DTG_OWT_DAV1D_INCLUDE_PATH=${lib.getDev dav1d}/include"
    "-DTG_OWT_FFMPEG_INCLUDE_PATH=${lib.getDev ffmpeg}/include"
  ];

  env.NIX_CFLAGS_COMPILE = "-DNDEBUG=1";

  installPhase = ''
    runHook preInstall
    install -Dm644 libtg_owt.a "$out/lib/libtg_owt.a"

    copyHeaders() {
      mkdir -p "$2"
      rsync -a --chmod=u+w --include='*/' --include='*.h' --include='*.inc' --exclude='*' "$1/" "$2/"
    }

    copyHeaders "$src/src" "$dev/include/tg_owt"
    copyHeaders "$src/deps/abseil-cpp" "$dev/include/tg_owt/third_party/abseil-cpp"
    copyHeaders "$src/deps/libyuv/third_party/libyuv" "$dev/include/tg_owt/third_party/libyuv"
    copyHeaders "$src/deps/libsrtp/third_party/libsrtp" "$dev/include/tg_owt/third_party/libsrtp"
    copyHeaders "$src/deps/crc32c" "$dev/include/tg_owt/third_party/crc32c"
    mkdir -p "$dev/include/tg_owt/third_party/opus/src"
    ln -s "${lib.getDev libopus}/include/opus" "$dev/include/tg_owt/third_party/opus/src/include"

    runHook postInstall
  '';

  meta = {
    description = "WebRTC M159 fork for Telegram for macOS";
    homepage = "https://github.com/macosswift/tg_owt";
    license = lib.licenses.bsd3;
    platforms = lib.platforms.darwin;
  };
}
