import Foundation

struct Config: Decodable {
    struct Service: Decodable {
        let name: String
        let executable: String
        let infoPlist: String
        let variables: [String: String]
    }

    let project: String
    let sourceRoot: String
    let app: String
    let target: String
    let module: String
    let executable: String
    let packageBundles: String
    let infoPlist: String
    let assetCatalogs: [String: String]
    let appIconName: String
    let deploymentTarget: String
    let actool: String
    let ibtool: String
    let variables: [String: String]
    let xpcServices: [Service]
}

func fail(_ message: String) -> Never {
    FileHandle.standardError.write(Data("assemble-app: \(message)\n".utf8))
    exit(1)
}

func url(_ path: String) -> URL {
    URL(fileURLWithPath: path)
}

func createDirectory(_ directory: URL) {
    do {
        try FileManager.default.createDirectory(at: directory, withIntermediateDirectories: true)
    } catch {
        fail("cannot create \(directory.path): \(error)")
    }
}

func copy(_ source: URL, into directory: URL) {
    let destination = directory.appendingPathComponent(source.lastPathComponent)
    do {
        if FileManager.default.fileExists(atPath: destination.path) {
            try FileManager.default.removeItem(at: destination)
        }
        try FileManager.default.copyItem(at: source.resolvingSymlinksInPath(), to: destination)
    } catch {
        fail("cannot copy \(source.path) to \(directory.path): \(error)")
    }
}

func run(_ executable: String, _ arguments: [String], quiet: Bool = false) {
    let process = Process()
    process.executableURL = url(executable)
    process.arguments = arguments
    if quiet {
        process.standardOutput = FileHandle.nullDevice
    }
    do {
        try process.run()
    } catch {
        fail("cannot run \(executable): \(error)")
    }
    process.waitUntilExit()
    guard process.terminationStatus == 0 else {
        fail("\(([executable] + arguments).joined(separator: " ")) exited with status \(process.terminationStatus)")
    }
}

func readPropertyList(_ file: URL) -> Any {
    do {
        return try PropertyListSerialization.propertyList(from: Data(contentsOf: file), format: nil)
    } catch {
        fail("cannot read property list \(file.path): \(error)")
    }
}

struct XcodeProject {
    let objects: [String: [String: Any]]
    let rootObject: [String: Any]
    let parents: [String: String]

    init(file: URL) {
        guard let plist = readPropertyList(file) as? [String: Any],
              let objects = plist["objects"] as? [String: [String: Any]],
              let rootId = plist["rootObject"] as? String,
              let rootObject = objects[rootId],
              let mainGroup = rootObject["mainGroup"] as? String
        else {
            fail("\(file.path) is not an Xcode project")
        }
        // Walk from the main group: the project also contains orphaned groups that
        // claim some of the same children.
        var parents: [String: String] = [:]
        var pending = [mainGroup]
        while let group = pending.popLast() {
            for child in objects[group]?["children"] as? [String] ?? [] where parents[child] == nil {
                parents[child] = group
                pending.append(child)
            }
        }
        self.objects = objects
        self.rootObject = rootObject
        self.parents = parents
    }

    func path(of id: String) -> String {
        var components: [String] = []
        var current: String? = id
        while let id = current, let object = objects[id] {
            if let path = object["path"] as? String {
                components.append(path)
            }
            if let tree = object["sourceTree"] as? String, tree != "<group>" {
                break
            }
            current = parents[id]
        }
        return components.reversed().joined(separator: "/")
    }

    func target(named name: String) -> [String: Any] {
        let targets = (rootObject["targets"] as? [String] ?? []).compactMap { objects[$0] }
        guard let target = targets.first(where: { $0["name"] as? String == name }) else {
            fail("the Xcode project has no target \(name)")
        }
        return target
    }

    func fileReferences(of target: [String: Any], phase isa: String) -> [String] {
        (target["buildPhases"] as? [String] ?? [])
            .compactMap { objects[$0] }
            .filter { $0["isa"] as? String == isa }
            .flatMap { $0["files"] as? [String] ?? [] }
            .compactMap { objects[$0]?["fileRef"] as? String }
    }
}

func substituteVariables(_ text: String, _ variables: [String: String]) -> String {
    let pattern = try! NSRegularExpression(pattern: #"\$\(([A-Z_]+)\)|\$\{([A-Z_]+)\}"#)
    var result = text
    let matches = pattern.matches(in: text, range: NSRange(text.startIndex..., in: text))
    for match in matches.reversed() {
        let group = match.range(at: 1).location != NSNotFound ? 1 : 2
        let name = String(text[Range(match.range(at: group), in: text)!])
        guard let value = variables[name] else {
            fail("Info.plist variable \(name) has no value")
        }
        result.replaceSubrange(Range(match.range, in: result)!, with: value)
    }
    return result
}

func writeInfoPlist(from source: URL, to destination: URL, variables: [String: String], extra: [String: Any] = [:]) {
    guard let text = try? String(contentsOf: source, encoding: .utf8) else {
        fail("cannot read \(source.path)")
    }
    let substituted = Data(substituteVariables(text, variables).utf8)
    guard var info = (try? PropertyListSerialization.propertyList(from: substituted, format: nil)) as? [String: Any] else {
        fail("\(source.path) is not a property list dictionary")
    }
    info.merge(extra) { _, new in new }
    do {
        let data = try PropertyListSerialization.data(fromPropertyList: info, format: .xml, options: 0)
        try data.write(to: destination)
    } catch {
        fail("cannot write \(destination.path): \(error)")
    }
}

func compileAssetDocuments(_ documents: [URL], into resources: URL, config: Config, work: URL) -> [String: Any] {
    let partial = work.appendingPathComponent("assets-partial.plist")
    var arguments = [
        "--compile", resources.path,
        "--platform", "macosx",
        "--minimum-deployment-target", config.deploymentTarget,
        "--output-partial-info-plist", partial.path,
    ]
    let providesAppIcon = documents.contains { document in
        if document.pathExtension == "icon" {
            return document.deletingPathExtension().lastPathComponent == config.appIconName
        }
        var isDirectory: ObjCBool = false
        let appIcon = document.appendingPathComponent(config.appIconName + ".appiconset")
        return FileManager.default.fileExists(atPath: appIcon.path, isDirectory: &isDirectory) && isDirectory.boolValue
    }
    if providesAppIcon {
        arguments += ["--app-icon", config.appIconName]
    }
    run(config.actool, arguments + documents.map(\.path), quiet: true)
    return readPropertyList(partial) as? [String: Any] ?? [:]
}

func copyResources(project: XcodeProject, config: Config, resources: URL, work: URL) -> [String: Any] {
    let sourceRoot = url(config.sourceRoot)
    let target = project.target(named: config.target)
    var assetDocuments: [URL] = []

    // Metal sources are compiled when the app starts (see the Metal patch).
    for ref in project.fileReferences(of: target, phase: "PBXSourcesBuildPhase") {
        let path = project.path(of: ref)
        if path.hasSuffix(".metal") {
            copy(sourceRoot.appendingPathComponent(path), into: resources)
        }
    }

    for ref in project.fileReferences(of: target, phase: "PBXResourcesBuildPhase") {
        guard let entry = project.objects[ref] else { continue }
        if entry["isa"] as? String == "PBXVariantGroup" {
            for child in entry["children"] as? [String] ?? [] {
                let source = sourceRoot.appendingPathComponent(project.path(of: child))
                let localization = source.deletingLastPathComponent().lastPathComponent
                let destination = resources.appendingPathComponent(localization)
                createDirectory(destination)
                if source.pathExtension == "xib" {
                    let nib = destination
                        .appendingPathComponent(source.deletingPathExtension().lastPathComponent)
                        .appendingPathExtension("nib")
                    run(config.ibtool, ["--compile", nib.path, "--module", config.module, source.path])
                } else {
                    copy(source, into: destination)
                }
            }
            continue
        }
        let path = project.path(of: ref)
        switch url(path).pathExtension {
        case "xcassets":
            guard let catalog = config.assetCatalogs[path] else {
                fail("no prepared asset catalog for \(path)")
            }
            assetDocuments.append(url(catalog))
        case "icon":
            assetDocuments.append(sourceRoot.appendingPathComponent(path))
        default:
            copy(sourceRoot.appendingPathComponent(path), into: resources)
        }
    }
    guard !assetDocuments.isEmpty else { return [:] }
    return compileAssetDocuments(assetDocuments, into: resources, config: config, work: work)
}

func makeWritable(_ root: URL) {
    let items = [root] + (FileManager.default.enumerator(at: root, includingPropertiesForKeys: nil)?.compactMap { $0 as? URL } ?? [])
    for item in items {
        guard let attributes = try? FileManager.default.attributesOfItem(atPath: item.path),
              attributes[.type] as? FileAttributeType != .typeSymbolicLink,
              let mode = attributes[.posixPermissions] as? Int
        else { continue }
        do {
            try FileManager.default.setAttributes([.posixPermissions: mode | 0o200], ofItemAtPath: item.path)
        } catch {
            fail("cannot make \(item.path) writable: \(error)")
        }
    }
}

guard CommandLine.arguments.count == 2 else {
    fail("usage: assemble-app <config.json>")
}
let config: Config
do {
    config = try JSONDecoder().decode(Config.self, from: Data(contentsOf: url(CommandLine.arguments[1])))
} catch {
    fail("cannot read configuration: \(error)")
}

guard let executableName = config.variables["EXECUTABLE_NAME"] else {
    fail("EXECUTABLE_NAME is not set")
}
let project = XcodeProject(file: url(config.project))
let contents = url(config.app).appendingPathComponent("Contents")
let resources = contents.appendingPathComponent("Resources")
createDirectory(contents.appendingPathComponent("MacOS"))
createDirectory(resources)

let executable = contents.appendingPathComponent("MacOS").appendingPathComponent(executableName)
do {
    try FileManager.default.copyItem(at: url(config.executable), to: executable)
} catch {
    fail("cannot copy the executable: \(error)")
}

let work = FileManager.default.temporaryDirectory.appendingPathComponent("assemble-app-\(UUID().uuidString)")
createDirectory(work)
let assetInfo = copyResources(project: project, config: config, resources: resources, work: work)
try? FileManager.default.removeItem(at: work)

let bundles = (try? FileManager.default.contentsOfDirectory(atPath: config.packageBundles)) ?? []
for bundle in bundles.sorted() {
    copy(url(config.packageBundles).appendingPathComponent(bundle), into: resources)
}

let sourceRoot = url(config.sourceRoot)
writeInfoPlist(
    from: sourceRoot.appendingPathComponent(config.infoPlist),
    to: contents.appendingPathComponent("Info.plist"),
    variables: config.variables,
    extra: assetInfo
)
do {
    try Data("APPL????".utf8).write(to: contents.appendingPathComponent("PkgInfo"))
} catch {
    fail("cannot write PkgInfo: \(error)")
}

for service in config.xpcServices {
    guard let name = service.variables["EXECUTABLE_NAME"] else {
        fail("EXECUTABLE_NAME is not set for \(service.name)")
    }
    let serviceContents = contents
        .appendingPathComponent("XPCServices")
        .appendingPathComponent(service.name + ".xpc")
        .appendingPathComponent("Contents")
    createDirectory(serviceContents.appendingPathComponent("MacOS"))
    do {
        try FileManager.default.copyItem(at: url(service.executable), to: serviceContents.appendingPathComponent("MacOS").appendingPathComponent(name))
    } catch {
        fail("cannot copy the \(service.name) executable: \(error)")
    }
    writeInfoPlist(
        from: sourceRoot.appendingPathComponent(service.infoPlist),
        to: serviceContents.appendingPathComponent("Info.plist"),
        variables: service.variables
    )
}

makeWritable(url(config.app))
