// The Control Manager's rules for scrolling text boxes: their data tags and
// what the values given to NewControl mean. The scrolling and the drawing
// are GraphiteControls'.

import GraphiteCore
import GraphiteControls

/// The data tags of a scrolling text box.
public enum ScrollingTextTag {
    /// kControlScrollTextBoxDelayBeforeAutoScrollTag: ticks, a UInt32.
    public static let delayBefore: UInt32 = 0x7374_646C
    /// kControlScrollTextBoxDelayBetweenAutoScrollTag: ticks, a UInt32.
    public static let delayBetween: UInt32 = 0x7363_646C
    /// kControlScrollTextBoxAutoScrollAmountTag: pixels, a UInt16.
    public static let amount: UInt32 = 0x7361_6D74
    /// kControlScrollTextBoxContentsTag: the ID of the 'TEXT' resource to
    /// show, an SInt16. It can only be set.
    public static let contents: UInt32 = 0x7472_6573
    /// kControlScrollTextBoxAnimatingTag: whether a box that scrolls
    /// itself does so, a Boolean.
    public static let animating: UInt32 = 0x616E_696D

    /// How a tag's data is kept.
    static func shape(of tag: UInt32) -> ControlDataTag.Shape {
        switch tag {
        case delayBefore, delayBetween: return .fixed(size: 4)
        case amount, contents: return .fixed(size: 2)
        case animating: return .fixed(size: 1)
        default: return .unsupported
        }
    }
}

public extension ControlModel {

    /// Whether GetControlData can read the tag.
    func canRead(_ tag: UInt32) -> Bool {
        !(isTextView && tag == TextViewTag.insert) && !(control.isScrollingText && tag == ScrollingTextTag.contents) && !(control.isListBox && tag == ListBoxTag.definition)
    }

    /// Takes the delays the smallest and largest values of a new scrolling
    /// text box are, leaving it no value. False for another kind.
    @discardableResult
    func takeScrollingTextValues(minimum: Int16, maximum: Int16) -> Bool {
        guard control.isScrollingText else { return false }
        if control.scrollsItself {
            control.delayBeforeScrolling = UInt32(UInt16(bitPattern: minimum))
            control.delayBetweenScrolls = UInt32(UInt16(bitPattern: maximum))
        }
        control.minimum = 0
        control.maximum = 0
        control.value = 0
        return true
    }

    /// A setting as GetControlData gives it; nil for another kind or tag.
    func scrollingTextData(for tag: UInt32) -> [UInt8]? {
        guard control.isScrollingText else { return nil }
        switch tag {
        case ScrollingTextTag.delayBefore: return withUnsafeBytes(of: control.delayBeforeScrolling) { Array($0) }
        case ScrollingTextTag.delayBetween: return withUnsafeBytes(of: control.delayBetweenScrolls) { Array($0) }
        case ScrollingTextTag.amount: return withUnsafeBytes(of: control.scrollAmount) { Array($0) }
        case ScrollingTextTag.animating: return [control.isScrollAnimating ? 1 : 0]
        default: return nil
        }
    }

    /// Takes a setting from SetControlData. False for another kind or tag,
    /// the contents among them, which the caller reads from the resource.
    @discardableResult
    func setScrollingTextData(_ bytes: [UInt8], for tag: UInt32) -> Bool {
        guard control.isScrollingText, ScrollingTextTag.shape(of: tag) == .fixed(size: bytes.count) else { return false }
        func value<Value>(_ type: Value.Type) -> Value { bytes.withUnsafeBytes { $0.loadUnaligned(as: type) } }
        switch tag {
        case ScrollingTextTag.delayBefore: control.delayBeforeScrolling = value(UInt32.self)
        case ScrollingTextTag.delayBetween: control.delayBetweenScrolls = value(UInt32.self)
        case ScrollingTextTag.amount: control.scrollAmount = value(UInt16.self)
        case ScrollingTextTag.animating: control.isScrollAnimating = bytes[0] != 0
        default: return false
        }
        return true
    }
}
