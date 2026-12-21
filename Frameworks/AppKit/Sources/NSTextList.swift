#if os(macOS)
import Foundation
import AppKitPrivate

// Text lists. The markers come from TextListMarkers. The defaults were read
// from the system's AppKit (macOS 27.0.1) and are pinned by TextBlockTests.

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
    /// QUIRK: false; observed on macOS 27.0.1, pinned by TextBlockTests.
    @objc class var includesTextListMarkers: Bool { false }

    /// A list is not changed once made, apart from its starting number, so a copy is a new list with the same values.
    @objc(copyWithZone:) func copy(with zone: NSZone?) -> Any {
        NSTextList(markerFormat: markerFormat, options: listOptions, startingItemNumber: start)
    }
}
#endif
