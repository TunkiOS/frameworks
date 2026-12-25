import Testing
import GraphiteCore
@testable import HIToolboxPrivate

/// The debugging calls' text. Nothing documents its wording, so these pin
/// what our own says: every fact asked for is there, and what is inside
/// something is indented under it.
@Suite struct DebugListingTests {

    private func window(_ address: UInt, _ title: String, visible: Bool = true) -> DebugListing.WindowFacts {
        DebugListing.WindowFacts(address: address, title: title, windowClass: 6, attributes: 0x0f,
                                 bounds: GraphiteCore.Rect(top: 40, left: 10, bottom: 240, right: 310),
                                 isVisible: visible, isActive: visible)
    }

    @Test func codesPrintAsCharactersOrHexadecimal() {
        #expect(DebugListing.code(0x6d6f7573) == "'mous'")
        #expect(DebugListing.code(0x00000001) == "0x1")
    }

    @Test func aWindowIsOneLine() {
        #expect(DebugListing.text(window: window(0x1000, "Notes"))
            == "Window 0x1000 \"Notes\" class 6 attributes 0xf (10, 40)-(310, 240) visible, active\n")
        #expect(DebugListing.text(window: window(0x2000, "", visible: false)).hasSuffix("hidden, inactive\n"))
    }

    @Test func theWindowListCountsAndIndents() {
        let text = DebugListing.text(windowList: [window(0x1000, "A"), window(0x2000, "B")])
        let lines = text.split(separator: "\n")
        #expect(lines.count == 3)
        #expect(lines[0] == "Window list: 2 windows")
        #expect(lines[1].hasPrefix("  Window 0x1000 \"A\""))
        #expect(DebugListing.text(windowList: [window(1, "A")]).hasPrefix("Window list: 1 window\n"))
        #expect(DebugListing.text(windowList: []) == "Window list: 0 windows\n")
    }

    @Test func aGroupHoldsItsWindowsAndGroups() {
        let inner = DebugListing.GroupFacts(address: 0x30, name: nil, level: 4, attributes: 0, windows: [window(0x2000, "B")],
                                            groups: [])
        let outer = DebugListing.GroupFacts(address: 0x20, name: "Documents", level: 2, attributes: 1,
                                            windows: [window(0x1000, "A")], groups: [inner])
        let lines = DebugListing.text(group: outer).split(separator: "\n")
        #expect(lines.count == 4)
        #expect(lines[0] == "Window group 0x20 \"Documents\" level 2 attributes 0x1")
        #expect(lines[1].hasPrefix("  Window 0x1000"))
        #expect(lines[2] == "  Window group 0x30 level 4 attributes 0x0")
        #expect(lines[3].hasPrefix("    Window 0x2000"))
    }

    @Test func aControlListsThoseEmbeddedOnlyWhenAsked() {
        let bounds = GraphiteCore.Rect(top: 1, left: 2, bottom: 21, right: 82)
        let button = DebugListing.ControlFacts(address: 0x50, kind: 0x70757368, title: "OK", bounds: bounds, value: 0,
                                               minimum: 0, maximum: 1, isVisible: true, isActive: false)
        let pane = DebugListing.ControlFacts(address: 0x40, kind: 0x75706e6c, title: "", bounds: bounds, value: 0,
                                             minimum: 0, maximum: 0, isVisible: false, isActive: true, embedded: [button])
        #expect(DebugListing.text(control: button, embedded: false)
            == "Control 0x50 kind 'push' \"OK\" (2, 1)-(82, 21) value 0 in 0...1 visible, inactive\n")
        #expect(DebugListing.text(control: pane, embedded: false).split(separator: "\n").count == 1)
        let lines = DebugListing.text(control: pane, embedded: true).split(separator: "\n")
        #expect(lines.count == 2)
        #expect(lines[0].hasSuffix("hidden, active"))
        #expect(lines[1].hasPrefix("  Control 0x50 kind 'push'"))
    }

    @Test func aDialogListsItsItems() {
        let item = DebugListing.ItemFacts(number: 1, type: 4, bounds: GraphiteCore.Rect(top: 0, left: 0, bottom: 20, right: 60),
                                          text: "OK")
        let facts = DebugListing.DialogFacts(window: window(0x1000, "Alert"), defaultItem: 1, cancelItem: 0, focusItem: 0,
                                             items: [item])
        let lines = DebugListing.text(dialog: facts).split(separator: "\n")
        #expect(lines.count == 3)
        #expect(lines[0] == "Dialog: default item 1, cancel item 0, keyboard focus item 0, 1 item")
        #expect(lines[1].hasPrefix("  Window 0x1000 \"Alert\""))
        #expect(lines[2] == "  Item 1 type 4 (0, 0)-(60, 20) \"OK\"")
    }

    @Test func tracingNeedsBothTheSwitchAndTheMark() {
        let trace = EventTrace()
        trace.setTraced(true, eventClass: 0x6d6f7573, kind: 1)
        #expect(!trace.traces(eventClass: 0x6d6f7573, kind: 1))
        trace.isEnabled = true
        #expect(trace.traces(eventClass: 0x6d6f7573, kind: 1))
        #expect(!trace.traces(eventClass: 0x6d6f7573, kind: 2))
        trace.setTraced(false, eventClass: 0x6d6f7573, kind: 1)
        #expect(!trace.traces(eventClass: 0x6d6f7573, kind: 1))
    }

    @Test func tracedEventsAreListedInOrder() {
        let trace = EventTrace()
        #expect(trace.text == "Event tracing is off: 0 traced\n")
        trace.isEnabled = true
        trace.setTraced(true, eventClass: 0x6d6f7573, kind: 5)
        trace.setTraced(true, eventClass: 0x6b657962, kind: 1)
        trace.setTraced(true, name: "kEventMouseDown")
        #expect(trace.text == "Event tracing is on: 3 traced\n  'keyb' kind 1\n  'mous' kind 5\n"
            + "  kEventMouseDown (by name, not matched to events)\n")
        trace.setTraced(false, name: "kEventMouseDown")
        #expect(trace.text.split(separator: "\n").count == 3)
    }
}
