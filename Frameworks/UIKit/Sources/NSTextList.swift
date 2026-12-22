import Foundation
import UIKitPrivate

// Text lists. The markers come from TextListMarkers. The markers were checked
// on Mac Catalyst 27.0 and are pinned by TextKitTests; the defaults and the
// archive form were read from AppKit's list (macOS 27.0.1).

@objc @implementation
extension NSTextList {
    private var format = ""
    private var options: UInt = 0
    private var start = 1

    /// A list with the format, starting at the number.
    @objc(initWithMarkerFormat:options:startingItemNumber:) init(markerFormat: NSTextList.MarkerFormat, options: NSTextList.Options, startingItemNumber: Int) {
        format = markerFormat.rawValue
        self.options = options.rawValue
        start = startingItemNumber
        super.init()
    }

    /// Reads the format, the options (none when missing) and the starting number (1 when missing).
    @objc(initWithCoder:) public required init?(coder: NSCoder) {
        format = coder.decodeObject(of: NSString.self, forKey: "NSMarkerFormat") as String? ?? ""
        options = UInt(truncatingIfNeeded: coder.decodeInteger(forKey: "NSOptions"))
        start = coder.containsValue(forKey: "NSStart") ? coder.decodeInteger(forKey: "NSStart") : 1
        super.init()
    }

    /// Writes the format, then the options and starting number when they are not the defaults, as AppKit's list does (macOS 27.0.1).
    @objc(encodeWithCoder:) func encode(with coder: NSCoder) {
        coder.encode(format as NSString, forKey: "NSMarkerFormat")
        coder.encode(nil as Any?, forKey: "NSMarkerTextAttachment")
        if options != 0 { coder.encode(Int(truncatingIfNeeded: options), forKey: "NSOptions") }
        if start != 1 { coder.encode(start, forKey: "NSStart") }
    }

    /// Lists archive securely.
    @objc class var supportsSecureCoding: Bool { true }

    /// A list with the format, starting at 1.
    @objc(initWithMarkerFormat:options:) convenience init(markerFormat: NSTextList.MarkerFormat, options: UInt) {
        self.init(markerFormat: markerFormat, options: NSTextList.Options(rawValue: options), startingItemNumber: 1)
    }

    @objc var markerFormat: NSTextList.MarkerFormat { NSTextList.MarkerFormat(rawValue: format) }
    @objc var listOptions: NSTextList.Options { NSTextList.Options(rawValue: options) }
    @objc var startingItemNumber: Int { get { start } set { start = newValue } }

    /// Whether the format numbers the items rather than showing a bullet.
    @objc(ordered) var isOrdered: Bool { @objc(isOrdered) get { TextListMarkers.isOrdered(format) } }

    /// The format with its token replaced by the number in the format's style.
    @objc(markerForItemNumber:) func marker(forItemNumber itemNumber: Int) -> String {
        TextListMarkers.marker(format: format, number: itemNumber)
    }

    /// False: markers are drawn, not stored in the text.
    /// QUIRK: false; observed on macOS 27.0.1 through AppKit's class of the same name, not yet on Mac Catalyst (AppKit's TextBlockTests pins it).
    @objc class var includesTextListMarkers: Bool { false }

    /// A list is not changed once made, apart from its starting number, so a copy is a new list with the same values.
    @objc(copyWithZone:) func copy(with zone: NSZone?) -> Any {
        NSTextList(markerFormat: markerFormat, options: listOptions, startingItemNumber: start)
    }
}
