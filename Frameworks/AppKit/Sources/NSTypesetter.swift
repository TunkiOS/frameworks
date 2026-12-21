#if os(macOS)
import Foundation

// Typesetters keep their settings; the layout manager lays out the text.

/// The behavior typesetters and layout managers start with.
/// QUIRK: the system reports NSTypesetterBehavior_10_4 (4) as the default behavior and as the behavior of new
/// typesetters and layout managers, not NSTypesetterLatestBehavior; observed on macOS 27.0.1, pinned by TextKitTests.
let defaultBehavior = NSLayoutManager.TypesetterBehavior.behavior_10_4

nonisolated(unsafe) private var sharedConcreteTypesetter: NSATSTypesetter?

@objc @implementation
extension NSTypesetter {
    private var leading = true
    private var behavior = defaultBehavior
    private var hyphenation: Float = 0
    private var padding: CGFloat = 0
    private var bidi = true

    /// Whether font leading is used.
    @objc var usesFontLeading: Bool {
        get { leading }
        set { leading = newValue }
    }
    /// The behavior version.
    @objc var typesetterBehavior: NSLayoutManager.TypesetterBehavior {
        get { behavior }
        set { behavior = newValue }
    }
    /// The hyphenation factor.
    @objc var hyphenationFactor: Float {
        get { hyphenation }
        set { hyphenation = newValue }
    }
    /// The line fragment padding.
    @objc var lineFragmentPadding: CGFloat {
        get { padding }
        set { padding = newValue }
    }
    /// Whether bidirectional processing is on.
    @objc var bidiProcessingEnabled: Bool {
        get { bidi }
        set { bidi = newValue }
    }

    /// The shared concrete typesetter.
    @objc class var sharedSystemTypesetter: NSTypesetter { NSATSTypesetter.shared }

    /// The shared concrete typesetter; there is one behavior here.
    @objc(sharedSystemTypesetterForBehavior:) class func sharedSystemTypesetter(for behavior: NSLayoutManager.TypesetterBehavior) -> Any {
        NSATSTypesetter.shared
    }

    /// The 10.4 behavior, as the system reports.
    @objc class var defaultTypesetterBehavior: NSLayoutManager.TypesetterBehavior { defaultBehavior }
}

@objc @implementation
extension NSATSTypesetter {
    /// The shared typesetter.
    @objc(sharedTypesetter) class var shared: NSATSTypesetter {
        if let sharedConcreteTypesetter { return sharedConcreteTypesetter }
        let typesetter = (NSATSTypesetter.self as NSObject.Type).init() as! NSATSTypesetter
        sharedConcreteTypesetter = typesetter
        return typesetter
    }
}
#endif
