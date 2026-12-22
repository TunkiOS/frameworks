import GraphiteCore
import Graphite2D
import GraphiteAppearance
import HIToolboxPrivate
import Testing

// HITheme's drawing, as the context calls each piece comes to. The look is
// the engine's flat theme, not Apple's artwork; the errors and the cases
// that draw nothing are the system's, observed with a bitmap context on
// macOS 27.0.1 (Tests/ThemeDrawingABI.c prints the same answers from both
// libraries).

private let box = Rect(top: 10, left: 10, bottom: 30, right: 70)

private func code(_ body: () throws -> Void) -> Int32? {
    do { try body(); return nil } catch { return (error as? MacError)?.code ?? 1 }
}

/// Every pixel the fills cover.
private func covered(_ fills: [ThemeFill]) -> Region {
    fills.reduce(Region()) { $0.union($1.region) }
}

// MARK: - The canvas

@Test func canvasRoundsEdgesDownToWholePixels() {
    #expect(ThemeCanvas.pixels(x: 10.6, y: -0.5, width: 59.5, height: 20.2) == Rect(top: -1, left: 10, bottom: 19, right: 70))
    #expect(ThemeCanvas.pixels(x: 1e9, y: -1e9, width: 1, height: 1) == Rect(top: .min, left: .max, bottom: .min, right: .max))
    #expect(ThemeCanvas.pixels(x: .infinity, y: .nan, width: 0, height: 0).left == .max)
    #expect(ThemeCanvas.rect(box) == ThemeCanvasRect(x: 10, y: 10, width: 60, height: 20))
}

@Test func canvasKeepsRowsForNormalOrientation() {
    let canvas = ThemeCanvas(area: box, orientation: 0)
    #expect(!canvas.isInverted)
    let rows = canvas.rects(Region(rect: Rect(top: 10, left: 10, bottom: 12, right: 70)))
    #expect(rows == [ThemeCanvasRect(x: 10, y: 10, width: 60, height: 2)])
}

@Test func canvasTurnsRowsOverWithinTheAreaWhenInverted() {
    let canvas = ThemeCanvas(area: box, orientation: 1)
    #expect(canvas.isInverted)
    // The top two rows of the piece land at the area's bottom.
    let rows = canvas.rects(Region(rect: Rect(top: 10, left: 10, bottom: 12, right: 70)))
    #expect(rows == [ThemeCanvasRect(x: 10, y: 28, width: 60, height: 2)])
    #expect(canvas.row(10) == 30)
}

@Test func canvasOperationsPaintEachAreaInsideASavedState() {
    let fills = [ThemeFill(box, .black), ThemeFill(Region(), .white), ThemeFill(Rect(top: 0, left: 0, bottom: 1, right: 1), .white)]
    let calls = ThemeCanvas(area: box, orientation: 0).operations(fills)
    #expect(calls == [
        .saveState,
        .setFillColor(Theme.Color(red: 0, green: 0, blue: 0)), .fillRects([ThemeCanvasRect(x: 10, y: 10, width: 60, height: 20)]),
        .setFillColor(Theme.Color(red: 1, green: 1, blue: 1)), .fillRects([ThemeCanvasRect(x: 0, y: 0, width: 1, height: 1)]),
        .restoreState,
    ])
}

// MARK: - Colors and backgrounds

@Test func brushErrorsDependOnTheCall() throws {
    // HIThemeBrushCreateCGColor: paramErr for 0, resNotFound past the last.
    #expect(code { _ = try ThemePieceDrawing.brushColor(0, forFill: false) } == -50)
    #expect(code { _ = try ThemePieceDrawing.brushColor(1000, forFill: false) } == -192)
    // HIThemeSetFill and HIThemeSetStroke: themeInvalidBrushErr for both.
    #expect(code { _ = try ThemePieceDrawing.brushColor(0, forFill: true) } == -30560)
    #expect(code { _ = try ThemePieceDrawing.brushColor(1000, forFill: true) } == -30560)
    #expect(try ThemePieceDrawing.brushColor(-1, forFill: true) == Theme.Color(red: 0, green: 0, blue: 0))
    #expect(try ThemePieceDrawing.brushColor(-2, forFill: false) == Theme.Color(red: 1, green: 1, blue: 1))
}

@Test func textColorsComeFromTheTheme() throws {
    #expect(try ThemePieceDrawing.textColor(-1) == Theme.Color(red: 0, green: 0, blue: 0))
    #expect(try ThemePieceDrawing.textColor(-2) == Theme.Color(red: 1, green: 1, blue: 1))
    #expect(code { _ = try ThemePieceDrawing.textColor(1000) } == -30563)
}

@Test func backgroundKindsHaveBrushes() throws {
    #expect(try ThemePieceDrawing.backgroundBrush(kind: 1, state: 1) == 1)
    #expect(try ThemePieceDrawing.backgroundBrush(kind: 1, state: 0) == 2)
    for kind: UInt32 in 2 ... 4 {
        #expect(try ThemePieceDrawing.backgroundBrush(kind: kind, state: 1) == 29)
        #expect(try ThemePieceDrawing.backgroundBrush(kind: kind, state: 0) == 30)
    }
    #expect(try ThemePieceDrawing.backgroundBrush(kind: 5, state: 1) == 36)
    // None, metal and kinds there aren't.
    for kind: UInt32 in [0, 6, 99] {
        #expect(code { _ = try ThemePieceDrawing.backgroundBrush(kind: kind, state: 1) } == -50)
    }
}

@Test func backgroundFillsTheRectangleInItsColor() throws {
    let fills = ThemePieceDrawing.background(box, kind: 2, state: 1)
    #expect(fills.count == 1)
    #expect(fills.first?.region == Region(rect: box))
    #expect(fills.first?.color == (try Theme.brushCGColor(29)))
}

@Test func backgroundOfUnknownKindDrawsNothing() {
    #expect(ThemePieceDrawing.background(box, kind: 99, state: 1).isEmpty)
    #expect(ThemePieceDrawing.background(box, kind: 6, state: 1).isEmpty)
}

// MARK: - Plain pieces

@Test func separatorIsALineAcrossTheMiddle() {
    // 60 pixels in the middle row, as the system paints for the same rectangle.
    let fills = ThemePieceDrawing.separator(box, state: 1)
    #expect(covered(fills) == Region(rect: Rect(top: 20, left: 10, bottom: 21, right: 70)))
    let tall = ThemePieceDrawing.separator(Rect(top: 0, left: 0, bottom: 40, right: 10), state: 1)
    #expect(covered(tall) == Region(rect: Rect(top: 0, left: 5, bottom: 40, right: 6)))
}

@Test func placardIsFramedAndFilledWithTheFace() throws {
    let fills = ThemePieceDrawing.placard(box, state: 1)
    #expect(fills.count == 2)
    #expect(fills[0].color == (try Theme.brushColor(27)))
    #expect(fills[1].region == Region(rect: box).insetBy(dh: 1, dv: 1))
    #expect(fills[1].color == (try Theme.brushColor(29)))
    // Inactive, the frame and face are the inactive brushes.
    let inactive = ThemePieceDrawing.placard(box, state: 0)
    #expect(inactive[0].color == (try Theme.brushColor(28)))
    #expect(inactive[1].color == (try Theme.brushColor(30)))
    #expect(ThemePieceDrawing.grabber(box, state: 1) == fills)
}

@Test func unknownStatesDrawAsActive() {
    #expect(ThemePieceDrawing.state(99) == .active)
    #expect(ThemePieceDrawing.placard(box, state: 99) == ThemePieceDrawing.placard(box, state: 1))
}

@Test func headerOfUnknownKindDrawsWindowHeader() {
    #expect(ThemePieceDrawing.header(box, kind: 9, state: 1) == ThemePieceDrawing.header(box, kind: 0, state: 1))
    #expect(!ThemePieceDrawing.header(box, kind: 1, state: 1).isEmpty)
}

@Test func groupBoxKinds() throws {
    #expect(try ThemePieceDrawing.groupBox(box, kind: 3, state: 1) == (try ThemePieceDrawing.groupBox(box, kind: 0, state: 1)))
    #expect(try ThemePieceDrawing.groupBox(box, kind: 4, state: 1) == (try ThemePieceDrawing.groupBox(box, kind: 1, state: 1)))
    #expect(code { _ = try ThemePieceDrawing.groupBox(box, kind: 9, state: 1) } == -50)
}

@Test func frameIsARingJustOutsideTheRectangle() {
    let fills = ThemePieceDrawing.frame(box, kind: 0, state: 1, isFocused: false)
    let outer = Region(rect: box).insetBy(dh: -1, dv: -1)
    #expect(covered(fills) == outer.subtracting(Region(rect: box)))
    for kind: UInt32 in [1000, 1001, 1002] {
        #expect(ThemePieceDrawing.frame(box, kind: kind, state: 1, isFocused: false) == fills)
    }
    #expect(!ThemePieceDrawing.frame(box, kind: 1, state: 1, isFocused: false).isEmpty)
}

@Test func focusedFrameAddsTheFocusRing() {
    let plain = ThemePieceDrawing.frame(box, kind: 0, state: 1, isFocused: false)
    let focused = ThemePieceDrawing.frame(box, kind: 0, state: 1, isFocused: true)
    #expect(focused == plain + ThemePieceDrawing.focusRect(box, hasFocus: true))
}

@Test func frameOfUnknownKindDrawsNothing() {
    #expect(ThemePieceDrawing.frame(box, kind: 9, state: 1, isFocused: true).isEmpty)
}

@Test func focusRingIsOutsideTheRectangleInTheHighlight() {
    #expect(ThemePieceDrawing.focusRect(box, hasFocus: false).isEmpty)
    let ring = ThemePieceDrawing.focusRect(box, hasFocus: true)
    let area = covered(ring)
    #expect(area.intersection(Region(rect: box)).isEmpty)
    #expect(area.bounds == Rect(top: 6, left: 6, bottom: 34, right: 74))
    #expect(ring.allSatisfy { $0.color == RGBColor(red: 0x3838, green: 0x7575, blue: 0xD7D7) })
}

@Test func popupArrowRefusesOrientationsAndSizesThereAreNot() throws {
    #expect(code { _ = try ThemePieceDrawing.popupArrow(box, orientation: 9, size: 0, state: 1) } == -50)
    #expect(code { _ = try ThemePieceDrawing.popupArrow(box, orientation: 0, size: 9, state: 1) } == -50)
    // Down, 7 points: 7 wide at the top, 1 at the bottom, 5 rows.
    let down = covered(try ThemePieceDrawing.popupArrow(box, orientation: 1, size: 2, state: 1))
    #expect(down.bounds == Rect(top: 10, left: 10, bottom: 15, right: 17))
}

@Test func chasingArrowsAreARingAtTheTopLeft() {
    let ring = covered(ThemePieceDrawing.chasingArrows(box, index: 0, state: 1))
    #expect(ring.bounds == Rect(top: 10, left: 10, bottom: 42, right: 42))
}

@Test func genericWellIsFilledWhenOn() {
    let off = ThemePieceDrawing.genericWell(box, state: 1, value: 0)
    let on = ThemePieceDrawing.genericWell(box, state: 1, value: 1)
    #expect(off.count == 1)
    #expect(on.count == 2)
}

// MARK: - Buttons, segments and tabs

@Test func buttonGivesItsLabelRectangle() throws {
    let push = try ThemePieceDrawing.button(box, kind: 0, state: 1, value: 0, adornment: 0)
    #expect(!push.fills.isEmpty)
    #expect(push.label == ThemeButton(kind: .push, bounds: box).contentBounds)
    #expect(code { _ = try ThemePieceDrawing.button(box, kind: 999, state: 1, value: 0, adornment: 0) } == -50)
}

@Test func buttonOnAndActiveIsHighlighted() throws {
    let highlight = RGBColor(red: 0x3838, green: 0x7575, blue: 0xD7D7)
    let on = try ThemePieceDrawing.button(box, kind: 3, state: 1, value: 1, adornment: 0)
    let off = try ThemePieceDrawing.button(box, kind: 3, state: 1, value: 0, adornment: 0)
    let inactive = try ThemePieceDrawing.button(box, kind: 3, state: 0, value: 1, adornment: 0)
    #expect(on.fills.last?.color == highlight)
    #expect(!off.fills.contains { $0.color == highlight })
    #expect(!inactive.fills.contains { $0.color == highlight })
    #expect(ThemePieceDrawing.segment(box, state: 1, value: 1) == on.fills)
}

@Test func tabStyles() {
    #expect(ThemePieceDrawing.tabStyle(0) == (false, .active))
    #expect(ThemePieceDrawing.tabStyle(1) == (false, .pressed))
    #expect(ThemePieceDrawing.tabStyle(3) == (true, .active))
    #expect(ThemePieceDrawing.tabStyle(4) == (true, .inactive))
    #expect(ThemePieceDrawing.tabStyle(5) == (false, .unavailable))
    #expect(ThemePieceDrawing.tabStyle(6) == (true, .unavailable))
}

@Test func tabOfUnknownDirectionDrawsNorth() {
    #expect(ThemePieceDrawing.tab(box, style: 3, direction: 9) == ThemePieceDrawing.tab(box, style: 3, direction: 0))
    #expect(ThemePieceDrawing.tab(box, style: 3, direction: 1) != ThemePieceDrawing.tab(box, style: 3, direction: 0))
    // The front tab's face is lighter than one behind.
    #expect(ThemePieceDrawing.tab(box, style: 3, direction: 0).last?.color != ThemePieceDrawing.tab(box, style: 0, direction: 0).last?.color)
}

// MARK: - Menus

@Test func onlyASelectedMenuItemIsHighlighted() {
    #expect(ThemePieceDrawing.menuItem(box, state: 0).isEmpty)
    #expect(ThemePieceDrawing.menuItem(box, state: 3).isEmpty)
    #expect(covered(ThemePieceDrawing.menuItem(box, state: 1)) == Region(rect: box))
    #expect(covered(ThemePieceDrawing.menuTitle(box, state: 1)) == Region(rect: box))
}

@Test func menuBarHasALineAlongItsBottom() throws {
    let fills = ThemePieceDrawing.menuBarBackground(box)
    #expect(fills.count == 2)
    #expect(fills[1].region == Region(rect: Rect(top: 29, left: 10, bottom: 30, right: 70)))
}

@Test func menuSeparatorIsALineInTheItem() {
    let line = covered(ThemePieceDrawing.menuSeparator(box))
    #expect(line == Region(rect: Rect(top: 19, left: 11, bottom: 20, right: 69)))
}

@Test func menuBackgroundIsWhiteInTheMenuShape() throws {
    let fills = try ThemePieceDrawing.menuBackground(box, type: 0)
    #expect(fills.count == 1)
    #expect(fills.first?.color == .white)
    #expect(code { _ = try ThemePieceDrawing.menuBackground(box, type: 99) } != nil)
}

// MARK: - Tracks

@Test func trackOfUnknownKindIsNone() {
    #expect(ThemePieceDrawing.track(kind: 99, bounds: box, minimum: 0, maximum: 10, value: 5, attributes: 0, viewSize: 0, thumbDirection: 0) == nil)
}

@Test func trackReadsOnlyItsOwnPartOfTheUnion() throws {
    let bar = try #require(ThemePieceDrawing.track(kind: 0, bounds: box, minimum: 0, maximum: 10, value: 5, attributes: 1, viewSize: 4,
                                                   thumbDirection: 2))
    #expect(bar.viewSize == 4)
    #expect(bar.thumbDirection == .plain)
    let slider = try #require(ThemePieceDrawing.track(kind: 2, bounds: box, minimum: 0, maximum: 10, value: 5, attributes: 1, viewSize: 4,
                                                      thumbDirection: 2))
    #expect(slider.viewSize == 0)
    #expect(slider.thumbDirection == .downward)
}

@Test func progressBarFillsItsDonePartWithTheHighlight() throws {
    let highlight = RGBColor(red: 0x3838, green: 0x7575, blue: 0xD7D7)
    let half = try #require(ThemePieceDrawing.track(kind: 3, bounds: box, minimum: 0, maximum: 10, value: 5, attributes: 1, viewSize: 0,
                                                    thumbDirection: 0))
    let done = ThemePieceDrawing.track(half, enableState: 0, ghost: nil).filter { $0.color == highlight }
    #expect(done.count == 1)
    let drag = half.dragRect
    #expect(done.first?.region.bounds.left == drag.left)
    #expect(done.first?.region.bounds.right == drag.left + (drag.right - drag.left) / 2)
    // Disabled, nothing is in the highlight.
    #expect(!ThemePieceDrawing.track(half, enableState: 1, ghost: nil).contains { $0.color == highlight })
}

@Test func ghostIsDrawnLastInTheFrameColor() throws {
    let bar = try #require(ThemePieceDrawing.track(kind: 0, bounds: box, minimum: 0, maximum: 10, value: 5, attributes: 1, viewSize: 4,
                                                   thumbDirection: 0))
    let ghost = Rect(top: 11, left: 20, bottom: 20, right: 30)
    let fills = ThemePieceDrawing.track(bar, enableState: 0, ghost: ghost)
    #expect(fills.last == ThemeFill(ghost, try Theme.brushColor(28)))
}

@Test func tickMarksAreTheTracks() throws {
    let slider = try #require(ThemePieceDrawing.track(kind: 2, bounds: Rect(top: 0, left: 0, bottom: 20, right: 100), minimum: 0, maximum: 10,
                                                      value: 0, attributes: 1, viewSize: 0, thumbDirection: 2))
    #expect(ThemePieceDrawing.trackTickMarks(slider, count: 5, enableState: 0).count == slider.tickMarks(5).count)
    #expect(ThemePieceDrawing.scrollBarDelimiters().isEmpty)
}

// MARK: - Windows

private let content = Rect(top: 40, left: 20, bottom: 240, right: 320)

@Test func windowOfUnknownTypeIsNone() {
    #expect(ThemePieceDrawing.window(type: 99, content: content, attributes: 0, titleWidth: 0) == nil)
    #expect(ThemePieceDrawing.window(type: 0, content: content, attributes: 0, titleWidth: .nan)?.titleWidth == 0)
    #expect(ThemePieceDrawing.window(type: 0, content: content, attributes: 0, titleWidth: 1e9)?.titleWidth == .max)
}

@Test func windowFrameSurroundsTheContent() throws {
    let window = try #require(ThemePieceDrawing.window(type: 0, content: content, attributes: 0xE0, titleWidth: 50))
    let frame = try ThemePieceDrawing.windowFrame(window, state: 1)
    let painted = covered(frame.fills)
    #expect(painted.intersection(Region(rect: content)).isEmpty)
    #expect(painted.bounds.top < content.top)
    #expect(frame.title == (try window.region(.titleText).bounds))
}

@Test func titleBarWidgetIsTheFrameUnderTheButton() throws {
    let window = try #require(ThemePieceDrawing.window(type: 0, content: content, attributes: 0xE0, titleWidth: 50))
    let close = covered(try ThemePieceDrawing.titleBarWidget(0, of: window, state: 1))
    #expect(!close.isEmpty)
    #expect(close.subtracting(try window.region(.closeBox)).isEmpty)
    #expect(try ThemePieceDrawing.titleBarWidget(3, of: window, state: 1) == (try ThemePieceDrawing.titleBarWidget(0, of: window, state: 1)))
    #expect(code { _ = try ThemePieceDrawing.titleBarWidget(99, of: window, state: 1) } == -50)
}

@Test func growBoxOfKindNoneIsTheFaceColor() throws {
    let corner = Point(v: 50, h: 50)
    let none = ThemePieceDrawing.growBox(origin: corner, kind: 1, direction: 0x6, isSmall: false, state: 1)
    #expect(none == [ThemeFill(ThemeGrowBox.bounds(origin: corner, direction: 0x6, isSmall: false), try Theme.brushColor(29))])
    let normal = ThemePieceDrawing.growBox(origin: corner, kind: 0, direction: 0x6, isSmall: false, state: 1)
    #expect(normal != none)
    #expect(!normal.isEmpty)
}

// MARK: - Text

/// Six units for each character.
private func measure(_ text: String) -> Double { Double(text.count * 6) }

private func layout(_ text: String, width: Double = 60, height: Double = 40, horizontal: UInt32 = 0, vertical: UInt32 = 0,
                    truncation: UInt32 = 0, lines: UInt32 = 0) -> ThemeTextLayout {
    ThemeTextLayout(text, x: 10, y: 100, width: width, height: height, horizontal: horizontal, vertical: vertical, truncation: truncation,
                    maximumLines: lines, lineHeight: 16, ascent: 13, measure: measure)
}

@Test func textStacksLinesFromTheTopLeft() {
    let set = layout("one\ntwo")
    #expect(set.lines == [ThemeTextLayout.Line(text: "one", x: 10, baseline: 113), ThemeTextLayout.Line(text: "two", x: 10, baseline: 129)])
    #expect(!set.isTruncated)
    #expect(layout("").lines.isEmpty)
}

@Test func textIsFlushedEachWay() {
    // "abcd" is 24 wide in 60: 36 to spare. One line is 16 high in 40: 24.
    #expect(layout("abcd", horizontal: 1).lines.first?.x == 28)
    #expect(layout("abcd", horizontal: 2).lines.first?.x == 46)
    #expect(layout("abcd", vertical: 1).lines.first?.baseline == 125)
    #expect(layout("abcd", vertical: 2).lines.first?.baseline == 137)
}

@Test func textWrapsAtSpacesPastTheWidth() {
    // Ten characters fit in 60.
    #expect(layout("aaaa bbbb cccc").lines.map(\.text) == ["aaaa bbbb", "cccc"])
}

@Test func textIsCutToItsLines() {
    let one = layout("aaaa bbbb cccc", truncation: 2)
    #expect(one.lines.count == 1)
    #expect(one.isTruncated)
    #expect(one.lines.first?.text.hasSuffix("…") == true)
    #expect(measure(one.lines[0].text) <= 60)
    let two = layout("aaaa bbbb cccc dddd eeee ffff", truncation: 2, lines: 2)
    #expect(two.lines.count == 2)
    #expect(two.lines[0].text == "aaaa bbbb")
    #expect(two.isTruncated)
    let middle = layout("abcdefghijklmnop", truncation: 1)
    #expect(middle.lines.first?.text.contains("…") == true)
    #expect(middle.lines.first?.text.hasPrefix("a") == true && middle.lines.first?.text.hasSuffix("p") == true)
    let fits = layout("short", truncation: 2)
    #expect(!fits.isTruncated)
    #expect(fits.lines.map(\.text) == ["short"])
}
