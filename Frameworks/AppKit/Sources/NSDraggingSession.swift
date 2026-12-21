#if os(macOS)
import Foundation

@objc @implementation
extension NSDraggingSession {
    /// The pasteboard the items were written to.
    @nonobjc final var dragPasteboard = NSPasteboard.pasteboard(withName: .drag)
    /// The number of the event that started the drag.
    @nonobjc final var dragSequence = 0
    /// The pointer, in screen coordinates, as the drag last saw it.
    @nonobjc final var dragLocation = NSPoint.zero
    private var formation = NSDraggingFormation.default
    private var slidesBack = true
    private var leader = 0

    @objc var draggingFormation: NSDraggingFormation {
        get { formation }
        set { formation = newValue }
    }

    @objc var animatesToStartingPositionsOnCancelOrFail: Bool {
        get { slidesBack }
        set { slidesBack = newValue }
    }

    @objc var draggingLeaderIndex: Int {
        get { leader }
        set { leader = newValue }
    }

    @objc var draggingPasteboard: NSPasteboard { dragPasteboard }

    @objc var draggingSequenceNumber: Int { dragSequence }

    @objc var draggingLocation: NSPoint { dragLocation }

    /// Each object the pasteboard reads as one of the classes, as an item.
    @objc(enumerateDraggingItemsWithOptions:forView:classes:searchOptions:usingBlock:)
    func enumerateDraggingItems(options enumOpts: NSDraggingItemEnumerationOptions = [], for view: NSView?, classes classArray: [AnyClass],
                                searchOptions: [NSPasteboard.ReadingOptionKey: Any] = [:],
                                using block: (NSDraggingItem, Int, UnsafeMutablePointer<ObjCBool>) -> Void) {
        let objects = dragPasteboard.readObjects(forClasses: classArray, options: searchOptions) ?? []
        var stop: ObjCBool = false
        for (index, object) in objects.enumerated() {
            guard let writer = object as? NSPasteboardWriting else { continue }
            block(NSDraggingItem(pasteboardWriter: writer), index, &stop)
            if stop.boolValue { break }
        }
    }
}
#endif
