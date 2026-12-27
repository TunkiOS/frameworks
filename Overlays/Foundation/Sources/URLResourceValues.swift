// File URLs' resource values: what NSURL reads and sets, under Swift names and
// types. A symbolic link has values of its own, not those of what it leads to.

/// Values of a file URL's resource: those that were read, or those to set.
public struct URLResourceValues {
    var _values: [URLResourceKey: Any]
    var _keys: Set<URLResourceKey>

    /// Initializes an empty set of values, to set.
    public init() {
        _values = [:]
        _keys = []
    }

    init(keys: Set<URLResourceKey>, values: [URLResourceKey: Any]) {
        _values = values
        _keys = keys
    }

    func value<T>(_ key: URLResourceKey) -> T? {
        _values[key] as? T
    }

    private mutating func set(_ key: URLResourceKey, _ value: Any?) {
        _keys.insert(key)
        _values[key] = value
    }

    /// All the values read or set, by key.
    public var allValues: [URLResourceKey: Any] { _values }

    /// The resource name provided by the file system.
    public var name: String? {
        get { value(.nameKey) }
        set { set(.nameKey, newValue) }
    }

    /// True if the resource is a regular file.
    public var isRegularFile: Bool? { value(.isRegularFileKey) }

    /// True if the resource is a directory.
    public var isDirectory: Bool? { value(.isDirectoryKey) }

    /// True if the resource is a symbolic link.
    public var isSymbolicLink: Bool? { value(.isSymbolicLinkKey) }

    /// True if the resource is normally not displayed to users.
    public var isHidden: Bool? {
        get { value(.isHiddenKey) }
        set { set(.isHiddenKey, newValue) }
    }

    /// The date the resource was created.
    public var creationDate: Date? { value(.creationDateKey) }

    /// The date the resource was last accessed.
    public var contentAccessDate: Date? { value(.contentAccessDateKey) }

    /// The time the resource content was last modified.
    public var contentModificationDate: Date? { value(.contentModificationDateKey) }

    /// True if the resource is a directory the system treats as one item.
    public var isPackage: Bool? { value(.isPackageKey) }

    /// True if the resource is an application.
    public var isApplication: Bool? { value(.isApplicationKey) }

    /// True if the resource is an alias file or a symbolic link.
    public var isAliasFile: Bool? { value(.isAliasFileKey) }

    /// True if the resource is the root of a volume.
    public var isVolume: Bool? { value(.isVolumeKey) }

    /// The name shown to users.
    public var localizedName: String? { value(.localizedNameKey) }

    /// The number of hard links to the file; 1 for a directory.
    public var linkCount: Int? { value(.linkCountKey) }

    /// The file's uniform type identifier.
    public var typeIdentifier: String? { value(.typeIdentifierKey) }

    /// The date the resource's attributes last changed.
    public var attributeModificationDate: Date? { value(.attributeModificationDateKey) }

    /// A number that files with the same content share while it is stored once.
    public var fileContentIdentifier: Int64? { value(.fileContentIdentifierKey) }

    /// What tells the file from others until the system restarts, to compare
    /// with `isEqual(_:)`.
    public var fileResourceIdentifier: (any NSCopying & NSSecureCoding & NSObjectProtocol)? {
        value(.fileResourceIdentifierKey)
    }

    /// Whether the file's extension is left out of its localized name.
    public var hasHiddenExtension: Bool? {
        get { value(.hasHiddenExtensionKey) }
        set { set(.hasHiddenExtensionKey, newValue) }
    }

    /// Whether the user may not change the resource.
    public var isUserImmutable: Bool? {
        get { value(.isUserImmutableKey) }
        set { set(.isUserImmutableKey, newValue) }
    }

    /// When the resource was added to its directory.
    public var addedToDirectoryDate: Date? { value(.addedToDirectoryDateKey) }

    /// True if the resource should be excluded from backups.
    public var isExcludedFromBackup: Bool? {
        get { value(.isExcludedFromBackupKey) }
        set { set(.isExcludedFromBackupKey, newValue) }
    }

    /// True if this process may read the resource.
    public var isReadable: Bool? { value(.isReadableKey) }

    /// True if this process may write the resource.
    public var isWritable: Bool? { value(.isWritableKey) }

    /// The file's size in bytes.
    public var fileSize: Int? { value(.fileSizeKey) }

    /// The size the file takes on disk, in bytes.
    public var fileAllocatedSize: Int? { value(.fileAllocatedSizeKey) }

    /// The size the file takes on disk with its other forks, in bytes.
    public var totalFileAllocatedSize: Int? { value(.totalFileAllocatedSizeKey) }

    /// The file's size with its other forks, in bytes.
    public var totalFileSize: Int? { value(.totalFileSizeKey) }

    /// The resource's path.
    public var path: String? { value(.pathKey) }

    /// The path as the file system has it, without symbolic links before the
    /// last name.
    public var canonicalPath: String? { value(.canonicalPathKey) }

    /// The bytes free on the volume the file is on.
    public var volumeAvailableCapacity: Int? { value(.volumeAvailableCapacityKey) }

    /// The bytes that can be made free there for what the user asked for.
    public var volumeAvailableCapacityForImportantUsage: Int64? { value(.volumeAvailableCapacityForImportantUsageKey) }

    /// The volume's size in bytes.
    public var volumeTotalCapacity: Int? { value(.volumeTotalCapacityKey) }
}

extension URLResourceValues: @unchecked Sendable {}

extension URL {
    /// Whether the file can be reached; throws what stands in the way. A
    /// symbolic link can be, wherever it leads.
    public func checkResourceIsReachable() throws -> Bool {
        var error: NSError?
        guard (self as NSURL).checkResourceIsReachableAndReturnError(&error) else {
            throw error ?? CocoaError(.fileReadUnknown, userInfo: [NSURLErrorKey: self])
        }
        return true
    }

    /// Sets the values that were given to `values`. A new name renames the
    /// file; this URL stays that of the old name.
    public mutating func setResourceValues(_ values: URLResourceValues) throws {
        try (self as NSURL).setResourceValues(values._values)
    }

    /// Returns the resource values for the given keys, read from the file.
    public func resourceValues(forKeys keys: Set<URLResourceKey>) throws -> URLResourceValues {
        URLResourceValues(keys: keys, values: try (self as NSURL).resourceValues(forKeys: Array(keys)))
    }
}
