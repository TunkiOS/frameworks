import Foundation

// What a nib's root object, its NSIBObjectData, lists: the root object
// (File's Owner), every object with its parent, the windows shown when
// the nib loads, and the connections. And the connectors themselves:
// outlets, actions, double-click actions, runtime attributes, help tags
// and bindings, read into plain descriptions that loading carries out.

/// The parts of a nib's NSIBObjectData that loading uses, by object index.
public struct NibObjectData {
    /// The index of the NSIBObjectData itself.
    public let index: Int
    /// The object File's Owner stands for.
    public let root: Int?
    /// The index of the list of objects.
    public let objectsList: Int?
    /// The index of the list of each object's parent, in the same order.
    public let parentsList: Int?
    /// The index of the set of windows shown when the nib loads.
    public let visibleWindowsList: Int?
    /// The connectors, in the order they are made.
    public let connections: [Int]

    /// Finds the object data of an archive; nil if the root has none.
    public init?(_ archive: NibArchive) {
        guard let first = archive.objects.first, let index = first.reference("IB.objectdata"),
              archive.objects.indices.contains(index) else { return nil }
        let data = archive.objects[index]
        self.index = index
        root = data.reference("NSRoot")
        func list(_ key: String) -> Int? {
            data.reference(key).flatMap { archive.objects.indices.contains($0) ? $0 : nil }
        }
        objectsList = list("NSObjectsKeys")
        parentsList = list("NSObjectsValues")
        visibleWindowsList = list("NSVisibleWindows")
        connections = list("NSConnections").map { archive.objects[$0].elements } ?? []
    }
}

/// A connection a nib makes once its objects exist.
public enum NibConnection: Equatable {
    /// The source's outlet `label` is set to the destination.
    case outlet(source: Int, destination: Int?, label: String)
    /// The source sends the action `selector` to the destination.
    case action(source: Int, destination: Int?, selector: String)
    /// The source's second action (its `trigger`, such as "doubleAction") is `selector`.
    case auxiliaryAction(source: Int, destination: Int?, selector: String, trigger: String)
    /// Values set on an object by key path.
    case runtimeAttributes(object: Int, keyPaths: [String], values: [Int?])
    /// A help tag for the destination.
    case help(destination: Int, marker: String, text: String)
    /// A Cocoa binding of the source's `binding` to the destination's `keyPath`.
    case binding(source: Int, destination: Int, binding: String, keyPath: String, options: Int?)

    /// Reads the connector at `index`; nil for kinds loading does not make.
    public init?(_ archive: NibArchive, at index: Int) {
        guard archive.objects.indices.contains(index) else { return nil }
        let connector = archive.objects[index]
        let label = archive.string("NSLabel", of: connector)
        let source = connector.reference("NSSource"), destination = connector.reference("NSDestination")
        switch connector.className {
        case "NSNibOutletConnector":
            guard let label, let source else { return nil }
            self = .outlet(source: source, destination: destination, label: label)
        case "NSNibControlConnector":
            guard let label, let source else { return nil }
            self = .action(source: source, destination: destination, selector: NibConnection.actionSelector(label))
        case "NSNibAuxiliaryActionConnector":
            guard let label, let source, let trigger = archive.string("NSTrigger", of: connector), !trigger.isEmpty else { return nil }
            self = .auxiliaryAction(source: source, destination: destination, selector: label, trigger: trigger)
        case "NSIBUserDefinedRuntimeAttributesConnector":
            guard let object = connector.reference("NSObject"), let paths = connector.reference("NSKeyPaths"),
                  let values = connector.reference("NSValues"), archive.objects.indices.contains(paths),
                  archive.objects.indices.contains(values) else { return nil }
            let keyPaths = archive.objects[paths].elements.compactMap { archive.string(at: $0) }
            self = .runtimeAttributes(object: object, keyPaths: keyPaths, values: archive.objects[values].elementValues.map(\.reference))
        case "NSIBHelpConnector":
            guard let destination, let marker = archive.string("NSMarker", of: connector),
                  let text = archive.string("NSFile", of: connector) else { return nil }
            self = .help(destination: destination, marker: marker, text: text)
        case "NSNibBindingConnector":
            guard let source, let destination, let binding = archive.string("NSBinding", of: connector),
                  let keyPath = archive.string("NSKeyPath", of: connector) else { return nil }
            self = .binding(source: source, destination: destination, binding: binding, keyPath: keyPath,
                            options: connector.reference("NSOptions"))
        default:
            return nil
        }
    }

    /// The selector an action label names. An old nib can leave out the
    /// colon, and an action always takes its sender.
    public static func actionSelector(_ label: String) -> String {
        label.hasSuffix(":") ? label : label + ":"
    }

    /// The setter of a property: "window" gives "setWindow:".
    public static func setter(_ key: String) -> String? {
        guard let first = key.first else { return nil }
        return "set" + first.uppercased() + key.dropFirst() + ":"
    }
}

/// Where nib files are found.
public enum NibFiles {
    /// The files a nib named `name` can be in a directory: a flat nib,
    /// then the archives of a nib directory, newest first.
    public static func candidates(named name: String, in directory: String) -> [String] {
        let base = name.hasSuffix(".nib") ? String(name.dropLast(4)) : name
        let nib = "\(directory)/\(base).nib"
        return [nib, "\(nib)/keyedobjects-110000.nib", "\(nib)/keyedobjects-101300.nib", "\(nib)/keyedobjects.nib",
                "\(nib)/runtime.nib", "\(nib)/objects.nib"]
    }

    /// The nib named `name` in a directory, and the nib directory it was
    /// inside, if it was in one.
    public static func load(named name: String, in directory: String) -> NibArchive? {
        let candidates = candidates(named: name, in: directory)
        for path in candidates {
            var isDirectory: ObjCBool = false
            guard FileManager.default.fileExists(atPath: path, isDirectory: &isDirectory), !isDirectory.boolValue,
                  let data = FileManager.default.contents(atPath: path), var archive = NibArchive([UInt8](data)) else { continue }
            if path != candidates[0] { archive.wrapper = candidates[0] }
            return archive
        }
        return nil
    }

    /// The directories of a bundle's resources a nib can be in: the
    /// resources, then the Base and English localizations.
    public static func directories(resources: String) -> [String] {
        [resources, resources + "/Base.lproj", resources + "/en.lproj", resources + "/English.lproj"]
    }

    /// The name a class is looked up by for its nib: a Swift class's name
    /// without its module ("App.Controller" or its mangled form gives "Controller").
    public static func unqualifiedClassName(_ name: String) -> String {
        if name.hasPrefix("_TtC") {
            // _TtC<length><module><length><name>
            var rest = Substring(name.dropFirst(4))
            var parts: [String] = []
            while case let digits = rest.prefix(while: \.isNumber), !digits.isEmpty, let length = Int(digits) {
                rest = rest.dropFirst(digits.count)
                parts.append(String(rest.prefix(length)))
                rest = rest.dropFirst(length)
            }
            return parts.last ?? name
        }
        if let dot = name.lastIndex(of: ".") { return String(name[name.index(after: dot)...]) }
        return name
    }
}

/// A compiled storyboard's Info.plist: its entry point, main menu and the
/// nib of each controller identifier.
public struct StoryboardInfo {
    /// The identifier of the initial controller.
    public let entryPoint: String?
    /// The nib of the main menu.
    public let mainMenu: String?
    /// The nib of each controller identifier.
    public let nibNames: [String: String]

    /// Reads the property list's dictionary.
    public init(_ plist: [String: Any]) {
        entryPoint = plist["NSStoryboardDesignatedEntryPointIdentifier"] as? String
        mainMenu = plist["NSStoryboardMainMenu"] as? String
        nibNames = plist["NSViewControllerIdentifiersToNibNames"] as? [String: String] ?? [:]
    }

    /// Reads `Info.plist` in a compiled storyboard directory.
    public init?(directory: String) {
        guard let data = FileManager.default.contents(atPath: directory + "/Info.plist"),
              let plist = try? PropertyListSerialization.propertyList(from: data, format: nil) as? [String: Any] else { return nil }
        self.init(plist)
    }

    /// The nib of a controller identifier, or the identifier itself if it names a nib.
    public func nibName(for identifier: String) -> String? {
        nibNames[identifier] ?? (nibNames.values.contains(identifier) ? identifier : nil)
    }
}
