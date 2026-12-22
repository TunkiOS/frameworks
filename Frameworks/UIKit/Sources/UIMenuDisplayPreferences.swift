import Foundation

@objc @implementation
extension UIMenuDisplayPreferences {
    @nonobjc final var lines = Int.max

    /// Preferences with no limit on title lines.
    @objc override init() {
        super.init()
    }

    /// Reads the title line limit from an archive.
    @objc(initWithCoder:) public required init?(coder: NSCoder) {
        super.init()
        if coder.containsValue(forKey: "maximumNumberOfTitleLines") {
            lines = coder.decodeInteger(forKey: "maximumNumberOfTitleLines")
        }
    }

    /// Writes the title line limit.
    @objc(encodeWithCoder:) func encode(with coder: NSCoder) {
        coder.encode(lines, forKey: "maximumNumberOfTitleLines")
    }

    /// Preferences can be read from secure archives.
    @objc class var supportsSecureCoding: Bool { true }

    /// The most lines a title wraps to.
    @objc var maximumNumberOfTitleLines: Int {
        get { lines }
        set { lines = newValue }
    }

    /// New preferences with the same limit.
    @objc(copyWithZone:) func copy(with zone: NSZone?) -> Any {
        let copy = UIMenuDisplayPreferences()
        copy.lines = lines
        return copy
    }

    /// Preferences are equal when their limits are.
    @objc(isEqual:) public override func isEqual(_ object: Any?) -> Bool {
        (object as? UIMenuDisplayPreferences)?.lines == lines
    }

    /// The limit's hash.
    @objc public override var hash: Int { lines.hashValue }
}
