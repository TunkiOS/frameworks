import Foundation

// What a UIKit nib's root object lists, and the parts of a nib that loading
// carries out once the objects exist: connections and runtime attributes.
// Also where nibs and storyboards are found on disk.

/// The lists a nib's root object keeps, by object index.
public struct NibRoot {
    /// The objects the nib hands back, placeholders among them.
    public let topLevelObjects: Int?
    /// Every object of the nib.
    public let objects: Int?
    /// The connections, in the order they are made.
    public let connections: Int?
    /// The windows shown once the nib is loaded.
    public let visibleWindows: Int?
    /// The values set by key path, before the connections are made.
    public let keyValuePairs: Int?

    /// Reads the root, the archive's first object; nil when it lists nothing.
    public init?(_ archive: NibArchive) {
        guard let root = archive.objects.first else { return nil }
        func list(_ key: String) -> Int? {
            root.reference(key).flatMap { archive.objects.indices.contains($0) ? $0 : nil }
        }
        topLevelObjects = list("UINibTopLevelObjectsKey")
        objects = list("UINibObjectsKey")
        connections = list("UINibConnectionsKey")
        visibleWindows = list("UINibVisibleWindowsKey")
        keyValuePairs = list("UINibKeyValuePairsKey")
        if topLevelObjects == nil && objects == nil { return nil }
    }
}

/// The identifiers a nib's placeholders carry.
public enum NibPlaceholder {
    /// The object that owns the nib.
    public static let filesOwner = "IBFilesOwner"
    /// The responder chain; stands for no object.
    public static let firstResponder = "IBFirstResponder"
    /// The storyboard a scene's nib was loaded from.
    public static let storyboard = "UIStoryboardPlaceholder"
}

/// A connection a nib makes once its objects exist.
public enum NibConnection: Equatable {
    /// The source's outlet `label` is set to the destination.
    case outlet(source: Int, destination: Int?, label: String)
    /// The source's outlet `label` is set to an array of the destinations
    /// a list holds.
    case outletCollection(source: Int, destinations: Int?, label: String)
    /// The source sends `selector` to the destination for the events in
    /// `events`; zero for a source with a single action, such as a
    /// gesture recognizer.
    case event(source: Int, destination: Int?, selector: String, events: UInt)

    /// Reads the connection at `index`; nil for kinds loading does not make.
    public init?(_ archive: NibArchive, at index: Int) {
        guard archive.objects.indices.contains(index) else { return nil }
        let entry = archive.objects[index]
        guard let label = archive.string("UILabel", of: entry), let source = entry.reference("UISource") else { return nil }
        let destination = entry.reference("UIDestination")
        switch entry.className {
        case "UIRuntimeOutletConnection":
            self = .outlet(source: source, destination: destination, label: label)
        case "UIRuntimeOutletCollectionConnection":
            self = .outletCollection(source: source, destinations: destination, label: label)
        case "UIRuntimeEventConnection":
            let events = archive.number(entry.value("UIEventMask"))?.integer ?? 0
            self = .event(source: source, destination: destination, selector: label, events: UInt(truncatingIfNeeded: events))
        default:
            return nil
        }
    }
}

/// A value a nib sets on one of its objects by key path, as Interface
/// Builder's user-defined runtime attributes are kept.
public struct NibKeyValuePair: Equatable {
    /// The object the value is set on.
    public let object: Int
    /// The key path.
    public let keyPath: String
    /// The value, a number, string or another object of the nib.
    public let value: NibArchive.Value?

    /// Reads the pair at `index`; nil if it is not one.
    public init?(_ archive: NibArchive, at index: Int) {
        guard archive.objects.indices.contains(index) else { return nil }
        let entry = archive.objects[index]
        guard entry.className == "UINibKeyValuePair", let object = entry.reference("UIObject"),
              let keyPath = archive.string("UIKeyPath", of: entry) else { return nil }
        (self.object, self.keyPath, value) = (object, keyPath, entry.value("UIValue"))
    }
}

/// Finding compiled nibs on disk.
public enum NibFiles {
    /// The files a nib named `name` can be in a directory: the iPad
    /// variant, a flat nib, then the archives of a nib directory.
    public static func candidates(named name: String, in directory: String) -> [String] {
        let base = name.hasSuffix(".nib") ? String(name.dropLast(4)) : name
        let nib = "\(directory)/\(base).nib"
        return ["\(directory)/\(base)~ipad.nib", nib, "\(nib)/runtime.nib", "\(nib)/objects-13.0+.nib",
                "\(nib)/objects-11.0+.nib", "\(nib)/objects-8.0+.nib", "\(nib)/objects.nib"]
    }

    /// The nib named `name` in a directory.
    public static func load(named name: String, in directory: String) -> NibArchive? {
        for path in candidates(named: name, in: directory) {
            var isDirectory: ObjCBool = false
            guard FileManager.default.fileExists(atPath: path, isDirectory: &isDirectory), !isDirectory.boolValue,
                  let data = FileManager.default.contents(atPath: path), let archive = NibArchive([UInt8](data)) else { continue }
            return archive
        }
        return nil
    }

    /// The directories of a bundle's resources a nib or storyboard can be
    /// in: the resources, then the Base and English localizations.
    public static func directories(resources: String) -> [String] {
        [resources, resources + "/Base.lproj", resources + "/en.lproj", resources + "/English.lproj"]
    }
}

/// A compiled storyboard's Info.plist: the initial controller and the nib
/// of each controller identifier.
public struct StoryboardInfo {
    /// The identifier of the initial controller.
    public let entryPoint: String?
    /// The nib of each controller identifier.
    public let nibNames: [String: String]

    /// Reads the property list's dictionary.
    public init(_ plist: [String: Any]) {
        entryPoint = plist["UIStoryboardDesignatedEntryPointIdentifier"] as? String
        nibNames = plist["UIViewControllerIdentifiersToNibNames"] as? [String: String] ?? [:]
    }

    /// Reads `Info.plist` in a compiled storyboard directory.
    public init?(directory: String) {
        guard let data = FileManager.default.contents(atPath: directory + "/Info.plist"),
              let plist = try? PropertyListSerialization.propertyList(from: data, format: nil) as? [String: Any] else { return nil }
        self.init(plist)
    }

    /// The nib of a controller identifier; nil if the storyboard has no such controller.
    public func nibName(for identifier: String) -> String? { nibNames[identifier] }
}
