import GraphiteCore
import Graphite2D
import GraphiteControls
import GraphiteViews
import Testing
@testable import HIToolboxPrivate

@Suite struct ViewMouseTests {

    private let registry = ControlRegistry()
    private let root: ControlModel, a: ControlModel, b: ControlModel, d: ControlModel

    init() throws {
        let registry = registry
        try registry.makeWindowViews(window: 1, frameAddress: 10, contentAddress: 11, isCompositing: true)
        registry.placeWindowViews(of: 1, structure: Rect(top: -22, left: 0, bottom: 300, right: 400), content: Rect(top: 0, left: 0, bottom: 300, right: 400))
        let content = try #require(registry.root(of: 1))
        func view(_ address: UInt, _ frame: ViewRect, in parent: ControlModel) throws -> ControlModel {
            let control = Control(kind: .userPane, bounds: .zero)
            control.supportsEmbedding = true
            let made = ControlModel(address: address, window: 1, control: control)
            made.paneHitTest = { _ in 1 }
            registry.add(made)
            try registry.addSubview(made, to: parent)
            registry.setFrame(frame, of: made)
            return made
        }
        root = try #require(registry.rootView(of: 1))
        a = try view(100, ViewRect(x: 10, y: 20, width: 200, height: 150), in: content)
        b = try view(101, ViewRect(x: 30, y: 40, width: 50, height: 60), in: a)
        d = try view(102, ViewRect(x: 100, y: 100, width: 180, height: 80), in: content)
    }

    @Test func aMouseEventIsForTheInnermostView() {
        // Recorded on Mac OS X 10.5.8: b, from the root and from a.
        let point = Point(v: 65, h: 45)
        #expect(registry.viewForMouse(from: root, at: point) === b)
        #expect(registry.viewForMouse(from: a, at: point) === b)
        #expect(registry.viewForMouse(from: root, at: Point(v: 110, h: 110)) === d)
        #expect(registry.viewForMouse(from: root, at: Point(v: -10, h: 110)) === root)
    }

    @Test func aViewCanKeepTheEventFromThoseInIt() {
        var asked: [UInt] = []
        let found = registry.viewForMouse(from: root, at: Point(v: 65, h: 45)) { view in
            asked.append(view.address)
            return view === a
        }
        #expect(found === a && asked == [10, 11, 100])
    }

    @Test func aViewIgnoringClicksIsPassedOver() throws {
        try d.changeViewFeatures(set: UInt64(ViewFeatures.ignoresClicks.rawValue), clear: 0)
        #expect(registry.viewForMouse(from: root, at: Point(v: 110, h: 110)) === a)
        // What is in it isn't.
        try a.changeViewFeatures(set: UInt64(ViewFeatures.ignoresClicks.rawValue), clear: 0)
        #expect(registry.viewForMouse(from: root, at: Point(v: 65, h: 45)) === b)
        #expect(registry.viewForMouse(from: root, at: Point(v: 110, h: 110)) === registry.root(of: 1))
    }

    @Test func aViewIsSeenWithinThoseItIsIn() {
        #expect(registry.isSeen(b, at: Point(v: 65, h: 45)))
        registry.setFrame(ViewRect(x: 190, y: 40, width: 50, height: 60), of: b)
        #expect(registry.isSeen(b, at: Point(v: 65, h: 205)) && !registry.isSeen(b, at: Point(v: 65, h: 215)))
        a.control.hide()
        #expect(!registry.isSeen(b, at: Point(v: 65, h: 205)))
    }

    @Test func areasAreToldOnceEachWay() {
        let areas = ViewTrackingAreas()
        let first = areas.add(view: 100, identifier: 42), second = areas.add(view: 102, identifier: 1 << 40)
        #expect(areas.area(at: first.reference)?.identifier == 42 && areas.area(at: second.reference)?.identifier == 1 << 40)
        func move(over view: UInt?) -> [String] { areas.mouseMoved { $0.view == view }.map { "\($0.area.view)\($0.entered ? "in" : "out")" } }
        #expect(move(over: 102) == ["102in"])
        #expect(move(over: 102) == [])
        #expect(move(over: 100) == ["102out", "100in"])
        #expect(areas.remove(first.reference) && !areas.remove(first.reference))
        #expect(areas.area(at: first.reference) == nil)
        #expect(move(over: nil) == [])
        areas.removeAll(of: 102)
        #expect(move(over: 102) == [])
    }

    @Test func areasOfPartOfAView() {
        let areas = ViewTrackingAreas()
        let part = areas.add(view: 100, identifier: 1, region: Region(rect: Rect(top: 0, left: 0, bottom: 10, right: 20)))
        func move(to point: Point) -> [Bool] { areas.mouseMoved { $0.contains(point) }.map(\.entered) }
        #expect(move(to: Point(v: 5, h: 25)) == [] && move(to: Point(v: 5, h: 15)) == [true] && move(to: Point(v: 10, h: 15)) == [false])
        part.region = nil
        #expect(move(to: Point(v: 10, h: 15)) == [true])
    }
}
