import Testing
import GraphiteCore
import Graphite2D
import GraphiteMenus
@testable import HIToolboxPrivate

// MenuSelect answers the menu and item the button is released on, and 0
// for a release elsewhere; a click on a title leaves its menu open until
// the next click. The screen is as it was once tracking ends.
@Suite struct MenuDisplayTests {

    private func display(_ list: MenuList = MenuList()) -> (display: MenuDisplay, file: Menu, edit: Menu) {
        let file = Menu(menuID: 129, title: "File")
        file.append(classic: "New/N;Open;(-;(Close;Quit/Q")
        let edit = Menu(menuID: 130, title: "Edit")
        edit.append(classic: "Cut;Copy")
        let bar = MenuBar()
        bar.insert(file, beforeID: 0)
        bar.insert(edit, beforeID: 0)
        let screen = Rect(top: 0, left: 0, bottom: 200, right: 320)
        let pixels = PixelBuffer(bounds: screen, format: .argb32)
        pixels.fill(screen, with: pixels.value(for: RGBColor(red: 0x4444, green: 0x8888, blue: 0xCCCC)))
        return (MenuDisplay(bar: bar, pixels: pixels, barHeight: 22, list: list), file, edit)
    }

    private func center(_ rect: Rect) -> Point {
        Point(v: rect.top + Int16(rect.height / 2), h: rect.left + Int16(rect.width / 2))
    }

    private func item(_ index: Int, of menu: Menu, in display: MenuDisplay) -> Point {
        center(menu.definition.itemRect(at: index, in: display.bounds(of: menu)!, items: menu.items))
    }

    private func snapshot(_ pixels: PixelBuffer) -> [UInt32] {
        var values: [UInt32] = []
        for v in pixels.bounds.top ..< pixels.bounds.bottom {
            for h in pixels.bounds.left ..< pixels.bounds.right { values.append(pixels.value(at: Point(v: v, h: h)) ?? 0) }
        }
        return values
    }

    @Test func aDragToAnItemChoosesIt() {
        let (display, file, edit) = display()
        display.drawBar()
        let before = snapshot(display.pixels)
        let title = center(display.layout.titles[129]!)
        var inputs: [MenuInput] = [.moved(item(1, of: file, in: display)), .released(item(1, of: file, in: display))]
        var opened = false
        let result = display.select(from: title) { waits in
            #expect(!waits)
            // While the menu is open the screen has it.
            if !opened { opened = snapshot(display.pixels) != before }
            return inputs.removeFirst()
        }
        #expect(opened && result.selection == MenuSelection(menuID: 129, itemIndex: 2))
        #expect(result.choice == result.selection && display.bar.hilitedMenuID == 129)
        // The menu is gone; the title stays hilited until HiliteMenu(0).
        display.bar.hilite(menuID: 0)
        display.drawBar()
        #expect(snapshot(display.pixels) == before)
        // Dragging along the bar opens the next menu.
        inputs = [.moved(center(display.layout.titles[130]!)), .released(item(0, of: edit, in: display))]
        #expect(display.select(from: title) { _ in inputs.removeFirst() }.selection == MenuSelection(menuID: 130, itemIndex: 1))
    }

    @Test func nothingIsChosenAwayFromTheItems() {
        let (display, file, _) = display()
        display.drawBar()
        let before = snapshot(display.pixels)
        let title = center(display.layout.titles[129]!)
        var inputs: [MenuInput] = [.released(Point(v: 150, h: 300))]
        #expect(display.select(from: title) { _ in inputs.removeFirst() }.selection.isNone)
        #expect(display.bar.hilitedMenuID == 0 && snapshot(display.pixels) == before)
        // A disabled item is MenuChoice's answer and no choice.
        inputs = [.released(item(3, of: file, in: display))]
        let disabled = display.select(from: title) { _ in inputs.removeFirst() }
        #expect(disabled.selection.isNone && disabled.choice == MenuSelection(menuID: 129, itemIndex: 4))
        // A press off the bar opens nothing.
        inputs = [.released(Point(v: 100, h: 100))]
        #expect(display.select(from: Point(v: 100, h: 100)) { _ in inputs.removeFirst() }.selection.isNone)
        inputs = [.cancelled]
        #expect(display.select(from: title) { _ in inputs.removeFirst() }.selection.isNone)
        #expect(display.bar.hilitedMenuID == 0 && snapshot(display.pixels) == before)
    }

    @Test func aClickLeavesTheMenuOpenForTheNext() {
        let (display, file, _) = display()
        let title = center(display.layout.titles[129]!)
        let quit = item(4, of: file, in: display)
        var inputs: [MenuInput] = [.released(title), .moved(quit), .pressed(quit), .released(quit)]
        var waited: [Bool] = []
        let result = display.select(from: title) { waits in
            waited.append(waits)
            return inputs.removeFirst()
        }
        #expect(result.selection == MenuSelection(menuID: 129, itemIndex: 5))
        #expect(waited == [false, true, true, false])
    }

    @Test func aPoppedUpMenuIsTrackedAtItsItem() {
        let (display, file, _) = display()
        let before = snapshot(display.pixels)
        let place = display.bounds(of: file, poppedUpAt: Point(v: 100, h: 60), item: 2)
        #expect(place.top == 84 && place.left == 60)
        let open = center(file.definition.itemRect(at: 1, in: place, items: file.items))
        var inputs: [MenuInput] = [.moved(open), .released(open)]
        let chosen = display.popUp(file, at: Point(v: 100, h: 60), item: 2) { _ in inputs.removeFirst() }
        #expect(chosen.selection == MenuSelection(menuID: 129, itemIndex: 2) && snapshot(display.pixels) == before)
        inputs = [.released(Point(v: 5, h: 5))]
        #expect(display.popUp(file, at: Point(v: 100, h: 60), item: 1) { _ in inputs.removeFirst() }.selection.isNone)
        #expect(snapshot(display.pixels) == before)
    }

    @Test func theProgramSelectsAnItemUntilTheMouseMoves() {
        let list = MenuList()
        let (display, file, _) = display(list)
        let place = display.bounds(of: file, poppedUpAt: Point(v: 100, h: 60), item: 2)
        let away = Point(v: 5, h: 5), open = center(file.definition.itemRect(at: 1, in: place, items: file.items))
        let model = MenuModel(address: 0x5E1EC7, menu: file)
        list.add(model)
        func pictures(_ selection: Int, _ points: [Point]) -> [[UInt32]] {
            model.selection = selection
            var inputs = points.map { MenuInput.moved($0) } + [.released(away)], seen: [[UInt32]] = []
            _ = display.popUp(file, at: Point(v: 100, h: 60), item: 2) { _ in
                seen.append(snapshot(display.pixels))
                return inputs.removeFirst()
            }
            return seen
        }
        let plain = pictures(0, [open]), selected = pictures(2, [away, away, Point(v: 6, h: 5)])
        #expect(selected[0] == plain[1] && selected[0] != plain[0])
        #expect(selected[2] == plain[1] && selected[3] == plain[0])
        #expect(model.selection == 0)
    }

    @Test func trackingCanBeCancelled() {
        let list = MenuList()
        let (display, file, _) = display(list)
        let before = snapshot(display.pixels)
        list.cancelTracking()
        #expect(!list.isTrackingCancelled)
        let place = display.bounds(of: file, poppedUpAt: Point(v: 100, h: 60), item: 2)
        let open = center(file.definition.itemRect(at: 1, in: place, items: file.items))
        var count = 0
        let chosen = display.popUp(file, at: Point(v: 100, h: 60), item: 2) { _ in
            count += 1
            if count == 2 { list.cancelTracking() }
            return count == 1 ? .moved(open) : .released(open)
        }
        #expect(count == 2 && chosen.selection.isNone && snapshot(display.pixels) == before)
        #expect(!list.isTracking && !list.isTrackingCancelled)
    }

    @Test func aQuietMomentIsReadFromTheButton() {
        let here = Point(v: 5, h: 20)
        #expect(MenuInput.idle(at: here, isButtonDown: true, isOpenAfterRelease: false, releaseWasEvent: false) == .moved(here))
        #expect(MenuInput.idle(at: here, isButtonDown: false, isOpenAfterRelease: false, releaseWasEvent: false) == .released(here))
        // A menu left open waits for a press, unless nothing reports events.
        #expect(MenuInput.idle(at: here, isButtonDown: false, isOpenAfterRelease: true, releaseWasEvent: true) == .moved(here))
        #expect(MenuInput.idle(at: here, isButtonDown: true, isOpenAfterRelease: true, releaseWasEvent: true) == .pressed(here))
        #expect(MenuInput.idle(at: here, isButtonDown: false, isOpenAfterRelease: true, releaseWasEvent: false) == .cancelled)
        #expect(MenuInput.eventTypes.count == 4 && MenuInput.cancelled.point == nil && MenuInput.pressed(here).point == here)
    }

    @Test func theProgramsBarIsOnTheMainScreen() {
        let display = MenuDisplay.onMainScreen()
        #expect(display?.barHeight == 22 && display?.pixels.bounds.right == 640)
        #expect(display?.layout.bounds == Rect(top: 0, left: 0, bottom: 22, right: 640))
    }
}
