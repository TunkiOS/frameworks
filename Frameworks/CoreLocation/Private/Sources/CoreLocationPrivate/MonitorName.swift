/// The names a monitor may have.
public enum MonitorName {
    /// Whether every character is a letter or digit, and there is at least one.
    public static func isValid(_ name: String) -> Bool { !name.isEmpty && name.allSatisfy { $0.isLetter || $0.isNumber } }
}
