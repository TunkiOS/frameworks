import Foundation
import CoreGraphics
import UIKitPrivate

// Choosing in an open menu by keys: the arrows move the highlight, Right and Left also open and close a menu in the
// menu, Return and Space choose, Escape puts the menu away, and typing goes to the element whose title starts so.

extension MenuPresentation: KeyEventHandling {
    /// The menu open over a window, the one in front of several.
    static func open(in window: UIWindow) -> MenuPresentation? {
        window.subviews.lazy.reversed().compactMap { $0 as? MenuPresentation }.first { $0.isUserInteractionEnabled }
    }

    /// Takes every key while the menu is open, also those it does nothing with: what is behind it gets none.
    func handleKey(_ stroke: KeyStroke) -> Bool {
        if stroke.isEscape { dismiss?() } else { list.takeKey(stroke, at: KeyDelivery.now, typeSelects: allowsTypeSelect) }
        return true
    }

    /// Only the arrows go on while they are held: a key that chooses, closes or types does so once.
    func repeatsKey(_ stroke: KeyStroke) -> Bool { stroke.arrow != nil }
}

extension MenuListView {
    /// The rows as the keys see them. Those beside each other start at one height.
    private var keyRows: [MenuKeyRow] {
        var line = -1, top = -CGFloat.infinity
        return rows.map { row in
            let frame = row.convert(row.bounds, to: self)
            if frame.minY > top + 0.5 { line += 1; top = frame.minY }
            return MenuKeyRow(line: line, middle: Double(frame.midX), isEnabled: row.isEnabled)
        }
    }

    /// Does what a key does in the menu.
    fileprivate func takeKey(_ stroke: KeyStroke, at time: TimeInterval, typeSelects: Bool) {
        let current = highlighted.flatMap { row in rows.firstIndex { $0 === row } }
        if let move = move(of: stroke) {
            if let next = MenuKeys.next(move, from: current, among: keyRows) { return go(to: rows[next]) }
            // Where nothing is beside a row, Right goes into its menu and Left back out of the one that is open.
            if move == .right, let row = highlighted, row.item.element is UIMenu { pickByKey(row) }
            if move == .left, let back = rows.first(where: { $0.item.isBack }) { pickByKey(back) }
            return
        }
        guard stroke.isPlain || stroke.modifiers & (KeyStroke.command | KeyStroke.control) == 0 else { return }
        if stroke.isReturn || (stroke.isSpace && !typeSelect.isTyping(at: time)) {
            if let row = highlighted, row.isEnabled { pickByKey(row) }
            return
        }
        guard typeSelects, case let .insert(text)? = stroke.edit, !stroke.isTab else { return }
        let titles = rows.map { $0.isEnabled && !$0.item.isBack ? $0.item.title : nil }
        if let found = typeSelect.type(text, at: time, titles: titles, current: current) { go(to: rows[found]) }
    }

    private func move(of stroke: KeyStroke) -> MenuKeyMove? {
        if stroke.isHome { return .first }
        if stroke.isEnd { return .last }
        switch stroke.arrow {
        case .up: return .up
        case .down: return .down
        case .left: return .left
        case .right: return .right
        case nil: return nil
        }
    }

    private func go(to row: MenuRowView) {
        highlight(row)
        show(row)
    }

    /// Chooses a row, and leaves the highlight where the next key goes on from: the first element of a menu that
    /// opened, the menu that was gone back from, or the same element when the menu stays.
    private func pickByKey(_ row: MenuRowView) {
        guard let index = rows.firstIndex(where: { $0 === row }) else { return }
        let depth = opened.count, inner = opened.last
        highlight(nil)
        pick(row)
        typeSelect = MenuTypeSelect()
        guard window != nil else { return }
        if opened.count > depth {
            if let first = rows.first(where: { $0.isEnabled && !$0.item.isBack }) { go(to: first) }
        } else if opened.count < depth {
            if let menu = rows.first(where: { ($0.item.element as? UIMenu)?.identifier == inner?.identifier }) { go(to: menu) }
        } else if rows.indices.contains(index), superview?.isUserInteractionEnabled ?? false {
            go(to: rows[index])
        }
    }
}

extension MenuItem {
    /// Whether the row leads out of the menu that is open.
    fileprivate var isBack: Bool { if case .back = self { return true } else { return false } }
}
