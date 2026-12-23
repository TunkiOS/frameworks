// The window template of a program's resources: a 'WIND', which
// GetNewWindow and GetNewCWindow make a window of. Resources are
// big-endian.

import GraphiteCore

/// A 'WIND' resource: the content's bounds in global coordinates, the
/// classic definition's procID, whether the window starts shown and has a
/// close box, its reference constant and its title.
public struct WindowTemplate: Equatable, Sendable {
    public var bounds: Rect
    public var procID: Int16
    public var isVisible: Bool
    public var hasGoAway: Bool
    public var referenceConstant: UInt32
    public var title: PascalString

    public init(bounds: Rect, procID: Int16, isVisible: Bool, hasGoAway: Bool, referenceConstant: UInt32, title: PascalString) {
        self.bounds = bounds
        self.procID = procID
        self.isVisible = isVisible
        self.hasGoAway = hasGoAway
        self.referenceConstant = referenceConstant
        self.title = title
    }

    /// The template in a resource's bytes: nil if they are too short for
    /// its fixed part or for the title's length. A Boolean is a word whose
    /// either byte may hold it. What follows the title (a position code)
    /// is left out.
    public init?(bytes: some Collection<UInt8>) {
        let data = Array(bytes)
        guard data.count >= 19 else { return nil }
        func word(_ at: Int) -> Int16 { Int16(bitPattern: UInt16(data[at]) << 8 | UInt16(data[at + 1])) }
        let length = Int(data[18])
        guard data.count >= 19 + length else { return nil }
        bounds = Rect(top: word(0), left: word(2), bottom: word(4), right: word(6))
        procID = word(8)
        isVisible = word(10) != 0
        hasGoAway = word(12) != 0
        referenceConstant = UInt32(UInt16(bitPattern: word(14))) << 16 | UInt32(UInt16(bitPattern: word(16)))
        title = PascalString(bytes: data[19 ..< 19 + length])
    }
}
