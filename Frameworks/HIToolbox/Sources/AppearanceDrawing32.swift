// The Appearance Manager's QuickDraw drawing, for the 32-bit HIToolbox off
// Apple platforms: GraphiteAppearance gives each piece as areas of the
// theme's colors, which are filled in the current port; the theme's
// brushes and text colors set its pen, background and text.
#if !canImport(Darwin) && !_pointerBitWidth(_64)
import Graphite2D
import GraphiteAppearance
import GraphiteCore
import HIToolboxPrivate
import HIToolboxHeaders

private let noError: Int32 = 0
private var parameterError: Int32 { ThemeStatus.parameter.rawValue }

private typealias EraseProcedure = @convention(c) (UnsafePointer<HIToolboxHeaders.Rect>?, UInt, Int16, UInt8) -> Void
private typealias ButtonLabelProcedure = @convention(c) (UnsafePointer<HIToolboxHeaders.Rect>?, UInt16,
                                                          UnsafePointer<ThemeButtonDrawInfo>?, UInt, Int16, UInt8) -> Void
private typealias TabTitleProcedure = @convention(c) (UnsafePointer<HIToolboxHeaders.Rect>?, UInt16, UInt16, Int16,
                                                       UInt8, UInt) -> Void
private typealias MenuDrawingProcedure = @convention(c) (UnsafePointer<HIToolboxHeaders.Rect>?, Int16, UInt8, Int) -> Void

/// The depth the procedures are told they draw at: the ports here are
/// 32-bit color.
private let depth: Int16 = 32

private func rect(_ rect: HIToolboxHeaders.Rect) -> GraphiteCore.Rect {
    GraphiteCore.Rect(top: rect.top, left: rect.left, bottom: rect.bottom, right: rect.right)
}

private func rect(_ rect: GraphiteCore.Rect) -> HIToolboxHeaders.Rect {
    HIToolboxHeaders.Rect(top: rect.top, left: rect.left, bottom: rect.bottom, right: rect.right)
}

private func color(_ color: Graphite2D.RGBColor) -> HIToolboxHeaders.RGBColor {
    HIToolboxHeaders.RGBColor(red: color.red, green: color.green, blue: color.blue)
}

private func color(_ color: HIToolboxHeaders.RGBColor) -> Graphite2D.RGBColor {
    Graphite2D.RGBColor(red: color.red, green: color.green, blue: color.blue)
}

private func state(_ raw: UInt32) -> GraphiteAppearance.ThemeDrawState { GraphiteAppearance.ThemeDrawState(rawValue: raw) ?? .active }

private var solid: HIToolboxHeaders.Pattern { HIToolboxHeaders.Pattern(pat: (0xFF, 0xFF, 0xFF, 0xFF, 0xFF, 0xFF, 0xFF, 0xFF)) }
private var empty: HIToolboxHeaders.Pattern { HIToolboxHeaders.Pattern(pat: (0, 0, 0, 0, 0, 0, 0, 0)) }

/// Fills each area in its color, in the current port, the foreground color
/// kept.
private func paint(_ fills: [ThemeFill]) {
    var saved = HIToolboxHeaders.RGBColor()
    GetForeColor(&saved)
    var pattern = solid
    for fill in fills {
        var shade = color(fill.color)
        RGBForeColor(&shade)
        for var box in fill.region.rectangles.map(rect) { FillRect(&box, &pattern) }
    }
    RGBForeColor(&saved)
}

/// Draws one of the plain pieces in a rectangle.
private func draw(_ piece: ThemePiece, _ bounds: UnsafePointer<HIToolboxHeaders.Rect>?, _ drawState: UInt32) -> Int32 {
    guard let bounds else { return parameterError }
    paint(ThemeDrawing.piece(piece, in: rect(bounds.pointee), state: state(drawState)))
    return noError
}

private func status(_ body: () throws(MacError) -> Void) -> Int32 {
    do throws(MacError) {
        try body()
        return noError
    } catch {
        return error.code
    }
}

private func erase(_ procedure: UnsafeRawPointer?, _ bounds: GraphiteCore.Rect, _ data: UInt) {
    guard let procedure else { return }
    var box = rect(bounds)
    unsafeBitCast(procedure, to: EraseProcedure.self)(&box, data, depth, 1)
}

// MARK: Pieces

@c(DrawThemeWindowHeader)
public func drawThemeWindowHeader(_ bounds: UnsafePointer<HIToolboxHeaders.Rect>?, _ state: UInt32) -> Int32 {
    draw(.windowHeader, bounds, state)
}

@c(DrawThemeWindowListViewHeader)
public func drawThemeWindowListViewHeader(_ bounds: UnsafePointer<HIToolboxHeaders.Rect>?, _ state: UInt32) -> Int32 {
    draw(.windowListViewHeader, bounds, state)
}

@c(DrawThemePlacard)
public func drawThemePlacard(_ bounds: UnsafePointer<HIToolboxHeaders.Rect>?, _ state: UInt32) -> Int32 {
    draw(.placard, bounds, state)
}

@c(DrawThemeEditTextFrame)
public func drawThemeEditTextFrame(_ bounds: UnsafePointer<HIToolboxHeaders.Rect>?, _ state: UInt32) -> Int32 {
    draw(.editTextFrame, bounds, state)
}

@c(DrawThemeListBoxFrame)
public func drawThemeListBoxFrame(_ bounds: UnsafePointer<HIToolboxHeaders.Rect>?, _ state: UInt32) -> Int32 {
    draw(.listBoxFrame, bounds, state)
}

@c(DrawThemePrimaryGroup)
public func drawThemePrimaryGroup(_ bounds: UnsafePointer<HIToolboxHeaders.Rect>?, _ state: UInt32) -> Int32 {
    draw(.primaryGroup, bounds, state)
}

@c(DrawThemeSecondaryGroup)
public func drawThemeSecondaryGroup(_ bounds: UnsafePointer<HIToolboxHeaders.Rect>?, _ state: UInt32) -> Int32 {
    draw(.secondaryGroup, bounds, state)
}

@c(DrawThemeSeparator)
public func drawThemeSeparator(_ bounds: UnsafePointer<HIToolboxHeaders.Rect>?, _ state: UInt32) -> Int32 {
    draw(.separator, bounds, state)
}

@c(DrawThemeModelessDialogFrame)
public func drawThemeModelessDialogFrame(_ bounds: UnsafePointer<HIToolboxHeaders.Rect>?, _ state: UInt32) -> Int32 {
    draw(.modelessDialogFrame, bounds, state)
}

@c(DrawThemeTabPane)
public func drawThemeTabPane(_ bounds: UnsafePointer<HIToolboxHeaders.Rect>?, _ state: UInt32) -> Int32 {
    draw(.tabPane, bounds, state)
}

@c(DrawThemeTickMark)
public func drawThemeTickMark(_ bounds: UnsafePointer<HIToolboxHeaders.Rect>?, _ state: UInt32) -> Int32 {
    draw(.tickMark, bounds, state)
}

@c(DrawThemeGenericWell)
public func drawThemeGenericWell(_ bounds: UnsafePointer<HIToolboxHeaders.Rect>?, _ state: UInt32,
                                 _ fillCenter: UInt8) -> Int32 {
    draw(.genericWell(filled: fillCenter != 0), bounds, state)
}

/// DrawThemeFocusRect: the focus ring around a rectangle; nothing when
/// the rectangle doesn't have the focus.
@c(DrawThemeFocusRect)
public func drawThemeFocusRect(_ bounds: UnsafePointer<HIToolboxHeaders.Rect>?, _ hasFocus: UInt8) -> Int32 {
    guard bounds != nil else { return parameterError }
    return hasFocus != 0 ? draw(.focusRect, bounds, GraphiteAppearance.ThemeDrawState.active.rawValue) : noError
}

/// DrawThemeFocusRegion: the focus ring around a region, as for a
/// rectangle.
@c(DrawThemeFocusRegion)
public func drawThemeFocusRegion(_ shape: RgnHandle?, _ hasFocus: UInt8) -> Int32 {
    guard let shape else { return parameterError }
    if hasFocus != 0 { paint(ThemeDrawing.focusRegion(region(of: shape))) }
    return noError
}

// MARK: Buttons

private func button(_ bounds: UnsafePointer<HIToolboxHeaders.Rect>?, _ kind: UInt16,
                    _ info: UnsafePointer<ThemeButtonDrawInfo>?) -> ThemeButton? {
    guard let bounds, let kind = GraphiteAppearance.ThemeButtonKind(rawValue: kind) else { return nil }
    return ThemeButton(kind: kind, bounds: rect(bounds.pointee),
                       adornment: GraphiteAppearance.ThemeButtonAdornment(rawValue: info?.pointee.adornment ?? 0))
}

/// DrawThemeButton: the button in its new state and value, after the erase
/// procedure clears its background; the label procedure draws in its
/// content.
@c(DrawThemeButton)
public func drawThemeButton(_ bounds: UnsafePointer<HIToolboxHeaders.Rect>?, _ kind: UInt16,
                            _ info: UnsafePointer<ThemeButtonDrawInfo>?, _ previous: UnsafePointer<ThemeButtonDrawInfo>?,
                            _ eraseProcedure: UnsafeRawPointer?, _ labelProcedure: UnsafeRawPointer?,
                            _ data: UInt) -> Int32 {
    guard let model = button(bounds, kind, info), let info else { return parameterError }
    erase(eraseProcedure, model.backgroundBounds, data)
    paint(ThemeDrawing.button(model, state: state(info.pointee.state),
                              isOn: ClassicTheme.isOn(buttonValue: info.pointee.value)))
    if let labelProcedure {
        var content = rect(model.contentBounds)
        unsafeBitCast(labelProcedure, to: ButtonLabelProcedure.self)(&content, kind, info, data, depth, 1)
    }
    return noError
}

@c(GetThemeButtonRegion)
public func getThemeButtonRegion(_ bounds: UnsafePointer<HIToolboxHeaders.Rect>?, _ kind: UInt16,
                                 _ info: UnsafePointer<ThemeButtonDrawInfo>?, _ output: RgnHandle?) -> Int32 {
    guard let model = button(bounds, kind, info), let output else { return parameterError }
    return status { () throws(MacError) in copyRegion(try model.region(), into: output) }
}

@c(GetThemeButtonContentBounds)
public func getThemeButtonContentBounds(_ bounds: UnsafePointer<HIToolboxHeaders.Rect>?, _ kind: UInt16,
                                        _ info: UnsafePointer<ThemeButtonDrawInfo>?,
                                        _ output: UnsafeMutablePointer<HIToolboxHeaders.Rect>?) -> Int32 {
    guard let model = button(bounds, kind, info), let output else { return parameterError }
    output.pointee = rect(model.contentBounds)
    return noError
}

@c(GetThemeButtonBackgroundBounds)
public func getThemeButtonBackgroundBounds(_ bounds: UnsafePointer<HIToolboxHeaders.Rect>?, _ kind: UInt16,
                                           _ info: UnsafePointer<ThemeButtonDrawInfo>?,
                                           _ output: UnsafeMutablePointer<HIToolboxHeaders.Rect>?) -> Int32 {
    guard let model = button(bounds, kind, info), let output else { return parameterError }
    output.pointee = rect(model.backgroundBounds)
    return noError
}

// MARK: Tabs

/// DrawThemeTab: a tab of a style and direction; the title procedure
/// draws in it.
@c(DrawThemeTab)
public func drawThemeTab(_ bounds: UnsafePointer<HIToolboxHeaders.Rect>?, _ style: UInt16, _ direction: UInt16,
                         _ titleProcedure: UnsafeRawPointer?, _ data: UInt) -> Int32 {
    guard let bounds, let tab = ClassicTheme.tab(style: style),
          let facing = GraphiteAppearance.ThemeTabDirection(rawValue: direction) else { return parameterError }
    paint(ThemeDrawing.tab(bounds: rect(bounds.pointee), direction: facing, isFront: tab.isFront, state: tab.state))
    if let titleProcedure {
        unsafeBitCast(titleProcedure, to: TabTitleProcedure.self)(bounds, style, direction, depth, 1, data)
    }
    return noError
}

@c(GetThemeTabRegion)
public func getThemeTabRegion(_ bounds: UnsafePointer<HIToolboxHeaders.Rect>?, _ style: UInt16, _ direction: UInt16,
                              _ output: RgnHandle?) -> Int32 {
    guard let bounds, let output, ClassicTheme.tab(style: style) != nil,
          let facing = GraphiteAppearance.ThemeTabDirection(rawValue: direction) else { return parameterError }
    copyRegion(ThemeTab.region(bounds: rect(bounds.pointee), direction: facing), into: output)
    return noError
}

// MARK: Menus

@c(DrawThemeMenuBarBackground)
public func drawThemeMenuBarBackground(_ bounds: UnsafePointer<HIToolboxHeaders.Rect>?, _ state: UInt16,
                                       _ attributes: UInt32) -> Int32 {
    draw(.menuBarBackground, bounds, GraphiteAppearance.ThemeDrawState.active.rawValue)
}

/// DrawThemeMenuTitle: a title's highlight when it is selected; the title
/// procedure draws the title.
@c(DrawThemeMenuTitle)
public func drawThemeMenuTitle(_ bar: UnsafePointer<HIToolboxHeaders.Rect>?, _ title: UnsafePointer<HIToolboxHeaders.Rect>?,
                               _ state: UInt16, _ attributes: UInt32, _ procedure: UnsafeRawPointer?,
                               _ data: Int) -> Int32 {
    guard let title else { return parameterError }
    paint(ThemeDrawing.menuTitle(rect(title.pointee), isSelected: ClassicTheme.isSelected(menuState: state)))
    if let procedure { unsafeBitCast(procedure, to: MenuDrawingProcedure.self)(title, depth, 1, data) }
    return noError
}

/// DrawThemeMenuItem: an item's highlight when it is selected; the
/// procedure draws the item's content.
@c(DrawThemeMenuItem)
public func drawThemeMenuItem(_ menu: UnsafePointer<HIToolboxHeaders.Rect>?, _ item: UnsafePointer<HIToolboxHeaders.Rect>?,
                              _ top: Int16, _ bottom: Int16, _ state: UInt16, _ type: UInt16,
                              _ procedure: UnsafeRawPointer?, _ data: Int) -> Int32 {
    guard let item else { return parameterError }
    paint(ThemeDrawing.menuItem(rect(item.pointee), isSelected: ClassicTheme.isSelected(menuState: state)))
    if let procedure { unsafeBitCast(procedure, to: MenuDrawingProcedure.self)(item, depth, 1, data) }
    return noError
}

@c(DrawThemeMenuSeparator)
public func drawThemeMenuSeparator(_ bounds: UnsafePointer<HIToolboxHeaders.Rect>?) -> Int32 {
    draw(.menuSeparator, bounds, GraphiteAppearance.ThemeDrawState.active.rawValue)
}

@c(GetThemeMenuBackgroundRegion)
public func getThemeMenuBackgroundRegion(_ bounds: UnsafePointer<HIToolboxHeaders.Rect>?, _ type: UInt16,
                                         _ output: RgnHandle?) -> Int32 {
    guard let bounds, let output else { return parameterError }
    return status { () throws(MacError) in
        copyRegion(try ThemeMenu.backgroundRegion(bounds: rect(bounds.pointee), type: type), into: output)
    }
}

// MARK: Small pieces

@c(DrawThemePopupArrow)
public func drawThemePopupArrow(_ bounds: UnsafePointer<HIToolboxHeaders.Rect>?, _ orientation: UInt16, _ size: UInt16,
                                _ drawState: UInt32, _ eraseProcedure: UnsafeRawPointer?, _ data: UInt) -> Int32 {
    guard let bounds else { return parameterError }
    erase(eraseProcedure, rect(bounds.pointee), data)
    paint(ThemeDrawing.popupArrow(in: rect(bounds.pointee), orientation: orientation, size: size, state: state(drawState)))
    return noError
}

@c(DrawThemeChasingArrows)
public func drawThemeChasingArrows(_ bounds: UnsafePointer<HIToolboxHeaders.Rect>?, _ index: UInt32, _ drawState: UInt32,
                                   _ eraseProcedure: UnsafeRawPointer?, _ data: UInt) -> Int32 {
    guard let bounds else { return parameterError }
    erase(eraseProcedure, rect(bounds.pointee), data)
    paint(ThemeDrawing.chasingArrows(in: rect(bounds.pointee), index: index, state: state(drawState)))
    return noError
}

@c(DrawThemeStandaloneGrowBox)
public func drawThemeStandaloneGrowBox(_ origin: HIToolboxHeaders.Point, _ direction: UInt16, _ isSmall: UInt8,
                                       _ drawState: UInt32) -> Int32 {
    paint(ThemeDrawing.growBox(origin: GraphiteCore.Point(v: origin.v, h: origin.h), direction: direction,
                               isSmall: isSmall != 0, state: state(drawState)))
    return noError
}

@c(GetThemeStandaloneGrowBoxBounds)
public func getThemeStandaloneGrowBoxBounds(_ origin: HIToolboxHeaders.Point, _ direction: UInt16, _ isSmall: UInt8,
                                            _ output: UnsafeMutablePointer<HIToolboxHeaders.Rect>?) -> Int32 {
    guard let output else { return parameterError }
    output.pointee = rect(ThemeGrowBox.bounds(origin: GraphiteCore.Point(v: origin.v, h: origin.h),
                                              direction: direction, isSmall: isSmall != 0))
    return noError
}

// MARK: Colors

private func brushColor(_ brush: Int16) -> Graphite2D.RGBColor? { try? Theme.brushColor(Int(brush)) }

/// SetThemePen: the brush's color in a solid pen.
@c(SetThemePen)
public func setThemePen(_ brush: Int16, _ depth: Int16, _ isColorDevice: UInt8) -> Int32 {
    guard let found = brushColor(brush) else { return parameterError }
    var shade = color(found)
    var pattern = solid
    RGBForeColor(&shade)
    PenPat(&pattern)
    return noError
}

/// SetThemeBackground: the brush's color as a solid background.
@c(SetThemeBackground)
public func setThemeBackground(_ brush: Int16, _ depth: Int16, _ isColorDevice: UInt8) -> Int32 {
    guard let found = brushColor(brush) else { return parameterError }
    var shade = color(found)
    var pattern = empty
    RGBBackColor(&shade)
    BackPat(&pattern)
    return noError
}

@c(SetThemeTextColor)
public func setThemeTextColor(_ textColor: Int16, _ depth: Int16, _ isColorDevice: UInt8) -> Int32 {
    guard let found = try? Theme.textColor(Int(textColor)) else { return parameterError }
    var shade = color(found)
    RGBForeColor(&shade)
    return noError
}

@c(GetThemeBrushAsColor)
public func getThemeBrushAsColor(_ brush: Int16, _ depth: Int16, _ isColorDevice: UInt8,
                                 _ output: UnsafeMutablePointer<HIToolboxHeaders.RGBColor>?) -> Int32 {
    guard let output else { return parameterError }
    return status { () throws(MacError) in output.pointee = color(try Theme.brushColor(Int(brush))) }
}

@c(GetThemeTextColor)
public func getThemeTextColor(_ textColor: Int16, _ depth: Int16, _ isColorDevice: UInt8,
                              _ output: UnsafeMutablePointer<HIToolboxHeaders.RGBColor>?) -> Int32 {
    guard let output else { return parameterError }
    return status { () throws(MacError) in output.pointee = color(try Theme.textColor(Int(textColor))) }
}

// MARK: Styles and clients

@c(GetThemeScrollBarThumbStyle)
public func getThemeScrollBarThumbStyle(_ output: UnsafeMutablePointer<UInt16>?) -> Int32 {
    guard let output else { return parameterError }
    output.pointee = Theme.scrollBarThumbStyle
    return noError
}

@c(GetThemeScrollBarArrowStyle)
public func getThemeScrollBarArrowStyle(_ output: UnsafeMutablePointer<UInt16>?) -> Int32 {
    guard let output else { return parameterError }
    output.pointee = Theme.scrollBarArrowStyle
    return noError
}

@c(GetThemeCheckBoxStyle)
public func getThemeCheckBoxStyle(_ output: UnsafeMutablePointer<UInt16>?) -> Int32 {
    guard let output else { return parameterError }
    output.pointee = Theme.checkBoxStyle
    return noError
}

// MARK: The theme's settings

/// GetTheme: the settings of the one theme there is, as a collection.
// QUIRK: only these seven tags are given, each with ID 0 and the sizes here;
// observed on Mac OS X 10.5.8 (PowerPC) with GetTheme, pinned by the GetTheme
// block of Load32.c.
@c(GetTheme)
public func getTheme(_ settings: Collection?) -> Int32 {
    guard let settings else { return parameterError }
    func bytes<Value>(_ value: Value) -> [UInt8] { withUnsafeBytes(of: value) { Array($0) } }
    func brush(_ number: Int) -> [UInt8] {
        let found = try? Theme.brushColor(number)
        return bytes(found.map(color) ?? HIToolboxHeaders.RGBColor())
    }
    func name(_ text: String) -> [UInt8] { [UInt8(text.utf8.count)] + text.utf8 }
    let tags: [(tag: GraphiteCore.FourCharCode, data: [UInt8])] = [
        ("coll", [1]), ("hcol", brush(-3)), ("name", name("Aqua")), ("sbar", bytes(Theme.scrollBarArrowStyle)),
        ("sbth", bytes(Theme.scrollBarThumbStyle)), ("tint", brush(-5)), ("varn", name("Blue")),
    ]
    for entry in tags {
        let status = AddCollectionItem(settings, entry.tag.rawValue, 0, Int32(entry.data.count), entry.data)
        guard status == 0 else { return Int32(status) }
    }
    return noError
}

/// SetTheme: there is one theme, which stays as it is.
@c(SetTheme)
public func setTheme(_ settings: Collection?) -> Int32 { settings == nil ? parameterError : noError }

/// IterateThemes: the callback isn't called, as on Mac OS X.
@c(IterateThemes)
public func iterateThemes(_ procedure: UnsafeRawPointer?, _ userData: UnsafeMutableRawPointer?) -> Int32 {
    procedure == nil ? parameterError : noError
}

// The theme has no sounds.
// QUIRK: any kind of sound is accepted, one there is no such sound for too;
// observed on Mac OS X 10.5.8 (PowerPC), pinned by the GetTheme block of
// Load32.c.

@c(PlayThemeSound)
public func playThemeSound(_ kind: UInt32) -> Int32 { noError }

@c(BeginThemeDragSound)
public func beginThemeDragSound(_ kind: UInt32) -> Int32 { noError }

@c(EndThemeDragSound)
public func endThemeDragSound() -> Int32 { noError }

/// RegisterAppearanceClient: every program already draws with the theme,
/// so there is nothing to register.
@c(RegisterAppearanceClient)
public func registerAppearanceClient() -> Int32 { noError }

@c(UnregisterAppearanceClient)
public func unregisterAppearanceClient() -> Int32 { noError }

/// IsAppearanceClient: true for every process, as all draw with the theme.
@c(IsAppearanceClient)
public func isAppearanceClient(_ process: UnsafeRawPointer?) -> UInt8 { 1 }

// MARK: Drawing state

private final class SavedPortState {
    let state: ThemePortState
    init(_ state: ThemePortState) { self.state = state }
}

private func currentPortState() -> ThemePortState? {
    var port: GrafPtr?
    GetPort(&port)
    guard let port else { return nil }
    var fore = HIToolboxHeaders.RGBColor(), back = HIToolboxHeaders.RGBColor()
    GetForeColor(&fore)
    GetBackColor(&back)
    var pen = HIToolboxHeaders.Point()
    _ = GetPortPenSize(port, &pen)
    return ThemePortState(foreColor: color(fore), backColor: color(back), penSize: GraphiteCore.Point(v: pen.v, h: pen.h),
                          penMode: Int16(truncatingIfNeeded: GetPortPenMode(port)), textFont: GetPortTextFont(port),
                          textFace: GetPortTextFace(port), textSize: GetPortTextSize(port),
                          textMode: GetPortTextMode(port))
}

private func apply(_ state: ThemePortState) {
    var fore = color(state.foreColor), back = color(state.backColor)
    RGBForeColor(&fore)
    RGBBackColor(&back)
    PenSize(state.penSize.h, state.penSize.v)
    PenMode(state.penMode)
    TextFont(state.textFont)
    TextFace(state.textFace)
    TextSize(state.textSize)
    TextMode(state.textMode)
}

/// GetThemeDrawingState: a copy of the current port's colors, pen and text
/// settings.
@c(GetThemeDrawingState)
public func getThemeDrawingState(_ output: UnsafeMutablePointer<OpaquePointer?>?) -> Int32 {
    guard let output, let state = currentPortState() else { return parameterError }
    output.pointee = OpaquePointer(Unmanaged.passRetained(SavedPortState(state)).toOpaque())
    return noError
}

/// SetThemeDrawingState: puts a saved state back in the current port,
/// disposing of it if asked.
@c(SetThemeDrawingState)
public func setThemeDrawingState(_ saved: OpaquePointer?, _ disposeNow: UInt8) -> Int32 {
    guard let saved else { return parameterError }
    let box = Unmanaged<SavedPortState>.fromOpaque(UnsafeRawPointer(saved))
    apply(box.takeUnretainedValue().state)
    if disposeNow != 0 { box.release() }
    return noError
}

@c(DisposeThemeDrawingState)
public func disposeThemeDrawingState(_ saved: OpaquePointer?) -> Int32 {
    guard let saved else { return parameterError }
    Unmanaged<SavedPortState>.fromOpaque(UnsafeRawPointer(saved)).release()
    return noError
}

/// NormalizeThemeDrawingState: a white background, a normal pen and srcOr
/// text in the current port.
@c(NormalizeThemeDrawingState)
public func normalizeThemeDrawingState() -> Int32 {
    guard let state = currentPortState() else { return parameterError }
    PenNormal()
    var white = empty
    BackPat(&white)
    apply(state.normalized)
    return noError
}

// MARK: Tracks

private typealias WindowTitleProcedure = @convention(c) (UnsafePointer<HIToolboxHeaders.Rect>?, Int16, UInt8, UInt) -> Void

/// The track a ThemeTrackDrawInfo describes; nil for an unknown kind.
private func track(_ info: UnsafePointer<ThemeTrackDrawInfo>?) -> GraphiteAppearance.ThemeTrack? {
    guard let info = info?.pointee, let kind = GraphiteAppearance.ThemeTrackKind(rawValue: info.kind) else { return nil }
    let isScrollBar = kind == .scrollBar || kind == .scrollBarSmall
    let isSlider = kind == .slider || kind == .sliderSmall || kind == .sliderMini
    return GraphiteAppearance.ThemeTrack(
        kind: kind, bounds: rect(info.bounds), minimum: info.min, maximum: info.max, value: info.value,
        attributes: GraphiteAppearance.ThemeTrackAttributes(rawValue: info.attributes),
        viewSize: isScrollBar ? info.trackInfo.scrollbar.viewsize : 0,
        thumbDirection: isSlider ? GraphiteAppearance.ThemeThumbDirection(rawValue: info.trackInfo.slider.thumbDir) ?? .plain
            : .plain)
}

/// DrawThemeTrack: the track, after the erase procedure clears its
/// bounds.
@c(DrawThemeTrack)
public func drawThemeTrack(_ info: UnsafePointer<ThemeTrackDrawInfo>?, _ ghost: RgnHandle?,
                           _ eraseProcedure: UnsafeRawPointer?, _ data: UInt) -> Int32 {
    guard let model = track(info), let info else { return parameterError }
    erase(eraseProcedure, model.bounds, data)
    paint(ThemeDrawing.track(model, state: ClassicTheme.trackState(enable: info.pointee.enableState)))
    return noError
}

@c(DrawThemeTrackTickMarks)
public func drawThemeTrackTickMarks(_ info: UnsafePointer<ThemeTrackDrawInfo>?, _ count: UInt,
                                    _ eraseProcedure: UnsafeRawPointer?, _ data: UInt) -> Int32 {
    guard let model = track(info), let info else { return parameterError }
    paint(ThemeDrawing.tickMarks(model, count: Int(count), state: ClassicTheme.trackState(enable: info.pointee.enableState)))
    return noError
}

/// HitTestThemeTrack: true, with the part, for a point on one of the
/// track's parts.
@c(HitTestThemeTrack)
public func hitTestThemeTrack(_ info: UnsafePointer<ThemeTrackDrawInfo>?, _ point: HIToolboxHeaders.Point,
                              _ part: UnsafeMutablePointer<Int16>?) -> UInt8 {
    guard let model = track(info), let found = model.part(at: GraphiteCore.Point(v: point.v, h: point.h)) else {
        return 0
    }
    part?.pointee = found.rawValue
    return 1
}

@c(GetThemeTrackBounds)
public func getThemeTrackBounds(_ info: UnsafePointer<ThemeTrackDrawInfo>?,
                                _ output: UnsafeMutablePointer<HIToolboxHeaders.Rect>?) -> Int32 {
    guard let model = track(info), let output else { return parameterError }
    output.pointee = rect(model.trackBounds)
    return noError
}

@c(GetThemeTrackDragRect)
public func getThemeTrackDragRect(_ info: UnsafePointer<ThemeTrackDrawInfo>?,
                                  _ output: UnsafeMutablePointer<HIToolboxHeaders.Rect>?) -> Int32 {
    guard let model = track(info), let output else { return parameterError }
    output.pointee = rect(model.dragRect)
    return noError
}

@c(GetThemeTrackThumbRgn)
public func getThemeTrackThumbRgn(_ info: UnsafePointer<ThemeTrackDrawInfo>?, _ output: RgnHandle?) -> Int32 {
    guard let model = track(info), let output else { return parameterError }
    copyRegion(model.thumbRegion, into: output)
    return noError
}

@c(GetThemeTrackThumbPositionFromOffset)
public func getThemeTrackThumbPositionFromOffset(_ info: UnsafePointer<ThemeTrackDrawInfo>?, _ offset: HIToolboxHeaders.Point,
                                                 _ output: UnsafeMutablePointer<Int32>?) -> Int32 {
    guard let model = track(info), let output else { return parameterError }
    output.pointee = model.thumbPosition(offsetBy: GraphiteCore.Point(v: offset.v, h: offset.h))
    return noError
}

@c(GetThemeTrackThumbPositionFromRegion)
public func getThemeTrackThumbPositionFromRegion(_ info: UnsafePointer<ThemeTrackDrawInfo>?, _ thumb: RgnHandle?,
                                                 _ output: UnsafeMutablePointer<Int32>?) -> Int32 {
    guard let model = track(info), let thumb, let output else { return parameterError }
    output.pointee = model.thumbPosition(of: region(of: thumb))
    return noError
}

@c(GetThemeTrackLiveValue)
public func getThemeTrackLiveValue(_ info: UnsafePointer<ThemeTrackDrawInfo>?, _ position: Int32,
                                   _ output: UnsafeMutablePointer<Int32>?) -> Int32 {
    guard let model = track(info), let output else { return parameterError }
    output.pointee = model.liveValue(at: position)
    return noError
}

// MARK: Scroll bar arrows

/// GetThemeScrollBarTrackRect: the track of a scroll bar, its arrows
/// included.
@c(GetThemeScrollBarTrackRect)
public func getThemeScrollBarTrackRect(_ bounds: UnsafePointer<HIToolboxHeaders.Rect>?, _ enable: UInt8, _ press: UInt8,
                                       _ isHorizontal: UInt8, _ output: UnsafeMutablePointer<HIToolboxHeaders.Rect>?) -> Int32 {
    guard let bounds, let output else { return parameterError }
    output.pointee = rect(ThemeScrollBarArrows.trackRect(bounds: rect(bounds.pointee)))
    return noError
}

/// DrawThemeScrollBarArrows: the arrows are drawn with the track here, so
/// this gives the track's rectangle and draws nothing more.
@c(DrawThemeScrollBarArrows)
public func drawThemeScrollBarArrows(_ bounds: UnsafePointer<HIToolboxHeaders.Rect>?, _ enable: UInt8, _ press: UInt8,
                                     _ isHorizontal: UInt8, _ output: UnsafeMutablePointer<HIToolboxHeaders.Rect>?) -> Int32 {
    getThemeScrollBarTrackRect(bounds, enable, press, isHorizontal, output)
}

/// HitTestThemeScrollBarArrows: true, with the part, for a point on an
/// arrow; none with nothing to scroll.
@c(HitTestThemeScrollBarArrows)
public func hitTestThemeScrollBarArrows(_ bounds: UnsafePointer<HIToolboxHeaders.Rect>?, _ enable: UInt8, _ press: UInt8,
                                        _ isHorizontal: UInt8, _ point: HIToolboxHeaders.Point,
                                        _ trackBounds: UnsafeMutablePointer<HIToolboxHeaders.Rect>?,
                                        _ part: UnsafeMutablePointer<Int16>?) -> UInt8 {
    guard let bounds else { return 0 }
    let bar = rect(bounds.pointee)
    trackBounds?.pointee = rect(ThemeScrollBarArrows.trackRect(bounds: bar))
    guard let found = ThemeScrollBarArrows.part(at: GraphiteCore.Point(v: point.v, h: point.h), bounds: bar,
                                                isHorizontal: isHorizontal != 0,
                                                hasNothingToScroll: ClassicTheme.hasNothingToScroll(enable: enable))
    else { return 0 }
    part?.pointee = found.rawValue
    return 1
}

// MARK: Window frames

/// The window frame a type, content and attributes describe; nil for a
/// type the theme doesn't draw.
private func themeWindow(_ type: UInt16, _ content: UnsafePointer<HIToolboxHeaders.Rect>?,
                         _ metrics: UnsafePointer<ThemeWindowMetrics>?, _ attributes: UInt32) -> ThemeWindow? {
    guard let content, ThemeWindow.isDrawn(type), let kind = GraphiteAppearance.ThemeWindowType(rawValue: type) else { return nil }
    return ThemeWindow(type: kind, content: rect(content.pointee),
                       attributes: GraphiteAppearance.ThemeWindowAttributes(rawValue: attributes),
                       titleWidth: metrics?.pointee.titleWidth ?? 0)
}

/// DrawThemeWindowFrame: the frame around the content; the title
/// procedure draws in the title's rectangle.
@c(DrawThemeWindowFrame)
public func drawThemeWindowFrame(_ type: UInt16, _ content: UnsafePointer<HIToolboxHeaders.Rect>?, _ drawState: UInt32,
                                 _ metrics: UnsafePointer<ThemeWindowMetrics>?, _ attributes: UInt32,
                                 _ titleProcedure: UnsafeRawPointer?, _ data: UInt) -> Int32 {
    guard let window = themeWindow(type, content, metrics, attributes) else { return parameterError }
    return status { () throws(MacError) in
        paint(try ThemeDrawing.window(window, state: state(drawState)))
        let title = try window.region(.titleText)
        if let titleProcedure, !title.isEmpty {
            var box = rect(title.bounds)
            unsafeBitCast(titleProcedure, to: WindowTitleProcedure.self)(&box, depth, 1, data)
        }
    }
}

@c(GetThemeWindowRegion)
public func getThemeWindowRegion(_ type: UInt16, _ content: UnsafePointer<HIToolboxHeaders.Rect>?, _ drawState: UInt32,
                                 _ metrics: UnsafePointer<ThemeWindowMetrics>?, _ attributes: UInt32, _ code: UInt16,
                                 _ output: RgnHandle?) -> Int32 {
    guard let window = themeWindow(type, content, metrics, attributes), let output,
          let which = ThemeWindowRegion(rawValue: code) else { return parameterError }
    return status { () throws(MacError) in copyRegion(try window.region(which), into: output) }
}

/// GetThemeWindowRegionHit: true, with the region, for a point in one of
/// the frame's regions.
@c(GetThemeWindowRegionHit)
public func getThemeWindowRegionHit(_ type: UInt16, _ content: UnsafePointer<HIToolboxHeaders.Rect>?, _ drawState: UInt32,
                                    _ metrics: UnsafePointer<ThemeWindowMetrics>?, _ attributes: UInt32,
                                    _ point: HIToolboxHeaders.Point, _ output: UnsafeMutablePointer<UInt16>?) -> UInt8 {
    guard let window = themeWindow(type, content, metrics, attributes),
          let found = window.part(at: GraphiteCore.Point(v: point.v, h: point.h)) else { return 0 }
    output?.pointee = found.rawValue
    return 1
}
#endif

#if !canImport(Darwin) && !_pointerBitWidth(_64)
// MARK: Title bar widgets, backgrounds and the rest

/// errInvalidWindowRef.
private let invalidWindow: Int32 = -5600

/// DrawThemeTitleBarWidget: the frame as DrawThemeWindowFrame draws it,
/// only where the widget is.
@c(DrawThemeTitleBarWidget)
public func drawThemeTitleBarWidget(_ type: UInt16, _ content: UnsafePointer<HIToolboxHeaders.Rect>?, _ drawState: UInt32,
                                    _ metrics: UnsafePointer<ThemeWindowMetrics>?, _ attributes: UInt32,
                                    _ widget: UInt16) -> Int32 {
    guard let window = themeWindow(type, content, metrics, attributes),
          let which = GraphiteAppearance.ThemeTitleBarWidget(rawValue: widget) else { return parameterError }
    return status { () throws(MacError) in paint(try ThemeDrawing.titleBarWidget(which, of: window, state: state(drawState))) }
}

/// DrawThemeScrollBarDelimiters: the theme's scroll bars draw their own
/// edges, so there is nothing more to draw.
@c(DrawThemeScrollBarDelimiters)
public func drawThemeScrollBarDelimiters(_ type: UInt16, _ content: UnsafePointer<HIToolboxHeaders.Rect>?, _ drawState: UInt32,
                                         _ attributes: UInt32) -> Int32 {
    content == nil ? parameterError : noError
}

/// DrawThemeStandaloneNoGrowBox: the grow box's square where a window
/// can't grow.
@c(DrawThemeStandaloneNoGrowBox)
public func drawThemeStandaloneNoGrowBox(_ origin: HIToolboxHeaders.Point, _ direction: UInt16, _ isSmall: UInt8,
                                         _ drawState: UInt32) -> Int32 {
    paint(ThemeDrawing.noGrowBox(origin: GraphiteCore.Point(v: origin.v, h: origin.h), direction: direction,
                                 isSmall: isSmall != 0))
    return noError
}

/// DrawThemeMenuBackground: a menu's background.
@c(DrawThemeMenuBackground)
public func drawThemeMenuBackground(_ bounds: UnsafePointer<HIToolboxHeaders.Rect>?, _ type: UInt16) -> Int32 {
    guard let bounds else { return parameterError }
    return status { () throws(MacError) in paint(try ThemeDrawing.menuBackground(bounds: rect(bounds.pointee), type: type)) }
}

/// ApplyThemeBackground: the background a kind of piece is erased with,
/// set in the current port.
@c(ApplyThemeBackground)
public func applyThemeBackground(_ kind: UInt32, _ bounds: UnsafePointer<HIToolboxHeaders.Rect>?, _ drawState: UInt32,
                                 _ depth: Int16, _ isColorDevice: UInt8) -> Int32 {
    guard bounds != nil, let which = ThemeBackgroundKind(rawValue: kind) else { return parameterError }
    return setThemeBackground(Int16(which.brush(isActive: [1, 2, 6].contains(drawState))), depth, isColorDevice)
}

/// GetThemeAccentColors: the theme has no accent colors.
@c(GetThemeAccentColors)
public func getThemeAccentColors(_ output: UnsafeMutablePointer<OpaquePointer?>?) -> Int32 {
    output == nil ? parameterError : MacError.themeHasNoAccents.code
}

/// SetThemeWindowBackground: a window's content color made a brush's,
/// its content redrawn if asked.
@c(SetThemeWindowBackground)
public func setThemeWindowBackground(_ window: OpaquePointer?, _ brush: Int16, _ update: UInt8) -> Int32 {
    guard let model = windowModel(window) else { return invalidWindow }
    return status { () throws(MacError) in
        var shade = color(try Theme.brushColor(Int(brush)))
        model.settings.themeBrush = brush
        _ = setWindowContentColor(window, &shade)
        guard update != 0 else { return }
        var bounds = HIToolboxHeaders.Rect()
        _ = getWindowPortBounds(window, &bounds)
        _ = invalWindowRect(window, &bounds)
    }
}

/// SetThemeTextColorForWindow: the current port's text color for a
/// window's dialog text, active or not.
@c(SetThemeTextColorForWindow)
public func setThemeTextColorForWindow(_ window: OpaquePointer?, _ active: UInt8, _ depth: Int16, _ isColorDevice: UInt8) -> Int32 {
    guard windowModel(window) != nil else { return invalidWindow }
    return setThemeTextColor(active != 0 ? 1 : 2, depth, isColorDevice)
}

/// SetThemeCursor: accepts the theme's cursors; there is no pointer to
/// change here yet.
@c(SetThemeCursor)
public func setThemeCursor(_ cursor: UInt32) -> Int32 {
    guard let index = Int(exactly: cursor), Theme.hasCursor(index) else { return MacError.themeBadCursorIndex.code }
    return noError
}

/// SetAnimatedThemeCursor: accepts the cursors that can animate, the
/// watch, the counting hands and the spinning one, at any step, and
/// answers `themeBadCursorIndexErr` for the others. As with
/// SetThemeCursor there is no pointer to change here yet.
@c(SetAnimatedThemeCursor)
public func setAnimatedThemeCursor(_ cursor: UInt32, _ step: UInt32) -> Int32 {
    guard let index = Int(exactly: cursor), Theme.isAnimatedCursor(index) else { return MacError.themeBadCursorIndex.code }
    return noError
}

/// IsThemeInColor: the theme is drawn in color at any depth, as the
/// headers say of Mac OS X.
@c(IsThemeInColor)
public func isThemeInColor(_ depth: Int16, _ isColorDevice: UInt8) -> UInt8 { 1 }

/// IsValidAppearanceFileType: no file type is a theme file's, as the
/// headers say of Mac OS X.
@c(IsValidAppearanceFileType)
public func isValidAppearanceFileType(_ fileType: UInt32) -> UInt8 { 0 }

/// GetDragHiliteColor: the color drag highlighting is drawn in, the
/// theme's drag highlight brush, whatever the window.
@c(GetDragHiliteColor)
public func getDragHiliteColor(_ window: OpaquePointer?, _ output: UnsafeMutablePointer<HIToolboxHeaders.RGBColor>?) -> Int16 {
    guard windowModel(window) != nil else { return Int16(truncatingIfNeeded: invalidWindow) }
    // kThemeBrushDragHilite.
    return Int16(truncatingIfNeeded: getThemeBrushAsColor(14, 32, 1, output))
}
#endif
