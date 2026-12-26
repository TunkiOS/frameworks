/// Where the rows of a section go while something dragged is about to be inserted among them.
public struct DropGap: Equatable, Sendable {
    /// The index the dragged item would have.
    public var destination: Int
    /// The index it has now, when it is one of the section's own.
    public var source: Int?

    public init(destination: Int, source: Int? = nil) {
        self.destination = destination
        self.source = source
    }

    /// The index whose place a row takes meanwhile: the rows after the gap make room, and those after the dragged one
    /// close up.
    public func slot(of index: Int) -> Int {
        if index == source { return destination }
        let closed = source.map { index > $0 ? index - 1 : index } ?? index
        return closed >= destination ? closed + 1 : closed
    }
}
