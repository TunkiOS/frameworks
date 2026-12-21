import Foundation

/// One kind of document an application declares in its information
/// property list: an entry of `CFBundleDocumentTypes`.
public struct DocumentType: Equatable, Sendable {
    /// The entry's name (`CFBundleTypeName`).
    public var name: String
    /// The uniform type identifiers of the kind (`LSItemContentTypes`).
    public var contentTypes: [String]
    /// The filename extensions of the kind (`CFBundleTypeExtensions`).
    public var extensions: [String]
    /// The name of the document class that handles it (`NSDocumentClass`).
    public var className: String?
    /// What the application does with it (`CFBundleTypeRole`): Editor, Viewer, Shell or None.
    public var role: String
    /// Whether a folder of this kind is treated as one file (`LSTypeIsPackage`).
    public var isPackage: Bool

    /// Makes a document type from its parts.
    public init(name: String, contentTypes: [String] = [], extensions: [String] = [], className: String? = nil,
                role: String = "Editor", isPackage: Bool = false) {
        self.name = name
        self.contentTypes = contentTypes
        self.extensions = extensions
        self.className = className
        self.role = role
        self.isPackage = isPackage
    }

    /// Makes a document type from an entry of the property list; nil when
    /// the entry names neither a type nor content types.
    public init?(entry: [String: Any]) {
        let strings = { (key: String) -> [String] in (entry[key] as? [Any] ?? []).compactMap { $0 as? String }.filter { !$0.isEmpty } }
        let name = entry["CFBundleTypeName"] as? String ?? ""
        let contentTypes = strings("LSItemContentTypes")
        guard !name.isEmpty || !contentTypes.isEmpty else { return nil }
        let className = (entry["NSDocumentClass"] as? String).flatMap { $0.isEmpty ? nil : $0 }
        let role = (entry["CFBundleTypeRole"] as? String).flatMap { $0.isEmpty ? nil : $0 } ?? "Editor"
        let package = (entry["LSTypeIsPackage"] as? NSNumber)?.boolValue ?? (entry["LSTypeIsPackage"] as? Bool ?? false)
        self.init(name: name, contentTypes: contentTypes, extensions: strings("CFBundleTypeExtensions"),
                  className: className, role: role, isPackage: package)
    }

    /// The name documents of this kind are given: the first content type, else the entry's name.
    public var identifier: String { contentTypes.first ?? name }

    /// Every name the kind answers to.
    public var names: [String] { contentTypes.isEmpty ? [name] : contentTypes }

    /// Whether the application can write documents of this kind.
    public var isWritable: Bool { role == "Editor" }

    /// Whether a type name is this kind's name or one of its content types.
    public func matches(_ type: String) -> Bool { type == name || contentTypes.contains(type) }

    /// Whether a filename extension is one of the kind's, compared without case.
    public func hasExtension(_ pathExtension: String) -> Bool {
        let lowered = pathExtension.lowercased()
        return extensions.contains { $0 == "*" || $0.lowercased() == lowered }
    }
}

/// The document types of an application, in the order it declares them.
public struct DocumentTypeList: Sendable {
    /// The types.
    public var types: [DocumentType]

    /// Makes a list of types.
    public init(types: [DocumentType]) { self.types = types }

    /// The types an information property list declares.
    public init(infoDictionary: [String: Any]?) {
        let entries = infoDictionary?["CFBundleDocumentTypes"] as? [Any] ?? []
        types = entries.compactMap { ($0 as? [String: Any]).flatMap(DocumentType.init(entry:)) }
    }

    /// The types handled by a document class.
    public func types(ofClass className: String) -> [DocumentType] { types.filter { $0.className == className } }

    /// The names of the types a document class reads.
    public func readableTypes(ofClass className: String) -> [String] { types(ofClass: className).flatMap(\.names) }

    /// The names of the types a document class writes: those it edits.
    public func writableTypes(ofClass className: String) -> [String] {
        types(ofClass: className).filter(\.isWritable).flatMap(\.names)
    }

    /// The type new documents are of: the first one the application edits that has a class.
    public var defaultType: String? { types.first { $0.isWritable && $0.className != nil }?.identifier }

    /// The document classes named, each once, in order.
    public var classNames: [String] {
        var seen: [String] = []
        for case let name? in types.map(\.className) where !seen.contains(name) { seen.append(name) }
        return seen
    }

    /// The type a name stands for.
    public func type(named name: String) -> DocumentType? { types.first { $0.matches(name) } }

    /// The type of a file by its extension. When a regular file and a
    /// package share an extension, `isDirectory` picks between them.
    public func type(forExtension pathExtension: String, isDirectory: Bool? = nil) -> DocumentType? {
        let matches = types.filter { $0.hasExtension(pathExtension) && !$0.extensions.contains("*") }
        if let isDirectory, let exact = matches.first(where: { $0.isPackage == isDirectory }) { return exact }
        return matches.first ?? types.first { $0.extensions.contains("*") }
    }

    /// The extensions of the type a name stands for.
    public func extensions(forType name: String) -> [String] { type(named: name)?.extensions ?? [] }
}

/// How many changes a document has had since it was saved and since it was
/// autosaved. A change that is undone counts back, so undoing past a save
/// leaves the document edited again.
public struct DocumentChangeCount: Equatable, Sendable {
    /// The kinds of change, as `NSDocumentChangeType` numbers them.
    public enum Change: UInt, Sendable {
        /// A change was made.
        case done = 0
        /// A change was undone.
        case undone = 1
        /// The document was saved.
        case cleared = 2
        /// The document took other contents, as by reverting to a version.
        case readOtherContents = 3
        /// The document was autosaved.
        case autosaved = 4
        /// A change was redone.
        case redone = 5
    }

    /// The flag that marks a change as one that may be thrown away.
    public static let discardableFlag: UInt = 256

    /// Changes since the last save, counting undone ones back.
    public private(set) var sinceSave = 0
    /// The count when the document was last autosaved.
    public private(set) var atAutosave = 0
    /// Whether the document took contents other than those saved.
    public private(set) var otherContents = false

    /// Makes a count with no changes.
    public init() {}

    /// Whether the document has changes that are not saved.
    public var isEdited: Bool { sinceSave != 0 || otherContents }

    /// Whether the document has changes that are not autosaved.
    public var hasUnautosavedChanges: Bool { sinceSave != atAutosave }

    /// Counts a change given as `NSDocumentChangeType`'s number, with or
    /// without the discardable flag.
    public mutating func apply(_ raw: UInt) {
        guard let change = Change(rawValue: raw & ~Self.discardableFlag) else { return }
        switch change {
        case .done, .redone: sinceSave += 1
        case .undone: sinceSave -= 1
        case .cleared: self = DocumentChangeCount()
        case .readOtherContents: otherContents = true
        case .autosaved: atAutosave = sinceSave
        }
    }
}

/// The documents opened most recently, newest first, at most so many.
public struct RecentDocumentList<Item: Equatable> {
    /// The documents.
    public private(set) var items: [Item] = []
    /// How many are kept.
    public var maximumCount: Int

    /// Makes an empty list that keeps at most `maximumCount`.
    public init(maximumCount: Int) { self.maximumCount = maximumCount }

    /// Puts a document first, taking it from where it was, and drops the oldest past the maximum.
    public mutating func note(_ item: Item) {
        items.removeAll { $0 == item }
        items.insert(item, at: 0)
        if items.count > maximumCount { items.removeLast(items.count - max(maximumCount, 0)) }
    }

    /// Forgets every document.
    public mutating func clear() { items = [] }
}
