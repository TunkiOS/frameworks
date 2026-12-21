#if os(macOS)
import Foundation

@objc @implementation
extension NSDraggingItem {
    private var writer: AnyObject
    private var frameValue = NSRect.zero
    private var provider: (() -> [NSDraggingImageComponent])?
    /// What setDraggingFrame:contents: gave the item to be drawn with.
    @nonobjc final var contents: Any?

    @objc(initWithPasteboardWriter:) init(pasteboardWriter: any NSPasteboardWriting) {
        writer = pasteboardWriter
        super.init()
    }

    @objc var item: Any { writer }

    @objc var draggingFrame: NSRect {
        get { frameValue }
        set { frameValue = newValue }
    }

    @objc var imageComponentsProvider: (() -> [NSDraggingImageComponent])? {
        get { provider }
        set { provider = newValue }
    }

    /// Keeps the frame and the image; the image is drawn as the item's icon.
    @objc(setDraggingFrame:contents:) func setDraggingFrame(_ frame: NSRect, contents: Any?) {
        frameValue = frame
        self.contents = contents
        provider = nil
    }

    @objc var imageComponents: [NSDraggingImageComponent]? { provider?() }
}
#endif
