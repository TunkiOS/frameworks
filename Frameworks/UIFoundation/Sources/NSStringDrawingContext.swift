import Foundation
import CoreGraphics

// A string drawing context holds what AppKit's and UIKit's string drawing is
// told and what it reports. The drawing itself is theirs: each writes its
// results here when it has measured or drawn.

@objc @implementation
extension NSStringDrawingContext {
    @nonobjc private var minimumScale: CGFloat = 0
    /// QUIRK: 0 in a context nothing was measured with, and 1 after a measuring that shrank nothing; observed
    /// with `boundingRect(with:options:context:)` on macOS 27.0 and Mac Catalyst 27.0, pinned by
    /// StringDrawingContextTests.
    @nonobjc private var usedScale: CGFloat = 0
    @nonobjc private var bounds = CGRect.zero

    @objc override init() { super.init() }

    @objc var minimumScaleFactor: CGFloat {
        get { minimumScale }
        set { minimumScale = newValue }
    }
    @objc var actualScaleFactor: CGFloat { usedScale }
    @objc var totalBounds: CGRect { bounds }
}

@objc(UIFoundationResults) @implementation
extension NSStringDrawingContext {
    @objc(_compatRecordScaleFactor:totalBounds:) func _compatRecordScaleFactor(_ scaleFactor: CGFloat, totalBounds: CGRect) {
        usedScale = scaleFactor
        bounds = totalBounds
    }
}
