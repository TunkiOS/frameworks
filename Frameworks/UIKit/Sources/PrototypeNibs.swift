import Foundation

// The prototype cells, headers and footers designed inside a table or collection view of a storyboard: the view's
// archive holds a nib for each, by reuse identifier, and the objects outside it that its connections name. The keys
// were recorded on Mac Catalyst 27.0 by decoding the views from coders that note the keys they are asked for, and what
// they mean by dequeuing with nibs given under each; runPrototypeNibTests pins them.

/// The prototype nibs of one sort in a view's archive.
struct PrototypeNibs {
    /// The nibs by reuse identifier; a supplementary view's by its kind and identifier.
    var nibs: [String: UINib] = [:]
    /// The objects outside each nib, by the names the nib gives them.
    var external: [String: [String: Any]] = [:]

    init() {}

    init(_ coder: NSCoder, _ key: String, external externalKey: String) {
        nibs = coder.decoded(key, as: [String: UINib].self) ?? [:]
        external = coder.decoded(externalKey, as: [String: [String: Any]].self) ?? [:]
    }

    /// The kind and reuse identifier of a supplementary view's name, which has a slash between them.
    static func supplementaryKey(_ name: String) -> ReuseKey? {
        guard let slash = name.firstIndex(of: "/") else { return nil }
        return ReuseKey(kind: String(name[..<slash]), identifier: String(name[name.index(after: slash)...]))
    }

    /// The options that give a nib the objects outside it.
    func options(_ name: String) -> [UINib.OptionsKey: Any]? { external[name].map { [.externalObjects: $0] } }
}

extension UINib {
    /// Reads a nib kept inside another archive. Its bundle is the one the enclosing nib is from.
    @objc(initWithCoder:) convenience init?(_archivedIn coder: NSCoder) {
        self.init()
        guard let data = coder.decoded("archiveData", as: Data.self) else { return nil }
        let bundle = (coder as? NibDecoder)?.bundle ?? .main
        let made = UINib.nib(data: data, bundle: bundle)
        (record.archive, record.bundle) = (made.record.archive, bundle)
        record.directory = (coder as? NibDecoder)?.directory ?? made.record.directory
        record.data = data
    }

    /// Writes the nib's bytes.
    @objc(encodeWithCoder:) func _encode(with coder: NSCoder) {
        coder.encodeIfPresent(record.data, forKey: "archiveData")
    }
}
