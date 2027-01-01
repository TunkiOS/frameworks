import Foundation

// Text lists. The markers come from TextListMarkers. The defaults and the
// archive were read from the system's list on macOS 27.0.1 and Mac Catalyst
// 27.0, which are alike, and are pinned by TextListTests.

@objc @implementation
extension NSTextList {
    @nonobjc private var format = ""
    @nonobjc private var options: UInt = 0
    @nonobjc private var start = 1

    @objc(initWithMarkerFormat:options:startingItemNumber:) init(markerFormat: String, options: UInt, startingItemNumber: Int) {
        format = markerFormat
        self.options = options
        start = startingItemNumber
        super.init()
    }

    @objc(initWithMarkerFormat:options:) convenience init(markerFormat: String, options: UInt) {
        self.init(markerFormat: markerFormat, options: options, startingItemNumber: 1)
    }

    /// Reads the format, the options (none when missing) and the starting number (1 when missing).
    @objc(initWithCoder:) public required init?(coder: NSCoder) {
        format = coder.decodeObject(of: NSString.self, forKey: "NSMarkerFormat") as String? ?? ""
        options = UInt(bitPattern: coder.decodeInteger(forKey: "NSOptions"))
        start = coder.containsValue(forKey: "NSStart") ? coder.decodeInteger(forKey: "NSStart") : 1
        super.init()
    }

    /// Writes the format, then the options and the starting number when they are not the defaults.
    @objc(encodeWithCoder:) func encode(with coder: NSCoder) {
        coder.encode(format as NSString, forKey: "NSMarkerFormat")
        coder.encode(nil as Any?, forKey: "NSMarkerTextAttachment")
        if options != 0 { coder.encode(Int(bitPattern: options), forKey: "NSOptions") }
        if start != 1 { coder.encode(start, forKey: "NSStart") }
    }

    @objc class var supportsSecureCoding: Bool { true }

    @objc var markerFormat: String { format }
    @objc var listOptions: UInt { options }
    @objc var startingItemNumber: Int {
        get { start }
        set { start = newValue }
    }

    /// Whether the format numbers the items rather than showing a bullet.
    @objc(ordered) var isOrdered: Bool { @objc(isOrdered) get { TextListMarkers.isOrdered(format) } }

    @objc(markerForItemNumber:) func marker(forItemNumber itemNumber: Int) -> String {
        TextListMarkers.marker(format: format, number: itemNumber)
    }

    /// QUIRK: false: markers are drawn, not stored in the text; observed on macOS 27.0.1 and Mac Catalyst 27.0,
    /// pinned by TextListTests.
    @objc class var includesTextListMarkers: Bool { false }

    /// The format, then the options and the first number when they are not the defaults.
    /// Observed on macOS 27.0 and Mac Catalyst 27.0, pinned by TextListTests.
    @objc public override var description: String {
        String(format: "NSTextList 0x%lx format <%@>", unsafeBitCast(self, to: Int.self), format as NSString)
            + (options == 0 ? "" : String(format: " options 0x%lx", options)) + (start == 1 ? "" : " start at \(start)")
    }

    /// A list with the same values. The two are not equal: lists are compared by identity.
    @objc(copyWithZone:) func copy(with zone: NSZone?) -> Any {
        NSTextList(markerFormat: format, options: options, startingItemNumber: start)
    }
}
