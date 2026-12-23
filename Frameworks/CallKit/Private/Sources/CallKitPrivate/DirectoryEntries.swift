/// The numbers that an extension gives, which must grow from one to the next.
public struct DirectoryEntries: Sendable {
    /// With the values of CXErrorCodeCallDirectoryManagerError.
    @frozen public enum Failure: Int, Error, Sendable {
        case outOfOrder = 3, duplicate
    }

    private var last: Int64?

    public init() {}

    /// Why a number can't come next, or nil.
    public mutating func add(_ number: Int64) -> Failure? {
        if let last, number <= last { return number == last ? .duplicate : .outOfOrder }
        last = number
        return nil
    }
}
