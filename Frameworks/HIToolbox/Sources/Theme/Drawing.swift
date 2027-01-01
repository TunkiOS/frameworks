// HIToolbox is a macOS framework; the C interface also builds where there is no SDK.
#if os(macOS) || !canImport(Darwin)
import GraphiteCore
import GraphiteAppearance
import HIToolboxPrivate
#if canImport(HIToolboxHeaders)
import HIToolboxHeaders
#endif

// HITheme's drawing calls. Each reads its draw info, asks
// ThemePieceDrawing what to paint, and paints it in the caller's context.
// A missing rectangle, draw info or context answers paramErr.

private func draw(_ rect: UnsafePointer<HIRect>?, _ context: OpaquePointer?, _ orientation: UInt32,
                  _ fills: (GraphiteCore.Rect) throws(MacError) -> [ThemeFill]) -> Int32 {
    guard let rect, context != nil else { return drawingParamErr }
    let area = rect.pointee.themePixels
    return drawingStatus { () throws(MacError) in drawThemeFills(try fills(area), area: area, context, orientation) }
}

// MARK: - Colors and backgrounds

private func setBrush(_ brush: Int16, stroke: Bool, _ context: OpaquePointer?) -> Int32 {
    drawingStatus { () throws(MacError) in
        let color = try ThemePieceDrawing.brushColor(brush, forFill: true)
        // QUIRK: with no context the call does nothing and answers noErr;
        // observed on macOS 27.0.1, pinned by `settingColorsWithoutContextDoesNothing`.
        guard let context else { return 0 }
        return setDrawingColor(color, stroke: stroke, in: context)
    }
}

/// Sets the context's fill color to a theme brush's.
@c(HIThemeSetFill)
public func themeSetFill(_ brush: ThemeBrush, _ info: UnsafeMutableRawPointer?, _ context: OpaquePointer?, _ orientation: HIThemeOrientation) -> OSStatus {
    setBrush(brush, stroke: false, context)
}

/// Sets the context's stroke color to a theme brush's.
@c(HIThemeSetStroke)
public func themeSetStroke(_ brush: ThemeBrush, _ info: UnsafeMutableRawPointer?, _ context: OpaquePointer?, _ orientation: HIThemeOrientation) -> OSStatus {
    setBrush(brush, stroke: true, context)
}

/// Sets the context's fill color to a theme text color, for the text drawn
/// next.
@c(HIThemeSetTextFill)
public func themeSetTextFill(_ color: ThemeTextColor, _ info: UnsafeMutableRawPointer?, _ context: OpaquePointer?,
                             _ orientation: HIThemeOrientation) -> OSStatus {
    drawingStatus { () throws(MacError) in
        let value = try ThemePieceDrawing.textColor(color)
        guard let context else { return 0 }
        return setDrawingColor(value, stroke: false, in: context)
    }
}

/// Makes a color of a theme brush's, which the caller releases.
@c(HIThemeBrushCreateCGColor)
public func themeBrushCreateCGColor(_ brush: ThemeBrush, _ color: UnsafeMutablePointer<OpaquePointer?>?) -> OSStatus {
    guard let color else { return drawingParamErr }
    return drawingStatus { () throws(MacError) in
        let value = try ThemePieceDrawing.brushColor(brush, forFill: false)
        guard let make = DrawingGraphics.makeColor else { return drawingUnimplemented }
        color.pointee = make(ThemeFloat(value.red), ThemeFloat(value.green), ThemeFloat(value.blue), ThemeFloat(value.alpha))
        return color.pointee == nil ? MacError.memoryFull.code : 0
    }
}

/// Sets the context's fill color to a kind of background's.
@c(HIThemeApplyBackground)
public func themeApplyBackground(_ bounds: UnsafePointer<HIRect>?, _ info: UnsafePointer<HIThemeBackgroundDrawInfo>?, _ context: OpaquePointer?,
                                 _ orientation: HIThemeOrientation) -> OSStatus {
    guard bounds != nil, let info else { return drawingParamErr }
    return drawingStatus { () throws(MacError) in
        let brush = try ThemePieceDrawing.backgroundBrush(kind: info.pointee.kind, state: info.pointee.state)
        return setBrush(brush, stroke: false, context)
    }
}

/// Fills a rectangle with a kind of background's color.
@c(HIThemeDrawBackground)
public func themeDrawBackground(_ bounds: UnsafePointer<HIRect>?, _ info: UnsafePointer<HIThemeBackgroundDrawInfo>?, _ context: OpaquePointer?,
                                _ orientation: HIThemeOrientation) -> OSStatus {
    guard let bounds, let info, let context else { return drawingParamErr }
    let area = bounds.pointee.themePixels
    let fills = ThemePieceDrawing.background(area, kind: info.pointee.kind, state: info.pointee.state)
    return performDrawing(ThemeCanvas(area: area, orientation: orientation).operations(fills), in: context)
}

// MARK: - Focus

/// Draws a focus ring around a rectangle, if it has the focus.
@c(HIThemeDrawFocusRect)
public func themeDrawFocusRect(_ rect: UnsafePointer<HIRect>?, _ hasFocus: UInt8, _ context: OpaquePointer?,
                               _ orientation: HIThemeOrientation) -> OSStatus {
    guard let rect else { return drawingParamErr }
    // QUIRK: with no context the call does nothing and answers noErr;
    // observed on macOS 27.0.1, pinned by `focusRectWithoutContextDoesNothing`.
    guard context != nil else { return 0 }
    let area = rect.pointee.themePixels
    return drawThemeFills(ThemePieceDrawing.focusRect(area, hasFocus: hasFocus != 0), area: area, context, orientation)
}

/// Starts drawing that HIThemeEndFocus ends. What is drawn between them is
/// drawn as it is: the theme puts no ring around it.
@c(HIThemeBeginFocus)
public func themeBeginFocus(_ context: OpaquePointer?, _ ring: HIThemeFocusRing, _ reserved: UnsafeMutableRawPointer?) -> OSStatus {
    guard let context else { return drawingParamErr }
    return performDrawing([.saveState], in: context)
}

/// Ends what HIThemeBeginFocus started, restoring the context's state.
@c(HIThemeEndFocus)
public func themeEndFocus(_ context: OpaquePointer?) -> OSStatus {
    guard let context else { return drawingParamErr }
    return performDrawing([.restoreState], in: context)
}

// MARK: - Plain pieces

/// Draws a placard.
@c(HIThemeDrawPlacard)
public func themeDrawPlacard(_ rect: UnsafePointer<HIRect>?, _ info: UnsafePointer<HIThemePlacardDrawInfo>?, _ context: OpaquePointer?,
                             _ orientation: HIThemeOrientation) -> OSStatus {
    guard let info else { return drawingParamErr }
    return draw(rect, context, orientation) { ThemePieceDrawing.placard($0, state: info.pointee.state) }
}

/// Draws a separator line.
@c(HIThemeDrawSeparator)
public func themeDrawSeparator(_ rect: UnsafePointer<HIRect>?, _ info: UnsafePointer<HIThemeSeparatorDrawInfo>?, _ context: OpaquePointer?,
                               _ orientation: HIThemeOrientation) -> OSStatus {
    guard let info else { return drawingParamErr }
    return draw(rect, context, orientation) { ThemePieceDrawing.separator($0, state: info.pointee.state) }
}

/// Draws a tick mark.
@c(HIThemeDrawTickMark)
public func themeDrawTickMark(_ rect: UnsafePointer<HIRect>?, _ info: UnsafePointer<HIThemeTickMarkDrawInfo>?, _ context: OpaquePointer?,
                              _ orientation: HIThemeOrientation) -> OSStatus {
    guard let info else { return drawingParamErr }
    return draw(rect, context, orientation) { ThemePieceDrawing.tickMark($0, state: info.pointee.state) }
}

/// Draws a grabber.
@c(HIThemeDrawGrabber)
public func themeDrawGrabber(_ rect: UnsafePointer<HIRect>?, _ info: UnsafePointer<HIThemeGrabberDrawInfo>?, _ context: OpaquePointer?,
                             _ orientation: HIThemeOrientation) -> OSStatus {
    guard let info else { return drawingParamErr }
    return draw(rect, context, orientation) { ThemePieceDrawing.grabber($0, state: info.pointee.state) }
}

/// Draws a pane splitter.
@c(HIThemeDrawPaneSplitter)
public func themeDrawPaneSplitter(_ rect: UnsafePointer<HIRect>?, _ info: UnsafePointer<HIThemeSplitterDrawInfo>?, _ context: OpaquePointer?,
                                  _ orientation: HIThemeOrientation) -> OSStatus {
    guard let info else { return drawingParamErr }
    return draw(rect, context, orientation) { ThemePieceDrawing.paneSplitter($0, state: info.pointee.state) }
}

/// Draws a window's or a list's header.
@c(HIThemeDrawHeader)
public func themeDrawHeader(_ rect: UnsafePointer<HIRect>?, _ info: UnsafePointer<HIThemeHeaderDrawInfo>?, _ context: OpaquePointer?,
                            _ orientation: HIThemeOrientation) -> OSStatus {
    guard let info else { return drawingParamErr }
    return draw(rect, context, orientation) { ThemePieceDrawing.header($0, kind: info.pointee.kind, state: info.pointee.state) }
}

/// Draws a primary or secondary group box.
@c(HIThemeDrawGroupBox)
public func themeDrawGroupBox(_ rect: UnsafePointer<HIRect>?, _ info: UnsafePointer<HIThemeGroupBoxDrawInfo>?, _ context: OpaquePointer?,
                              _ orientation: HIThemeOrientation) -> OSStatus {
    guard let info else { return drawingParamErr }
    return draw(rect, context, orientation) { area throws(MacError) in
        try ThemePieceDrawing.groupBox(area, kind: info.pointee.kind, state: info.pointee.state)
    }
}

/// Draws a text field's or a list box's frame, and its focus ring.
@c(HIThemeDrawFrame)
public func themeDrawFrame(_ rect: UnsafePointer<HIRect>?, _ info: UnsafePointer<HIThemeFrameDrawInfo>?, _ context: OpaquePointer?,
                           _ orientation: HIThemeOrientation) -> OSStatus {
    guard let info else { return drawingParamErr }
    return draw(rect, context, orientation) {
        ThemePieceDrawing.frame($0, kind: info.pointee.kind, state: info.pointee.state, isFocused: drawingTruth(info.pointee.isFocused))
    }
}

/// Draws a generic well, filled when the button is on.
@c(HIThemeDrawGenericWell)
public func themeDrawGenericWell(_ rect: UnsafePointer<HIRect>?, _ info: UnsafePointer<HIThemeButtonDrawInfo>?, _ context: OpaquePointer?,
                                 _ orientation: HIThemeOrientation) -> OSStatus {
    guard let info else { return drawingParamErr }
    return draw(rect, context, orientation) { ThemePieceDrawing.genericWell($0, state: info.pointee.state, value: info.pointee.value) }
}

/// Draws one frame of the chasing arrows.
@c(HIThemeDrawChasingArrows)
public func themeDrawChasingArrows(_ rect: UnsafePointer<HIRect>?, _ info: UnsafePointer<HIThemeChasingArrowsDrawInfo>?, _ context: OpaquePointer?,
                                   _ orientation: HIThemeOrientation) -> OSStatus {
    guard let info else { return drawingParamErr }
    return draw(rect, context, orientation) { ThemePieceDrawing.chasingArrows($0, index: info.pointee.index, state: info.pointee.state) }
}

/// Draws a pop-up arrow pointing one way.
@c(HIThemeDrawPopupArrow)
public func themeDrawPopupArrow(_ rect: UnsafePointer<HIRect>?, _ info: UnsafePointer<HIThemePopupArrowDrawInfo>?, _ context: OpaquePointer?,
                                _ orientation: HIThemeOrientation) -> OSStatus {
    guard let info else { return drawingParamErr }
    return draw(rect, context, orientation) { area throws(MacError) in
        try ThemePieceDrawing.popupArrow(area, orientation: info.pointee.orientation, size: info.pointee.size, state: info.pointee.state)
    }
}

// MARK: - Buttons and segments

/// Draws a button, and gives the rectangle its label goes in.
@c(HIThemeDrawButton)
public func themeDrawButton(_ rect: UnsafePointer<HIRect>?, _ info: UnsafePointer<HIThemeButtonDrawInfo>?, _ context: OpaquePointer?,
                            _ orientation: HIThemeOrientation, _ label: UnsafeMutablePointer<HIRect>?) -> OSStatus {
    guard let rect, let info, context != nil else { return drawingParamErr }
    let area = rect.pointee.themePixels
    return drawingStatus { () throws(MacError) in
        let button = try ThemePieceDrawing.button(area, kind: info.pointee.kind, state: info.pointee.state, value: info.pointee.value,
                                                  adornment: UInt32(info.pointee.adornment))
        label?.pointee = HIRect(themePixels: button.label)
        return drawThemeFills(button.fills, area: area, context, orientation)
    }
}

/// Draws a segment of a segmented control.
@c(HIThemeDrawSegment)
public func themeDrawSegment(_ rect: UnsafePointer<HIRect>?, _ info: UnsafePointer<HIThemeSegmentDrawInfo>?, _ context: OpaquePointer?,
                             _ orientation: HIThemeOrientation) -> OSStatus {
    guard let info else { return drawingParamErr }
    return draw(rect, context, orientation) { ThemePieceDrawing.segment($0, state: info.pointee.state, value: info.pointee.value) }
}

// MARK: - Tabs

/// Draws a tab, and gives the rectangle its label goes in: the tab's own.
@c(HIThemeDrawTab)
public func themeDrawTab(_ rect: UnsafePointer<HIRect>?, _ info: UnsafePointer<HIThemeTabDrawInfo>?, _ context: OpaquePointer?,
                         _ orientation: HIThemeOrientation, _ label: UnsafeMutablePointer<HIRect>?) -> OSStatus {
    guard let rect, let info else { return drawingParamErr }
    let result = draw(rect, context, orientation) { ThemePieceDrawing.tab($0, style: info.pointee.style, direction: info.pointee.direction) }
    if result == 0 { label?.pointee = rect.pointee }
    return result
}

/// Draws a tab pane.
@c(HIThemeDrawTabPane)
public func themeDrawTabPane(_ rect: UnsafePointer<HIRect>?, _ info: UnsafePointer<HIThemeTabPaneDrawInfo>?, _ context: OpaquePointer?,
                             _ orientation: HIThemeOrientation) -> OSStatus {
    guard let info else { return drawingParamErr }
    return draw(rect, context, orientation) { ThemePieceDrawing.tabPane($0, state: info.pointee.state) }
}

// MARK: - Menus

/// Draws the menu bar's background.
@c(HIThemeDrawMenuBarBackground)
public func themeDrawMenuBarBackground(_ rect: UnsafePointer<HIRect>?, _ info: UnsafePointer<HIThemeMenuBarDrawInfo>?, _ context: OpaquePointer?,
                                       _ orientation: HIThemeOrientation) -> OSStatus {
    guard info != nil else { return drawingParamErr }
    return draw(rect, context, orientation) { ThemePieceDrawing.menuBarBackground($0) }
}

/// Draws a menu title's highlight, and gives the rectangle its label goes in.
@c(HIThemeDrawMenuTitle)
public func themeDrawMenuTitle(_ bar: UnsafePointer<HIRect>?, _ title: UnsafePointer<HIRect>?, _ info: UnsafePointer<HIThemeMenuTitleDrawInfo>?,
                               _ context: OpaquePointer?, _ orientation: HIThemeOrientation, _ label: UnsafeMutablePointer<HIRect>?) -> OSStatus {
    guard bar != nil, let title, let info else { return drawingParamErr }
    let result = draw(title, context, orientation) { ThemePieceDrawing.menuTitle($0, state: info.pointee.state) }
    if result == 0 { label?.pointee = title.pointee }
    return result
}

/// Draws a menu's background in its shape.
@c(HIThemeDrawMenuBackground)
public func themeDrawMenuBackground(_ menu: UnsafePointer<HIRect>?, _ info: UnsafePointer<HIThemeMenuDrawInfo>?, _ context: OpaquePointer?,
                                    _ orientation: HIThemeOrientation) -> OSStatus {
    guard let info else { return drawingParamErr }
    return draw(menu, context, orientation) { area throws(MacError) in try ThemePieceDrawing.menuBackground(area, type: info.pointee.menuType) }
}

/// Draws a menu item's highlight, and gives the rectangle its content goes
/// in.
@c(HIThemeDrawMenuItem)
public func themeDrawMenuItem(_ menu: UnsafePointer<HIRect>?, _ item: UnsafePointer<HIRect>?, _ info: UnsafePointer<HIThemeMenuItemDrawInfo>?,
                              _ context: OpaquePointer?, _ orientation: HIThemeOrientation, _ content: UnsafeMutablePointer<HIRect>?) -> OSStatus {
    guard menu != nil, let item, let info else { return drawingParamErr }
    let result = draw(item, context, orientation) { ThemePieceDrawing.menuItem($0, state: info.pointee.state) }
    if result == 0 { content?.pointee = item.pointee }
    return result
}

/// Draws a separator item of a menu.
@c(HIThemeDrawMenuSeparator)
public func themeDrawMenuSeparator(_ menu: UnsafePointer<HIRect>?, _ item: UnsafePointer<HIRect>?, _ info: UnsafePointer<HIThemeMenuItemDrawInfo>?,
                                   _ context: OpaquePointer?, _ orientation: HIThemeOrientation) -> OSStatus {
    guard menu != nil, info != nil else { return drawingParamErr }
    return draw(item, context, orientation) { ThemePieceDrawing.menuSeparator($0) }
}

// MARK: - Tracks

/// The track an HIThemeTrackDrawInfo describes, in whole pixels.
private func drawnTrack(_ info: UnsafePointer<HIThemeTrackDrawInfo>) -> GraphiteAppearance.ThemeTrack? {
    let value = info.pointee
    return ThemePieceDrawing.track(kind: value.kind, bounds: value.bounds.themePixels, minimum: value.min, maximum: value.max, value: value.value,
                                   attributes: value.attributes, viewSize: value.trackInfo.scrollbar.viewsize,
                                   thumbDirection: value.trackInfo.slider.thumbDir)
}

/// Draws a scroll bar, slider or progress bar, and the ghost of a thumb.
@c(HIThemeDrawTrack)
public func themeDrawTrack(_ info: UnsafePointer<HIThemeTrackDrawInfo>?, _ ghost: UnsafePointer<HIRect>?, _ context: OpaquePointer?,
                           _ orientation: HIThemeOrientation) -> OSStatus {
    guard let info, context != nil, let track = drawnTrack(info) else { return drawingParamErr }
    let fills = ThemePieceDrawing.track(track, enableState: info.pointee.enableState, ghost: ghost?.pointee.themePixels)
    return drawThemeFills(fills, area: track.bounds, context, orientation)
}

/// Draws a slider's tick marks.
@c(HIThemeDrawTrackTickMarks)
public func themeDrawTrackTickMarks(_ info: UnsafePointer<HIThemeTrackDrawInfo>?, _ count: UInt, _ context: OpaquePointer?,
                                    _ orientation: HIThemeOrientation) -> OSStatus {
    guard let info, context != nil, let track = drawnTrack(info) else { return drawingParamErr }
    let fills = ThemePieceDrawing.trackTickMarks(track, count: Int(clamping: count), enableState: info.pointee.enableState)
    return drawThemeFills(fills, area: track.bounds, context, orientation)
}

/// Draws the lines between a window's scroll bars and its content: the
/// theme has none.
@c(HIThemeDrawScrollBarDelimiters)
public func themeDrawScrollBarDelimiters(_ rect: UnsafePointer<HIRect>?, _ info: UnsafePointer<HIThemeScrollBarDelimitersDrawInfo>?,
                                         _ context: OpaquePointer?, _ orientation: HIThemeOrientation) -> OSStatus {
    guard info != nil else { return drawingParamErr }
    return draw(rect, context, orientation) { _ in ThemePieceDrawing.scrollBarDelimiters() }
}

// MARK: - Windows

/// Draws a window's frame and title bar, and gives the rectangle its title
/// goes in.
@c(HIThemeDrawWindowFrame)
public func themeDrawWindowFrame(_ content: UnsafePointer<HIRect>?, _ info: UnsafePointer<HIThemeWindowDrawInfo>?, _ context: OpaquePointer?,
                                 _ orientation: HIThemeOrientation, _ title: UnsafeMutablePointer<HIRect>?) -> OSStatus {
    guard let content, let info, context != nil else { return drawingParamErr }
    guard let window = ThemePieceDrawing.window(type: info.pointee.windowType, content: content.pointee.themePixels,
                                                attributes: info.pointee.attributes, titleWidth: Double(info.pointee.titleWidth)) else {
        return drawingParamErr
    }
    return drawingStatus { () throws(MacError) in
        let frame = try ThemePieceDrawing.windowFrame(window, state: info.pointee.state)
        title?.pointee = HIRect(themePixels: frame.title)
        return drawThemeFills(frame.fills, area: window.content, context, orientation)
    }
}

/// Draws one of a title bar's buttons.
@c(HIThemeDrawTitleBarWidget)
public func themeDrawTitleBarWidget(_ content: UnsafePointer<HIRect>?, _ info: UnsafePointer<HIThemeWindowWidgetDrawInfo>?, _ context: OpaquePointer?,
                                    _ orientation: HIThemeOrientation) -> OSStatus {
    guard let content, let info, context != nil else { return drawingParamErr }
    guard let window = ThemePieceDrawing.window(type: info.pointee.windowType, content: content.pointee.themePixels,
                                                attributes: info.pointee.attributes, titleWidth: Double(info.pointee.titleWidth)) else {
        return drawingParamErr
    }
    return drawingStatus { () throws(MacError) in
        let fills = try ThemePieceDrawing.titleBarWidget(info.pointee.widgetType, of: window, state: info.pointee.widgetState)
        return drawThemeFills(fills, area: window.content, context, orientation)
    }
}

/// Draws a grow box at a window's corner.
@c(HIThemeDrawGrowBox)
public func themeDrawGrowBox(_ origin: UnsafePointer<HIPoint>?, _ info: UnsafePointer<HIThemeGrowBoxDrawInfo>?, _ context: OpaquePointer?,
                             _ orientation: HIThemeOrientation) -> OSStatus {
    guard let origin, let info, context != nil else { return drawingParamErr }
    let corner = ThemeCanvas.pixels(x: Double(origin.pointee.x), y: Double(origin.pointee.y), width: 0, height: 0)
    let point = GraphiteCore.Point(v: corner.top, h: corner.left)
    let isSmall = info.pointee.size == 1
    let fills = ThemePieceDrawing.growBox(origin: point, kind: info.pointee.kind, direction: info.pointee.direction, isSmall: isSmall,
                                          state: info.pointee.state)
    let area = ThemeGrowBox.bounds(origin: point, direction: info.pointee.direction, isSmall: isSmall)
    return drawThemeFills(fills, area: area, context, orientation)
}
#endif
