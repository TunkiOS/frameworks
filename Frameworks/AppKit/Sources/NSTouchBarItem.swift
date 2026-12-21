#if os(macOS)
import AppKitPrivate
import Foundation
import ObjectiveC

private final class TouchBarItemState {
    var identifier = NSTouchBarItem.Identifier("")
    var visibilityPriority = NSTouchBarItem.Priority.normal
}

@objc @implementation
extension NSTouchBarItem {
    @nonobjc private var item = TouchBarItemState()

    /// An item with an identifier and the normal priority.
    @objc(initWithIdentifier:) public init(identifier: NSTouchBarItem.Identifier) {
        super.init()
        item.identifier = identifier
    }

    /// An item read from an archive: its identifier and priority.
    @objc(initWithCoder:) public required init?(coder: NSCoder) {
        super.init()
        let identifier = coder.decodeObject(of: NSString.self, forKey: TouchBarArchiveKey.itemIdentifier) as String? ?? ""
        item.identifier = NSTouchBarItem.Identifier(identifier)
        item.visibilityPriority = NSTouchBarItem.Priority(coder.decodeFloat(forKey: TouchBarArchiveKey.itemPriority))
    }

    /// Writes the identifier and priority.
    @objc(encodeWithCoder:) func encode(with coder: NSCoder) {
        coder.encode(item.identifier.rawValue as NSString, forKey: TouchBarArchiveKey.itemIdentifier)
        coder.encode(item.visibilityPriority.rawValue, forKey: TouchBarArchiveKey.itemPriority)
    }

    /// The identifier given.
    @objc var identifier: NSTouchBarItem.Identifier { item.identifier }

    /// The priority; normal unless set.
    @objc var visibilityPriority: NSTouchBarItem.Priority {
        get { item.visibilityPriority }
        set { item.visibilityPriority = newValue }
    }

    /// None: the base class shows nothing.
    @objc var view: NSView? { nil }

    /// None.
    @objc var viewController: NSViewController? { nil }

    /// Empty.
    @objc var customizationLabel: String { "" }

    /// Whether the platform's Touch Bar shows the item.
    @objc(visible) var isVisible: Bool {
        @objc(isVisible) get { TouchBarSinks.current.isShowing(self) }
    }
}
#endif
