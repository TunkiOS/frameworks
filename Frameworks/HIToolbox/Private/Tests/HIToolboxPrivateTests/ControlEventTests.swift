import GraphiteCore
import GraphiteControls
import GraphiteEvents
import GraphiteViews
@testable import HIToolboxPrivate
import Testing

// The events a view is sent about itself, against what a view of the
// program's own logged on Mac OS X 10.5.8 (PowerPC): ReferenceTests/Carbon in
// Graphite, HIView-macos-10.5.8-ppc.txt. The events that ask for its regions
// aren't among these.

@Suite struct ControlEventTests {

    private let registry = ControlRegistry()
    private let window: UInt = 1, other: UInt = 2
    private let a: ControlModel, b: ControlModel, d: ControlModel
    private let log = Log()

    private final class Log { var lines: [String] = [] }

    init() throws {
        let registry = registry
        for (window, address) in [(window, UInt(10)), (other, 20)] {
            try registry.makeWindowViews(window: window, frameAddress: address, contentAddress: address + 1, isCompositing: window == 1)
            registry.placeWindowViews(of: window, structure: Rect(top: -22, left: 0, bottom: 300, right: 400),
                                      content: Rect(top: 0, left: 0, bottom: 300, right: 400))
        }
        func view(_ address: UInt, _ frame: ViewRect) -> ControlModel {
            let control = Control(bounds: .zero, definition: StandardControlDefinition())
            control.supportsEmbedding = true
            let made = ControlModel(address: address, window: 0, control: control)
            registry.addOutsideWindows(made)
            registry.setFrame(frame, of: made)
            return made
        }
        a = view(97, ViewRect(x: 10, y: 20, width: 200, height: 150))
        b = view(98, ViewRect(x: 30, y: 40, width: 50, height: 60))
        d = view(100, ViewRect(x: 100, y: 100, width: 80, height: 80))
        let log = log
        registry.sendEvent = { model, event in
            guard model.address >= 97 else { return }
            func name(_ address: UInt?) -> String { address.map { String(UnicodeScalar(UInt8($0))) } ?? "?" }
            func rect(_ key: GraphiteCore.FourCharCode) -> String {
                let bytes = event.parameter(key)?.bytes ?? []
                return bytes.withUnsafeBytes { raw in (0 ..< bytes.count / 2).map { "\(raw.loadUnaligned(fromByteOffset: $0 * 2, as: Int16.self))" } }
                    .joined(separator: ",")
            }
            let me = name(event.value("----", as: UInt.self))
            switch event.type.kind {
            case 154:
                let change = String(event.value("attr", as: UInt32.self) ?? 0, radix: 16)
                log.lines.append("bounds:\(me)/\(change)(\(rect("orct"))>\(rect("crct")))")
            case 159:
                let (old, new) = (event.value("coow", as: UInt.self), event.value("ccow", as: UInt.self))
                log.lines.append("window:\(me)(\(old == 0 ? 0 : 1)>\(new == 0 ? 0 : 1))")
            case 152, 153:
                log.lines.append("\(event.type.kind == 152 ? "added" : "removing"):\(me)<\(name(event.value("csub", as: UInt.self)))")
            default: log.lines.append("control\(event.type.kind):\(me)")
            }
        }
    }

    private func sent(_ body: () throws -> Void) rethrows -> String {
        log.lines = []
        try body()
        return log.lines.joined(separator: " ")
    }

    private func build() throws {
        let content = try #require(registry.root(of: window))
        for view in [a, d] { try registry.addSubview(view, to: content) }
        try registry.addSubview(b, to: a)
    }

    @Test func theTree() throws {
        let content = try #require(registry.root(of: window))
        #expect(try sent { try registry.addSubview(a, to: content) } == "window:a(0>1)")
        #expect(try sent { try registry.addSubview(b, to: a) } == "added:a<b window:b(0>1)")
        #expect(try sent { try registry.addSubview(b, to: a) } == "")
        #expect(try sent { try registry.addSubview(b, to: content) } == "removing:a<b")
        #expect(sent { registry.removeFromSuperview(b) } == "window:b(1>0)")
    }

    @Test func aViewIsWhereItGoesWhenItIsTold() throws {
        let content = try #require(registry.root(of: window)), registry = registry, b = b
        try registry.addSubview(a, to: content)
        var frame: ViewRect?
        registry.sendEvent = { _, event in if event.type.kind == 152 { frame = registry.frame(of: b) } }
        try registry.addSubview(b, to: a)
        #expect(frame == ViewRect(x: 30, y: 40, width: 50, height: 60))
    }

    @Test func frames() throws {
        try build()
        func move(_ x: Double, _ y: Double, _ width: Double, _ height: Double) -> String {
            sent { registry.setFrame(ViewRect(x: x, y: y, width: width, height: height), of: a) }
        }
        #expect(move(12, 24, 200, 150) == "bounds:a/8(20,10,170,210>24,12,174,212)")
        #expect(move(12, 24, 220, 160) == "bounds:a/4(24,12,174,212>24,12,184,232)")
        #expect(move(12, 24, 220, 160) == "")
        #expect(move(10.5, 20.25, 100.5, 50.75) == "bounds:a/c(24,12,184,232>20,10,70,110)")
        #expect(move(10.6, 20.6, 100.6, 50.6) == "bounds:a/c(20,10,70,110>20,10,70,110)")
        #expect(move(5, 5, -10, 20) == "bounds:a/c(20,10,70,110>5,5,25,-5)")
        #expect(move(0, 0, 40000, 10) == "bounds:a/c(5,5,25,-5>0,0,10,-25536)")
        #expect(sent { registry.setBoundsOrigin(ViewPoint(x: 7, y: 9), of: a) } == "")
    }

    @Test func aViewLaidOutByAnotherIsToldFirst() throws {
        try build()
        registry.setFrame(ViewRect(x: 0, y: 0, width: 200, height: 100), of: a)
        registry.setFrame(ViewRect(x: 20, y: 10, width: 60, height: 30), of: b)
        var layout = ViewLayout()
        layout.right = SideBinding(.max)
        layout.bottom = SideBinding(.max)
        b.layout = layout
        #expect(sent { registry.setFrame(ViewRect(x: 0, y: 0, width: 300, height: 160), of: a) }
            == "bounds:b/8(10,20,40,80>70,120,100,180) bounds:a/4(0,0,100,200>0,0,160,300)")
    }

    @Test func withoutCompositingWhatIsInAViewIsToldToo() throws {
        let root = ControlModel(address: 30, window: other, control: Control(kind: .userPane, bounds: Rect(top: 0, left: 0, bottom: 200, right: 200)))
        registry.add(root)
        for view in [a, b] { try registry.addSubview(view, to: root) }
        try registry.addSubview(b, to: a)
        #expect(sent { registry.setFrame(registry.frame(of: a).offsetBy(ViewPoint(x: 1, y: 2)), of: a) }
            == "bounds:a/8(20,10,170,210>22,11,172,211) bounds:b/8(40,30,100,80>42,31,102,81)")
        #expect(sent { registry.place(a, Rect(top: 0, left: 0, bottom: 150, right: 200)) } == "bounds:a/8(22,11,172,211>0,0,150,200)")
        #expect(sent { registry.place(a, Rect(top: 0, left: 0, bottom: 150, right: 200)) } == "")
    }

    @Test func states() throws {
        #expect(sent { a.control.hide() } == "")
        a.control.show()
        try build()
        #expect(sent { a.control.hide() } == "control157:b control157:a")
        #expect(sent { b.control.hide() } == "")
        #expect(sent { a.control.show() } == "control157:a")
        b.control.show()
        #expect(sent { a.control.disable() } == "control161:a control161:b")
        a.control.enable()
        #expect(sent { a.control.deactivate() } == "control10:a control10:b")
        #expect(sent { a.control.activate() } == "control9:a control9:b")
        #expect(sent { a.setViewHilite(1) } == "control160:a")
        #expect(sent { a.setViewHilite(1) } == "")
        #expect(sent { a.setViewHilite(254) } == "control161:a control161:b")
        #expect(sent { a.setViewHilite(0) } == "control161:a control161:b")
    }

    @Test func values() throws {
        try build()
        #expect(sent { a.control.maximum = 100 } == "control151:a")
        #expect(sent { a.control.value = 50 } == "control151:a")
        #expect(sent { a.control.value = 50 } == "")
        #expect(sent { a.viewSize = 10 } == "control151:a")
        #expect(sent { a.viewSize = 10 } == "")
        a.control.title = "Hello"
        #expect(sent { a.control.title = "Hello" } == "control158:a")
    }

    @Test func aControlThatIsGoneIsToldNothing() throws {
        try build()
        registry.remove(a)
        #expect(sent { a.control.value = 1; b.control.hide() } == "")
    }

    @Test func pointsAreTheViews() throws {
        try build()
        #expect(registry.handlerPoint(Point(v: 65, h: 45), of: b) == Point(v: 5, h: 5))
        registry.setBoundsOrigin(ViewPoint(x: 7, y: 9), of: b)
        #expect(registry.handlerPoint(Point(v: 65, h: 45), of: b) == Point(v: 14, h: 12))
    }

    @Test func aProgramsViewDeclaresItsFeatures() {
        #expect(!a.isCustomView)
        a.setDefinition(CustomControl(viewFeatures: CustomViewFeatures.initial) { _, _, _ in 0 })
        #expect(a.isCustomView && a.features & 0xFFFFFFFD == 0x20040)
        a.takeInitialViewFeatures(0x20040 | 0x102)
        #expect(a.features == 0x20142 && a.viewFeatures == [.allowsSubviews, .getsFocusOnClick])
        #expect(a.custom?.supports(ControlFeature.focus) == true && a.custom?.supports(ControlFeature.tracking) == false)
        a.control.takesFocus = true
        #expect(a.getsFocusOnClick)
    }

    @Test func aTargetKnowsWhichEventsItsHandlersTake() throws {
        let target = EventDispatchTarget(), draw = ControlEventKind.type(ControlEventKind.draw), hit = ControlEventKind.type(ControlEventKind.hitTest)
        _ = target.install(key: EventDispatchTarget.standardKey(1), types: [draw]) { _, _ in .handled }
        #expect(!target.isWatched(draw))
        let id = try #require(target.install(key: EventHandlerKey(procedure: 1, userData: 1), types: [draw]) { _, _ in .handled })
        #expect(target.isWatched(draw) && !target.isWatched(hit))
        _ = target.addTypes([hit], to: id)
        _ = target.removeTypes([draw], from: id)
        #expect(!target.isWatched(draw) && target.isWatched(hit))
        _ = target.remove(id)
        #expect(!target.isWatched(hit))
    }

    @Test func eachClassOfAnObjectIsSentAnEventAlone() throws {
        let classes = HIObjectClassRegistry(), type = ControlEventKind.type(ControlEventKind.initialize)
        var seen: [UInt] = []
        for (name, base) in [("base", nil), ("one", "base"), ("two", "one")] as [(String, String?)] {
            let types: Set<GraphiteEvents.EventType> = [HIObjectEvent.construct, HIObjectEvent.destruct]
            let handler = HIObjectClassHandler(types: name == "base" ? types : types.union([type]), constructData: UInt(name.count), construct: { _ in 0 }, call: { event, data in
                seen.append(data)
                event.event.set("cftr", "magn", (event.event.value("cftr", as: UInt32.self) ?? 0) + 1)
                return seen.count < 3 ? .handled : .error(-5)
            }, install: { _, _ in })
            _ = classes.register(name, base: base, options: 0, handler: handler)
        }
        let object = HIObjectInstance(address: 9001, objectClass: classes["two"])
        #expect(object.construct { EventReference(CarbonEvent(type: HIObjectEvent.construct, time: 0)) } == 0)
        var count: UInt32 = 0
        func send() -> Int32 {
            object.sendToClasses(type) {
                var event = CarbonEvent(type: type, time: 0)
                event.set("cftr", "magn", count)
                return EventReference(event)
            } then: { count = $0.event.value("cftr", as: UInt32.self) ?? 0 }
        }
        #expect(send() == 0 && seen == [3, 3] && count == 2)
        #expect(send() == -5 && count == 2)
        _ = object.destroy { EventReference(CarbonEvent(type: HIObjectEvent.destruct, time: 0)) }
    }

    @Test func geometryIsConverted() throws {
        func shorts(_ values: Int16...) -> [UInt8] { values.withUnsafeBytes { Array($0) } }
        func numbers(_ values: Double...) -> [UInt8] { values.withUnsafeBytes { Array($0) } }
        func convert(_ type: GraphiteCore.FourCharCode, _ bytes: [UInt8], _ desired: GraphiteCore.FourCharCode) -> [UInt8]? {
            ParameterConversion.convert(EventParameter(type: type, bytes: bytes), to: desired)?.bytes
        }
        #expect(convert("QDpt", shorts(20, 10), "hipt") == numbers(10, 20))
        #expect(convert("hipt", numbers(10.5, -0.5), "QDpt") == shorts(-1, 10))
        #expect(convert("qdrt", shorts(1, 2, 11, 22), "hirc") == numbers(2, 1, 20, 10))
        #expect(convert("hirc", numbers(2.5, 1.5, 20.9, 10.9), "qdrt") == shorts(1, 2, 11, 22))
        #expect(convert("hipt", shorts(1, 2), "QDpt") == nil)
    }
}
