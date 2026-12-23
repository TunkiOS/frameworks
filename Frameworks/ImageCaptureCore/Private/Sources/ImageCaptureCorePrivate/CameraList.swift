/// The cameras attached, as they come and go.
public struct CameraList: Sendable {
    public struct Change: Equatable, Sendable {
        public var added: [Camera]
        public var removed: [Camera]
        public var isEmpty: Bool { added.isEmpty && removed.isEmpty }
    }

    public private(set) var cameras: [Camera] = []

    public init() {}

    /// Takes what is attached now, and gives the difference.
    public mutating func update(_ found: [Camera]) -> Change {
        let change = Change(added: found.filter { !cameras.contains($0) }, removed: cameras.filter { !found.contains($0) })
        cameras = cameras.filter(found.contains) + change.added
        return change
    }
}
