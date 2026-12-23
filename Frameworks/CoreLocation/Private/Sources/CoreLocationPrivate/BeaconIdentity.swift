/// What tells beacons apart: a UUID, and a major and minor number where they matter.
public struct BeaconIdentity: Hashable, Sendable {
    /// The UUID as text.
    public var uuid: String
    public var major, minor: UInt16?

    public init(uuid: String, major: UInt16? = nil, minor: UInt16? = nil) { (self.uuid, self.major, self.minor) = (uuid, major, minor) }

    /// The three values as text, as conditions and regions describe themselves.
    public var description: String {
        func text(_ number: UInt16?) -> String { number.map(String.init) ?? "(null)" }
        return "uuid:\(uuid), major:\(text(major)), minor:\(text(minor))"
    }
}
