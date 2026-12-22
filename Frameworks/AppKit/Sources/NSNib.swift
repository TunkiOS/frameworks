#if os(macOS)
import AppKitPrivate
import Foundation

// A nib in memory, and the loading messages AppKit adds to NSBundle and
// NSObject. The archive is read when the nib is made; each instantiation
// makes fresh objects from it (NibLoading.swift).

@objc @implementation
extension NSNib {
    private final var nibArchive: NibBox<NibArchive>?
    private var nibBytes: Data?
    private var nibBundle: Bundle?
    private var nibDirectory: String?

    /// Reads the nib of that name from the bundle's resources and their
    /// Base and English localizations; nil if it is not there.
    @objc(initWithNibNamed:bundle:) init?(nibNamed nibName: NSNib.Name, bundle: Bundle?) {
        guard let found = NibLoader.find(nibName, bundle: bundle) else { return nil }
        nibArchive = NibBox(found.archive)
        nibBundle = bundle ?? .main
        nibDirectory = found.directory
        super.init()
    }

    /// Holds the nib's bytes; the resources it names are looked for in the bundle.
    @objc(initWithNibData:bundle:) init(nibData: Data, bundle: Bundle?) {
        nibBytes = nibData
        nibArchive = NibArchive([UInt8](nibData)).map(NibBox.init)
        nibBundle = bundle ?? .main
        nibDirectory = (bundle ?? .main).resourcePath
        super.init()
    }

    /// Reads a nib kept in an archive under "NSNibFileData".
    @objc(initWithCoder:) public required init?(coder: NSCoder) {
        guard let data = coder.decodeObject(forKey: "NSNibFileData") as? Data else { return nil }
        nibBytes = data
        nibArchive = NibArchive([UInt8](data)).map(NibBox.init)
        let decoder = coder as? NibDecoder
        nibBundle = decoder?.bundle ?? .main
        nibDirectory = decoder?.directory ?? Bundle.main.resourcePath
        super.init()
    }

    /// Writes the nib's bytes under "NSNibFileData", when it was made from bytes.
    @objc(encodeWithCoder:) func encode(with coder: NSCoder) {
        if let nibBytes { coder.encode(nibBytes, forKey: "NSNibFileData") }
    }

    /// Makes the nib's objects with the owner as File's Owner. The
    /// top-level objects are returned through the pointer, or kept for the
    /// program's life when there is no pointer.
    @objc(instantiateWithOwner:topLevelObjects:)
    func instantiate(withOwner owner: Any?, topLevelObjects: AutoreleasingUnsafeMutablePointer<NSArray?>?) -> Bool {
        guard let nibArchive,
              let objects = NibLoader.instantiate(nibArchive.value, owner: owner as AnyObject?, bundle: nibBundle, directory: nibDirectory)
        else { return false }
        if let topLevelObjects {
            topLevelObjects.pointee = objects as NSArray
        } else {
            NibLoader.kept += objects
        }
        return true
    }

    /// The archive read, and the bundle and folder its resources are looked for in.
    @nonobjc final var olderLoadingSource: (archive: NibArchive, bundle: Bundle?, directory: String?)? {
        nibArchive.map { ($0.value, nibBundle, nibDirectory) }
    }
}

@objc(NSNibLoading) @implementation
extension Bundle {
    /// Makes the objects of the bundle's nib of that name with the owner as
    /// File's Owner; no if there is no such nib.
    @objc(loadNibNamed:owner:topLevelObjects:)
    func loadNibNamed(_ nibName: NSNib.Name, owner: Any?, topLevelObjects: AutoreleasingUnsafeMutablePointer<NSArray?>?) -> Bool {
        guard let nib = NSNib(nibNamed: nibName, bundle: self) else { return false }
        return nib.instantiate(withOwner: owner, topLevelObjects: topLevelObjects)
    }
}
#endif
