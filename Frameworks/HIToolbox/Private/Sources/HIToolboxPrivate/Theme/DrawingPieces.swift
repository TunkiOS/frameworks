import GraphiteCore
import Graphite2D
import GraphiteAppearance

/// What each HIThemeDraw call paints, from the fields of its draw info, as
/// GraphiteAppearance's areas of flat color.
///
/// The look is the engine's (see `ThemeDrawing` in GraphiteAppearance): flat
/// areas in the theme's brush colors, framed in the frame color, with the
/// selection highlight for what is on or selected. It is not Apple's artwork.
/// A call whose kind or type the system refuses throws the error it answers;
/// one the system accepts and draws nothing for returns no areas.
public enum ThemePieceDrawing {

    // MARK: States and colors

    /// A ThemeDrawState as a caller gives it: one the theme doesn't know
    /// draws as active.
    public static func state(_ raw: UInt32) -> ThemeDrawState {
        ThemeDrawState(rawValue: raw) ?? .active
    }

    /// A ThemeBrush's color, for HIThemeSetFill, HIThemeSetStroke and
    /// HIThemeBrushCreateCGColor.
    ///
    /// QUIRK: HIThemeSetFill and HIThemeSetStroke answer
    /// themeInvalidBrushErr (-30560) for brush 0 and for one past the last,
    /// where HIThemeBrushCreateCGColor answers paramErr and
    /// resNotFound (-192); observed with a bitmap context on macOS 27.0.1,
    /// pinned by `brushErrorsDependOnTheCall`.
    public static func brushColor(_ brush: Int16, forFill: Bool) throws(MacError) -> Theme.Color {
        do throws(MacError) {
            return try Theme.brushCGColor(Int(brush))
        } catch {
            throw forFill ? MacError(-30560) : error
        }
    }

    /// A ThemeTextColor's color, for HIThemeSetTextFill: themeBadTextColorErr
    /// for one the theme doesn't have.
    public static func textColor(_ color: Int16) throws(MacError) -> Theme.Color {
        Theme.Color(try Theme.textColor(Int(color)))
    }

    /// The brush a ThemeBackgroundKind is filled with: a tab's pane, a
    /// placard, a window's header or a list's, and a secondary group box.
    /// Metal and every other kind answer paramErr.
    public static func backgroundBrush(kind: UInt32, state: UInt32) throws(MacError) -> Int16 {
        let isActive = state == ThemeDrawState.active.rawValue
        switch kind {
        case 1: return isActive ? 1 : 2
        case 2, 3, 4: return isActive ? 29 : 30
        case 5: return 36
        default: throw .parameter
        }
    }

    /// HIThemeDrawBackground: the rectangle in its background's color.
    ///
    /// QUIRK: a kind HIThemeApplyBackground refuses draws nothing and answers
    /// noErr; observed with a bitmap context on macOS 27.0.1, pinned by
    /// `backgroundOfUnknownKindDrawsNothing`.
    public static func background(_ rect: Rect, kind: UInt32, state: UInt32) -> [(region: Region, color: Theme.Color)] {
        guard let brush = try? backgroundBrush(kind: kind, state: state), let color = try? Theme.brushCGColor(Int(brush)) else { return [] }
        return [(Region(rect: rect), color)]
    }

    // MARK: Plain pieces

    /// HIThemeDrawPlacard.
    public static func placard(_ rect: Rect, state: UInt32) -> [ThemeFill] {
        ThemeDrawing.piece(.placard, in: rect, state: Self.state(state))
    }

    /// HIThemeDrawSeparator: a line along the longer side's middle.
    public static func separator(_ rect: Rect, state: UInt32) -> [ThemeFill] {
        ThemeDrawing.piece(.separator, in: rect, state: Self.state(state))
    }

    /// HIThemeDrawPaneSplitter: drawn as a separator.
    public static func paneSplitter(_ rect: Rect, state: UInt32) -> [ThemeFill] {
        separator(rect, state: state)
    }

    /// HIThemeDrawTickMark.
    public static func tickMark(_ rect: Rect, state: UInt32) -> [ThemeFill] {
        ThemeDrawing.piece(.tickMark, in: rect, state: Self.state(state))
    }

    /// HIThemeDrawGrabber: a framed area, as a placard is.
    public static func grabber(_ rect: Rect, state: UInt32) -> [ThemeFill] {
        placard(rect, state: state)
    }

    /// HIThemeDrawTabPane.
    public static func tabPane(_ rect: Rect, state: UInt32) -> [ThemeFill] {
        ThemeDrawing.piece(.tabPane, in: rect, state: Self.state(state))
    }

    /// HIThemeDrawHeader: a list's header for kHIThemeHeaderKindList, a
    /// window's for any other kind.
    ///
    /// QUIRK: an unknown kind draws a header and answers noErr; observed
    /// with a bitmap context on macOS 27.0.1, pinned by
    /// `headerOfUnknownKindDrawsWindowHeader`.
    public static func header(_ rect: Rect, kind: UInt32, state: UInt32) -> [ThemeFill] {
        ThemeDrawing.piece(kind == 1 ? .windowListViewHeader : .windowHeader, in: rect, state: Self.state(state))
    }

    /// HIThemeDrawGroupBox: primary or secondary, opaque or not; paramErr for
    /// any other kind.
    public static func groupBox(_ rect: Rect, kind: UInt32, state: UInt32) throws(MacError) -> [ThemeFill] {
        switch kind {
        case 0, 3: return ThemeDrawing.piece(.primaryGroup, in: rect, state: Self.state(state))
        case 1, 4: return ThemeDrawing.piece(.secondaryGroup, in: rect, state: Self.state(state))
        default: throw .parameter
        }
    }

    /// HIThemeDrawFrame: an edit text frame for the text field kinds, a list
    /// box's for kHIThemeFrameListBox, then the focus ring if it has focus.
    ///
    /// QUIRK: an unknown kind draws nothing and answers noErr; observed with
    /// a bitmap context on macOS 27.0.1, pinned by
    /// `frameOfUnknownKindDrawsNothing`.
    public static func frame(_ rect: Rect, kind: UInt32, state: UInt32, isFocused: Bool) -> [ThemeFill] {
        let piece: ThemePiece
        switch kind {
        case 0, 1000, 1001, 1002: piece = .editTextFrame
        case 1: piece = .listBoxFrame
        default: return []
        }
        var fills = ThemeDrawing.piece(piece, in: rect, state: Self.state(state))
        if isFocused { fills += focusRing(rect) }
        return fills
    }

    /// HIThemeDrawGenericWell: filled in when the button is on.
    public static func genericWell(_ rect: Rect, state: UInt32, value: UInt16) -> [ThemeFill] {
        ThemeDrawing.piece(.genericWell(filled: value == 1), in: rect, state: Self.state(state))
    }

    /// HIThemeDrawFocusRect: a ring around the rectangle, or nothing without
    /// the focus.
    public static func focusRect(_ rect: Rect, hasFocus: Bool) -> [ThemeFill] {
        hasFocus ? focusRing(rect) : []
    }

    private static func focusRing(_ rect: Rect) -> [ThemeFill] {
        ThemeDrawing.piece(.focusRect, in: rect, state: .active)
    }

    /// HIThemeDrawChasingArrows: a ring of arrows at the rectangle's top left.
    public static func chasingArrows(_ rect: Rect, index: UInt32, state: UInt32) -> [ThemeFill] {
        ThemeDrawing.chasingArrows(in: rect, index: index, state: Self.state(state))
    }

    /// HIThemeDrawPopupArrow: paramErr for an orientation or size there isn't.
    public static func popupArrow(_ rect: Rect, orientation: UInt16, size: UInt16, state: UInt32) throws(MacError) -> [ThemeFill] {
        guard orientation <= 3, size <= 3 else { throw .parameter }
        return ThemeDrawing.popupArrow(in: rect, orientation: orientation, size: size, state: Self.state(state))
    }

    // MARK: Buttons

    /// HIThemeDrawButton: the button, and the rectangle its label goes in.
    /// paramErr for a kind there isn't.
    public static func button(_ rect: Rect, kind: UInt16, state: UInt32, value: UInt16,
                              adornment: UInt32) throws(MacError) -> (fills: [ThemeFill], label: Rect) {
        guard let kind = ThemeButtonKind(rawValue: kind) else { throw .parameter }
        let button = ThemeButton(kind: kind, bounds: rect, adornment: ThemeButtonAdornment(rawValue: UInt16(truncatingIfNeeded: adornment)))
        return (ThemeDrawing.button(button, state: Self.state(state), isOn: value != 0), button.contentBounds)
    }

    /// HIThemeDrawSegment: a bevel box, highlighted when on.
    public static func segment(_ rect: Rect, state: UInt32, value: UInt16) -> [ThemeFill] {
        ThemeDrawing.button(ThemeButton(kind: .bevel, bounds: rect), state: Self.state(state), isOn: value != 0)
    }

    // MARK: Tabs

    /// A ThemeTabStyle: whether the tab is in front, and its state.
    public static func tabStyle(_ style: UInt16) -> (isFront: Bool, state: ThemeDrawState) {
        switch style {
        case 0: (false, .active)
        case 1: (false, .pressed)
        case 2: (false, .inactive)
        case 3: (true, .active)
        case 4: (true, .inactive)
        case 5: (false, .unavailable)
        default: (true, .unavailable)
        }
    }

    /// HIThemeDrawTab: the tab, framed, its face lighter in front.
    ///
    /// QUIRK: a direction there isn't draws a tab and answers noErr;
    /// observed with a bitmap context on macOS 27.0.1, pinned by
    /// `tabOfUnknownDirectionDrawsNorth`.
    public static func tab(_ rect: Rect, style: UInt16, direction: UInt16) -> [ThemeFill] {
        let (isFront, state) = tabStyle(style)
        return ThemeDrawing.tab(bounds: rect, direction: ThemeTabDirection(rawValue: direction) ?? .north, isFront: isFront, state: state)
    }

    // MARK: Menus

    /// Whether a ThemeMenuState is selected.
    public static func isSelected(menuState: UInt16) -> Bool { menuState & 0xFF == 1 }

    /// HIThemeDrawMenuBarBackground: the bar's color, with a line along its
    /// bottom.
    public static func menuBarBackground(_ rect: Rect) -> [ThemeFill] {
        ThemeDrawing.piece(.menuBarBackground, in: rect, state: .active)
    }

    /// HIThemeDrawMenuTitle: the highlight behind a selected title.
    public static func menuTitle(_ title: Rect, state: UInt16) -> [ThemeFill] {
        ThemeDrawing.menuItem(title, isSelected: isSelected(menuState: state))
    }

    /// HIThemeDrawMenuItem: the highlight behind a selected item; the menu's
    /// background is the caller's to draw first.
    public static func menuItem(_ item: Rect, state: UInt16) -> [ThemeFill] {
        ThemeDrawing.menuItem(item, isSelected: isSelected(menuState: state))
    }

    /// HIThemeDrawMenuSeparator: a line across the item's middle.
    public static func menuSeparator(_ item: Rect) -> [ThemeFill] {
        ThemeDrawing.piece(.menuSeparator, in: item, state: .active)
    }

    /// HIThemeDrawMenuBackground: the menu's shape in white; paramErr for a
    /// ThemeMenuType there isn't.
    public static func menuBackground(_ menu: Rect, type: UInt16) throws(MacError) -> [ThemeFill] {
        [ThemeFill(try ThemeMenu.backgroundRegion(bounds: menu, type: type), .white)]
    }

    // MARK: Tracks

    /// A track from HIThemeTrackDrawInfo's fields; nil for a kind there
    /// isn't. Of the union, a scroll bar reads its view size and a slider its
    /// thumb's direction.
    public static func track(kind: UInt16, bounds: Rect, minimum: Int32, maximum: Int32, value: Int32, attributes: UInt16,
                             viewSize: Int32, thumbDirection: UInt8) -> GraphiteAppearance.ThemeTrack? {
        guard let kind = ThemeTrackKind(rawValue: kind) else { return nil }
        let isScrollBar = kind == .scrollBar || kind == .scrollBarSmall
        let isSlider = kind == .slider || kind == .sliderSmall || kind == .sliderMini
        return GraphiteAppearance.ThemeTrack(kind: kind, bounds: bounds, minimum: minimum, maximum: maximum, value: value,
                          attributes: ThemeTrackAttributes(rawValue: attributes), viewSize: isScrollBar ? viewSize : 0,
                          thumbDirection: (isSlider ? ThemeThumbDirection(rawValue: thumbDirection) : nil) ?? .plain)
    }

    /// A ThemeTrackEnableState: active, or disabled or with nothing to
    /// scroll.
    public static func trackState(_ enableState: UInt8) -> ThemeDrawState { enableState == 0 ? .active : .inactive }

    /// HIThemeDrawTrack: the track, then the ghost of the thumb where it was,
    /// in the frame color.
    public static func track(_ track: GraphiteAppearance.ThemeTrack, enableState: UInt8, ghost: Rect?) -> [ThemeFill] {
        var fills = ThemeDrawing.track(track, state: trackState(enableState))
        if let ghost { fills.append(ThemeFill(ghost, (try? Theme.brushColor(28)) ?? .black)) }
        return fills
    }

    /// HIThemeDrawTrackTickMarks.
    public static func trackTickMarks(_ track: GraphiteAppearance.ThemeTrack, count: Int, enableState: UInt8) -> [ThemeFill] {
        ThemeDrawing.tickMarks(track, count: count, state: trackState(enableState))
    }

    /// HIThemeDrawScrollBarDelimiters: the theme's scroll bars draw their own
    /// edges, so there is nothing to draw.
    public static func scrollBarDelimiters() -> [ThemeFill] { [] }

    // MARK: Windows

    /// A window from HIThemeWindowDrawInfo's fields; nil for a type there
    /// isn't.
    public static func window(type: UInt16, content: Rect, attributes: UInt32, titleWidth: Double) -> ThemeWindow? {
        guard let type = ThemeWindowType(rawValue: type) else { return nil }
        let width = titleWidth.isFinite ? Int16(clamping: Int(max(min(titleWidth, Double(Int16.max)), Double(Int16.min)))) : 0
        return ThemeWindow(type: type, content: content, attributes: ThemeWindowAttributes(rawValue: attributes), titleWidth: width)
    }

    /// HIThemeDrawWindowFrame: the frame and title bar, and where the title
    /// goes.
    public static func windowFrame(_ window: ThemeWindow, state: UInt32) throws(MacError) -> (fills: [ThemeFill], title: Rect) {
        let fills = try ThemeDrawing.window(window, state: Self.state(state))
        return (fills, try window.region(.titleText).bounds)
    }

    /// HIThemeDrawTitleBarWidget: the part of the frame under one of the
    /// title bar's buttons: 0 close, 1 zoom, 2 collapse, 3 close for a
    /// changed document; paramErr for any other.
    public static func titleBarWidget(_ widget: UInt16, of window: ThemeWindow, state: UInt32) throws(MacError) -> [ThemeFill] {
        let code: ThemeWindowRegion = switch widget {
        case 0, 3: .closeBox
        case 1: .zoomBox
        case 2: .collapseBox
        default: throw .parameter
        }
        let region = try window.region(code)
        return try ThemeDrawing.window(window, state: Self.state(state)).compactMap { fill in
            let part = fill.region.intersection(region)
            return part.isEmpty ? nil : ThemeFill(part, fill.color)
        }
    }

    /// HIThemeDrawGrowBox: the box at a corner, or, for
    /// kHIThemeGrowBoxKindNone, the same square in the window's face color.
    public static func growBox(origin: Point, kind: UInt32, direction: UInt16, isSmall: Bool, state: UInt32) -> [ThemeFill] {
        if kind == 1 {
            let bounds = ThemeGrowBox.bounds(origin: origin, direction: direction, isSmall: isSmall)
            return [ThemeFill(bounds, (try? Theme.brushColor(29)) ?? .white)]
        }
        return ThemeDrawing.growBox(origin: origin, direction: direction, isSmall: isSmall, state: Self.state(state))
    }
}
