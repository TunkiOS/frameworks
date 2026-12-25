import Testing
import GraphiteCore
import GraphiteControls
@testable import HIToolboxPrivate

// TrackControl's work, from the Control Manager reference: the part is
// answered only if the button comes up over it; a scroll bar's arrows act
// while held; the thumb follows the mouse; toggling controls toggle. And
// the order a window's controls are drawn in.

@Suite struct ControlTrackingTests {

    private let window: UInt = 0x2000

    private func model(_ address: UInt, _ kind: ControlKind, _ rect: Rect, in registry: ControlRegistry) -> ControlModel {
        let made = ControlModel(address: address, window: window, control: Control(kind: kind, bounds: rect))
        registry.add(made)
        return made
    }

    @Test func aButtonIsPressedWhileTheMouseIsOverIt() {
        let registry = ControlRegistry()
        let button = model(1, .button, Rect(top: 10, left: 10, bottom: 30, right: 80), in: registry)
        let track = ControlTrack(model: button, start: Point(v: 20, h: 20))
        #expect(track.start() == nil)
        #expect(button.control.hilitedPart.rawValue == 10 && track.needsDrawing)
        track.drew()
        #expect(track.move(to: Point(v: 50, h: 50)) == nil)
        #expect(button.control.hilitedPart == .none && track.needsDrawing)
        #expect(track.move(to: Point(v: 25, h: 25)) == nil)
        #expect(track.end(at: Point(v: 25, h: 25)) == 10)
        #expect(button.control.hilitedPart == .none)
    }

    // Little arrows act for as long as an arrow is held, like a scroll
    // bar's (the reference's action procedure steps the value on each
    // call); a disclosure triangle made to toggle itself opens and closes.

    @Test func littleArrowsActWhileHeld() {
        let registry = ControlRegistry()
        let arrows = model(7, .littleArrows, Rect(top: 10, left: 10, bottom: 32, right: 23), in: registry)
        let track = ControlTrack(model: arrows, start: Point(v: 12, h: 15))
        #expect(track.start() == 20)
        #expect(track.move(to: Point(v: 13, h: 15)) == 20)
        #expect(track.move(to: Point(v: 30, h: 15)) == nil)
        #expect(track.end(at: Point(v: 13, h: 15)) == 20)
        let down = ControlTrack(model: arrows, start: Point(v: 30, h: 15))
        #expect(down.start() == 21)
    }

    @Test func aDisclosureTriangleTogglesItself() {
        let registry = ControlRegistry()
        let triangle = model(8, .disclosureTriangle(isLeftFacing: false), Rect(top: 10, left: 10, bottom: 22, right: 22), in: registry)
        triangle.control.maximum = 1
        triangle.togglesItself = true
        let open = ControlTrack(model: triangle, start: Point(v: 15, h: 15))
        #expect(open.start() == nil)
        #expect(open.end(at: Point(v: 15, h: 15)) == 4 && triangle.control.value == 1)
        let close = ControlTrack(model: triangle, start: Point(v: 15, h: 15))
        _ = close.start()
        #expect(close.end(at: Point(v: 15, h: 15)) == 4 && triangle.control.value == 0)
        triangle.togglesItself = false
        let kept = ControlTrack(model: triangle, start: Point(v: 15, h: 15))
        _ = kept.start()
        #expect(kept.end(at: Point(v: 15, h: 15)) == 4 && triangle.control.value == 0)
    }

    // A slider's thumb follows the mouse as a scroll bar's does, and
    // answers the indicator part wherever the button comes up.

    @Test func aSlidersThumbFollowsTheMouse() {
        let registry = ControlRegistry()
        let slider = model(9, .slider, Rect(top: 20, left: 20, bottom: 46, right: 220), in: registry)
        slider.control.maximum = 100
        slider.control.value = 50
        let thumb = slider.control.sliderTrack.thumbRegion.bounds
        let middle = Point(v: (thumb.top + thumb.bottom) / 2, h: (thumb.left + thumb.right) / 2)
        let track = ControlTrack(model: slider, start: middle)
        #expect(track.part == 129 && track.start() == nil)
        #expect(track.move(to: Point(v: middle.v, h: 400)) == nil)
        #expect(slider.control.value == 100 && track.needsDrawing)
        #expect(track.end(at: Point(v: 90, h: 0)) == 129)
        #expect(slider.control.value == 0)
        #expect(slider.kindCode == 0x736C_6472)
    }

    // A click on a button in a radio group turns it on and the others
    // off, though the buttons don't toggle themselves. A checkbox group
    // box made to toggle itself toggles on its title row.

    @Test func aRadioGroupChoosesTheButtonClicked() throws {
        let registry = ControlRegistry()
        let list = registry.list(of: window)
        _ = try list.createRoot()
        let group = model(20, .radioGroup, Rect(top: 10, left: 10, bottom: 100, right: 200), in: registry)
        let first = model(21, .radioButton, Rect(top: 10, left: 10, bottom: 28, right: 200), in: registry)
        let second = model(22, .radioButton, Rect(top: 30, left: 10, bottom: 48, right: 200), in: registry)
        try list.embed(first.control, in: group.control)
        try list.embed(second.control, in: group.control)
        #expect(group.control.maximum == 2 && group.kindCode == 0x7267_7270)
        let inside = Point(v: 38, h: 40)
        let track = ControlTrack(model: second, start: inside)
        _ = track.start()
        #expect(track.end(at: inside) == 11)
        #expect(group.control.value == 2 && second.control.value == 1 && first.control.value == 0)
        #expect(track.changedGroup === group.control)
        let again = ControlTrack(model: first, start: Point(v: 18, h: 40))
        _ = again.start()
        #expect(again.end(at: Point(v: 150, h: 250)) == 0)
        #expect(group.control.value == 2 && again.changedGroup == nil)
    }

    @Test func aCheckGroupBoxTogglesOnItsTitleRow() {
        let registry = ControlRegistry()
        let box = model(30, .checkGroupBox(isSecondary: false), Rect(top: 20, left: 20, bottom: 120, right: 220), in: registry)
        box.togglesItself = true
        #expect(box.part(at: Point(v: 60, h: 40)) == 0 && box.kindCode == 0x6367_7270)
        let title = Point(v: 26, h: 40)
        let track = ControlTrack(model: box, start: title)
        _ = track.start()
        #expect(track.end(at: title) == 11 && box.control.value == 1)
    }

    // A bevel button's click follows the behavior it was made with: a
    // toggling one flips, a sticky one stays on, a push button keeps 0.

    @Test func aBevelButtonFollowsItsBehavior() {
        #expect(ControlModel.bevelBehavior(flags: 0) == .pushes)
        #expect(ControlModel.bevelBehavior(flags: 0x0100) == .toggles)
        #expect(ControlModel.bevelBehavior(flags: 0x0200) == .sticks)
        #expect(ControlModel.bevelBehavior(flags: 0x8100) == .toggles)
        let registry = ControlRegistry()
        let rect = Rect(top: 10, left: 10, bottom: 50, right: 90), inside = Point(v: 30, h: 40)
        func click(_ button: ControlModel, at point: Point) -> Int16 {
            let track = ControlTrack(model: button, start: inside)
            _ = track.start()
            return track.end(at: point)
        }
        let toggling = model(50, .bevelButton(bevel: 1), rect, in: registry)
        toggling.control.bevelBehavior = ControlModel.bevelBehavior(flags: 0x0100)
        #expect(toggling.kindCode == 0x6265_766C)
        #expect(click(toggling, at: inside) == 10 && toggling.control.value == 1)
        #expect(click(toggling, at: Point(v: 200, h: 200)) == 0 && toggling.control.value == 1)
        #expect(click(toggling, at: inside) == 10 && toggling.control.value == 0)
        let sticky = model(51, .bevelButton(bevel: 0), rect, in: registry)
        sticky.control.bevelBehavior = .sticks
        #expect(click(sticky, at: inside) == 10 && click(sticky, at: inside) == 10 && sticky.control.value == 1)
        let push = model(52, .bevelButton(bevel: 2), rect, in: registry)
        #expect(click(push, at: inside) == 10 && push.control.value == 0)
        #expect(ControlDataTag.shape(of: ControlDataTag.bevelGraphicOffset, for: .bevelButton(bevel: 1)) == .fixed(size: 4))
        #expect(ControlDataTag.shape(of: ControlDataTag.bevelMenuValue, for: .bevelButton(bevel: 1)) == .fixed(size: 2))
        #expect(ControlDataTag.shape(of: ControlDataTag.bevelMenuValue, for: .button) == .unsupported)
    }

    // A click on a tab answers the tab's number and brings it to the
    // front; let go elsewhere, the front tab stays.

    @Test func aTabClickedComesToTheFront() {
        let registry = ControlRegistry()
        let tabs = model(60, .tabs(direction: 0, isSmall: false), Rect(top: 10, left: 10, bottom: 210, right: 310), in: registry)
        tabs.control.tabs = [Control.Tab(title: [65]), Control.Tab(title: [66]), Control.Tab(title: [67], isEnabled: false)]
        #expect(tabs.kindCode == 0x7461_6273 && tabs.control.value == 1)
        let rects = tabs.control.tabRects
        let second = Point(v: rects[1].top + 5, h: rects[1].left + 5)
        let track = ControlTrack(model: tabs, start: second)
        #expect(track.part == 2 && track.start() == nil)
        #expect(track.end(at: second) == 2 && tabs.control.value == 2 && track.needsDrawing)
        let away = ControlTrack(model: tabs, start: Point(v: rects[0].top + 5, h: rects[0].left + 5))
        _ = away.start()
        #expect(away.end(at: Point(v: 150, h: 150)) == 0 && tabs.control.value == 2)
        #expect(ControlTrack(model: tabs, start: Point(v: rects[2].top + 5, h: rects[2].left + 5)).part == 0)
    }

    @Test func aButtonLetGoOutsideAnswersNoPart() {
        let registry = ControlRegistry()
        let button = model(1, .button, Rect(top: 10, left: 10, bottom: 30, right: 80), in: registry)
        let track = ControlTrack(model: button, start: Point(v: 20, h: 20))
        _ = track.start()
        #expect(track.end(at: Point(v: 90, h: 90)) == 0)
    }

    @Test func aStartOutsideTheControlTracksNothing() {
        let registry = ControlRegistry()
        let button = model(1, .button, Rect(top: 10, left: 10, bottom: 30, right: 80), in: registry)
        let track = ControlTrack(model: button, start: Point(v: 90, h: 90))
        #expect(track.part == 0 && track.start() == nil && track.end(at: Point(v: 20, h: 20)) == 0)
    }

    @Test func togglingControlsToggle() {
        let registry = ControlRegistry()
        let box = model(1, .checkBox, Rect(top: 10, left: 10, bottom: 28, right: 100), in: registry)
        box.togglesItself = true
        box.control.maximum = 2
        for expected: Int32 in [1, 0] {
            let track = ControlTrack(model: box, start: Point(v: 15, h: 15))
            _ = track.start()
            #expect(track.end(at: Point(v: 15, h: 15)) == 11)
            #expect(box.control.value == expected)
        }
        box.control.value = 2
        let mixed = ControlTrack(model: box, start: Point(v: 15, h: 15))
        _ = mixed.start()
        _ = mixed.end(at: Point(v: 15, h: 15))
        #expect(box.control.value == 0)

        let radio = model(2, .radioButton, Rect(top: 40, left: 10, bottom: 58, right: 100), in: registry)
        radio.togglesItself = true
        for _ in 0 ..< 2 {
            let track = ControlTrack(model: radio, start: Point(v: 45, h: 15))
            _ = track.start()
            _ = track.end(at: Point(v: 45, h: 15))
            #expect(radio.control.value == 1)
        }
    }

    @Test func aScrollBarsArrowActsWhileHeld() {
        let registry = ControlRegistry()
        let bar = model(1, .scrollBar, Rect(top: 0, left: 0, bottom: 200, right: 16), in: registry)
        bar.control.maximum = 100
        let down = Point(v: 195, h: 8)
        let track = ControlTrack(model: bar, start: down)
        #expect(track.part == 21)
        #expect(track.start() == 21)
        #expect(track.move(to: down) == 21)
        #expect(track.move(to: Point(v: 100, h: 50)) == nil)
        #expect(track.end(at: down) == 21)
    }

    @Test func theThumbFollowsTheMouse() {
        let registry = ControlRegistry()
        let bar = model(1, .scrollBar, Rect(top: 0, left: 0, bottom: 200, right: 16), in: registry)
        bar.control.maximum = 100
        guard let thumb = StandardControlDefinition().thumbRect(bounds: bar.control.bounds, kind: .scrollBar,
                                                                value: 0, minimum: 0, maximum: 100) else {
            Issue.record("no thumb")
            return
        }
        let track = ControlTrack(model: bar, start: Point(v: thumb.top + 2, h: 8))
        #expect(track.part == 129)
        #expect(track.start() == nil)
        #expect(track.end(at: Point(v: 184, h: 8)) == 129)
        #expect(bar.control.value == 100)
    }

    @Test func containersAreDrawnBeforeWhatIsInThem() throws {
        let registry = ControlRegistry()
        let root = try registry.makeRoot(window: window, address: 9)
        let first = model(1, .button, Rect(top: 0, left: 0, bottom: 20, right: 60), in: registry)
        let second = model(2, .button, Rect(top: 30, left: 0, bottom: 50, right: 60), in: registry)
        #expect(registry.drawingOrder(of: window).map(\.address) == [1, 2])
        #expect(registry.drawingOrder(from: root).map(\.address) == [9, 1, 2])
        #expect(first.control.superControl === root.control && second.control.superControl === root.control)
    }

    @Test func thePlainListIsDrawnFromTheFirstMade() {
        let registry = ControlRegistry()
        _ = model(1, .button, Rect(top: 0, left: 0, bottom: 20, right: 60), in: registry)
        _ = model(2, .button, Rect(top: 30, left: 0, bottom: 50, right: 60), in: registry)
        #expect(registry.drawingOrder(of: window).map(\.address) == [1, 2])
    }
}
