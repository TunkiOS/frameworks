// What Swift makes of the NSUInteger in UIKit's headers. UIKit is a module of the system, and from such a
// module an NSUInteger that is a count, an index or the raw value of a typed constant comes into Swift as
// Int; only the raw values of NS_ENUM and NS_OPTIONS types stay UInt. Source written against the SDK
// relies on it. Type-checked with -verify against the SDK and against this repository's UIKit by
// Scripts/test-uikit-headers.sh; the diagnostics were recorded from the SDK of Mac Catalyst 27.
import UIKit

// A typed constant over NSUInteger.
let task = UIBackgroundTaskIdentifier(rawValue: Int(0))
let taskNumber: Int = UIBackgroundTaskIdentifier.invalid.rawValue
_ = UIBackgroundTaskIdentifier(rawValue: UInt(0)) // expected-error {{cannot convert value of type 'UInt' to expected argument type 'Int'}}

@MainActor func touches(_ touch: UITouch, _ recognizer: UIGestureRecognizer, _ view: UIView) {
    let taps: Int = touch.tapCount
    let down: Int = recognizer.numberOfTouches
    let place: (Int, UIView?) -> CGPoint = recognizer.location(ofTouch:in:)
    let unsigned: UInt = touch.tapCount // expected-error {{cannot convert value of type 'Int' to specified type 'UInt'}}
    _ = (taps, down, place, unsigned)
}

@MainActor func recognizers(_ tap: UITapGestureRecognizer, _ press: UILongPressGestureRecognizer, _ pan: UIPanGestureRecognizer, _ swipe: UISwipeGestureRecognizer) {
    let counts: [Int] = [tap.numberOfTapsRequired, tap.numberOfTouchesRequired, press.numberOfTapsRequired, press.numberOfTouchesRequired,
                         pan.minimumNumberOfTouches, pan.maximumNumberOfTouches, swipe.numberOfTouchesRequired]
    tap.numberOfTapsRequired = Int(2)
    pan.maximumNumberOfTouches = Int.max
    _ = counts
}

@MainActor func controls(_ segments: UISegmentedControl, _ stack: UIStackView, _ tabs: UITabBarController, _ field: UISearchTextField) {
    let count: Int = segments.numberOfSegments
    let insert: (String?, Int, Bool) -> Void = segments.insertSegment(withTitle:at:animated:)
    let title: (Int) -> String? = segments.titleForSegment(at:)
    let arrange: (UIView, Int) -> Void = stack.insertArrangedSubview(_:at:)
    let selected: Int = tabs.selectedIndex
    tabs.selectedIndex = NSNotFound
    let replace: (UITextRange, UISearchToken, Int) -> Void = field.replaceTextualPortion(of:with:at:)
    _ = (count, insert, title, arrange, selected, replace)
}

func text(_ layout: NSLayoutManager, _ container: NSTextContainer, _ attachment: NSTextAttachment) {
    let glyphs: Int = layout.numberOfGlyphs
    let glyph: (Int) -> Int = layout.glyphIndexForCharacter(at:)
    let character: (Int) -> Int = layout.characterIndexForGlyph(at:)
    let valid: (Int) -> Bool = layout.isValidGlyphIndex
    let place: (Int) -> CGPoint = layout.location(forGlyphAt:)
    let insert: (NSTextContainer, Int) -> Void = layout.insertTextContainer(_:at:)
    let lines: Int = container.maximumNumberOfLines
    let image: (CGRect, NSTextContainer?, Int) -> UIImage? = attachment.image(forBounds:textContainer:characterIndex:)
    let list = NSTextList(markerFormat: .disc, options: Int(0))
    _ = (glyphs, glyph, character, valid, place, insert, lines, image, list)
}

// The raw values of enumerations and option sets keep their sign.
let mask: UInt = UIView.AutoresizingMask.flexibleWidth.rawValue
let state: UInt = UIControl.State.highlighted.rawValue
let edges: UInt = UIRectEdge.all.rawValue
let category: UInt = UICollectionView.ElementCategory.cell.rawValue
