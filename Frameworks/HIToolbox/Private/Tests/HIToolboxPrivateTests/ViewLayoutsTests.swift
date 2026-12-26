import GraphiteCore
import GraphiteControls
import GraphiteViews
import Testing
@testable import HIToolboxPrivate

// Layout, features and drawing of controls as views, with the frames and
// answers Mac OS X 10.5.8 (PowerPC) gave for the same calls.

@Suite struct ViewLayoutsTests {

    private let registry = ControlRegistry()
    private let content: ControlModel, a: ControlModel, b: ControlModel, d: ControlModel

    init() throws {
        let registry = registry
        try registry.makeWindowViews(window: 1, frameAddress: 10, contentAddress: 11, isCompositing: true)
        let content = try #require(registry.root(of: 1))
        func view(_ address: UInt, _ frame: ViewRect, in parent: ControlModel) throws -> ControlModel {
            let control = Control(kind: .userPane, bounds: .zero)
            control.supportsEmbedding = true
            let made = ControlModel(address: address, window: 1, control: control)
            registry.add(made)
            try registry.addSubview(made, to: parent)
            registry.setFrame(frame, of: made)
            return made
        }
        self.content = content
        a = try view(100, ViewRect(x: 0, y: 0, width: 200, height: 100), in: content)
        b = try view(101, ViewRect(x: 20, y: 10, width: 60, height: 30), in: a)
        d = try view(102, ViewRect(x: 120, y: 50, width: 40, height: 20), in: a)
    }

    private func size(_ width: Double, _ height: Double) { registry.setFrame(ViewRect(x: 0, y: 0, width: width, height: height), of: a) }

    @Test func aViewFollowsItsSuperview() {
        b.layout.left = SideBinding(.min)
        b.layout.right = SideBinding(.max)
        b.layout.top = SideBinding(.max)
        b.layout.bottom = SideBinding(.min)
        #expect(registry.frame(of: b) == ViewRect(x: 20, y: 10, width: 60, height: 30))
        size(300, 160)
        #expect(registry.frame(of: b) == ViewRect(x: 20, y: 70, width: 160, height: -30))
        size(50, 30)
        #expect(registry.frame(of: b) == ViewRect(x: 20, y: -60, width: -90, height: 100))
        size(200, 100)
        #expect(registry.frame(of: b) == ViewRect(x: 20, y: 10, width: 60, height: 30))
    }

    @Test func aViewFollowsOneBesideIt() {
        b.layout.left = SideBinding(.min, to: d.layoutView)
        b.layout.top = SideBinding(.max, to: d.layoutView, offset: 5)
        #expect(registry.siblingsLaidOut(by: d).map(\.address) == [101] && registry.siblingsLaidOut(by: b).isEmpty)
        #expect(registry.model(ofLayoutView: b.layout.left.view) === d && registry.model(ofLayoutView: b.layout.right.view) == nil)
        registry.setFrame(ViewRect(x: 130, y: 55, width: 40, height: 25), of: d)
        #expect(registry.frame(of: b) == ViewRect(x: 30, y: 20, width: 60, height: 30))
    }

    @Test func viewsBoundToEachOtherStop() {
        b.layout.left = SideBinding(.min, to: d.layoutView)
        d.layout.left = SideBinding(.min, to: b.layoutView)
        registry.setFrame(registry.frame(of: d).offsetBy(ViewPoint(x: 10, y: 0)), of: d)
        #expect(registry.frame(of: b).origin.x == 30 && registry.frame(of: d).origin.x == 130)
        #expect(registry.siblingsLaidOut(by: d).map(\.address) == [101])
    }

    @Test func aResizedWindowLaysOutItsContent() {
        func place(_ width: Int16, _ height: Int16) {
            registry.placeWindowViews(of: 1, structure: Rect(top: -22, left: 0, bottom: height, right: width),
                                      content: Rect(top: 0, left: 0, bottom: height, right: width))
        }
        place(400, 300)
        a.layout.right = SideBinding(.max)
        a.layout.left = SideBinding(.min)
        b.layout.right = SideBinding(.max)
        place(450, 300)
        #expect(registry.frame(of: a).size.width == 250 && registry.frame(of: b).origin.x == 70)
        #expect(b.control.bounds.left == 70)
    }

    @Test func suspendedLayoutsAreNotMadeUpFor() {
        b.layout.right = SideBinding(.max)
        #expect(registry.isLayoutActive(b) && !registry.isLayoutLatentlyActive(b))
        b.isLayoutSuspended = true
        #expect(!registry.isLayoutActive(b) && !registry.isLayoutLatentlyActive(b))
        size(300, 160)
        b.isLayoutSuspended = false
        #expect(registry.frame(of: b).origin.x == 20)
        size(200, 100)
        #expect(registry.frame(of: b).origin.x == -80)
        a.isLayoutSuspended = true
        #expect(!registry.isLayoutActive(b) && registry.isLayoutLatentlyActive(b))
    }

    @Test func features() throws {
        #expect(content.viewFeatures.rawValue == 0x0200_0002 && a.viewFeatures.rawValue == 2)
        #expect(registry.rootView(of: 1)?.viewFeatures.rawValue == 2)
        try a.changeViewFeatures(set: 0x2200_0000, clear: 2)
        #expect(a.viewFeatures.rawValue == 0x2200_0000 && !a.control.supportsEmbedding)
        #expect(throws: ToolboxStatus(-50)) { try a.changeViewFeatures(set: 0xFFFF_FFFF, clear: 0) }
        #expect(throws: ToolboxStatus(-50)) { try a.changeViewFeatures(set: 0, clear: 0xFFFF_FFFF) }
        #expect(a.viewFeatures.rawValue == 0x2200_0000)
        func features(_ kind: ControlKind) -> UInt32 {
            ControlModel(address: 1, window: 1, control: Control(kind: kind, bounds: .zero)).viewFeatures.rawValue
        }
        #expect(features(.button) == 0x0100_0000 && features(.checkBox) == 0x0100_4000)
        #expect(features(.scrollBar) == 0x0080_0001 && features(.staticText) == 0)
    }

    @Test func drawingIsTurnedOnAsOftenAsOff() {
        #expect(!a.setDrawingEnabled(false) && !registry.isDrawingEnabled(a) && !registry.isDrawingEnabled(b) && registry.isDrawingEnabled(content))
        a.setDrawingEnabled(false)
        #expect(!a.setDrawingEnabled(true) && !registry.isDrawingEnabled(b))
        #expect(a.setDrawingEnabled(true) && registry.isDrawingEnabled(b))
        #expect(!a.setDrawingEnabled(true))
    }
}
