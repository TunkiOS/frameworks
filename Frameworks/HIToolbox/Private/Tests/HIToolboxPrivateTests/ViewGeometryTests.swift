import GraphiteCore
import GraphiteControls
import GraphiteViews
import Testing
@testable import HIToolboxPrivate

// Where views are, with compositing and without it. The numbers are the ones
// Mac OS X 10.5.8 (PowerPC) gave for the same calls.

@Suite struct ViewGeometryTests {

    private let registry = ControlRegistry()
    /// A compositing window, and one without it.
    private let composited: UInt = 1, plain: UInt = 2

    init() throws {
        try registry.makeWindowViews(window: composited, frameAddress: 10, contentAddress: 11, isCompositing: true)
        try registry.makeWindowViews(window: plain, frameAddress: 21, contentAddress: 22, isCompositing: false)
        _ = try registry.makeRoot(window: plain, address: 20)
        for window in [composited, plain] {
            registry.placeWindowViews(of: window, structure: Rect(top: -22, left: 0, bottom: 300, right: 400),
                                      content: Rect(top: 0, left: 0, bottom: 300, right: 400))
        }
    }

    private func view(_ address: UInt, _ frame: ViewRect, in parent: ControlModel) throws -> ControlModel {
        let control = Control(kind: .userPane, bounds: .zero)
        control.supportsEmbedding = true
        let made = ControlModel(address: address, window: parent.window, control: control)
        registry.add(made)
        try registry.addSubview(made, to: parent)
        registry.setFrame(frame, of: made)
        return made
    }

    private func tree(_ window: UInt) throws -> (a: ControlModel, b: ControlModel, d: ControlModel) {
        let root = try #require(registry.root(of: window))
        let a = try view(100, ViewRect(x: 10, y: 20, width: 200, height: 150), in: root)
        return (a, try view(101, ViewRect(x: 30, y: 40, width: 50, height: 60), in: a),
                try view(102, ViewRect(x: 100, y: 100, width: 80, height: 80), in: root))
    }

    @Test func aCompositingWindowHasTwoViews() throws {
        let frame = try #require(registry.rootView(of: composited)), content = try #require(registry.root(of: composited))
        #expect(frame !== content && content.control.superControl === frame.control && frame.control.superControl == nil)
        #expect(frame.kindCodes.kind == 0x7766_726D && content.kindCodes.kind == 0x636E_7677)
        #expect(frame.control.view(signature: 0x7769_6E64, id: 1) === content.control)
        #expect(registry.frame(of: content) == ViewRect(x: 0, y: 22, width: 400, height: 300))
        #expect(registry.localBounds(of: content) == ViewRect(x: 0, y: 0, width: 400, height: 300))
        #expect(registry.frame(of: frame).size == ViewSize(width: 400, height: 322))
    }

    @Test func anotherWindowsRootControlIsBesideItsContentView() throws {
        let frame = try #require(registry.rootView(of: plain)), root = try #require(registry.root(of: plain))
        let content = try #require(frame.control.view(signature: 0x7769_6E64, id: 1).flatMap(registry.model(of:)))
        #expect(frame !== root && content !== root && content.address == 22 && !registry.isCompositing(plain))
        #expect(root.control.superControl === frame.control && content.control.superControl === frame.control)
        #expect(registry.frame(of: content) == ViewRect(x: 0, y: 0, width: 400, height: 300))
        let control = ControlModel(address: 100, window: plain, control: Control(kind: .button, bounds: .zero))
        registry.add(control)
        #expect(throws: ToolboxStatus(-30598)) { try registry.addSubview(control, to: content) }
        #expect(Set(registry.forgetWindow(plain)) == [20, 21, 22, 100])
    }

    @Test func framesAreInTheSuperview() throws {
        let (a, b, _) = try tree(composited)
        #expect(b.control.bounds == Rect(top: 60, left: 40, bottom: 120, right: 90))
        #expect(registry.pixelFrame(of: b) == Rect(top: 40, left: 30, bottom: 100, right: 80))
        registry.setFrame(ViewRect(x: 10.5, y: 20.25, width: 100.5, height: 50.75), of: a)
        #expect(registry.frame(of: a) == ViewRect(x: 10.5, y: 20.25, width: 100.5, height: 50.75))
        #expect(registry.pixelFrame(of: a) == Rect(top: 20, left: 10, bottom: 71, right: 111))
        registry.setFrame(ViewRect(x: 0, y: 0, width: 40000, height: 10), of: a)
        #expect(registry.pixelFrame(of: a) == Rect(top: 0, left: 0, bottom: 10, right: -25536))
        #expect(registry.frame(of: a).size.width == 40000)
        #expect(registry.frame(of: b) == ViewRect(x: 30, y: 40, width: 50, height: 60))
        #expect(b.control.bounds.topLeft == Point(v: 40, h: 30))
        #expect(!registry.setFrame(ViewRect(x: 30, y: 40, width: 50, height: 60), of: b))
    }

    @Test func theOriginMovesWhatIsInAView() throws {
        let (a, b, d) = try tree(composited), content = registry.root(of: composited)
        #expect(registry.setBoundsOrigin(ViewPoint(x: 7, y: 9), of: a))
        #expect(!registry.setBoundsOrigin(ViewPoint(x: 7, y: 9), of: a))
        #expect(registry.localBounds(of: a) == ViewRect(x: 7, y: 9, width: 200, height: 150))
        #expect(registry.frame(of: b).origin == ViewPoint(x: 30, y: 40) && b.control.bounds.topLeft == Point(v: 51, h: 33))
        #expect(registry.offset(from: a, to: content) == ViewPoint(x: 3, y: 11))
        #expect(registry.offset(from: b, to: content) == ViewPoint(x: 33, y: 51))
        #expect(registry.offset(from: b, to: d) == ViewPoint(x: -67, y: -49))
        #expect(registry.offset(from: b, to: nil) == ViewPoint(x: 33, y: 73))
        #expect(registry.offset(from: nil, to: b) == ViewPoint(x: -33, y: -73))
        #expect(registry.offset(from: nil, to: nil) == nil && registry.offset(from: a, to: registry.root(of: plain)) == nil)
        #expect(registry.contentPoint(ViewPoint(x: 1.5, y: 2), of: b) == Point(v: 53, h: 34))
    }

    @Test func withoutCompositingAllIsInTheContent() throws {
        let root = try #require(registry.root(of: plain))
        let a = try view(100, ViewRect(x: 10, y: 20, width: 50, height: 40), in: root)
        let b = try view(101, ViewRect(x: 5, y: 5, width: 20, height: 10), in: a)
        registry.setFrame(registry.frame(of: a).offsetBy(ViewPoint(x: 3, y: 3)), of: a)
        #expect(registry.frame(of: a).origin == ViewPoint(x: 13, y: 23) && registry.localBounds(of: a) == registry.frame(of: a))
        #expect(registry.frame(of: b) == ViewRect(x: 8, y: 8, width: 20, height: 10))
        #expect(b.control.bounds == Rect(top: 8, left: 8, bottom: 18, right: 28))
        #expect(!registry.setBoundsOrigin(ViewPoint(x: 2, y: 3), of: a))
        #expect(registry.offset(from: b, to: nil) == ViewPoint(x: 0, y: 22) && registry.offset(from: b, to: a) == .zero)
    }

    @Test func aViewKeepsItsFrameInItsNewSuperview() throws {
        let (a, b, d) = try tree(composited)
        #expect(try registry.addSubview(a, to: d))
        #expect(registry.frame(of: a).origin == ViewPoint(x: 10, y: 20) && a.control.bounds.topLeft == Point(v: 120, h: 110))
        #expect(registry.frame(of: b).origin == ViewPoint(x: 30, y: 40) && b.control.bounds.topLeft == Point(v: 160, h: 140))
        #expect(try !registry.addSubview(a, to: d))
        #expect(throws: ToolboxStatus(-30594)) { try registry.addSubview(d, to: b) }
        #expect(throws: ToolboxStatus(-30594)) { try registry.addSubview(a, to: a) }
        #expect(registry.removeFromSuperview(a) && !registry.removeFromSuperview(a))
        #expect(a.window == 0 && b.window == 0 && b.control.superControl === a.control && registry.frame(of: a).origin == ViewPoint(x: 10, y: 20))
        // Into a window without compositing, each at its own frame there.
        try registry.addSubview(a, to: try #require(registry.root(of: plain)))
        #expect(a.window == plain && b.window == plain && b.control.bounds.topLeft == Point(v: 40, h: 30))
        #expect(registry.removeFromSuperview(try #require(registry.root(of: composited))) == false)
    }

    @Test func hits() throws {
        let (a, b, d) = try tree(composited), content = try #require(registry.root(of: composited))
        for each in [a, b, d] {
            each.paneHitTest = { point in each.control.bounds.contains(point) ? 7 : 0 }
        }
        func hit(_ v: Int16, _ h: Int16, deep: Bool) -> ControlModel? { registry.subviewHit(content, at: Point(v: v, h: h), deep: deep) }
        #expect(hit(5, 5, deep: true) == nil && registry.partHit(content, at: Point(v: 5, h: 5)) == 1)
        #expect(hit(65, 45, deep: false) === a && hit(65, 45, deep: true) === b)
        #expect(hit(150, 150, deep: true) === d)
        d.control.hide()
        #expect(hit(150, 150, deep: true) === a)
        a.control.disable()
        #expect(hit(65, 45, deep: true) === b && registry.partHit(b, at: Point(v: 500, h: 500)) == 0)
    }

    @Test func aWindowTakesItsViewsWithIt() throws {
        let (a, b, d) = try tree(composited)
        #expect(Set(registry.removeAll(ofWindow: composited)) == [a.address, b.address, d.address])
        #expect(registry.root(of: composited) != nil && registry.isCompositing(composited))
        #expect(Set(registry.forgetWindow(composited)) == [10, 11] && !registry.isCompositing(composited))
    }
}
