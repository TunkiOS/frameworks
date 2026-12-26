import GraphiteCore
import Graphite2D
import GraphiteControls
import GraphiteViews
import Testing
@testable import HIToolboxPrivate

// The views of the "Shapes" recording from Mac OS X 10.5.8 (PowerPC): b and h
// in a, and d beside it and in front.

@Suite struct ViewDisplayTests {

    private let registry = ControlRegistry()
    private let content: ControlModel, a: ControlModel, b: ControlModel, d: ControlModel, h: ControlModel

    init() throws { try self.init(compositing: true) }

    private init(compositing: Bool) throws {
        let registry = registry
        try registry.makeWindowViews(window: 1, frameAddress: 10, contentAddress: 11, isCompositing: compositing)
        if !compositing { _ = try registry.makeRoot(window: 1, address: 12) }
        let content = try #require(registry.root(of: 1))
        registry.placeWindowViews(of: 1, structure: Rect(top: -22, left: 0, bottom: 300, right: 400), content: Rect(top: 0, left: 0, bottom: 300, right: 400))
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
        a = try view(100, ViewRect(x: 10, y: 20, width: 200, height: 150), in: content)
        b = try view(101, ViewRect(x: 30, y: 40, width: 50, height: 60), in: a)
        d = try view(102, ViewRect(x: 100, y: 100, width: 180, height: 80), in: content)
        h = try view(103, ViewRect(x: -5, y: -5, width: 20, height: 20), in: a)
    }

    /// A rectangle of a view's own coordinates in the content.
    private func area(_ x: Int16, _ y: Int16, _ width: Int16, _ height: Int16, of view: ControlModel) -> Region {
        let corner = view.control.bounds.topLeft
        return Region(rect: Rect(top: corner.v + y, left: corner.h + x, bottom: corner.v + y + height, right: corner.h + x + width))
    }

    private func marks(_ view: ControlModel) {
        registry.setNeedsDisplay(true, in: Region(rect: view.control.bounds), of: view)
    }

    private var marked: [UInt] { [content, a, b, d, h].filter { registry.needsDisplay($0) }.map(\.address) }

    private func render(_ view: ControlModel? = nil) -> [UInt] {
        registry.views(in: registry.takeInvalid(of: 1, within: view.map { Region(rect: $0.control.bounds) }), of: 1).map(\.address)
    }

    @Test func whatShowsThroughAViewIsMarkedToo() {
        #expect(marked == [])
        marks(a)
        #expect(marked == [11, 100])
        #expect(render(a) == [100, 101, 103, 102])
        #expect(marked == [])
    }

    @Test func partsAreMarkedAndTakenBack() {
        registry.setNeedsDisplay(true, in: area(0, 0, 10, 10, of: a), of: a)
        #expect(marked == [11, 100])
        registry.setNeedsDisplay(false, in: area(0, 0, 10, 10, of: a), of: a)
        #expect(marked == [])
        registry.setSubviewsNeedDisplay(true, in: area(150, 100, 10, 10, of: a), of: a)
        #expect(marked == [11, 100])
        registry.setNeedsDisplay(true, in: area(0, 0, 5, 5, of: b), of: b)
        // h, where the mark was taken back, isn't drawn.
        #expect(render() == [100, 101, 102])
    }

    @Test func anOpaqueViewHidesWhatIsBehind() throws {
        try d.changeViewFeatures(set: UInt64(ViewFeatures.isOpaque.rawValue), clear: 0)
        marks(d)
        #expect(marked == [11, 102]) // The content because d is in it.
        #expect(registry.takeInvalid(of: 1) == Region(rect: d.control.bounds))
    }

    @Test func onlyThePartOfTheViewRenderedIsTaken() {
        marks(content)
        _ = render(b)
        #expect(marked == [11])
        #expect(registry.takeInvalid(of: 1) == Region(rect: content.control.bounds).subtracting(Region(rect: b.control.bounds)))
    }

    @Test func aMarkGoesWithItsView() {
        try? d.changeViewFeatures(set: UInt64(ViewFeatures.isOpaque.rawValue), clear: 0)
        marks(d)
        registry.setFrame(ViewRect(x: 0, y: 0, width: 180, height: 80), of: d)
        #expect(registry.takeInvalid(of: 1) == Region(rect: Rect(top: 0, left: 0, bottom: 80, right: 180)))
    }

    @Test func theHiddenAreNeitherMarkedNorDrawn() {
        d.control.hide()
        marks(d)
        #expect(marked == [])
        b.setDrawingEnabled(false)
        marks(b)
        #expect(marked == [])
        marks(content)
        #expect(render() == [100, 103])
    }

    @Test func withoutCompositingNothingIsMarked() throws {
        let plain = try ViewDisplayTests(compositing: false)
        plain.marks(plain.a)
        #expect(plain.marked == [])
        #expect(plain.render() == [])
    }

    @Test func theLoopLetsViewsBeDrawnBeforeItWaits() {
        let loop = EventLoop(), told = Told()
        loop.beforeWaiting = { told.count += 1 }
        #expect(!loop.run(timeout: 0))
        #expect(told.count == 1)
        let event = EventReference(CarbonEvent(type: EventType(eventClass: "test", kind: 1), time: 0))
        // An event drawing posts is there at once.
        loop.beforeWaiting = { loop.post(event, priority: .standard) }
        guard case .event = loop.receive(matching: [], timeout: 0, pull: true) else { Issue.record("no event"); return }
        // One already there comes first.
        loop.beforeWaiting = { told.count += 1 }
        loop.post(event, priority: .standard)
        guard case .event = loop.receive(matching: [], timeout: 0, pull: true) else { Issue.record("no event"); return }
        #expect(told.count == 1)
    }

    private final class Told { var count = 0 }
}
