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

    // SetDialogTimeout counts whole seconds from the last event; AppendDITL's
    // method is one of three constants or the negative of an item.

    @Test func aTimeoutCountsDownFromTheLastEvent() {
        var timeout = DialogTimeout(item: 2, seconds: 3, start: 600)
        #expect(timeout.remaining(at: 600) == 3 && !timeout.hasElapsed(at: 600))
        #expect(timeout.remaining(at: 659) == 3 && timeout.remaining(at: 660) == 2)
        #expect(timeout.remaining(at: 779) == 1 && !timeout.hasElapsed(at: 779))
        #expect(timeout.hasElapsed(at: 780) && timeout.remaining(at: 9000) == 0)
        timeout.restart(at: 780)
        #expect(timeout.remaining(at: 780) == 3 && timeout.item == 2 && timeout.seconds == 3)
        // The tick count wraps.
        let late = DialogTimeout(item: 1, seconds: 2, start: UInt32.max - 29)
        #expect(late.remaining(at: 29) == 2 && late.remaining(at: 30) == 1 && late.hasElapsed(at: 90))
    }

    @Test func appendMethodsAndForgottenItems() {
        func same(_ position: Dialog.AppendPosition?, _ other: Dialog.AppendPosition) -> Bool {
            switch (position, other) {
            case (.overlay?, .overlay), (.right?, .right), (.bottom?, .bottom): return true
            case (.relativeToItem(let a)?, .relativeToItem(let b)): return a == b
            default: return false
            }
        }
        #expect(same(appendPosition(method: 0), .overlay) && same(appendPosition(method: 1), .right))
        #expect(same(appendPosition(method: 2), .bottom) && same(appendPosition(method: -3), .relativeToItem(3)))
        #expect(appendPosition(method: 3) == nil)
        let model = DialogModel(window: 1, dialog: dialog())
        #expect(model.timeout == nil && model.eventMask == 0x7F7F)
        model.textHandles = [2: 20, 3: 30]
        model.userProcedures = [1: 10, 3: 31]
        #expect(model.forgetItems(past: 2) == [30])
        #expect(model.textHandles == [2: 20] && model.userProcedures == [1: 10])
    }

    // GetStandardAlertDefaultParams: not movable, no help button, the
    // standard OK button as the default, and no cancel or other button.

    @Test func renumberedItemsKeepWhatTheProgramWasGiven() {
        let model = DialogModel(window: 1, dialog: dialog())
        model.textHandles = [2: 0x200, 3: 0x300]
        model.controls = [1: 0x100]
        model.userProcedures = [3: 0x30]
        // An item goes in after the first.
        var gone = model.renumberItems { $0 > 1 ? $0 + 1 : $0 }
        #expect(gone.textHandles.isEmpty && gone.controls.isEmpty)
        #expect(model.textHandles == [3: 0x200, 4: 0x300])
        #expect(model.controls == [1: 0x100])
        #expect(model.userProcedures == [4: 0x30])
        // The first three go.
        gone = model.renumberItems { $0 > 3 ? $0 - 3 : nil }
        #expect(gone.textHandles == [0x200])
        #expect(gone.controls == [0x100])
        #expect(model.textHandles == [1: 0x300])
        #expect(model.controls.isEmpty)
        #expect(model.userProcedures == [1: 0x30])
    }

    @Test func standardAlertParametersRoundTrip() {
        let defaults = StandardAlertParameters()
        #expect(!defaults.isMovable && !defaults.hasHelpButton && defaults.defaultText == .max)
        #expect(defaults.cancelText == 0 && defaults.otherText == 0 && defaults.defaultButton == 1 && defaults.cancelButton == 0)
        #expect(defaults.bytes(pointerBytes: 4).count == 28 && StandardAlertParameters(version: 2).bytes(pointerBytes: 4).count == 32)
        #expect(StandardAlertParameters.size(version: 1, pointerBytes: 8) == 40 && StandardAlertParameters.size(version: 3) == nil)
        #expect(Array(defaults.bytes(pointerBytes: 4)[6 ..< 10]) == [255, 255, 255, 255])
        var custom = StandardAlertParameters(version: 2)
        custom.isMovable = true
        custom.hasHelpButton = true
        custom.defaultText = 0x1000
        custom.cancelText = .max
        custom.otherText = 0x3000
        custom.defaultButton = 2
        custom.cancelButton = 3
        custom.position = 9
        custom.flags = 1
        for size in [4, 8] {
            #expect(StandardAlertParameters(bytes: custom.bytes(pointerBytes: size), pointerBytes: size) == custom)
            #expect(StandardAlertParameters(bytes: defaults.bytes(pointerBytes: size), pointerBytes: size) == defaults)
        }
        #expect(StandardAlertParameters(bytes: Array(custom.bytes(pointerBytes: 4).dropLast()), pointerBytes: 4) == nil)
        #expect(StandardAlertParameters(bytes: [9, 9, 9, 9] + [UInt8](repeating: 0, count: 40), pointerBytes: 4) == nil)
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

@Suite struct AlertTests {

    private func alert(_ packed: UInt16) throws -> AlertResource {
        try AlertResource(bytes: [0, 10, 0, 10, 0, 100, 0, 200, 0, 129, UInt8(packed >> 8), UInt8(packed & 0xFF)])
    }

    @Test func theSameAlertGoesThroughItsStages() throws {
        let stages = AlertStages()
        // Stage 1 drawn, 2 drawn with the second item default, 3 not drawn,
        // 4 drawn with two sounds.
        let resource = try alert(0x6_0_C_4)
        #expect(stages.advance(id: 130, resource: resource).isDrawn)
        #expect(stages.stage == 0)
        #expect(stages.advance(id: 130, resource: resource).secondItemIsDefault)
        #expect(stages.stage == 1)
        #expect(!stages.advance(id: 130, resource: resource).isDrawn)
        let fourth = stages.advance(id: 130, resource: resource)
        #expect(fourth.isDrawn && fourth.soundCount == 2 && stages.stage == 3)
        #expect(stages.advance(id: 130, resource: resource).soundCount == 2)
        #expect(stages.stage == 3)
        _ = stages.advance(id: 131, resource: resource)
        #expect(stages.stage == 0)
        _ = stages.advance(id: 131, resource: resource)
        stages.reset()
        #expect(stages.stage == 0)
        #expect(!stages.advance(id: 131, resource: resource).secondItemIsDefault)
    }

    @Test func standardAlertButtonText() {
        let read: (Int) -> PascalString = { _ in "Mine" }
        #expect(StandardAlertButtons.text(0, standard: StandardAlertButtons.okText, read: read) == nil)
        #expect(StandardAlertButtons.text(-1, standard: StandardAlertButtons.cancelText, read: read) == "Cancel")
        #expect(StandardAlertButtons.text(0x1000, standard: StandardAlertButtons.otherText, read: read) == "Mine")
        #expect(StandardAlertButtons.kind(0) == .stop && StandardAlertButtons.kind(2) == .caution)
        #expect(StandardAlertButtons.kind(9) == .plain)
    }

    @Test func aSheetsButtonsAreCommands() {
        #expect((1 ... 4).map { StandardSheet.command(ofItem: $0) } == ["ok  ", "not!", "othr", nil])
        #expect(StandardSheet.isButton(0x6E6F_7421) && !StandardSheet.isButton(0))
        #expect(StandardSheet(flags: 1, notified: nil).isReusable && !StandardSheet(flags: 0x1E, notified: nil).isReusable)
    }

    @Test func theDialogFontIsForLaterDialogs() {
        let registry = DialogRegistry()
        let bounds = Rect(top: 0, left: 0, bottom: 100, right: 100)
        let before = DialogModel(window: 0x1000, dialog: Dialog(kind: .modal, bounds: bounds))
        let after = DialogModel(window: 0x2000, dialog: Dialog(kind: .modal, bounds: bounds))
        registry.add(before)
        registry.textFont = 4
        registry.add(after)
        #expect(before.dialog.textFont == nil && after.dialog.textFont == 4)
    }
}
