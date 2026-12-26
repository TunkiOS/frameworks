import Testing
import GraphiteCore
import GraphiteControls
@testable import HIToolboxPrivate

// A user pane's procedures are called only for a pane with their feature,
// as each one's description in the Control Manager's reference says.
@Suite struct UserPaneTests {

    private let bounds = Rect(top: 0, left: 0, bottom: 40, right: 40)

    private func pane(_ features: UInt32, address: UInt = 1, in registry: ControlRegistry = ControlRegistry()) -> ControlModel {
        let made = ControlModel(address: address, window: 1, control: Control(kind: .userPane, bounds: bounds))
        made.pane = UserPane(features: features)
        made.control.takesFocus = features & UserPaneCall.focus.feature != 0
        for call in UserPaneCall.allCases { made.pane.setCallback(0x1000, for: call.rawValue) }
        registry.add(made)
        return made
    }

    @Test func eachProcedureNeedsItsFeature() {
        let plain = pane(0)
        #expect(UserPaneCall.allCases.allSatisfy { plain.paneProcedure($0) == nil })
        #expect(pane(1 << 2).paneProcedure(.focus) == 0x1000 && pane(1 << 2).paneProcedure(.keyDown) == 0x1000)
        #expect(pane(1 << 3).paneProcedure(.idle) == 0x1000 && pane(1 << 3).paneProcedure(.activate) == nil)
        #expect(pane(1 << 4).paneProcedure(.activate) == 0x1000)
        #expect(pane(1 << 5).paneProcedure(.tracking) == 0x1000)
        let made = pane(1 << 3)
        made.pane.setCallback(0, for: UserPaneCall.idle.rawValue)
        #expect(made.paneProcedure(.idle) == nil)
    }

    @Test func aClickFocusesAPaneWithBothFeatures() {
        #expect(!pane(1 << 2).getsFocusOnClick)
        #expect(!pane(1 << 8).getsFocusOnClick)
        #expect(pane(1 << 2 | 1 << 8).getsFocusOnClick)
        #expect(ControlModel(address: 2, window: 1, control: Control(kind: .editText(isPassword: false), bounds: bounds)).getsFocusOnClick)
        #expect(!ControlModel(address: 3, window: 1, control: Control(kind: .button, bounds: bounds)).getsFocusOnClick)
    }

    @Test func aPanesFeaturesAreAnsweredFor() {
        #expect(pane(1 << 2 | 1 << 8).features & (1 << 2 | 1 << 8) == 1 << 2 | 1 << 8)
        // One nothing here acts on: drag and drop.
        #expect(pane(1 << 12).features & 1 << 12 == 0)
    }

    @Test func panesAreToldOnlyWhenTheirOwnActivityChanges() throws {
        let registry = ControlRegistry()
        let root = try registry.makeRoot(window: 1, address: 0x100)
        let outer = pane(1 << 4, address: 0x200, in: registry), inner = pane(1 << 4, address: 0x300, in: registry)
        try registry.list(of: 1).embed(inner.control, in: outer.control)
        func told(_ activating: Bool, _ model: ControlModel) -> [UInt] {
            registry.panesToTell(activating: activating, model).map(\.address)
        }
        #expect(told(false, root) == [0x200, 0x300])
        #expect(told(true, root) == [])
        #expect(told(false, inner) == [0x300])
        // Deactivated itself, it isn't told as its container changes.
        inner.control.deactivate()
        #expect(told(false, outer) == [0x200])
        outer.control.deactivate()
        #expect(told(true, inner) == [])
        #expect(told(true, outer) == [0x200])
    }
}
