{
  runCommand,
  flatc,
  sources,
}:
runCommand "telegram-flat-serialization-generated" { nativeBuildInputs = [ flatc ]; } ''
  mkdir -p "$out"
  flatc --require-explicit-ids --swift -o "$out" \
    ${sources.telegram-ios}/submodules/TelegramCore/FlatSerialization/Models/*.fbs
  for model in ${sources.telegram-ios}/submodules/TelegramCore/FlatSerialization/Models/*.fbs; do
    test -s "$out/$(basename "$model" .fbs)_generated.swift"
  done
''
