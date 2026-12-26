import Foundation
import ObjectiveC

@objc(Interactions) @implementation
extension UIView {
    /// The interactions the view holds, in the order they were added. Setting the list takes out the ones not in
    /// it and adds the new ones, telling each about its move.
    @objc var interactions: [any UIInteraction] {
        get { interactionList.items }
        set {
            for old in interactionList.items where !newValue.contains(where: { $0 === old }) { removeInteraction(old) }
            for new in newValue where !interactionList.items.contains(where: { $0 === new }) { addInteraction(new) }
            interactionList.items = newValue.reduce(into: []) { list, item in
                if !list.contains(where: { $0 === item }) { list.append(item) }
            }
        }
    }

    /// Adds an interaction, first taking it out of any other view that holds it. The interaction hears
    /// `willMoveToView:` before and `didMoveToView:` after; adding one the view already holds does nothing.
    @objc(addInteraction:) func addInteraction(_ interaction: any UIInteraction) {
        guard !interactionList.items.contains(where: { $0 === interaction }) else { return }
        if let holder = interaction.view, holder !== self { holder.removeInteraction(interaction) }
        interaction.willMove(to: self)
        interactionList.items.append(interaction)
        interaction.didMove(to: self)
    }

    /// Takes an interaction out of the view: it hears `willMoveToView:` and `didMoveToView:` with nil.
    @objc(removeInteraction:) func removeInteraction(_ interaction: any UIInteraction) {
        guard let index = interactionList.items.firstIndex(where: { $0 === interaction }) else { return }
        interaction.willMove(to: nil)
        interactionList.items.remove(at: index)
        interaction.didMove(to: nil)
    }
}

extension UIView {
    /// Tells the interactions that keep something of theirs outside of the view that it went to another window, or to
    /// another superview in the same one.
    @nonobjc func interactionsFollowMove(toWindow windowChanged: Bool) {
        guard let list = objc_getAssociatedObject(self, &interactionListKey) as? InteractionList else { return }
        for item in list.items {
            if windowChanged {
                (item as? UIEditMenuInteraction)?.dismissMenu()
                (item as? UIContextMenuInteraction)?.dismissMenu()
                (item as? UIPointerInteraction)?._compatPointerExited()
                (item as? UIToolTipInteraction).map(ToolTips.end)
            }
            (item as? UIFindInteraction)?.viewMoved()
        }
    }
}

/// The interactions of one view.
final class InteractionList {
    var items: [any UIInteraction] = []
}

private nonisolated(unsafe) var interactionListKey: UInt8 = 0

extension UIView {
    /// The view's interaction list, made when first asked for.
    @nonobjc var interactionList: InteractionList {
        if let list = objc_getAssociatedObject(self, &interactionListKey) as? InteractionList { return list }
        let list = InteractionList()
        objc_setAssociatedObject(self, &interactionListKey, list, .OBJC_ASSOCIATION_RETAIN_NONATOMIC)
        return list
    }
}
