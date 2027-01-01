// How an application can open a document, as the Translation Manager's
// CanDocBeOpened answers it, on a system that has no translation extensions:
// a document is opened as it is or not at all.

/// DocOpenMethod: the way an application can open a document.
public enum DocumentOpenMethod: Int16, Hashable, Sendable {
    /// domCannot: it can't.
    case cannot = 0
    /// domNative: as it is, its type being one the application opens.
    case native = 1
    /// domTranslateFirst: after a translation.
    case translateFirst = 2
    /// domWildcard: as it is, the application opening files of every type.
    case wildcard = 3

    /// The type that stands for every type in a list of those an application opens: '****'.
    public static let everyType: UInt32 = 0x2A2A_2A2A

    /// How an application that opens some types of file as they are opens a document of one type, with nothing
    /// to translate it: natively if the type is in the list, by the wildcard if '****' is, and not at all
    /// otherwise. A type listed by name counts before the wildcard.
    public static func method(forType type: UInt32, nativeTypes: [UInt32]) -> DocumentOpenMethod {
        if nativeTypes.contains(type) { return .native }
        return nativeTypes.contains(everyType) ? .wildcard : .cannot
    }

    /// The types of a list that ends at its first zero, as the Translation Manager's lists of native types do,
    /// or at a count of entries if that comes first.
    public static func types(upToZero list: some Sequence<UInt32>, atMost count: Int = 64) -> [UInt32] {
        Array(list.prefix(count).prefix { $0 != 0 })
    }
}
