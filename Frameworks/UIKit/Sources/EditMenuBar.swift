import Foundation
import CoreGraphics

// The edit menu as it is seen: a dark row of buttons beside the text it is
// for. What does not fit in the window is on further pages, and a menu
// within the menu opens in its place. The look is this framework's own.

// The initializers a Swift program uses are in a module above this one, so
// that the two are made here through the classes' own.

/// An action for a button or a menu made in this framework.
func menuAction(_ title: String = "", isOn: Bool = false, _ handler: @escaping UIActionHandler) -> UIAction {
    let action = UIAction()
    action._compatConfigure(title: title, image: nil, identifier: nil, handler: handler)
    action.state = isOn ? .on : .off
    return action
}

/// A menu made in this framework.
func plainMenu(titled title: String = "", of children: [UIMenuElement]) -> UIMenu {
    UIMenu(_compatTitle: title, image: nil, identifier: nil, options: [], children: children)
}

/// The buttons of an edit menu.
final class EditMenuBar: UIView, MadeBySuperview {
    /// One button: what it does, or the menu it opens.
    private struct Entry {
        var title: String
        var isEnabled: Bool
        var isDestructive: Bool
        var run: () -> Void
    }

    private static let height: CGFloat = 40, margin: CGFloat = 8, gap: CGFloat = 8
    private let sender: UIResponder
    private let dismiss: () -> Void
    /// Told of a touch that lands in the window beside the bar.
    var touchedOutside: ((UITouch) -> Void)?
    private var pages: [[Entry]] = []
    private var page = 0
    private var entries: [Entry] = []
    private var target = CGRect.zero
    private var arrow = UIEditMenuArrowDirection.automatic

    /// A bar for a menu whose commands go to a responder; `dismiss` is called before a chosen element runs.
    init(menu: UIMenu, sender: UIResponder, dismiss: @escaping () -> Void) {
        self.sender = sender
        self.dismiss = dismiss
        super.init(frame: .zero)
        backgroundColor = UIColor(white: 0.15, alpha: 0.95)
        layer.cornerRadius = 10
        clipsToBounds = true
        accessibilityLabel = menu.title
        entries = entries(of: menu)
    }

    required init?(coder: NSCoder) { nil }

    /// Whether the menu has nothing to choose.
    var isEmpty: Bool { entries.isEmpty }

    private func entries(of menu: UIMenu) -> [Entry] {
        menu.children.flatMap { element -> [Entry] in
            if let inner = element as? UIMenu {
                if inner.options.contains(.displayInline) { return entries(of: inner) }
                guard !inner.children.isEmpty else { return [] }
                return [Entry(title: inner.title, isEnabled: true, isDestructive: false) { [weak self] in self?.open(inner) }]
            }
            if let action = element as? UIAction {
                guard !action.attributes.contains(.hidden) else { return [] }
                return [Entry(title: action.title, isEnabled: !action.attributes.contains(.disabled), isDestructive: action.attributes.contains(.destructive)) { [weak self] in
                    // Held here, as ending the menu lets go of the bar.
                    guard let self else { return }
                    self.dismiss()
                    action.perform(sender: self.sender)
                }]
            }
            if let command = element as? UICommand {
                guard !command.attributes.contains(.hidden) else { return [] }
                return [Entry(title: command.title, isEnabled: !command.attributes.contains(.disabled), isDestructive: command.attributes.contains(.destructive)) { [weak self] in
                    guard let self else { return }
                    self.dismiss()
                    (self.sender.target(forAction: command.action, withSender: command) as? NSObject)?.perform(command.action, with: command)
                }]
            }
            return []
        }
    }

    /// Tells the bars of a window about a touch that begins, except the one it lands in; false when there are none to tell.
    static func touch(_ touch: UITouch, landedIn window: UIWindow, on hit: UIView?) -> Bool {
        let others = window.subviews.compactMap { $0 as? EditMenuBar }.filter { !(hit?.isDescendant(of: $0) ?? false) }
        others.forEach { $0.touchedOutside?(touch) }
        return !others.isEmpty
    }

    /// Shows a menu within the menu.
    private func open(_ menu: UIMenu) {
        entries = entries(of: menu)
        guard !entries.isEmpty else { return dismiss() }
        arrange()
    }

    /// Lays the buttons out beside a rectangle of the window: above it, or below where there is no room or the arrow is to
    /// point up.
    func place(at target: CGRect, arrow: UIEditMenuArrowDirection) {
        self.target = target
        self.arrow = arrow
        arrange()
    }

    private func button(_ title: String, enabled: Bool = true, destructive: Bool = false) -> UIButton {
        let button = UIButton(frame: .zero)
        button.setTitle(title, for: .normal)
        button.setTitleColor(destructive ? .systemRed : .white, for: .normal)
        button.setTitleColor(UIColor(white: 0.6, alpha: 1), for: .disabled)
        button.titleLabel?.font = UIFont.systemFont(ofSize: 14)
        button.isEnabled = enabled
        let width = (title as NSString).size(withAttributes: [.font: UIFont.systemFont(ofSize: 14)]).width
        button.frame = CGRect(x: 0, y: 0, width: width.rounded(.up) + 24, height: Self.height)
        return button
    }

    /// Divides the buttons into pages as wide as the window allows, and shows the first.
    private func arrange() {
        guard let window = superview else { return }
        let most = max(window.bounds.width - 2 * Self.margin - 2 * Self.height, Self.height)
        pages = [[]]
        var width: CGFloat = 0
        for entry in entries {
            let next = button(entry.title).frame.width
            if width + next > most, !pages[pages.count - 1].isEmpty { pages.append([]); width = 0 }
            pages[pages.count - 1].append(entry)
            width += next
        }
        show(0)
    }

    private func show(_ index: Int) {
        page = index
        subviews.forEach { $0.removeFromSuperview() }
        var x: CGFloat = 0
        func add(_ button: UIButton, _ run: @escaping () -> Void) {
            button.addAction(menuAction { _ in run() }, for: .touchUpInside)
            button.frame.origin.x = x
            x += button.frame.width
            addSubview(button)
        }
        if index > 0 { add(button("\u{25C0}")) { [weak self] in self?.show(index - 1) } }
        for entry in pages[index] { add(button(entry.title, enabled: entry.isEnabled, destructive: entry.isDestructive), entry.run) }
        if index < pages.count - 1 { add(button("\u{25B6}")) { [weak self] in self?.show(index + 1) } }
        guard let window = superview else { return }
        let above = target.minY - Self.gap - Self.height
        let below = min(target.maxY + Self.gap, window.bounds.height - Self.height)
        let y = above < window.safeAreaInsets.top || arrow == .up ? below : above
        let left = min(max(target.midX - x / 2, Self.margin), max(window.bounds.width - x - Self.margin, Self.margin))
        frame = CGRect(x: left, y: y, width: x, height: Self.height)
    }
}
