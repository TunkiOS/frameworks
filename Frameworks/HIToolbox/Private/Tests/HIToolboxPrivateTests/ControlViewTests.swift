import GraphiteCore
import GraphiteControls
import Testing
@testable import HIToolboxPrivate

// Controls as views, from the HIView reference and what Mac OS X 10.5.8
// (PowerPC) answered through the public calls.

@Suite struct ControlViewTests {

    private let list = ControlList()
    private let pane: Control, a: Control, b: Control, d: Control

    init() throws {
        func make() -> Control { Control(kind: .button, bounds: Rect(top: 0, left: 0, bottom: 20, right: 60)) }
        (pane, a, b, d) = (Control(kind: .userPane, bounds: Rect(top: 0, left: 0, bottom: 100, right: 100)), make(), make(), make())
        pane.supportsEmbedding = true
        _ = try list.createRoot()
        for each in [pane, a, b, d] { list.add(each) }
        for each in [a, b, d] { try list.embed(each, in: pane) }
    }

    @Test func theLastAddedIsInFront() {
        #expect(pane.subviews.map(ObjectIdentifier.init) == [d, b, a].map(ObjectIdentifier.init))
        #expect(d.nextView === b && b.nextView === a && a.nextView == nil)
        #expect(a.previousView === b && d.previousView == nil)
        #expect(pane.subview(at: 1) === a && pane.subview(at: 3) === d)
        #expect(pane.subview(at: 0) == nil && pane.subview(at: 4) == nil)
    }

    @Test func aViewIsFoundInItselfAndWhatIsInIt() {
        b.identifier = (FourCharCode(rawValue: 0x7465_7374), 5)
        #expect(pane.view(signature: 0x7465_7374, id: 5) === b && b.view(signature: 0x7465_7374, id: 5) === b)
        #expect(pane.view(signature: 0x7465_7374, id: 6) == nil && a.view(signature: 0x7465_7374, id: 5) == nil)
    }

    @Test func aSuperviewDisablesWhatIsInIt() {
        #expect(a.isEnabledInHierarchy && !a.isLatentlyEnabled && !a.isLatentlyActive)
        pane.disable()
        pane.deactivate()
        #expect(!a.isEnabledInHierarchy && a.isLatentlyEnabled && a.isLatentlyActive && !pane.isLatentlyEnabled)
        a.disable()
        #expect(!a.isLatentlyEnabled)
    }

    @Test func hiliteUndoesDisablingFirst() {
        let model = ControlModel(address: 1, window: 1, control: a)
        model.setViewHilite(1)
        #expect(model.hilite == 1)
        model.setViewHilite(254)
        #expect(model.hilite == 254)
        model.setViewHilite(0)
        #expect(model.hilite == 1)
        model.setViewHilite(255)
        #expect(model.hilite == 255)
        model.setViewHilite(0)
        #expect(model.hilite == 1)
        model.setViewHilite(0)
        #expect(model.hilite == 0)
    }

    @Test func attributes() {
        let model = ControlModel(address: 1, window: 1, control: a)
        #expect(model.changeViewAttributes(set: 1, clear: 0) && model.changeViewAttributes(set: 6, clear: 0) && model.viewAttributes == 7)
        #expect(!model.changeViewAttributes(set: 0x80, clear: 0) && !model.changeViewAttributes(set: 2, clear: 2))
        #expect(model.changeViewAttributes(set: 0, clear: 1) && model.viewAttributes == 6)
    }
}
