/// A length of time as text. What is below zero, or no number, is zero.
public struct LengthText: Sendable {
    private let whole: Int
    private let hundredths: Int

    public init(_ seconds: Double) {
        let seconds = seconds > 0 && seconds < 1e13 ? seconds : 0
        whole = Int(seconds)
        // QUIRK: the hundredths are cut off from the fraction alone, so 3599.99 has 98 of them. Observed by calling FormatTime on macOS 27.0;
        // pinned by testFunctions in Tests/main.swift.
        hundredths = Int((seconds - Double(whole)) * 100)
    }

    public var hasHours: Bool { whole >= 3600 }

    /// "05:09", or "1:02:03" with hours, and ".45" after it if asked.
    public func text(showsHundredths: Bool) -> String {
        func two(_ value: Int) -> String { value < 10 ? "0\(value)" : "\(value)" }
        return (hasHours ? "\(whole / 3600):" : "") + two(whole / 60 % 60) + ":" + two(whole % 60) + (showsHundredths ? "." + two(hundredths) : "")
    }
}
