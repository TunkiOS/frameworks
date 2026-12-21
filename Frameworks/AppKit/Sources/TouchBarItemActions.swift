#if os(macOS)
import Foundation

/// The target of the controls a touch bar item shows: it passes a press on
/// as the item's own action, with the item as the sender, as the item's
/// documentation describes.
final class TouchBarActionRelay: NSObject {
    /// The item whose action is sent.
    weak var item: NSTouchBarItem?
    /// Runs before the action is sent, to bring the item up to date with
    /// its control.
    var willSend: (() -> Void)?
    /// The item's target and action at the time of sending.
    var message: () -> (target: AnyObject?, action: Selector?)

    /// A relay for an item, reading its target and action when sent.
    init(item: NSTouchBarItem, message: @escaping () -> (target: AnyObject?, action: Selector?)) {
        self.item = item
        self.message = message
    }

    /// Sends the item's action from the item.
    @objc func send(_ sender: Any?) {
        willSend?()
        let (target, action) = message()
        guard let action, let item else { return }
        _ = NSApplication.shared.sendAction(action, to: target, from: item)
    }
}
#endif
