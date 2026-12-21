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

    /// The provider's components; after setDraggingFrame:contents:, one icon component over the frame's size.
    @objc var imageComponents: [NSDraggingImageComponent]? {
        if let provider { return provider() }
        guard let contents else { return nil }
        let icon = NSDraggingImageComponent(key: .iconKey)
        icon.contents = contents
        icon.frame = NSRect(origin: .zero, size: frameValue.size)
        return [icon]
    }
}

@objc @implementation
extension NSDraggingImageComponent {
    private var kind: NSDraggingItem.ImageComponentKey
    private var drawn: Any?
    private var place = NSRect.zero

    @objc(initWithKey:) init(key: NSDraggingItem.ImageComponentKey) {
        kind = key
        super.init()
    }

    @objc var key: NSDraggingItem.ImageComponentKey {
        get { kind }
        set { kind = NSDraggingItem.ImageComponentKey(rawValue: newValue.rawValue) }
    }

    @objc var contents: Any? {
        get { drawn }
        set { drawn = newValue }
    }

    @objc var frame: NSRect {
        get { place }
        set { place = newValue }
    }
}
#endif
