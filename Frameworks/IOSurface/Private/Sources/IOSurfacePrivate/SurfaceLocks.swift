/// The locks on a surface. Those for reading and those for writing are counted apart.
public struct SurfaceLocks: Equatable, Sendable {
    private var readers = 0, writers = 0
    public init() {}

    static let readOnly: UInt32 = 1

    /// Counts a lock. True if it is one for writing, which gives the surface a new seed.
    public mutating func lock(_ options: UInt32) -> Bool {
        if options & Self.readOnly != 0 {
            readers += 1
            return false
        }
        writers += 1
        return true
    }

    /// Ends a lock. False if there is none of the same kind.
    public mutating func unlock(_ options: UInt32) -> Bool {
        if options & Self.readOnly != 0 {
            guard readers > 0 else { return false }
            readers -= 1
        } else {
            guard writers > 0 else { return false }
            writers -= 1
        }
        return true
    }
}
