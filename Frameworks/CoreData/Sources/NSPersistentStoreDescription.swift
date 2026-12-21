import Foundation

@objc @implementation
extension NSPersistentStoreDescription {
    @nonobjc final private var storedType: String = "SQLite"
    @nonobjc final private var storedConfiguration: String?
    @nonobjc final private var storedURL: NSURL?
    // QUIRK: a new description's options hold exactly the two migration flags, both on. Observed on
    // macOS 27 by printing `options` of +persistentStoreDescriptionWithURL:; pinned by the
    // "container" block of Tests/main.swift.
    @nonobjc final private var storedOptions: [String : NSObject] = [
        "NSMigratePersistentStoresAutomaticallyOption": NSNumber(value: true),
        "NSInferMappingModelAutomaticallyOption": NSNumber(value: true),
    ]
    @nonobjc final private var storedTimeout: TimeInterval = 240
    @nonobjc final private var storedPragmas: [String : NSObject] = [:]
    @nonobjc final private var storedAddsAsynchronously = false

    /// Sets a flag kept as a boolean option.
    @nonobjc final private func setFlag(_ value: Bool, forOption key: String) {
        storedOptions[key] = NSNumber(value: value)
    }

    /// Reads a flag kept as a boolean option; false when absent.
    @nonobjc final private func flag(forOption key: String) -> Bool {
        (storedOptions[key] as? NSNumber)?.boolValue ?? false
    }

    /// The store type's name; SQLite by default.
    @objc(type)
    var type: String {
        get { storedType }
        set { storedType = newValue }
    }

    /// The model configuration the store holds, or nil for the default one.
    @objc(configuration)
    var configuration: String? {
        get { storedConfiguration }
        set { storedConfiguration = newValue }
    }

    /// Where the store lives.
    @objc(URL)
    var url: URL? {
        get { storedURL as URL? }
        set { storedURL = newValue as NSURL? }
    }

    /// The options the store is opened with.
    @objc(options)
    var options: [String : NSObject] { storedOptions }

    /// Sets the option, or removes it when the value is nil.
    @objc(setOption:forKey:)
    func setOption(_ option: NSObject?, forKey key: String) {
        storedOptions[key] = option
    }

    /// Whether the store is opened read-only; kept as the read-only option.
    @objc(readOnly)
    var isReadOnly: Bool {
        @objc(isReadOnly) get { flag(forOption: "NSReadOnlyPersistentStoreOption") }
        set { setFlag(newValue, forOption: "NSReadOnlyPersistentStoreOption") }
    }

    /// Seconds to wait for the store's lock; 240 by default.
    // QUIRK: the default timeout is 240 seconds. Observed on macOS 27 by reading `timeout` of a new
    // description; pinned by the "container" block of Tests/main.swift.
    @objc(timeout)
    var timeout: TimeInterval {
        get { storedTimeout }
        set { storedTimeout = newValue }
    }

    /// The SQLite pragmas set when the store opens.
    @objc(sqlitePragmas)
    var sqlitePragmas: [String : NSObject] { storedPragmas }

    /// Sets the pragma, or removes it when the value is nil.
    @objc(setValue:forPragmaNamed:)
    func setValue(_ value: NSObject?, forPragmaNamed name: String) {
        storedPragmas[name] = value
    }

    /// Whether the store is added in the background; false by default.
    @objc(shouldAddStoreAsynchronously)
    var shouldAddStoreAsynchronously: Bool {
        get { storedAddsAsynchronously }
        set { storedAddsAsynchronously = newValue }
    }

    /// Whether an older store is migrated when added; kept as the migration option.
    @objc(shouldMigrateStoreAutomatically)
    var shouldMigrateStoreAutomatically: Bool {
        get { flag(forOption: "NSMigratePersistentStoresAutomaticallyOption") }
        set { setFlag(newValue, forOption: "NSMigratePersistentStoresAutomaticallyOption") }
    }

    /// Whether a mapping model is inferred when none is found; kept as the inference option.
    @objc(shouldInferMappingModelAutomatically)
    var shouldInferMappingModelAutomatically: Bool {
        get { flag(forOption: "NSInferMappingModelAutomaticallyOption") }
        set { setFlag(newValue, forOption: "NSInferMappingModelAutomaticallyOption") }
    }

    /// Makes a description of a store at the location, with the default settings.
    @objc(initWithURL:)
    init(url: URL) {
        storedURL = url as NSURL
        super.init()
    }

    /// Makes a description with the default settings at /dev/null.
    // QUIRK: a description made with -init (or +new) has the URL file:///dev/null. Observed on
    // macOS 27 by reading URL of `[NSPersistentStoreDescription new]`; pinned by the "container"
    // block of Tests/main.swift.
    @objc(init)
    override convenience init() {
        self.init(url: URL(fileURLWithPath: "/dev/null"))
    }

    /// A description with the same settings.
    @objc(copyWithZone:)
    func copy(with zone: NSZone? = nil) -> Any {
        let copy = NSPersistentStoreDescription(url: (storedURL as URL?) ?? URL(fileURLWithPath: "/dev/null"))
        copy.storedURL = storedURL
        copy.storedType = storedType
        copy.storedConfiguration = storedConfiguration
        copy.storedOptions = storedOptions
        copy.storedTimeout = storedTimeout
        copy.storedPragmas = storedPragmas
        copy.storedAddsAsynchronously = storedAddsAsynchronously
        return copy
    }
}
