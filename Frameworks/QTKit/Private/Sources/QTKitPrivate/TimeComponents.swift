/// A time as days, hours, minutes and seconds. All have the sign of the time.
public struct TimeComponents: Equatable, Sendable {
    public var days: Int64 = 0, hours: Int64 = 0, minutes: Int64 = 0, seconds: Int64 = 0

    private init(whole: Int64) {
        (days, hours, minutes, seconds) = (whole / 86400, whole / 3600 % 24, whole / 60 % 60, whole % 60)
    }

    /// The components of some seconds, and what is left of the last one. A time that isn't
    /// finite has the lowest number for each, and what is left isn't a number.
    public static func split(_ time: Double) -> (components: TimeComponents, fraction: Double) {
        guard time.isFinite, let whole = Int64(exactly: time.rounded(.towardZero)) else {
            var components = TimeComponents(whole: 0)
            (components.days, components.hours, components.minutes, components.seconds) = (.min, .min, .min, .min)
            return (components, .nan)
        }
        return (TimeComponents(whole: whole), time - Double(whole))
    }

    /// The components of a number of units, `scale` of which make a second, and how many
    /// units are left.
    public static func split(_ value: Int64, scale: Int64) -> (components: TimeComponents, units: Int64) {
        guard scale != 0, scale != -1 else { return (TimeComponents(whole: scale == 0 ? 0 : 0 &- value), 0) }
        return (TimeComponents(whole: value / scale), value % scale)
    }
}
