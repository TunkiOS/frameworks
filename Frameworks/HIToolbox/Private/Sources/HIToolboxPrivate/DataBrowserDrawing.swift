// Drawing a data browser in a port. The look is GraphiteAppearance's; the
// program draws its custom items itself. An icon's place is left empty, as
// nothing here draws an IconRef.

import GraphiteAppearance
import GraphiteControls
import GraphiteCore
import Graphite2D
import GraphiteLists
import GraphiteText

/// What the C interface does for a data browser being drawn.
public struct DataBrowserHooks {
    /// The program's own drawing of an item, in the content of its cell.
    public var drawCustom: (_ item: UInt, _ property: UInt, _ state: UInt32, _ content: Rect) -> Void
    /// The text of a menu's item, by its number.
    public var menuText: (_ menu: UInt, _ item: Int32) -> [UInt8]?

    public init(drawCustom: @escaping (UInt, UInt, UInt32, Rect) -> Void = { _, _, _, _ in },
                menuText: @escaping (UInt, Int32) -> [UInt8]? = { _, _ in nil }) {
        self.drawCustom = drawCustom
        self.menuText = menuText
    }
}

/// The types of column beside those of DataBrowserDisplay.
public extension DataBrowserDisplay {
    static var date: UInt32 { 0x6461_7465 }          // 'date'
    static var slider: UInt32 { 0x736C_6472 }        // 'sldr'
    static var checkBox: UInt32 { 0x6368_6278 }      // 'chbx'
    static var progressBar: UInt32 { 0x7072_6F67 }   // 'prog'
    static var relevance: UInt32 { 0x7261_6E6B }     // 'rank'
    static var popUpMenu: UInt32 { 0x6D65_6E75 }     // 'menu'

    /// A date in seconds since 1904, with the parts a column's flags ask
    /// for. The form is our own, the same everywhere; a relative date is
    /// shown as any other.
    static func text(ofDate seconds: Int64, flags: UInt32) -> String {
        func two(_ number: Int64) -> String { number < 10 ? "0\(number)" : "\(number)" }
        func below(_ number: Int64, _ size: Int64) -> (Int64, Int64) {
            let rest = ((number % size) + size) % size
            return ((number - rest) / size, rest)
        }
        let (days, time) = below(seconds, 86400)
        // Days since March 1, 1600: years that start in March end with the
        // leap day. January 1, 1904 is 110,973 days after that.
        let (eras, start) = below(days + 110_973, 146_097)
        var day = start
        let centuries = min(day / 36524, 3)
        day -= centuries * 36524
        let fours = day / 1461
        day -= fours * 1461
        let singles = min(day / 365, 3)
        day -= singles * 365
        let month = (5 * day + 2) / 153, date = day - (153 * month + 2) / 5 + 1
        let year = 1600 + eras * 400 + centuries * 100 + fours * 4 + singles + (month >= 10 ? 1 : 0)
        let shown = "\(month >= 10 ? month - 9 : month + 3)/\(date)/\(year)"
        let hour = time / 3600
        var clock = "\((hour + 11) % 12 + 1):" + two(time / 60 % 60)
        if flags & 1 << 11 != 0 { clock += ":" + two(time % 60) }
        clock += hour < 12 ? " AM" : " PM"
        if flags & 1 << 9 != 0 { return shown }
        if flags & 1 << 10 != 0 { return clock }
        return shown + ", " + clock
    }

    /// Text cut to a width, with an ellipsis where a column's flags say.
    static func cut(_ text: [UInt8], to width: Int, flags: UInt32, measure: ([UInt8]) -> Int) -> [UInt8] {
        let place = flags >> 8 & 3
        guard place != 3, measure(text) > width else { return text }
        func shortened(_ count: Int) -> [UInt8] {
            let ellipsis: UInt8 = 0xC9
            switch place {
            case 1: return [ellipsis] + text.suffix(count)
            case 2: return text.prefix(count) + [ellipsis]
            default: return text.prefix((count + 1) / 2) + [ellipsis] + text.suffix(count / 2)
            }
        }
        // The most characters that fit.
        var low = 0, high = max(0, text.count - 1)
        while low < high {
            let middle = (low + high + 1) / 2
            if measure(shortened(middle)) <= width { low = middle } else { high = middle - 1 }
        }
        return shortened(low)
    }
}

/// Text as the controls here keep it.
func macRoman(_ text: String) -> [UInt8] { text.map { MacRoman.encode(String($0)).flatMap { $0.count == 1 ? $0[0] : nil } ?? 63 } }

public extension DataBrowserModel {

    /// The items in sight, each with a property it is shown by: every column
    /// in a list, and only the identity in a column view.
    func itemsInSight(in bounds: Rect) -> [(item: UInt, properties: [UInt])] {
        let list = layout(in: bounds).list
        guard !list.isEmpty else { return [] }
        let seen = Int(list.bottom) - Int(list.top)
        switch style {
        case .list:
            let all = items.rows, properties = columns.all.map(\.id)
            guard var row = rows.row(at: scrollPosition.top, in: items) else { return [] }
            var top = rows.top(ofRow: row, in: items) - scrollPosition.top
            var found: [(UInt, [UInt])] = []
            while row < all.count, top < seen {
                found.append((all[row], properties))
                top += max(1, rows.height(of: all[row], isOpen: items.isOpen(all[row])))
                row += 1
            }
            return found
        case .columns:
            let count = seen / max(1, rows.commonHeight) + 1
            return path.flatMap { items.children(of: $0).prefix(count).map { ($0, [DataBrowserProperty.identity]) } }
        }
    }

    /// Whether an item's cell is drawn as selected: with minimal
    /// highlighting only the selection column's is, or the first's if there
    /// is none.
    func isHighlighted(_ item: UInt, _ property: UInt) -> Bool {
        guard items.isSelected(item) || (style == .columns && path.contains(item)) else { return false }
        guard style == .list, highlightStyle == 0 else { return true }
        let chosen = columns.all.first { $0.flags & 1 << 16 != 0 } ?? columns.all.first
        return chosen?.id == property
    }

    /// Draws the browser in its bounds, inside the port's clip region.
    func draw(in port: Port, bounds: Rect, isActive: Bool, hasFocus: Bool, fonts: FontRegistry, hooks: DataBrowserHooks) {
        let saved = (port.text, port.foreColor, port.backColor, port.pen, port.clipRegion)
        defer { (port.text, port.foreColor, port.backColor, port.pen, port.clipRegion) = saved }
        DataBrowserPainter(model: self, port: port, bounds: bounds, isActive: isActive, hasFocus: hasFocus, fonts: fonts,
                           hooks: hooks, clip: port.clipRegion).draw()
    }
}

private struct DataBrowserPainter {
    let model: DataBrowserModel
    let port: Port
    let bounds: Rect
    let isActive: Bool
    let hasFocus: Bool
    let fonts: FontRegistry
    let hooks: DataBrowserHooks
    let clip: Region

    private static let grey = RGBColor(red: 0x7777, green: 0x7777, blue: 0x7777)

    private func limit(to rect: Rect) { port.clipRegion = clip.intersection(Region(rect: rect)) }

    private func paint(_ fills: [ThemeFill]) {
        for fill in fills {
            port.foreColor = fill.color
            port.draw(fill.region, pattern: .black, mode: .patCopy)
        }
    }

    private func fill(_ rect: Rect, _ color: RGBColor) { paint([ThemeFill(Region(rect: rect), color)]) }

    private func state(_ isLive: Bool) -> ThemeDrawState { isLive ? .active : .inactive }

    func draw() {
        port.backColor = .white
        let layout = model.layout(in: bounds)
        limit(to: bounds)
        port.perform(.erase, rect: bounds)
        if model.hasFrame { paint(ThemeDrawing.piece(.listBoxFrame, in: bounds.insetBy(dh: 1, dv: 1), state: state(isActive))) }
        if !layout.header.isEmpty { drawHeader(layout) }
        for (item, properties) in model.itemsInSight(in: bounds) {
            drawRow(item, properties, in: layout.list)
        }
        guard model.style == .columns else { return }
        // A line after each column.
        limit(to: layout.list)
        for index in 1 ... model.path.count {
            let edge = Int(layout.list.left) + index * model.columns.commonWidth - model.scrollPosition.left - 1
            let line = Rect(left: Int16(clamping: edge), top: layout.list.top, right: Int16(clamping: edge + 1), bottom: layout.list.bottom)
            fill(line, Self.grey)
        }
    }

    /// The columns' titles, and beside that of the one that sorts an arrow.
    private func drawHeader(_ layout: BrowserLayout) {
        limit(to: layout.header)
        paint(ThemeDrawing.piece(.windowListViewHeader, in: layout.header, state: state(isActive)))
        for column in model.columns.all {
            guard let left = model.columns.left(of: column.id) else { continue }
            let start = Int(layout.header.left) + left - model.scrollPosition.left
            let place = Rect(left: Int16(clamping: start), top: layout.header.top,
                             right: Int16(clamping: start + model.columns.width(of: column)), bottom: layout.header.bottom)
            guard !place.isEmpty, place.intersects(layout.header) else { continue }
            let sorts = model.sortProperty == column.id, button = ThemeButton(kind: .listHeader, bounds: place)
            limit(to: layout.header)
            paint(ThemeDrawing.button(button, state: state(isActive), isOn: sorts))
            var title = place.insetBy(dh: 4, dv: 0)
            title.left = title.left &+ Int16(clamping: column.titleOffset)
            if sorts {
                let top = place.top &+ Int16((place.height - 5) / 2)
                let arrow = Rect(left: title.right &- 8, top: top, right: title.right, bottom: top &+ 5)
                if arrow.left > place.left {
                    paint(ThemeDrawing.popupArrow(in: arrow, orientation: column.order == .decreasing ? 1 : 3, size: 2, state: state(isActive)))
                    title.right = arrow.left &- 2
                }
            }
            drawText(macRoman(column.title), in: title, within: layout.header, color: isActive ? (sorts ? .white : .black) : Self.grey, flags: 2 << 8)
        }
    }

    private func drawRow(_ item: UInt, _ properties: [UInt], in list: Rect) {
        let isLive = isActive && model.isActive(item)
        let showsFocus = isActive && hasFocus
        let highlight = (try? Theme.brushColor(showsFocus ? -5 : -4)) ?? Self.grey
        var isFilled = false
        for property in properties {
            guard case .success(let cell) = model.cell(item, property, in: bounds) else { continue }
            let isHighlighted = model.isHighlighted(item, property)
            if isHighlighted {
                limit(to: list)
                if model.style == .list, model.highlightStyle != 0 {
                    // The whole row, once.
                    if !isFilled { fill(Rect(left: list.left, top: cell.enclosing.top, right: list.right, bottom: cell.enclosing.bottom), highlight) }
                    isFilled = true
                } else {
                    fill(cell.enclosing, highlight)
                }
            }
            guard cell.enclosing.intersects(list) else { continue }
            drawCell(cell, item, property, in: list, isLive: isLive, color: !isLive ? Self.grey : isHighlighted && showsFocus ? .white : .black)
        }
    }

    private func drawCell(_ cell: BrowserCell, _ item: UInt, _ property: UInt, in list: Rect, isLive: Bool, color: RGBColor) {
        limit(to: cell.enclosing.intersection(list))
        let column = model.columns[property], isList = model.style == .list
        if let triangle = cell.triangle, model.isContainer(item) {
            let button = ThemeButton(kind: .disclosureTriangle, bounds: triangle)
            paint(ThemeDrawing.button(button, state: state(isLive), isOn: model.items.isOpen(item)))
        }
        if !isList, model.isContainer(item) {
            let right = cell.enclosing.right &- 4, top = cell.enclosing.top &+ Int16((cell.enclosing.height - 7) / 2)
            paint(ThemeDrawing.popupArrow(in: Rect(left: right &- 5, top: top, right: right, bottom: top &+ 7), orientation: 2, size: 2,
                                          state: state(isLive)))
        }
        if let edit = model.edit, edit.item == item, edit.property == property {
            drawEdit(edit, in: cell.text)
            return
        }
        let type = isList ? column?.type ?? 0 : DataBrowserDisplay.iconAndText, flags = column?.flags ?? 0
        if type == DataBrowserDisplay.custom {
            limit(to: cell.content.intersection(list))
            hooks.drawCustom(item, property, model.state(of: item), cell.content)
            return
        }
        guard let data = model.data(item, property) else { return }
        let state = data.drawState.flatMap(ThemeDrawState.init(rawValue:)) ?? self.state(isLive)
        switch type {
        case DataBrowserDisplay.text, DataBrowserDisplay.iconAndText:
            let own = data.color.map { RGBColor(red: $0[0], green: $0[1], blue: $0[2]) }
            drawText(macRoman(data.text ?? ""), in: cell.text, within: list, color: color == .black ? own ?? color : color, flags: flags)
        case DataBrowserDisplay.date:
            guard let date = data.date else { return }
            drawText(macRoman(DataBrowserDisplay.text(ofDate: date, flags: flags)), in: cell.content, within: list, color: color, flags: 2 << 8)
        case DataBrowserDisplay.checkBox:
            // Off, on or mixed.
            let value = data.buttonValue.map(Int32.init) ?? data.value ?? 0
            paint(ThemeDrawing.button(ThemeButton(kind: .checkBox, bounds: cell.content), state: state, isOn: value != 0))
        case DataBrowserDisplay.progressBar, DataBrowserDisplay.relevance, DataBrowserDisplay.slider:
            let kind: ThemeTrackKind = type == DataBrowserDisplay.slider ? .slider : type == DataBrowserDisplay.relevance ? .relevanceBar : .progressBar
            var place = cell.content
            let height = min(Int(place.height), type == DataBrowserDisplay.slider ? 21 : 14)
            place.top = place.top &+ Int16((Int(place.height) - height) / 2)
            place.bottom = place.top &+ Int16(height)
            paint(ThemeDrawing.track(GraphiteAppearance.ThemeTrack(kind: kind, bounds: place, minimum: data.minimum ?? 0, maximum: data.maximum ?? 100, value: data.value ?? 0,
                                                attributes: .horizontal, thumbDirection: ThemeThumbDirection(rawValue: UInt8(flags >> 8 & 0xFF)) ?? .plain),
                                     state: state))
        case DataBrowserDisplay.popUpMenu:
            var area = cell.content
            if flags & 1 << 8 == 0 {
                let button = ThemeButton(kind: .popup, bounds: area.insetBy(dh: 0, dv: 1))
                paint(ThemeDrawing.button(button, state: state, isOn: false))
                area = button.contentBounds
            }
            let text = hooks.menuText(data.menu ?? 0, data.value ?? 0) ?? []
            drawText(text, in: area, within: list, color: flags & 1 << 8 == 0 && isLive ? .black : color, flags: 2 << 8)
        default:
            return
        }
    }

    /// A line of text, its baseline centered in an area, cut to its width.
    private func drawText(_ text: [UInt8], in area: Rect, within list: Rect, color: RGBColor, flags: UInt32) {
        guard !text.isEmpty, !area.isEmpty else { return }
        limit(to: area.intersection(list))
        port.foreColor = color
        let shown = DataBrowserDisplay.cut(text, to: Int(area.width), flags: flags) { port.textWidth(macRoman: $0, fonts: fonts) }
        let metrics = port.fontInfo(fonts: fonts)
        let baseline = Int(area.top) + (Int(area.height) + Int(metrics.ascent) - Int(metrics.descent)) / 2
        port.move(to: Point(v: Int16(clamping: baseline), h: area.left))
        port.drawText(macRoman: shown, fonts: fonts)
    }

    private func drawEdit(_ edit: DataBrowserModel.Edit, in area: Rect) {
        let field = Control(kind: .editText(isPassword: false), bounds: area.insetBy(dh: 2, dv: 2))
        field.text = macRoman(edit.text)
        field.selection = edit.selection
        field.draw(in: port, fonts: fonts)
    }
}

public extension ControlModel {

    private static let browserFonts = FontRegistry()

    /// Draws a data browser, without its scroll bars, which are controls.
    func drawDataBrowser(in port: Port, hooks: DataBrowserHooks) {
        guard let dataBrowser, !dataBrowser.isDrawing else { return }
        dataBrowser.isDrawing = true
        defer { dataBrowser.isDrawing = false }
        let saved = port.text
        defer { port.text = saved }
        if !control.usesOwnersFont || !control.fontStyle.flags.isEmpty { port.text = control.fontStyle.textSettings }
        dataBrowser.draw(in: port, bounds: control.bounds, isActive: control.isActiveInHierarchy && control.isEnabled,
                         hasFocus: control.focusedPart != .none, fonts: Self.browserFonts, hooks: hooks)
    }
}
