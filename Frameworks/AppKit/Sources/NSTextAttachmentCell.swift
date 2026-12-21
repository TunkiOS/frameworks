#if os(macOS)
import Foundation

// The usual cell of a text attachment: it draws the image and is as big as
// it. The defaults were read from the system's AppKit (macOS 27.0.1) and are
// pinned by TextBlockTests.

@objc @implementation
extension NSTextAttachmentCell {
    /// The attachment; not retained.
    @objc unowned(unsafe) var attachment: NSTextAttachment?

    /// The image's size, or zero without one.
    @objc func cellSize() -> NSSize { image?.size ?? .zero }

    /// No offset: the image sits on the baseline.
    @objc func cellBaselineOffset() -> NSPoint { .zero }

    /// Whether clicks are followed: they are.
    @objc func wantsToTrackMouse() -> Bool { true }

    /// Draws the image filling the frame.
    @objc(drawWithFrame:inView:) public override func draw(withFrame cellFrame: NSRect, in controlView: NSView?) {
        image?.draw(in: cellFrame)
    }

    /// Draws as for any frame.
    @objc(drawWithFrame:inView:characterIndex:) func draw(withFrame cellFrame: NSRect, in controlView: NSView?, characterIndex charIndex: UInt) {
        draw(withFrame: cellFrame, in: controlView)
    }

    /// Draws as for any frame.
    @objc(drawWithFrame:inView:characterIndex:layoutManager:) func draw(withFrame cellFrame: NSRect, in controlView: NSView?, characterIndex charIndex: UInt, layoutManager: NSLayoutManager) {
        draw(withFrame: cellFrame, in: controlView)
    }

    /// Highlighting draws nothing more.
    @objc(highlight:withFrame:inView:) public override func highlight(_ flag: Bool, withFrame cellFrame: NSRect, in controlView: NSView?) {}

    /// Whether the mouse went up inside the frame.
    @objc(trackMouse:inRect:ofView:untilMouseUp:) public override func trackMouse(with theEvent: NSEvent, in cellFrame: NSRect, of controlView: NSView?, untilMouseUp flag: Bool) -> Bool {
        let point = controlView.map { $0.convert(theEvent.locationInWindow, from: nil) } ?? theEvent.locationInWindow
        return cellFrame.contains(point)
    }

    /// Whether clicks on the character are followed: they are.
    @objc(wantsToTrackMouseForEvent:inRect:ofView:atCharacterIndex:) func wantsToTrackMouse(for theEvent: NSEvent, in cellFrame: NSRect, of controlView: NSView?, atCharacterIndex charIndex: UInt) -> Bool { true }

    /// Follows the mouse as for any frame.
    @objc(trackMouse:inRect:ofView:atCharacterIndex:untilMouseUp:) func trackMouse(with theEvent: NSEvent, in cellFrame: NSRect, of controlView: NSView?, atCharacterIndex charIndex: UInt, untilMouseUp flag: Bool) -> Bool {
        trackMouse(with: theEvent, in: cellFrame, of: controlView, untilMouseUp: flag)
    }

    /// The cell's size at the origin, with the baseline offset.
    /// QUIRK: the frame is the cell size at the baseline offset, whatever the line fragment and glyph position; observed on macOS 27.0.1, pinned by TextBlockTests.
    @objc(cellFrameForTextContainer:proposedLineFragment:glyphPosition:characterIndex:) func cellFrame(for textContainer: NSTextContainer, proposedLineFragment lineFrag: NSRect, glyphPosition position: NSPoint, characterIndex charIndex: UInt) -> NSRect {
        NSRect(origin: cellBaselineOffset(), size: cellSize())
    }
}
#endif
