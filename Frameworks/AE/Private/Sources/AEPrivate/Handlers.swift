/// A function someone installed, by its address, with the value it is called with.
public struct HandlerEntry: Sendable, Equatable {
    /// The function's address, which is zero for an entry installed with no function.
    public var handler: UInt
    /// The value handed to the function.
    public var context: UInt
    /// For a coercion handler: whether it takes a descriptor and not a pointer to data.
    public var takesDescriptor: Bool

    /// An entry from its parts.
    public init(handler: UInt, context: UInt, takesDescriptor: Bool = false) {
        self.handler = handler
        self.context = context
        self.takesDescriptor = takesDescriptor
    }
}

/// Handlers by a pair of four-character codes, either of which may be the wildcard.
// QUIRK: observed on macOS 27.0 through the functions for event handlers: installing over an entry replaces it;
// asking for a handler finds only the very pair it was installed under; removing with a function other than the
// installed one succeeds and leaves the entry, and removing with no function takes whichever is there. Pinned by
// HandlerTableTests.
public struct HandlerTable: Sendable {
    private struct Pair: Hashable, Sendable {
        let first: UInt32
        let second: UInt32
    }

    private var entries: [Pair: HandlerEntry] = [:]

    /// A table with no handlers.
    public init() {}

    /// Installs a handler for a pair, in place of the one there.
    public mutating func install(_ entry: HandlerEntry, first: UInt32, second: UInt32) {
        entries[Pair(first: first, second: second)] = entry
    }

    /// The handler installed for exactly a pair.
    public func entry(first: UInt32, second: UInt32) -> HandlerEntry? {
        entries[Pair(first: first, second: second)]
    }

    /// Removes the handler of a pair. False when the pair has none. A function that is not the installed one
    /// leaves the entry where it is.
    public mutating func remove(first: UInt32, second: UInt32, handler: UInt) -> Bool {
        let pair = Pair(first: first, second: second)
        guard let entry = entries[pair] else { return false }
        if handler == 0 || handler == entry.handler { entries[pair] = nil }
        return true
    }

    /// The handler for a pair: the one for exactly it, else the one for its first code and any second, else for
    /// any first and its second, else for any pair.
    public func lookup(first: UInt32, second: UInt32) -> HandlerEntry? {
        entry(first: first, second: second) ?? entry(first: first, second: Code.wildcard)
            ?? entry(first: Code.wildcard, second: second) ?? entry(first: Code.wildcard, second: Code.wildcard)
    }
}
