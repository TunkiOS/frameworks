import Testing
import GraphiteCore
import GraphiteDialogs
@testable import HIToolboxPrivate

@Suite struct DialogManagerTests {

    private func dialog() -> Dialog {
        Dialog(kind: .modal, bounds: Rect(top: 0, left: 0, bottom: 100, right: 200), items: [
            DialogItem(bounds: Rect(top: 10, left: 10, bottom: 30, right: 80), kind: .button, text: "OK"),
            DialogItem(bounds: Rect(top: 40, left: 10, bottom: 56, right: 190), kind: .staticText, text: "^0 and ^1", isEnabled: false),
            DialogItem(bounds: Rect(top: 60, left: 10, bottom: 76, right: 190), kind: .editText, text: "abc"),
        ])
    }

    @Test func definitionIDsMakeTheirKinds() {
        #expect(dialogKind(procID: 1) == .modal)
        #expect(dialogKind(procID: 2) == .modal)
        #expect(dialogKind(procID: 3) == .modal)
        #expect(dialogKind(procID: 5) == .movableModal)
        #expect(dialogKind(procID: 0) == .modeless)
        #expect(dialogKind(procID: 4) == .modeless)
    }

    @Test func paramTextReachesEveryDialog() {
        let registry = DialogRegistry()
        let first = DialogModel(window: 1, dialog: dialog())
        registry.add(first)
        registry.setParamText(["Anna", "Bo"])
        let second = DialogModel(window: 2, dialog: dialog())
        registry.add(second)
        #expect(first.dialog.drawnText(of: 2) == "Anna and Bo")
        #expect(second.dialog.drawnText(of: 2) == "Anna and Bo")
        #expect(registry.paramText.count == 4)
        #expect(registry.remove(window: 1) === first)
        #expect(registry.model(ofWindow: 1) == nil)
    }

    @Test func findingIncludesDisabledItems() {
        let found = DialogModel(window: 1, dialog: dialog())
        #expect(found.findItem(at: Point(v: 20, h: 20)) == 0)
        #expect(found.findItem(at: Point(v: 45, h: 20)) == 1)
        #expect(found.findItem(at: Point(v: 95, h: 20)) == -1)
        found.dialog.hideItem(1)
        #expect(found.findItem(at: Point(v: 20, h: 20)) == -1)
    }

    @Test func textHandlesNameTheirItems() {
        let registry = DialogRegistry()
        let found = DialogModel(window: 7, dialog: dialog())
        registry.add(found)
        found.textHandles[3] = 0x1000
        #expect(registry.owner(ofTextHandle: 0x1000)?.item == 3)
        #expect(registry.owner(ofTextHandle: 0x2000) == nil)
    }

    @Test func theFocusIsMinusOneForNone() {
        let found = DialogModel(window: 1, dialog: dialog())
        #expect(found.keyboardFocusItem == -1)
        found.dialog.selectText(of: 3)
        #expect(found.keyboardFocusItem == 3)
    }
}
