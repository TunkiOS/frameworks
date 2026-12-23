/// Where the mesh buffers of a zone are in the one Metal buffer they share.
///
/// Each takes the first gap that is large enough, and gives it back when it goes.
public struct ZoneLayout {
    /// Vertices start at a multiple of this many bytes. Indices start anywhere.
    public static let vertexAlignment = 4

    public let capacity: Int
    /// What is taken, from the start to the end.
    private var taken: [Range<Int>] = []

    public init(capacity: Int) { self.capacity = max(capacity, 0) }

    /// A capacity that holds buffers of these sizes however they are ordered: vertices can each lose bytes to their alignment.
    public static func capacity(for buffers: [(size: Int, isVertices: Bool)]) -> Int {
        buffers.reduce(0) { $0 + max($1.size, 0) + ($1.isVertices ? vertexAlignment - 1 : 0) }
    }

    /// Takes `length` bytes and returns where they start, or nil when no gap is large enough.
    public mutating func take(_ length: Int, isVertices: Bool) -> Int? {
        guard length > 0 else { return nil }
        let alignment = isVertices ? Self.vertexAlignment : 1
        var start = 0
        for index in 0...taken.count {
            let end = index < taken.count ? taken[index].lowerBound : capacity
            let aligned = (start + alignment - 1) / alignment * alignment
            if length <= end - aligned {
                taken.insert(aligned..<aligned + length, at: index)
                return aligned
            }
            if index < taken.count { start = taken[index].upperBound }
        }
        return nil
    }

    /// Gives back what was taken at `offset`.
    public mutating func giveBack(_ offset: Int) {
        taken.removeAll { $0.lowerBound == offset }
    }
}
