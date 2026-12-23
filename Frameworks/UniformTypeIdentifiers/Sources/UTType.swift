import Foundation
import UniformTypeIdentifiersPrivate

/// The types of this process: the system's, and those of the program's information property list.
private let database: TypeDatabase = {
    let database = TypeDatabase()
    database.declare(TypeRecord.declarations(in: Bundle.main.infoDictionary ?? [:]))
    return database
}()

/// The object of each declared type, so that a type has one object, as the constants do.
private final class TypeObjects: @unchecked Sendable {
    static let shared = TypeObjects()
    private let lock = NSLock()
    private var objects: [String: UTTypeReference] = [:]

    func object(_ record: TypeRecord) -> UTTypeReference {
        guard !record.isDynamic, database.type(record.identifier) != nil else { return UTTypeReference.make(record) }
        return lock.withLock {
            if let object = objects[record.identifier] { return object }
            let object = UTTypeReference.make(record)
            objects[record.identifier] = object
            return object
        }
    }
}

// What the factory methods of UTTypeFactories.m find. Swift takes such methods for initializers, which
// make a new object, so they are written in Objective-C.

/// The type with an identifier.
@_cdecl("UTTypeForIdentifier")
func typeForIdentifier(_ identifier: NSString, _ allowUndeclared: Bool) -> UTTypeReference? {
    database.type(identifier as String, allowUndeclared: allowUndeclared).map(TypeObjects.shared.object)
}

/// The type of one of the constants, the framework's or a program's.
@_cdecl("UTTypeForConstant")
func typeForConstant(_ identifier: NSString) -> UTTypeReference { TypeObjects.shared.object(database.constantType(identifier as String)) }

/// The preferred type for a tag. The conforming type is the identifier of one.
@_cdecl("UTTypeForTag")
func typeForTag(_ tag: NSString, _ tagClass: NSString, _ supertype: NSString?) -> UTTypeReference? {
    database.type(tag: tag as String, tagClass: tagClass as String, conformingTo: supertype as String?).map(TypeObjects.shared.object)
}

/// Holds a type's record: a class laid out for its interface can't hold a value of another module.
private final class RecordStorage: Sendable {
    let record: TypeRecord
    init(_ record: TypeRecord = TypeRecord(identifier: "")) { self.record = record }
}

@objc @implementation
extension UTTypeReference {
    @nonobjc private final var storage = RecordStorage()
    @nonobjc fileprivate final var record: TypeRecord {
        get { storage.record }
        set { storage = RecordStorage(newValue) }
    }

    override init() { super.init() }

    /// A new object. The interface marks `init` unavailable, so it is reached through NSObject.
    @nonobjc fileprivate static func make(_ record: TypeRecord) -> UTTypeReference {
        let object = unsafeDowncast((UTTypeReference.self as NSObject.Type).init(), to: UTTypeReference.self)
        object.record = record
        return object
    }

    // MARK: What a type says

    var identifier: String { record.identifier }
    var preferredFilenameExtension: String? { record.preferredFilenameExtension }
    var preferredMIMEType: String? { record.preferredMIMEType }
    var localizedDescription: String? { record.description }
    var version: NSNumber? { record.version.map { NSNumber(value: $0) } }
    var referenceURL: URL? { record.referenceURL.flatMap { URL(string: $0) } }
    @objc(dynamic) var isDynamic: Bool { @objc(isDynamic) get { record.isDynamic } }
    @objc(declared) var isDeclared: Bool { @objc(isDeclared) get { record.isDeclared } }
    @objc(publicType) var isPublicType: Bool { @objc(isPublicType) get { record.isPublic } }

    // MARK: NSObject

    open override func isEqual(_ object: Any?) -> Bool {
        guard let other = object as? UTTypeReference else { return false }
        return self === other || identifier.lowercased() == other.identifier.lowercased()
    }
    open override var hash: Int { identifier.lowercased().hashValue }
    open override var description: String { identifier }
    open override var debugDescription: String {
        "<\(NSStringFromClass(UTTypeReference.self)) \(Unmanaged.passUnretained(self).toOpaque())> \(record.debugSummary)"
    }

    // MARK: NSCopying and NSSecureCoding

    @objc(copyWithZone:)
    func copy(with zone: NSZone?) -> Any { self }

    class var supportsSecureCoding: Bool { true }

    /// The system's own archives also number its constants; it reads one without a number (-1) by its identifier.
    @objc(encodeWithCoder:)
    func encode(with coder: NSCoder) {
        coder.encode(identifier as NSString, forKey: "identifier")
        coder.encode(isDeclared as NSNumber, forKey: "declared")
        coder.encode(isDynamic as NSNumber, forKey: "dynamic")
        coder.encode(-1, forKey: "constantIndex")
    }

    required init?(coder: NSCoder) {
        guard let identifier = coder.decodeObject(of: NSString.self, forKey: "identifier"),
              let record = database.type(identifier as String) else { return nil }
        super.init()
        self.record = record
    }

    @objc(awakeAfterUsingCoder:)
    open override func awakeAfter(using coder: NSCoder) -> Any? { TypeObjects.shared.object(record) }
}

@objc(Conformance) @implementation
extension UTTypeReference {
    @objc(conformsToType:)
    func conforms(to type: UTTypeReference) -> Bool { database.conforms(record, to: type.identifier) }

    @objc(isSupertypeOfType:)
    func isSupertype(of type: UTTypeReference) -> Bool { database.isSubtype(type.record, of: identifier) }

    @objc(isSubtypeOfType:)
    func isSubtype(of type: UTTypeReference) -> Bool { database.isSubtype(record, of: type.identifier) }

    var supertypes: Set<UTTypeReference> { Set(database.supertypes(of: record).map(TypeObjects.shared.object)) }
}

@objc(UTTagSpecification) @implementation
extension UTTypeReference {
    @objc(typesWithTag:tagClass:conformingToType:)
    class func types(withTag tag: String, tagClass: String, conformingTo supertype: UTTypeReference?) -> [UTTypeReference] {
        database.types(tag: tag, tagClass: tagClass, conformingTo: supertype?.identifier).map(TypeObjects.shared.object)
    }

    var tags: [String: [String]] { record.tags }
}

extension UTTypeReference {
    /// The extension to add to a name for a file of this type.
    @nonobjc func extensionToAppend(to name: String) -> String? { database.extensionToAppend(to: name, for: record) }
}
