import Foundation
import UIKitPrivate

// What a context menu's action provider is offered: the elements the responder chain puts in the context menu system.

extension UIMenuSystem {
    /// The elements suggested for a context menu opened at a responder.
    ///
    /// The menu starts with the editing commands something in the responder chain performs; then every responder from
    /// that one up to the application's delegate may change it through `buildMenuWithBuilder:`, with the context
    /// system as the builder's.
    @nonobjc static func suggestedActions(from responder: UIResponder) -> [UIMenuElement] {
        let editing = EditMenuCommands.commands(from: responder)
        let group = UIMenu(_compatTitle: "", image: nil, identifier: .standardEdit, options: .displayInline, children: editing)
        let root = UIMenu(_compatTitle: "", image: nil, identifier: .root, options: [], children: [group])
        let builder = MenuTreeBuilder(system: .context, root: root)
        var asked: [UIResponder] = []
        var current: UIResponder? = responder
        while let next = current, !asked.contains(where: { $0 === next }) {
            asked.append(next)
            next.buildMenu(with: builder)
            current = next.next
        }
        return builder.rootMenu.children.filter { ($0 as? UIMenu).map { !$0.children.isEmpty } ?? true }
    }
}
