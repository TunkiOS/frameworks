// What a file URL's resource values say of the volume the file is on. All are read through NSURL.

extension URLResourceValues {
    /// The root directory of the volume the file is on.
    public var volume: URL? { value(.volumeURLKey) }

    /// The volume's name.
    public var volumeName: String? { value(.volumeNameKey) }

    /// The volume's name as it is shown to people.
    public var volumeLocalizedName: String? { value(.volumeLocalizedNameKey) }

    /// The kind of file system, in words for people.
    public var volumeLocalizedFormatDescription: String? { value(.volumeLocalizedFormatDescriptionKey) }

    /// The file system's short name, as `apfs`.
    @available(macOS 13.3, iOS 16.4, watchOS 9.4, tvOS 16.4, *)
    public var volumeTypeName: String? { value(.volumeTypeNameKey) }

    /// The variant of the file system.
    @available(macOS 13.3, iOS 16.4, watchOS 9.4, tvOS 16.4, *)
    public var volumeSubtype: Int? { value(.volumeSubtypeKey) }

    /// What the volume was mounted from, as a device's path.
    @available(macOS 13.3, iOS 16.4, watchOS 9.4, tvOS 16.4, *)
    public var volumeMountFromLocation: String? { value(.volumeMountFromLocationKey) }

    /// The volume's own identifier, if it has one.
    public var volumeUUIDString: String? { value(.volumeUUIDStringKey) }

    /// When the volume was made.
    public var volumeCreationDate: Date? { value(.volumeCreationDateKey) }

    /// Where to mount a network volume from again.
    public var volumeURLForRemounting: URL? { value(.volumeURLForRemountingKey) }

    /// How many files and directories the volume holds.
    public var volumeResourceCount: Int? { value(.volumeResourceCountKey) }

    /// The bytes the largest file can have.
    public var volumeMaximumFileSize: Int? { value(.volumeMaximumFileSizeKey) }

    /// The bytes that may be used for what can be done without.
    @available(macOS 10.13, iOS 11.0, *)
    @available(watchOS, unavailable)
    @available(tvOS, unavailable)
    public var volumeAvailableCapacityForOpportunisticUsage: Int64? { value(.volumeAvailableCapacityForOpportunisticUsageKey) }

    /// Whether the volume is on a device of this computer.
    public var volumeIsLocal: Bool? { value(.volumeIsLocalKey) }

    /// Whether its device is inside the computer.
    public var volumeIsInternal: Bool? { value(.volumeIsInternalKey) }

    /// Whether the medium comes out of its device.
    public var volumeIsRemovable: Bool? { value(.volumeIsRemovableKey) }

    /// Whether software can eject the medium.
    public var volumeIsEjectable: Bool? { value(.volumeIsEjectableKey) }

    /// Whether nothing can be written to it.
    public var volumeIsReadOnly: Bool? { value(.volumeIsReadOnlyKey) }

    /// Whether it is to be shown to people.
    public var volumeIsBrowsable: Bool? { value(.volumeIsBrowsableKey) }

    /// Whether it was mounted when it was first used.
    public var volumeIsAutomounted: Bool? { value(.volumeIsAutomountedKey) }

    /// Whether the system started from it.
    @available(macOS 10.12, iOS 10.0, watchOS 3.0, tvOS 10.0, *)
    public var volumeIsRootFileSystem: Bool? { value(.volumeIsRootFileSystemKey) }

    /// Whether what it holds is encrypted.
    @available(macOS 10.12, iOS 10.0, watchOS 3.0, tvOS 10.0, *)
    public var volumeIsEncrypted: Bool? { value(.volumeIsEncryptedKey) }

    /// Whether it keeps a journal now.
    public var volumeIsJournaling: Bool? { value(.volumeIsJournalingKey) }

    /// Whether it can keep a journal.
    public var volumeSupportsJournaling: Bool? { value(.volumeSupportsJournalingKey) }

    /// Whether a file's number stays the same.
    public var volumeSupportsPersistentIDs: Bool? { value(.volumeSupportsPersistentIDsKey) }

    /// Whether it can hold symbolic links.
    public var volumeSupportsSymbolicLinks: Bool? { value(.volumeSupportsSymbolicLinksKey) }

    /// Whether a file can have several names.
    public var volumeSupportsHardLinks: Bool? { value(.volumeSupportsHardLinksKey) }

    /// Whether files can have holes that take no space.
    public var volumeSupportsSparseFiles: Bool? { value(.volumeSupportsSparseFilesKey) }

    /// Whether it keeps track of runs of zeros.
    public var volumeSupportsZeroRuns: Bool? { value(.volumeSupportsZeroRunsKey) }

    /// Whether names can differ only in their letters' case.
    public var volumeSupportsCaseSensitiveNames: Bool? { value(.volumeSupportsCaseSensitiveNamesKey) }

    /// Whether a name keeps its letters' case.
    public var volumeSupportsCasePreservedNames: Bool? { value(.volumeSupportsCasePreservedNamesKey) }

    /// Whether the root directory's dates mean something.
    public var volumeSupportsRootDirectoryDates: Bool? { value(.volumeSupportsRootDirectoryDatesKey) }

    /// Whether it can tell its size and what is free.
    public var volumeSupportsVolumeSizes: Bool? { value(.volumeSupportsVolumeSizesKey) }

    /// Whether the volume can get another name.
    public var volumeSupportsRenaming: Bool? { value(.volumeSupportsRenamingKey) }

    /// Whether files on it can be locked with `flock`.
    public var volumeSupportsAdvisoryFileLocking: Bool? { value(.volumeSupportsAdvisoryFileLockingKey) }

    /// Whether files can have access control lists.
    public var volumeSupportsExtendedSecurity: Bool? { value(.volumeSupportsExtendedSecurityKey) }

    /// Whether files can be compressed.
    @available(macOS 10.12, iOS 10.0, watchOS 3.0, tvOS 10.0, *)
    public var volumeSupportsCompression: Bool? { value(.volumeSupportsCompressionKey) }

    /// Whether a copy can share its blocks with the original.
    @available(macOS 10.12, iOS 10.0, watchOS 3.0, tvOS 10.0, *)
    public var volumeSupportsFileCloning: Bool? { value(.volumeSupportsFileCloningKey) }

    /// Whether two files can swap their names.
    @available(macOS 10.12, iOS 10.0, watchOS 3.0, tvOS 10.0, *)
    public var volumeSupportsSwapRenaming: Bool? { value(.volumeSupportsSwapRenamingKey) }

    /// Whether renaming can fail when the new name is taken.
    @available(macOS 10.12, iOS 10.0, watchOS 3.0, tvOS 10.0, *)
    public var volumeSupportsExclusiveRenaming: Bool? { value(.volumeSupportsExclusiveRenamingKey) }

    /// Whether files can be marked as not to be changed.
    @available(macOS 10.13, iOS 11.0, watchOS 4.0, tvOS 11.0, *)
    public var volumeSupportsImmutableFiles: Bool? { value(.volumeSupportsImmutableFilesKey) }

    /// Whether files have owners and permissions.
    @available(macOS 10.13, iOS 11.0, watchOS 4.0, tvOS 11.0, *)
    public var volumeSupportsAccessPermissions: Bool? { value(.volumeSupportsAccessPermissionsKey) }
}
