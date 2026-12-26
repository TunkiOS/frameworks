import Testing
import GraphiteCore
import GraphiteControls
import GraphiteMenus
@testable import HIToolboxPrivate

// A clock control's flags and data tags, how its arrows repeat, and a
// pop-up group box's menu. The flags, tags and record layouts are the
// headers'.
@Suite struct ClockControlTests {

    private let bounds = Rect(top: 10, left: 10, bottom: 32, right: 150)

    private func clock(_ type: ClockType = .hourMinuteSecond, _ parts: DateParts? = nil) -> ControlModel {
        let made = ControlModel(address: 1, window: 1, control: Control(kind: .clock(type), bounds: bounds))
        made.control.clockDate = MacDate(parts ?? DateParts(year: 2005, month: 4, day: 29, hour: 18, minute: 5, second: 9))
        return made
    }

    private func shorts(_ bytes: [UInt8]?) -> [Int16] {
        (bytes ?? []).withUnsafeBytes { raw in (0 ..< raw.count / 2).map { raw.loadUnaligned(fromByteOffset: $0 * 2, as: Int16.self) } }
    }

    @Test func theInitialValueIsTheFlags() {
        let made = clock()
        #expect(made.takeInitialClockValue(1))
        #expect(made.control.isDisplayOnlyClock && !made.control.isLiveClock && made.control.value == 0)
        made.setClockFlags(2)
        #expect(made.control.isLiveClock && !made.control.isEditableClock)
        let button = ControlModel(address: 2, window: 1, control: Control(kind: .checkBox, bounds: bounds))
        #expect(!button.takeInitialClockValue(1) && button.kindCode == 0x6362_6F78)
    }

    @Test func aLongDateRecGoesInAndOut() {
        let made = clock()
        #expect(ControlDataTag.shape(of: ClockTag.longDate, for: made.control.kind) == .fixed(size: 28))
        #expect(shorts(made.clockData(for: ClockTag.longDate)) == [0, 2005, 4, 29, 18, 5, 9, 6, 119, 17, 1, 0, 0, 0])
        let other: [Int16] = [0, 1999, 12, 31, 23, 59, 58, 0, 0, 0, 0, 0, 0, 0]
        #expect(made.setClockData(other.withUnsafeBytes { Array($0) }, for: ClockTag.longDate))
        #expect(made.control.clockDate.parts.year == 1999 && made.control.clockText(.clockSecondYear) == "58")
        #expect(!made.setClockData([1], for: ClockTag.animating) && made.clockData(for: ClockTag.animating) == nil)
    }

    @Test func anAbsoluteTimeCountsFrom2001() {
        let made = clock()
        func set(_ time: Double) { made.setClockData(withUnsafeBytes(of: time) { Array($0) }, for: ClockTag.absoluteTime) }
        set(86_400.75)
        #expect(made.control.clockDate == MacDate(unixTime: 978_307_200 + 86_400))
        #expect(made.clockData(for: ClockTag.absoluteTime) == withUnsafeBytes(of: 86_400.0) { Array($0) })
        set(.nan)
        set(.infinity)
        #expect(made.control.clockDate == MacDate(unixTime: 978_307_200 + 86_400))
    }

    @Test func itsPartsHaveRectanglesAndItTakesTheFocus() throws {
        let made = clock()
        #expect(made.kindCode == 0x636C_636B && made.getsFocusOnClick)
        #expect(made.features & (1 << 2 | 1 << 6 | 1 << 8) == 1 << 2 | 1 << 6 | 1 << 8)
        #expect(made.rect(ofPart: 9) == made.control.clockFields[0].rect && made.rect(ofPart: 8) == bounds)
        let up = try #require(made.rect(ofPart: 20)), down = try #require(made.rect(ofPart: 21))
        #expect(up.bottom == down.top && made.part(at: Point(v: up.top, h: up.left)) == 20)
        made.setClockFlags(1)
        #expect(!made.getsFocusOnClick && made.features & (1 << 2) == 0 && made.rect(ofPart: 20) == nil)
    }

    @Test func aHeldArrowStepsAndThenRepeats() throws {
        let made = clock(), arrow = try #require(made.rect(ofPart: 20))
        let place = Point(v: arrow.top + 1, h: arrow.left + 1)
        var now = 0.0
        let track = ControlTrack(model: made, start: place, clock: { now })
        // Without the focus the first field, the hour, steps.
        #expect(track.start() == 20 && made.control.clockDate.parts.hour == 19 && track.clockChanged)
        now = 0.3
        #expect(track.move(to: place) == nil)
        now = 0.45
        #expect(track.move(to: place) == 20 && made.control.clockDate.parts.hour == 20)
        #expect(track.move(to: place) == nil)
        now = 1
        #expect(track.move(to: Point(v: 0, h: 0)) == nil && made.control.clockDate.parts.hour == 20)
        #expect(track.end(at: Point(v: 0, h: 0)) == 0)
    }

    @Test func aLiveClocksFaceChangesOnce() {
        let made = clock(.monthYear)
        #expect(!made.clockFaceChanged())
        made.setClockFlags(3)
        #expect(made.clockFaceChanged() && !made.clockFaceChanged())
    }

    @Test func aPopUpGroupBoxChoosesFromItsMenu() throws {
        let box = ControlModel(address: 5, window: 1, control: Control(kind: .popUpGroupBox(isSecondary: true), bounds: Rect(top: 20, left: 30, bottom: 120, right: 250)))
        #expect(box.kindCode == 0x7067_7270 && box.isPopupButton && box.features & 1 << 1 != 0)
        #expect(ControlDataTag.shape(of: ControlDataTag.popupMenu, for: box.control.kind) == .pointer)
        #expect(ControlDataTag.shape(of: ControlDataTag.popupMenuID, for: box.control.kind) == .unsupported)
        let menu = Menu(menuID: 9, title: "Units")
        menu.append(classic: "Inches;Points")
        box.setPopupMenu(address: 0x10, menu: menu)
        #expect(box.control.minimum == 1 && box.control.maximum == 2 && box.control.text == Array("Inches".utf8))
        let button = try #require(box.rect(ofPart: 10))
        #expect(button == Control.popUpGroupButton(in: box.control.bounds))
        #expect(box.popupCorner(origin: Point(v: 100, h: 100)) == Point(v: button.top + 100, h: button.left + 100))
    }
}
