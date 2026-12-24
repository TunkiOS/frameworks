import Foundation
import UIKit

// The counts and indexes that are NSUInteger in the headers and Int in Swift, at the edges where the
// two differ: a negative Int is a number past the largest Int for the Objective-C side. Expected values
// were recorded from the system's UIKit on Mac Catalyst 27.0.

/// A type encoding or property attribute string recorded on arm64, as this architecture reports it. Objective-C's
/// BOOL is a C `bool` (B) on arm64 and a `signed char` (c) for Intel Mac Catalyst and macOS, and the system's UIKit
/// reports each: B on arm64 and c on x86_64 under Rosetta, both observed on Mac Catalyst 27.0. For the Intel
/// simulator the compiler makes BOOL a `bool`, as on arm64.
func encodingWithThisArchitecturesBool(_ recorded: String) -> String {
    #if arch(x86_64) && (targetEnvironment(macCatalyst) || os(macOS))
    return recorded.replacingOccurrences(of: "B", with: "c")
    #else
    return recorded
    #endif
}

@MainActor func runUnsignedIntegerTests() {
    // A tab bar controller ignores an index its tabs do not have, a negative one too.
    let tabs = UITabBarController()
    let none: Int = tabs.selectedIndex
    check(none == NSNotFound, "no tab selected is NSNotFound")
    tabs.viewControllers = [UIViewController(), UIViewController()]
    tabs.selectedIndex = 1
    tabs.selectedIndex = -1
    check(tabs.selectedIndex == 1, "a negative index selects nothing new")
    tabs.selectedIndex = 7
    check(tabs.selectedIndex == 1, "nor does one past the tabs")

    // Recognizers keep the numbers they are given.
    let pan = UIPanGestureRecognizer()
    let most: Int = pan.maximumNumberOfTouches
    check(pan.minimumNumberOfTouches == 1 && most == Int(UInt32.max), "a pan starts with one touch to the largest 32-bit number")
    pan.minimumNumberOfTouches = -1
    pan.maximumNumberOfTouches = -2
    check(pan.minimumNumberOfTouches == -1 && pan.maximumNumberOfTouches == -2, "and keeps negative numbers as given")
    let tap = UITapGestureRecognizer()
    tap.numberOfTapsRequired = -1
    tap.numberOfTouchesRequired = -1
    check(tap.numberOfTapsRequired == -1 && tap.numberOfTouchesRequired == -1, "a tap keeps them")
    let swipe = UISwipeGestureRecognizer()
    swipe.numberOfTouchesRequired = -1
    check(swipe.numberOfTouchesRequired == -1, "a swipe keeps them")
    let press = UILongPressGestureRecognizer()
    check(press.numberOfTapsRequired == 0 && press.numberOfTouchesRequired == 1, "a long press starts with no taps and one touch")
    press.numberOfTapsRequired = -1
    press.numberOfTouchesRequired = -1
    check(press.numberOfTapsRequired == -1 && press.numberOfTouchesRequired == -1, "a long press keeps them")
    press.numberOfTouchesRequired = 0
    check(press.numberOfTouchesRequired == 0, "and keeps no touches too")
    let down: Int = pan.numberOfTouches
    check(down == 0, "a recognizer with no touches counts none")

    // No glyph has a negative index.
    let storage = NSTextStorage(string: "Hello")
    let layout = NSLayoutManager()
    storage.addLayoutManager(layout)
    let container = NSTextContainer(size: CGSize(width: 200, height: 200))
    layout.addTextContainer(container)
    let glyphs: Int = layout.numberOfGlyphs
    check(glyphs == 5 && layout.isValidGlyphIndex(4) && !layout.isValidGlyphIndex(5), "glyph indexes stop at the count")
    check(!layout.isValidGlyphIndex(-1) && !layout.isValidGlyphIndex(NSNotFound), "a negative index and NSNotFound are not glyphs")
    check(container.maximumNumberOfLines == 0, "a container starts with no line limit")
    container.maximumNumberOfLines = -1
    check(container.maximumNumberOfLines == -1, "and keeps a negative one as given")

    // A background task's number is an Int, and no task has the number zero.
    let invalid: Int = UIBackgroundTaskIdentifier.invalid.rawValue
    check(invalid == 0 && UIBackgroundTaskIdentifier(rawValue: -1).rawValue == -1, "task identifiers carry any Int")

    runUnsignedEncodingTests()
    runUnsignedKeyValueTests()
}

// The Objective-C runtime's type encodings of those members: unsigned (Q) where Swift says Int, since the
// headers say NSUInteger. Recorded from the system's UIKit on Mac Catalyst 27.0 with
// method_getTypeEncoding and property_getAttributes.
private func runUnsignedEncodingTests() {
    let methods: [(String, String, String)] = [
        ("NSLayoutManager", "insertTextContainer:atIndex:", "v32@0:8@16Q24"),
        ("NSLayoutManager", "removeTextContainerAtIndex:", "v24@0:8Q16"),
        ("NSLayoutManager", "numberOfGlyphs", "Q16@0:8"),
        ("NSLayoutManager", "characterIndexForGlyphAtIndex:", "Q24@0:8Q16"),
        ("NSLayoutManager", "glyphIndexForCharacterAtIndex:", "Q24@0:8Q16"),
        ("NSLayoutManager", "isValidGlyphIndex:", "B24@0:8Q16"),
        ("NSLayoutManager", "getFirstUnlaidCharacterIndex:glyphIndex:", "v32@0:8^Q16^Q24"),
        ("NSLayoutManager", "firstUnlaidCharacterIndex", "Q16@0:8"),
        ("NSLayoutManager", "firstUnlaidGlyphIndex", "Q16@0:8"),
        ("NSLayoutManager", "textContainerForGlyphAtIndex:effectiveRange:", "@32@0:8Q16^{_NSRange=QQ}24"),
        ("NSLayoutManager", "lineFragmentRectForGlyphAtIndex:effectiveRange:", "{CGRect={CGPoint=dd}{CGSize=dd}}32@0:8Q16^{_NSRange=QQ}24"),
        ("NSLayoutManager", "locationForGlyphAtIndex:", "{CGPoint=dd}24@0:8Q16"),
        ("NSLayoutManager", "glyphIndexForPoint:inTextContainer:", "Q40@0:8{CGPoint=dd}16@32"),
        ("NSLayoutManager", "CGGlyphAtIndex:", "S24@0:8Q16"),
        ("NSLayoutManager", "propertyForGlyphAtIndex:", "q24@0:8Q16"),
        ("NSLayoutManager", "setNotShownAttribute:forGlyphAtIndex:", "v28@0:8B16Q20"),
        ("NSLayoutManager", "attachmentSizeForGlyphAtIndex:", "{CGSize=dd}24@0:8Q16"),
        ("NSLayoutManager", "truncatedGlyphRangeInLineFragmentForGlyphAtIndex:", "{_NSRange=QQ}24@0:8Q16"),
        ("NSLayoutManager", "rangeOfNominallySpacedGlyphsContainingIndex:", "{_NSRange=QQ}24@0:8Q16"),
        ("NSTextAttachment", "imageForBounds:textContainer:characterIndex:", "@64@0:8{CGRect={CGPoint=dd}{CGSize=dd}}16@48Q56"),
        ("NSTextAttachment", "attachmentBoundsForTextContainer:proposedLineFragment:glyphPosition:characterIndex:", "{CGRect={CGPoint=dd}{CGSize=dd}}80@0:8@16{CGRect={CGPoint=dd}{CGSize=dd}}24{CGPoint=dd}56Q72"),
        ("NSTextContainer", "maximumNumberOfLines", "Q16@0:8"),
        ("NSTextContainer", "setMaximumNumberOfLines:", "v24@0:8Q16"),
        ("NSTextList", "initWithMarkerFormat:options:", "@32@0:8@16Q24"),
        ("UIGestureRecognizer", "numberOfTouches", "Q16@0:8"),
        ("UIGestureRecognizer", "locationOfTouch:inView:", "{CGPoint=dd}32@0:8Q16@24"),
        ("UILongPressGestureRecognizer", "numberOfTouchesRequired", "Q16@0:8"),
        ("UILongPressGestureRecognizer", "setNumberOfTouchesRequired:", "v24@0:8Q16"),
        ("UILongPressGestureRecognizer", "numberOfTapsRequired", "Q16@0:8"),
        ("UILongPressGestureRecognizer", "setNumberOfTapsRequired:", "v24@0:8Q16"),
        ("UIPanGestureRecognizer", "minimumNumberOfTouches", "Q16@0:8"),
        ("UIPanGestureRecognizer", "setMinimumNumberOfTouches:", "v24@0:8Q16"),
        ("UIPanGestureRecognizer", "maximumNumberOfTouches", "Q16@0:8"),
        ("UIPanGestureRecognizer", "setMaximumNumberOfTouches:", "v24@0:8Q16"),
        ("UISwipeGestureRecognizer", "numberOfTouchesRequired", "Q16@0:8"),
        ("UISwipeGestureRecognizer", "setNumberOfTouchesRequired:", "v24@0:8Q16"),
        ("UITapGestureRecognizer", "numberOfTapsRequired", "Q16@0:8"),
        ("UITapGestureRecognizer", "setNumberOfTapsRequired:", "v24@0:8Q16"),
        ("UITapGestureRecognizer", "numberOfTouchesRequired", "Q16@0:8"),
        ("UITapGestureRecognizer", "setNumberOfTouchesRequired:", "v24@0:8Q16"),
        ("UISearchTextField", "replaceTextualPortionOfRange:withToken:atIndex:", "v40@0:8@16@24Q32"),
        ("UISegmentedControl", "numberOfSegments", "Q16@0:8"),
        ("UISegmentedControl", "insertSegmentWithAction:atIndex:animated:", "v36@0:8@16Q24B32"),
        ("UISegmentedControl", "setAction:forSegmentAtIndex:", "v32@0:8@16Q24"),
        ("UISegmentedControl", "actionForSegmentAtIndex:", "@24@0:8Q16"),
        ("UISegmentedControl", "insertSegmentWithTitle:atIndex:animated:", "v36@0:8@16Q24B32"),
        ("UISegmentedControl", "insertSegmentWithImage:atIndex:animated:", "v36@0:8@16Q24B32"),
        ("UISegmentedControl", "removeSegmentAtIndex:animated:", "v28@0:8Q16B24"),
        ("UISegmentedControl", "setTitle:forSegmentAtIndex:", "v32@0:8@16Q24"),
        ("UISegmentedControl", "titleForSegmentAtIndex:", "@24@0:8Q16"),
        ("UISegmentedControl", "setImage:forSegmentAtIndex:", "v32@0:8@16Q24"),
        ("UISegmentedControl", "imageForSegmentAtIndex:", "@24@0:8Q16"),
        ("UISegmentedControl", "setWidth:forSegmentAtIndex:", "v32@0:8d16Q24"),
        ("UISegmentedControl", "widthForSegmentAtIndex:", "d24@0:8Q16"),
        ("UISegmentedControl", "setContentOffset:forSegmentAtIndex:", "v40@0:8{CGSize=dd}16Q32"),
        ("UISegmentedControl", "contentOffsetForSegmentAtIndex:", "{CGSize=dd}24@0:8Q16"),
        ("UISegmentedControl", "setEnabled:forSegmentAtIndex:", "v28@0:8B16Q20"),
        ("UISegmentedControl", "isEnabledForSegmentAtIndex:", "B24@0:8Q16"),
        ("UIStackView", "insertArrangedSubview:atIndex:", "v32@0:8@16Q24"),
        ("UITabBarController", "selectedIndex", "Q16@0:8"),
        ("UITabBarController", "setSelectedIndex:", "v24@0:8Q16"),
        ("UITouch", "tapCount", "Q16@0:8"),
        ("UIWebView", "pageCount", "Q16@0:8"),
        ("UIApplication", "beginBackgroundTaskWithExpirationHandler:", "Q24@0:8@?16"),
        ("UIApplication", "endBackgroundTask:", "v24@0:8Q16"),
    ]
    for (name, selector, encoding) in methods {
        let method = NSClassFromString(name).flatMap { class_getInstanceMethod($0, NSSelectorFromString(selector)) }
        let found = method.flatMap { method_getTypeEncoding($0) }.map { String(cString: $0) } ?? "none"
        let expected = encodingWithThisArchitecturesBool(encoding)
        check(found == expected, "-[\(name) \(selector)] is \(expected): \(found)")
    }
    let properties: [(String, String, String)] = [
        ("NSLayoutManager", "numberOfGlyphs", "TQ"),
        ("NSTextContainer", "maximumNumberOfLines", "TQ"),
        ("UIGestureRecognizer", "numberOfTouches", "TQ"),
        ("UILongPressGestureRecognizer", "numberOfTouchesRequired", "TQ"),
        ("UILongPressGestureRecognizer", "numberOfTapsRequired", "TQ"),
        ("UIPanGestureRecognizer", "minimumNumberOfTouches", "TQ"),
        ("UIPanGestureRecognizer", "maximumNumberOfTouches", "TQ"),
        ("UISwipeGestureRecognizer", "numberOfTouchesRequired", "TQ"),
        ("UITapGestureRecognizer", "numberOfTapsRequired", "TQ"),
        ("UITapGestureRecognizer", "numberOfTouchesRequired", "TQ"),
        ("UISegmentedControl", "numberOfSegments", "TQ"),
        ("UITabBarController", "selectedIndex", "TQ"),
        ("UITouch", "tapCount", "TQ"),
        ("UIWebView", "pageCount", "TQ"),
    ]
    for (name, property, type) in properties {
        let attributes = NSClassFromString(name).flatMap { class_getProperty($0, property) }.flatMap { property_getAttributes($0) }
        let found = attributes.map { String(cString: $0) }?.split(separator: ",").first.map(String.init) ?? "none"
        check(found == type, "\(name).\(property) is \(type): \(found)")
    }
}

// Key-value coding goes by those encodings: the largest unsigned number comes back as it went in, not as -1.
@MainActor private func runUnsignedKeyValueTests() {
    let largest = NSNumber(value: UInt.max)
    let pan = UIPanGestureRecognizer()
    pan.setValue(largest, forKey: "maximumNumberOfTouches")
    let read = pan.value(forKey: "maximumNumberOfTouches") as? NSNumber
    check(read?.stringValue == "18446744073709551615", "key-value coding reads an unsigned count: \(read?.stringValue ?? "nil")")
}
