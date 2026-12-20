import Foundation

/// The rate and times of a display link: how often it is called, and the
/// times it reports for the frame being drawn. The one display runs at 60
/// frames a second, which a link may ask to go slower than but not faster.
public struct FrameClock {
    /// The frames a second of the display.
    public static let displayRate = 60

    /// The frames a second asked for; 0 for the display's own rate.
    public var preferredFramesPerSecond = 0
    /// When the frame being drawn was called for, on the media clock.
    public private(set) var timestamp: Double = 0

    /// Makes a clock that has not run.
    public init() {}

    /// The frames a second the link runs at: the one asked for, at most the display's.
    public var rate: Double {
        preferredFramesPerSecond > 0 ? Double(min(preferredFramesPerSecond, FrameClock.displayRate)) : Double(FrameClock.displayRate)
    }

    /// The time between frames.
    public var duration: Double { 1 / rate }

    /// When the next frame is due.
    public var targetTimestamp: Double { timestamp + duration }

    /// The display frames between calls, 1 at the display's rate.
    public var frameInterval: Int {
        get { max(FrameClock.displayRate / max(Int(rate), 1), 1) }
        set { preferredFramesPerSecond = FrameClock.displayRate / max(newValue, 1) }
    }

    /// Notes that a frame is being drawn at a time.
    public mutating func record(frameAt time: Double) { timestamp = time }

    /// The frames a second a range of rates comes to: the preferred rate, else the maximum; 0 for neither.
    public static func framesPerSecond(minimum: Float, maximum: Float, preferred: Float) -> Int {
        let wanted = preferred > 0 ? preferred : maximum
        return wanted > 0 ? Int(wanted.rounded()) : 0
    }
}
