/// The answer to a window scene's request for interface orientations.
///
/// Orientations are UIKit's raw values (portrait 1, upside down 2, landscape
/// right 3, landscape left 4) and masks hold the bit `1 << orientation`.
public enum OrientationRequest: Equatable, Sendable {
    /// The interface turns to this orientation, or stays if it is the same.
    case turn(to: Int)
    /// None of the orientations asked for is one the app supports.
    case denied

    /// The orientations a request tries, in order, when the current one is
    /// not among those asked for: portrait, then landscape right and left,
    /// then upside down.
    public static let preference = [1, 3, 4, 2]

    /// What a request for `requested` does when the app supports `supported`
    /// and the interface is now at `current`. A request with no orientations
    /// asks for any the app supports.
    public static func resolve(requested: UInt, supported: UInt, current: Int) -> OrientationRequest {
        let wanted = requested == 0 ? supported : requested & supported
        guard wanted != 0 else { return .denied }
        if wanted & (1 << UInt(current)) != 0 { return .turn(to: current) }
        for orientation in preference where wanted & (1 << UInt(orientation)) != 0 {
            return .turn(to: orientation)
        }
        return .denied
    }
}
