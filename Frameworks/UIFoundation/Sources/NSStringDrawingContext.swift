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
    /// What a caller asks of a measuring, and what a measuring would answer, below the public interface.
    @nonobjc private var requests = Requests()
    @nonobjc private var keptLayout: Any?
    @nonobjc private var linkAttributes: (() -> Void)?

    @objc override init() { super.init() }

    @objc var minimumScaleFactor: CGFloat {
        get { minimumScale }
        set { minimumScale = newValue }
    }
    @objc var actualScaleFactor: CGFloat { usedScale }
    @objc var totalBounds: CGRect { bounds }
}

/// The plain values of a context that only the system's own callers know of.
private struct Requests {
    var wrapsBeforeCutting = false
    var wantsBaseline = false, wantsScaledHeight = false, wantsScaledBaseline = false, wantsLineCount = false
    var cachesLayout = false
    var mostLines: UInt = 0, renderers: UInt = 0
    var lastBaseline: CGFloat = 0, firstBaseline: CGFloat = 0, scaledHeight: CGFloat = 0, scaledBaseline: CGFloat = 0
    var lineCount: UInt = 0
    var cutShort = false
}

// QUIRK: the system's class answers these sixteen properties, none of them in a public header, and
// SwiftUICore sets five of them on every context it makes. Their names and type encodings were listed
// through the Objective-C runtime on macOS 27.0 and Mac Catalyst 27.0, and each was read in a new context
// (zero, false or nothing) and read back after being set; pinned by StringDrawingContextTests. They are
// kept here and not acted on: no measuring in this repository reads the requests or writes the results.
@objc(UIFoundationRequests) @implementation
extension NSStringDrawingContext {
    @objc var wrapsForTruncationMode: Bool {
        get { requests.wrapsBeforeCutting }
        set { requests.wrapsBeforeCutting = newValue }
    }
    @objc var wantsBaselineOffset: Bool {
        get { requests.wantsBaseline }
        set { requests.wantsBaseline = newValue }
    }
    @objc var wantsScaledLineHeight: Bool {
        get { requests.wantsScaledHeight }
        set { requests.wantsScaledHeight = newValue }
    }
    @objc var wantsScaledBaselineOffset: Bool {
        get { requests.wantsScaledBaseline }
        set { requests.wantsScaledBaseline = newValue }
    }
    @objc var wantsNumberOfLineFragments: Bool {
        get { requests.wantsLineCount }
        set { requests.wantsLineCount = newValue }
    }
    @objc var cachesLayout: Bool {
        get { requests.cachesLayout }
        set { requests.cachesLayout = newValue }
    }
    @objc var maximumNumberOfLines: UInt {
        get { requests.mostLines }
        set { requests.mostLines = newValue }
    }
    @objc var activeRenderers: UInt {
        get { requests.renderers }
        set { requests.renderers = newValue }
    }
    @objc var layout: Any? {
        get { keptLayout }
        set { keptLayout = newValue }
    }
    @objc var linkTextAttributesProvider: (() -> Void)? {
        get { linkAttributes }
        set { linkAttributes = newValue }
    }
    @objc var baselineOffset: CGFloat {
        get { requests.lastBaseline }
        set { requests.lastBaseline = newValue }
    }
    @objc var firstBaselineOffset: CGFloat {
        get { requests.firstBaseline }
        set { requests.firstBaseline = newValue }
    }
    @objc var scaledLineHeight: CGFloat {
        get { requests.scaledHeight }
        set { requests.scaledHeight = newValue }
    }
    @objc var scaledBaselineOffset: CGFloat {
        get { requests.scaledBaseline }
        set { requests.scaledBaseline = newValue }
    }
    @objc var numberOfLineFragments: UInt {
        get { requests.lineCount }
        set { requests.lineCount = newValue }
    }
    @objc var hasTruncatedRanges: Bool {
        get { requests.cutShort }
        set { requests.cutShort = newValue }
    }
}

@objc(UIFoundationResults) @implementation
extension NSStringDrawingContext {
    @objc(_compatRecordScaleFactor:totalBounds:) func _compatRecordScaleFactor(_ scaleFactor: CGFloat, totalBounds: CGRect) {
        usedScale = scaleFactor
        bounds = totalBounds
    }
}
