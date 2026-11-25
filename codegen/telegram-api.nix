{
  runCommand,
  swifttl,
  sources,
}:
runCommand "telegram-api-generated" { nativeBuildInputs = [ swifttl ]; } ''
  api=${sources.telegram-ios}/submodules/TelegramApi
  SwiftTL "$api/swift_scheme.tl" "$out/Sources/SwiftPMGenerated" \
    --objc-output="$out/ObjC/SwiftPMGenerated" \
    --fixtures-output="$out/Tests/SwiftPMGenerated/SchemaFixtures.swift"
  for required in Sources/SwiftPMGenerated/Api0.swift ObjC/SwiftPMGenerated/TLApiSchemaData.m; do
    test -s "$out/$required"
  done
  grep -q tlTypeRegistry "$out/Sources/SwiftPMGenerated/Api0.swift"
''
