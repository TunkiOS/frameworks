import Foundation
import UIKitPrivate

// A nib in memory, and the loading messages UIKit adds to NSBundle and
// NSObject. The archive is read when the nib is made; each instantiation
// makes fresh objects from it (NibLoading.swift).

/// A nib's archive, or what to report when it has none.
final class NibRecord {
    var archive: NibArchive?
    var bundle: Bundle?
    var directory: String?
    /// The name the nib was asked for by, when it was not found.
    var missingName: String?
    /// The bytes the nib was made from, to archive it again.
    var data: Data?
}

@objc @implementation
extension UINib {
    @nonobjc final let record = NibRecord()

    @objc(nibWithNibName:bundle:) class func nib(nibName name: String, bundle bundleOrNil: Bundle?) -> UINib {
        let nib = UINib()
        let bundle = bundleOrNil ?? .main
        nib.record.bundle = bundle
        if let found = NibLoader.find(name, bundle: bundle) {
            nib.record.archive = found.archive
            nib.record.directory = found.directory
        } else {
            nib.record.missingName = name
        }
        return nib
    }

    @objc(nibWithData:bundle:) class func nib(data: Data, bundle bundleOrNil: Bundle?) -> UINib {
        let nib = UINib()
        let bundle = bundleOrNil ?? .main
        nib.record.archive = NibArchive([UInt8](data))
        nib.record.data = data
        nib.record.bundle = bundle
        nib.record.directory = bundle.resourcePath
        return nib
    }

    /// QUIRK: a nib that was not found, or whose bytes are no nib, is still
    /// made; instantiating it raises NSInternalInconsistencyException,
    /// naming the bundle and nib when it was not found and with no reason
    /// when it could not be read. Observed on Mac Catalyst 27.0, pinned by
    /// the nib checks in Tests/NibTests.swift and by `nibMessages`.
    @objc(instantiateWithOwner:options:)
    func instantiate(withOwner ownerOrNil: Any?, options optionsOrNil: [UINib.OptionsKey: Any]? = nil) -> [Any] {
        guard let archive = record.archive,
              let objects = NibLoader.instantiate(archive, owner: ownerOrNil as AnyObject?,
                                                  external: UINib.externalObjects(optionsOrNil),
                                                  bundle: record.bundle, directory: record.directory) else {
            let reason = record.missingName.map { NibMessages.missingNib(name: $0, bundle: record.bundle?.description ?? "(null)") }
            NSException(name: .internalInconsistencyException, reason: reason, userInfo: nil).raise()
            return []
        }
        return objects
    }
}

extension UINib {
    /// The Swift initializer for `+nibWithNibName:bundle:`.
    public convenience init(nibName name: String, bundle bundleOrNil: Bundle?) {
        self.init()
        let made = UINib.nib(nibName: name, bundle: bundleOrNil)
        record.archive = made.record.archive
        (record.bundle, record.directory, record.missingName) = (made.record.bundle, made.record.directory, made.record.missingName)
    }

    /// The Swift initializer for `+nibWithData:bundle:`.
    public convenience init(data: Data, bundle bundleOrNil: Bundle?) {
        self.init()
        let made = UINib.nib(data: data, bundle: bundleOrNil)
        record.archive = made.record.archive
        (record.bundle, record.directory, record.data) = (made.record.bundle, made.record.directory, made.record.data)
    }

    /// The objects the options pass in for placeholders, by identifier.
    @nonobjc static func externalObjects(_ options: [UINib.OptionsKey: Any]?) -> [String: AnyObject] {
        guard let objects = options?[.externalObjects] as? [String: Any] else { return [:] }
        return objects.mapValues { $0 as AnyObject }
    }
}

@objc(UINibLoadingAdditions) @implementation
extension Bundle {
    @objc(loadNibNamed:owner:options:)
    func loadNibNamed(_ name: String, owner: Any?, options: [UINib.OptionsKey: Any]? = nil) -> [Any]? {
        UINib.nib(nibName: name, bundle: self).instantiate(withOwner: owner, options: options)
    }
}
