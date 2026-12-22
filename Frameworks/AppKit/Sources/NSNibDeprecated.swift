#if os(macOS)
import AppKitPrivate
import Foundation

@objc(NSDeprecated) @implementation
extension NSNib {
    /// The same as instantiating with the owner.
    @objc(instantiateNibWithOwner:topLevelObjects:)
    func instantiateNib(withOwner owner: Any!, topLevel topLevelObjects: AutoreleasingUnsafeMutablePointer<NSArray?>!) -> Bool {
        instantiate(withOwner: owner, topLevelObjects: topLevelObjects)
    }

}

/// The entry NSNibURLLoading.m uses for instantiateNibWithExternalNameTable:.
extension NSNib {
    @objc(_appKitInstantiateWithExternalNameTable:) func _appKitInstantiate(externalNameTable: NSDictionary?) -> Bool {
        guard let source = olderLoadingSource else { return false }
        return loadOlderNib(source.archive, table: externalNameTable, bundle: source.bundle, directory: source.directory)
    }
}

/// Makes a nib's objects for the older loading messages: the table's
/// "NSOwner" is File's Owner, its other entries are outside objects by
/// name, and the top-level objects are added to its "NSTopLevelObjects"
/// array when it has one, or kept for the program's life.
private func loadOlderNib(_ archive: NibArchive, table: NSDictionary?, bundle: Bundle?, directory: String?) -> Bool {
    var external: [String: AnyObject] = [:]
    for (key, value) in table ?? [:] {
        guard let key = key as? String, key != NSNibOwner, key != NSNibTopLevelObjects else { continue }
        external[key] = value as AnyObject
    }
    let owner = table?[NSNibOwner] as AnyObject?
    guard let objects = NibLoader.instantiate(archive, owner: owner, external: external, bundle: bundle, directory: directory) else { return false }
    if let topLevel = table?[NSNibTopLevelObjects] as? NSMutableArray {
        topLevel.addObjects(from: objects)
    } else {
        NibLoader.kept += objects
    }
    return true
}

/// The nib at a path: a nib file, or a nib folder holding one.
private func olderNibArchive(atPath path: String) -> NibArchive? {
    for candidate in [path, path + "/keyedobjects.nib", path + "/objects.nib"] {
        var isDirectory: ObjCBool = false
        guard FileManager.default.fileExists(atPath: candidate, isDirectory: &isDirectory), !isDirectory.boolValue,
              let data = FileManager.default.contents(atPath: candidate) else { continue }
        if let archive = NibArchive([UInt8](data)) { return archive }
    }
    return nil
}

@objc(NSNibLoadingDeprecated) @implementation
extension Bundle {
    /// Makes the objects of the nib at the path.
    @objc(loadNibFile:externalNameTable:withZone:)
    class func loadNibFile(_ fileName: String!, externalNameTable context: [AnyHashable: Any]!, with zone: NSZone!) -> Bool {
        guard let fileName, !fileName.isEmpty, let archive = olderNibArchive(atPath: fileName) else { return false }
        let directory = (fileName as NSString).deletingLastPathComponent
        return loadOlderNib(archive, table: context as NSDictionary?, bundle: nil, directory: directory)
    }

    /// Makes the objects of the nib of that name in the owner's bundle, else the main bundle.
    @objc(loadNibNamed:owner:)
    class func loadNibNamed(_ nibName: String!, owner: Any!) -> Bool {
        guard let nibName else { return false }
        let ownerObject = owner as AnyObject?
        let ownerBundle = ownerObject.map { Bundle(for: type(of: $0)) }
        guard let found = ownerBundle.flatMap({ NibLoader.find(nibName, bundle: $0) }) ?? NibLoader.find(nibName, bundle: nil) else { return false }
        let table: NSDictionary? = ownerObject.map { [NSNibOwner: $0] }
        return loadOlderNib(found.archive, table: table, bundle: ownerBundle, directory: found.directory)
    }

    /// Makes the objects of the bundle's nib of that name, or of the nib at an absolute path.
    @objc(loadNibFile:externalNameTable:withZone:)
    func loadNibFile(_ fileName: String!, externalNameTable context: [AnyHashable: Any]!, with zone: NSZone!) -> Bool {
        guard let fileName, !fileName.isEmpty else { return false }
        if !fileName.hasPrefix("/"), let found = NibLoader.find(fileName, bundle: self) {
            return loadOlderNib(found.archive, table: context as NSDictionary?, bundle: self, directory: found.directory)
        }
        return Bundle.loadNibFile(fileName, externalNameTable: context, with: zone)
    }
}
#endif
