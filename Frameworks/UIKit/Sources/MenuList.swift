import Foundation
import CoreGraphics
import UIKitPrivate

// A menu as it is seen: a column of rows on a rounded card. A menu inside the menu opens in the card's place, under a
// row that leads back; one shown inline is a group of rows, a palette a row of pictures. The look is this framework's
// own; what is shown, and in which order, follows the documentation.

/// Something a menu's card shows.
@MainActor enum MenuItem {
    case element(UIMenuElement)
    /// A command that nothing performs.
    case dead(UICommand)
    /// An element whose provider has not answered yet, with its title.
    case waiting(String)
    /// Back out of the menu that is open.
    case back(String)

    var title: String {
        switch self {
        case .element(let element): return element.title
        case .dead(let command): return command.title
        case .waiting(let title), .back(let title): return title
        }
    }

    var element: UIMenuElement? {
        switch self {
        case .element(let element): return element
        case .dead(let command): return command
        default: return nil
        }
    }

    var state: UIMenuElement.State { element.flatMap { MenuLeaves.state(of: $0) } ?? .off }

    var attributes: UIMenuElement.Attributes {
        switch self {
        case .waiting: return .disabled
        case .back: return []
        case .dead(let command): return command.attributes.union(.disabled)
        case .element(let element):
            if let action = element as? UIAction { return action.attributes }
            if let command = element as? UICommand { return command.attributes }
            return (element as? UIMenu)?.options.contains(.destructive) ?? false ? .destructive : []
        }
    }

    /// The picture beside the title: the one for an element that is on, if it has one, unless pictures are not wanted.
    var image: UIImage? {
        guard let element, element.elementRecord.imageVisibility != MenuItem.hiddenImage else { return nil }
        if state == .on, let selected = (element as? UIAction)?.selectedImage ?? (element as? UICommand)?.selectedImage { return selected }
        return element.image
    }

    /// `UIMenuElementImageVisibilityHidden`, which the oldest systems this is built for do not name.
    private static let hiddenImage = 2
}

/// A row of a menu, or one of the elements beside each other in it.
final class MenuRowView: UIView {
    enum Look { case wide, medium, small }

    static let margin: CGFloat = 16, stateWidth: CGFloat = 22, imageWidth: CGFloat = 30, least: CGFloat = 44
    let item: MenuItem
    let look: Look
    private weak var list: MenuListView?
    private let titleLabel = UILabel(), subtitleLabel = UILabel(), stateLabel = UILabel(), openLabel = UILabel()
    private let imageView = UIImageView()
    private let showsStates: Bool

    /// Whether the row is under a finger or the pointer.
    var isHighlighted = false {
        didSet {
            guard isHighlighted != oldValue else { return }
            updateBackground()
            if #available(iOS 27.0, macCatalyst 27.0, *), let element = item.element { element.highlightStateUpdateHandler?(element, isHighlighted) }
        }
    }

    var isEnabled: Bool { !item.attributes.contains(.disabled) }

    init(_ item: MenuItem, look: Look, showsStates: Bool, titleLines: Int, in list: MenuListView) {
        self.item = item
        self.look = look
        self.list = list
        self.showsStates = showsStates
        super.init(frame: .zero)
        let attributes = item.attributes
        let color: UIColor = attributes.contains(.destructive) ? .systemRed : .label
        titleLabel.text = item.title
        titleLabel.textColor = color
        titleLabel.font = UIFont.systemFont(ofSize: look == .wide ? 17 : 12)
        titleLabel.numberOfLines = look == .wide ? (titleLines == Int.max ? 0 : max(titleLines, 0)) : 1
        subtitleLabel.text = item.element?.subtitle
        subtitleLabel.textColor = .secondaryLabel
        subtitleLabel.font = UIFont.systemFont(ofSize: 12)
        subtitleLabel.numberOfLines = 0
        stateLabel.text = item.state == .on ? "\u{2713}" : item.state == .mixed ? "\u{2212}" : nil
        stateLabel.textColor = color
        stateLabel.font = UIFont.systemFont(ofSize: 15)
        openLabel.text = item.element is UIMenu ? "\u{203A}" : { if case .back = item { return "\u{2039}" } else { return nil } }()
        openLabel.textColor = .secondaryLabel
        openLabel.font = UIFont.systemFont(ofSize: 20)
        imageView.image = item.image
        imageView.contentMode = .scaleAspectFit
        imageView.tintColor = color
        // Beside each other, elements without a picture show their titles.
        if look != .wide {
            titleLabel.textAlignment = .center
            titleLabel.isHidden = look == .small && item.image != nil
        }
        for view in [imageView, titleLabel, subtitleLabel, stateLabel, openLabel] { addSubview(view) }
        if !isEnabled { alpha = 0.4 }
        isAccessibilityElement = true
        accessibilityLabel = item.title
        var traits = UIAccessibilityTraits.button.rawValue
        if !isEnabled { traits |= UIAccessibilityTraits.notEnabled.rawValue }
        if item.state == .on { traits |= UIAccessibilityTraits.selected.rawValue }
        accessibilityTraits = UIAccessibilityTraits(rawValue: traits)
        updateBackground()
    }

    required init?(coder: NSCoder) { nil }

    private func updateBackground() {
        // Beside each other there is no room for a mark, so that an element that is on is filled.
        backgroundColor = isHighlighted ? .systemFill : look != .wide && item.state == .on ? .secondarySystemFill : nil
    }

    /// Where the title starts and how wide it may be, in a row of a width.
    private func titleSpan(_ width: CGFloat) -> (x: CGFloat, width: CGFloat) {
        var x = Self.margin
        if showsStates { x += Self.stateWidth }
        if case .back = item { x += Self.stateWidth }
        if imageView.image != nil { x += Self.imageWidth }
        return (x, max(0, width - x - Self.margin - (item.element is UIMenu ? Self.stateWidth : 0)))
    }

    /// The height of the row across a width.
    func height(width: CGFloat) -> CGFloat {
        guard look == .wide else { return look == .medium ? 60 : Self.least }
        let room = CGSize(width: titleSpan(width).width, height: .greatestFiniteMagnitude)
        var height = titleLabel.sizeThatFits(room).height
        if subtitleLabel.text != nil { height += subtitleLabel.sizeThatFits(room).height + 2 }
        return max(Self.least, height.rounded(.up) + 22)
    }

    override func layoutSubviews() {
        super.layoutSubviews()
        let size = bounds.size
        guard look == .wide else {
            let titled = !titleLabel.isHidden
            let pictured = imageView.image != nil
            imageView.frame = CGRect(x: (size.width - 24) / 2, y: titled ? 10 : (size.height - 24) / 2, width: 24, height: 24)
            titleLabel.frame = pictured ? CGRect(x: 4, y: size.height - 22, width: max(0, size.width - 8), height: 16) : CGRect(x: 4, y: 0, width: max(0, size.width - 8), height: size.height)
            return
        }
        var x = Self.margin
        let marked = CGRect(x: x, y: 0, width: Self.stateWidth, height: size.height)
        stateLabel.frame = marked
        if case .back = item { openLabel.frame = marked } else {
            openLabel.frame = CGRect(x: size.width - Self.margin - 8, y: 0, width: 12, height: size.height)
        }
        if showsStates { x += Self.stateWidth }
        imageView.frame = CGRect(x: x, y: (size.height - 22) / 2, width: 22, height: 22)
        let span = titleSpan(size.width)
        let title = titleLabel.sizeThatFits(CGSize(width: span.width, height: .greatestFiniteMagnitude)).height
        let subtitle = subtitleLabel.text == nil ? 0 : subtitleLabel.sizeThatFits(CGSize(width: span.width, height: .greatestFiniteMagnitude)).height + 2
        let top = ((size.height - title - subtitle) / 2).rounded()
        titleLabel.frame = CGRect(x: span.x, y: top, width: span.width, height: title)
        subtitleLabel.frame = CGRect(x: span.x, y: top + title + 2, width: span.width, height: max(0, subtitle - 2))
    }

    // A finger that slides over the menu takes the highlight along, and chooses where it lifts.

    override func touchesBegan(_ touches: Set<UITouch>, with event: UIEvent?) { follow(touches) }
    override func touchesMoved(_ touches: Set<UITouch>, with event: UIEvent?) { follow(touches) }
    override func touchesEnded(_ touches: Set<UITouch>, with event: UIEvent?) {
        guard let list, let touch = touches.first else { return }
        list.release(at: touch.location(in: list))
    }
    override func touchesCancelled(_ touches: Set<UITouch>, with event: UIEvent?) { list?.highlight(nil) }

    private func follow(_ touches: Set<UITouch>) {
        guard let list, let touch = touches.first else { return }
        list.highlight(at: touch.location(in: list))
    }
}

/// The card with a menu's rows.
final class MenuListView: UIView {
    static let width: CGFloat = 250, groupGap: CGFloat = 8, titleHeight: CGFloat = 32

    /// The menu shown first.
    private(set) var root: UIMenu
    /// The menus opened within it, each inside the one before.
    private(set) var opened: [UIMenu] = []
    /// Where commands start looking for something that takes them.
    private let responder: UIResponder
    /// Called with an action or command that is chosen.
    var choose: ((UIMenuElement) -> Void)?
    /// Called when the rows changed.
    var rowsChanged: (() -> Void)?
    /// Whether the first element is at the bottom.
    var isReversed = false {
        didSet { if isReversed != oldValue { arrange(keepsPlace: false) } }
    }

    /// Finds rows by what is typed.
    var typeSelect = MenuTypeSelect()
    private let scroll = UIScrollView()
    private(set) var rows: [MenuRowView] = []
    /// The rows of palettes that are scrolled across, in order.
    private var strips: [UIScrollView] = []
    private(set) var highlighted: MenuRowView?
    /// What providers answered while the menu shows, by element; nil for one that has not answered.
    private var answers: [ObjectIdentifier: [UIMenuElement]?] = [:]
    private var isArranging = false
    private var contentHeight: CGFloat = 0

    init(menu: UIMenu, responder: UIResponder) {
        root = menu
        self.responder = responder
        super.init(frame: CGRect(x: 0, y: 0, width: Self.width, height: 0))
        backgroundColor = .secondarySystemBackground
        layer.cornerRadius = 14
        clipsToBounds = true
        scroll.alwaysBounceVertical = false
        scroll.backgroundColor = nil
        addSubview(scroll)
        addGestureRecognizer(UIHoverGestureRecognizer(target: self, action: #selector(hovered(_:))))
        arrange(keepsPlace: false)
    }

    required init?(coder: NSCoder) { nil }

    /// Whether there is nothing to show.
    var isEmpty: Bool { rows.isEmpty }

    /// The size of the card with every row in sight.
    var fullSize: CGSize { CGSize(width: Self.width, height: contentHeight) }

    /// Shows another menu, keeping the menus open that it still has.
    func show(_ menu: UIMenu) {
        root = menu
        var parent = menu
        var kept: [UIMenu] = []
        for old in opened {
            guard let same = submenus(of: parent).first(where: { $0.identifier == old.identifier }) else { break }
            kept.append(same)
            parent = same
        }
        let isSame = kept.count == opened.count
        opened = kept
        reload(keepsPlace: isSame)
    }

    /// Reads the menu's elements again, as they may have changed. The rows stay scrolled to where they are, unless
    /// another menu shows from now on.
    func reload(keepsPlace: Bool = true) {
        arrange(keepsPlace: keepsPlace)
        rowsChanged?()
    }

    private func submenus(of menu: UIMenu) -> [UIMenu] {
        menu.children.compactMap { $0 as? UIMenu }.flatMap { [$0] + ($0.options.contains(.displayInline) ? submenus(of: $0) : []) }
    }

    // MARK: Elements

    private func size(of menu: UIMenu) -> MenuItemSize {
        switch menu.preferredElementSize {
        case .small: return .small
        case .medium: return .medium
        default: return .large
        }
    }

    /// The elements of a menu, those of deferred elements in their place.
    private func entries(of elements: [UIMenuElement]) -> [MenuEntry<MenuItem>] {
        elements.flatMap { element -> [MenuEntry<MenuItem>] in
            if let deferred = element as? UIDeferredMenuElement {
                guard let answered = answer(of: deferred) else { return [MenuEntry(.waiting(deferred.title))] }
                return entries(of: answered)
            }
            if let menu = element as? UIMenu {
                if menu.options.contains(.displayInline) {
                    return [MenuEntry(.element(menu), kind: .inline(title: menu.title, size: size(of: menu), palette: menu.options.contains(.displayAsPalette),
                                                                   entries(of: menu.children)))]
                }
                return [MenuEntry(.element(menu), isHidden: menu.children.isEmpty)]
            }
            var item = MenuItem.element(element)
            if let command = element as? UICommand, !validate(command) { item = .dead(command) }
            return [MenuEntry(item, isHidden: item.attributes.contains(.hidden))]
        }
    }

    /// Lets what would perform a command change it before it shows; whether there is something that would.
    private func validate(_ command: UICommand) -> Bool {
        guard let target = responder.target(forAction: command.action, withSender: command) else { return false }
        (target as? UIResponder)?.validate(command)
        return true
    }

    /// The elements a deferred element gives, asked for once while the menu shows; nil until they are there.
    private func answer(of element: UIDeferredMenuElement) -> [UIMenuElement]? {
        let key = ObjectIdentifier(element)
        if let asked = answers[key] { return asked }
        answers[key] = .some(nil)
        element._compatLoadElements { [weak self] elements in
            guard let self else { return }
            self.answers[key] = elements
            if !self.isArranging { self.reload() }
        }
        return answers[key] ?? nil
    }

    // MARK: Rows

    /// How far the rows are scrolled from the first element, which is at the bottom when reversed.
    private var distance: CGFloat {
        get { isReversed ? contentHeight - scroll.frame.height - scroll.contentOffset.y : scroll.contentOffset.y }
        set {
            let most = max(0, contentHeight - scroll.frame.height), kept = max(0, min(newValue, most))
            scroll.contentOffset = CGPoint(x: 0, y: isReversed ? most - kept : kept)
        }
    }

    private func arrange(keepsPlace: Bool) {
        let start = keepsPlace ? distance : 0, across = keepsPlace ? strips.map(\.contentOffset.x) : []
        isArranging = true
        defer { isArranging = false }
        highlight(nil)
        rows.forEach { $0.removeFromSuperview() }
        rows = []
        strips = []
        scroll.subviews.forEach { $0.removeFromSuperview() }
        let menu = opened.last ?? root
        var sections = MenuListing.sections(of: entries(of: menu.children), title: opened.isEmpty ? menu.title : "", size: size(of: menu),
                                            palette: menu.options.contains(.displayAsPalette))
        if isReversed { sections = MenuListing.reversed(sections) }
        let marks = sections.contains { $0.lines.contains { if case .row(let item) = $0 { return item.state != .off } else { return false } } }
        let lines = menu.displayPreferences?.maximumNumberOfTitleLines ?? Int.max
        var y: CGFloat = 0
        func add(_ item: MenuItem, _ look: MenuRowView.Look) -> MenuRowView {
            let row = MenuRowView(item, look: look, showsStates: marks && look == .wide, titleLines: lines, in: self)
            rows.append(row)
            return row
        }
        func separate(_ height: CGFloat, inset: CGFloat = 0) {
            let line = UIView(frame: CGRect(x: inset, y: y, width: Self.width - inset, height: height))
            line.backgroundColor = height > 1 ? .tertiarySystemFill : .separator
            line.isUserInteractionEnabled = false
            scroll.addSubview(line)
            y += height
        }
        if !opened.isEmpty {
            let back = add(.back(menu.title), .wide)
            back.frame = CGRect(x: 0, y: 0, width: Self.width, height: back.height(width: Self.width))
            scroll.addSubview(back)
            y = back.frame.maxY
        }
        for (index, section) in sections.enumerated() {
            if index > 0 || !opened.isEmpty { separate(Self.groupGap) }
            if !section.title.isEmpty {
                let title = UILabel(frame: CGRect(x: MenuRowView.margin, y: y, width: Self.width - 2 * MenuRowView.margin, height: Self.titleHeight))
                title.text = section.title
                title.font = UIFont.systemFont(ofSize: 12)
                title.textColor = .secondaryLabel
                scroll.addSubview(title)
                y += Self.titleHeight
            }
            for (number, line) in section.lines.enumerated() {
                if number > 0 { separate(0.5, inset: MenuRowView.margin) }
                switch line {
                case .row(let item):
                    let row = add(item, .wide)
                    row.frame = CGRect(x: 0, y: y, width: Self.width, height: row.height(width: Self.width))
                    scroll.addSubview(row)
                    y = row.frame.maxY
                case .strip(let items, let size):
                    y += place(items.map { add($0, size == .small ? .small : .medium) }, in: scroll, at: y, width: Self.width / CGFloat(items.count))
                case .palette(let items):
                    // More elements than fit are scrolled across.
                    let strip = UIScrollView(frame: CGRect(x: 0, y: y, width: Self.width, height: MenuRowView.least))
                    strip.backgroundColor = nil
                    let width = max(MenuRowView.least, Self.width / CGFloat(items.count))
                    let height = place(items.map { add($0, .small) }, in: strip, at: 0, width: width)
                    strip.contentSize = CGSize(width: width * CGFloat(items.count), height: height)
                    strip.isScrollEnabled = strip.contentSize.width > Self.width
                    if strips.count < across.count {
                        strip.contentOffset.x = max(0, min(across[strips.count], strip.contentSize.width - Self.width))
                    }
                    strips.append(strip)
                    scroll.addSubview(strip)
                    y += height
                }
            }
        }
        contentHeight = y
        scroll.contentSize = CGSize(width: Self.width, height: y)
        distance = start
        setNeedsLayout()
    }

    /// Puts elements beside each other, and gives their height.
    private func place(_ rows: [MenuRowView], in view: UIView, at y: CGFloat, width: CGFloat) -> CGFloat {
        let height = rows.map { $0.height(width: width) }.max() ?? 0
        for (index, row) in rows.enumerated() {
            row.frame = CGRect(x: CGFloat(index) * width, y: y, width: width, height: height)
            view.addSubview(row)
        }
        return height
    }

    override func layoutSubviews() {
        super.layoutSubviews()
        let place = distance, wasCut = scroll.frame.height
        scroll.frame = bounds
        scroll.isScrollEnabled = contentHeight > bounds.height
        if wasCut != bounds.height { distance = place }
    }

    // MARK: Choosing

    /// The row at a point of the card that can be chosen.
    private func row(at point: CGPoint) -> MenuRowView? {
        guard bounds.contains(point) else { return nil }
        return rows.first { $0.isEnabled && $0.bounds.contains($0.convert(point, from: self)) }
    }

    /// Highlights the row at a point, and no other.
    func highlight(at point: CGPoint?) {
        highlight(point.flatMap { self.row(at: $0) })
    }

    /// Highlights a row, and no other.
    func highlight(_ row: MenuRowView?) {
        guard row !== highlighted else { return }
        highlighted?.isHighlighted = false
        highlighted = row
        row?.isHighlighted = true
    }

    /// Chooses the row at a point.
    func release(at point: CGPoint) {
        let row = row(at: point)
        highlight(nil)
        if let row { pick(row) }
    }

    /// Chooses a row: a menu opens, the way back closes one, and an action or command is handed on.
    func pick(_ row: MenuRowView) {
        switch row.item {
        case .back:
            opened.removeLast()
            reload(keepsPlace: false)
        case .waiting, .dead:
            break
        case .element(let element):
            if let menu = element as? UIMenu {
                opened.append(menu)
                reload(keepsPlace: false)
            } else {
                choose?(element)
            }
        }
    }

    /// Scrolls the menu, and the palette a row is in, so that the row can be seen.
    func show(_ row: MenuRowView) {
        if let strip = row.superview as? UIScrollView, strip !== scroll { strip.scrollRectToVisible(row.frame, animated: false) }
        scroll.scrollRectToVisible(row.convert(row.bounds, to: scroll), animated: false)
    }

    @objc private func hovered(_ recognizer: UIHoverGestureRecognizer) {
        highlight(at: recognizer.state == .ended ? nil : recognizer.location(in: self))
    }
}
