// An overload of ALAssetsLibrary group enumeration that takes the group
// types as a 32-bit value, as older Swift code passed them.


extension ALAssetsLibrary {
    /// Enumerates the library's groups of the given types, with the types
    /// given as a `UInt32` and forwarded to the imported method.
    @available(iOS, introduced: 9.0, deprecated: 9.0, obsoleted: 26.0)
    @nonobjc
    public func enumerateGroupsWithTypes(_ types: UInt32, usingBlock enumerationBlock: ALAssetsLibraryGroupsEnumerationResultsBlock!,
                                         failureBlock: ALAssetsLibraryAccessFailureBlock!) {
        enumerateGroups(withTypes: ALAssetsGroupType(types), using: enumerationBlock, failureBlock: failureBlock)
    }
}
