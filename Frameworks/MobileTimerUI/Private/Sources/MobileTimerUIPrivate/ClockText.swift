/// What the clock's views say.
public enum ClockText {
    private static func two(_ value: Int) -> String { value < 10 ? "0\(value)" : "\(value)" }

    /// A stopwatch's time: "02:03.45", or "1:02:03.45" with hours. What is below zero, or no number, is zero.
    public static func stopwatch(_ seconds: Double) -> String {
        let seconds = seconds > 0 && seconds < 1e13 ? seconds : 0
        // QUIRK: the hundredths are cut off from the fraction alone, so 3599.99 shows as 59:59.98. Observed by setting MTUITimeView's time on
        // macOS 27.0; pinned by testTimeView in Tests/main.swift.
        let whole = Int(seconds), hundredths = Int((seconds - Double(whole)) * 100), hours = whole / 3600
        return (hours > 0 ? "\(hours):" : "") + two(whole / 60 % 60) + ":" + two(whole % 60) + "." + two(hundredths)
    }

    /// How far away a time zone is: "+1HR", "-9HRS", "+30MINS" or "+5:30".
    // QUIRK: one minute is "1MINS", and less than one is "0MINS", while no distance is "0HRS". Observed through
    // MTUIWorldClockCellView's class method on macOS 27.0; pinned by testWorldClock in Tests/main.swift.
    static func distance(_ seconds: Int, space: Bool) -> String {
        let minutes = abs(seconds) / 60, hours = minutes / 60, rest = minutes % 60
        let sign = seconds < 0 ? "-" : "+", gap = space ? " " : ""
        if hours > 0, rest > 0 { return "\(sign)\(hours):\(two(rest))" }
        if hours == 0, seconds != 0 { return "\(sign)\(rest)\(gap)MINS" }
        return "\(sign)\(hours)\(gap)\(hours == 1 ? "HR" : "HRS")"
    }

    /// Which day it is there, and how far away: "Tomorrow, CET, +9HRS". `secondOfDay` is what the time is here.
    public static func dayAndDistance(secondOfDay: Int, offset: Int, abbreviation: String?, space: Bool) -> String {
        let there = secondOfDay + offset
        let day = there < 0 ? "Yesterday" : there >= 86400 ? "Tomorrow" : "Today"
        return ([day, abbreviation].compactMap { $0 } + [distance(offset, space: space)]).joined(separator: ", ")
    }
}
