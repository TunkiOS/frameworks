import Testing
import GraphiteCore
import GraphiteControls
@testable import HIToolboxPrivate

// Controls with a program's own definition, from the Control Manager's
// reference: ControlDefProcPtr's messages and their features, the control
// collection tags, and RegisterControlDefinition.
@Suite struct CustomControlTests {

    /// What a definition was told, and what it answers.
    private final class Definition {
        var told: [Int16] = []
        var answers: [Int16: Int] = [:]
        // Holds the definition, which a test may keep only through this.
        lazy var custom = CustomControl { [self] _, message, _ in
            told.append(message)
            return answers[message] ?? 0
        }

        init(features: UInt32? = nil) {
            guard let features else { return }
            answers = [ControlDefinitionMessage.testNewMessages: 0x206F_6B20, ControlDefinitionMessage.getFeatures: Int(features)]
        }
    }

    private func model(_ definition: Definition, address: UInt = 1, in registry: ControlRegistry = ControlRegistry()) -> ControlModel {
        let control = Control(bounds: Rect(top: 0, left: 0, bottom: 20, right: 20), definition: StandardControlDefinition())
        let made = ControlModel(address: address, window: 1, control: control)
        made.setDefinition(definition.custom)
        made.updateDefinitionFeatures()
        registry.add(made)
        return made
    }

    @Test func aClassicDefinitionHasNoFeatures() {
        let classic = Definition()
        classic.answers[ControlDefinitionMessage.getFeatures] = 0xFF
        #expect(classic.custom.features == nil && !classic.custom.supports(ControlFeature.focus))
        #expect(!classic.told.contains(ControlDefinitionMessage.getFeatures))
        #expect(Definition(features: 1 << 2 | 1 << 1).custom.features == 1 << 2 | 1 << 1)
    }

    @Test func featuresDecideFocusAndEmbedding() {
        let made = model(Definition(features: ControlFeature.focus | ControlFeature.embedding | ControlFeature.focusOnClick))
        #expect(made.control.takesFocus && made.control.supportsEmbedding && made.getsFocusOnClick)
        let plain = model(Definition(features: ControlFeature.focusOnClick))
        #expect(!plain.control.takesFocus && !plain.control.supportsEmbedding && !plain.getsFocusOnClick)
    }

    @Test func theDefinitionFindsTheClickedPart() {
        let definition = Definition(), registry = ControlRegistry()
        definition.answers[ControlDefinitionMessage.test] = 7
        let made = model(definition, in: registry)
        #expect(made.part(at: Point(v: 3, h: 4)) == 7)
        #expect(registry.find(at: Point(v: 3, h: 4), in: 1)?.part == 7)
        #expect(registry.underMouse(at: Point(v: 3, h: 4), in: 1)?.part == 7)
        made.control.hide()
        definition.told = []
        #expect(made.part(at: Point(v: 3, h: 4)) == 0 && definition.told.isEmpty)
    }

    @Test func aPointHasItsVerticalPartInTheHighWord() {
        #expect(ControlDefinitionMessage.parameter(Point(v: 2, h: 3)) == 0x0002_0003)
        #expect(ControlDefinitionMessage.parameter(Point(v: 0, h: -1)) == 0x0000_FFFF)
        #expect(ControlDefinitionMessage.parameter(Point(v: -1, h: 0)) == -0x1_0000)
    }

    @Test func partsRepeatWhileHeldButNotTheIndicator() {
        let definition = Definition()
        definition.answers[ControlDefinitionMessage.test] = 20
        let track = ControlTrack(model: model(definition), start: Point(v: 1, h: 1))
        #expect(track.start() == 20 && track.move(to: Point(v: 1, h: 1)) == 20)
        #expect(track.model.hilite == 20)
        #expect(track.end(at: Point(v: 1, h: 1)) == 20 && track.model.hilite == 0)
        definition.answers[ControlDefinitionMessage.test] = 129
        #expect(ControlTrack(model: track.model, start: Point(v: 1, h: 1)).start() == nil)
    }

    @Test func theMessageForARegionDependsOnTheFeature() {
        let classic = model(Definition())
        #expect(classic.regionMessage(forPart: -1) == ControlDefinitionMessage.controlRegion)
        #expect(classic.regionMessage(forPart: 129) == ControlDefinitionMessage.thumbRegion)
        #expect(classic.regionMessage(forPart: 5) == nil)
        #expect(model(Definition(features: ControlFeature.getRegion)).regionMessage(forPart: 5) == ControlDefinitionMessage.getRegion)
    }

    @Test func aCollectionGivesTheStartingValues() {
        func bytes<Value: BitwiseCopyable>(_ value: Value) -> [UInt8] { withUnsafeBytes(of: value) { Array($0) } }
        let items: [UInt32: [UInt8]] = [
            0x626F_756E: [Int16(5), 6, 25, 46].flatMap { bytes($0) },
            0x7661_6C75: bytes(Int32(70_000)), 0x6D69_6E20: bytes(Int32(-3)), 0x6D61_7820: bytes(Int32(80_000)),
            0x7669_6577: bytes(Int32(9)), 0x7265_6663: bytes(UInt(0x1234)), 0x7469_746C: Array("Knob".utf8),
            0x6964_7369: bytes(UInt32(0x7465_7374)), 0x6964_6964: bytes(Int32(8)), 0x636D_6420: bytes(UInt32(0x6F70_656E)),
            0x7661_7263: bytes(Int16(3)), 0x7669_7369: [0],
        ]
        let made = model(Definition())
        made.takeInitialValues { items[$0] }
        #expect(made.control.bounds == Rect(top: 5, left: 6, bottom: 25, right: 46))
        #expect(made.control.value == 70_000 && made.control.minimum == -3 && made.control.maximum == 80_000)
        #expect(made.viewSize == 9 && made.reference == 0x1234 && made.control.title == "Knob" && made.variant == 3)
        #expect(made.control.identifier?.signature.rawValue == 0x7465_7374 && made.control.identifier?.id == 8)
        #expect(made.control.commandID.rawValue == 0x6F70_656E)
        // The visible state isn't read.
        #expect(made.control.isVisible)
        // One too short for its type is left alone, and so is an absent one.
        made.takeInitialValues { $0 == 0x7661_6C75 ? [1] : nil }
        #expect(made.control.value == 70_000)
    }

    @Test func aUnicodeTitleStartsWithAByteOrderMark() {
        let made = model(Definition())
        made.takeInitialValues { $0 == 0x7574_746C ? [0xFE, 0xFF, 0, 0x4F, 0, 0x6B] : nil }
        #expect(made.control.title == "Ok")
        made.takeInitialValues { $0 == 0x7574_746C ? [0xFF, 0xFE, 0x4E, 0, 0x6F, 0] : nil }
        #expect(made.control.title == "No")
        made.takeInitialValues { $0 == 0x7574_746C ? [0x41, 0x42] : nil }
        #expect(made.control.title == "No")
    }

    @Test func aDefinitionIsToldOnceThatItsControlGoes() {
        let definition = Definition()
        definition.custom.dispose()
        definition.custom.dispose()
        // A control that had the focus loses it as it goes.
        definition.custom.tell(ControlDefinitionMessage.focus, 0)
        #expect(definition.told == [ControlDefinitionMessage.dispose])
        let other = Definition()
        other.custom.abandon()
        other.custom.dispose()
        #expect(other.told.isEmpty)
    }

    @Test func embeddedControlsGoFirst() throws {
        let registry = ControlRegistry()
        _ = try registry.makeRoot(window: 1, address: 0x100)
        let outer = model(Definition(features: ControlFeature.embedding), address: 2, in: registry)
        let inner = model(Definition(), address: 3, in: registry)
        try registry.list(of: 1).embed(inner.control, in: outer.control)
        #expect(registry.definitionsToDispose(registry.drawingOrder(from: outer)).map(\.address) == [3, 2])
    }

    @Test func theNearestSpecialBackgroundIsUsed() throws {
        let registry = ControlRegistry()
        _ = try registry.makeRoot(window: 1, address: 0x100)
        let special = model(Definition(features: ControlFeature.embedding | ControlFeature.specialBackground), address: 2, in: registry)
        let pane = ControlModel(address: 3, window: 1, control: Control(kind: .userPane, bounds: special.control.bounds))
        pane.pane = UserPane(features: ControlFeature.specialBackground)
        registry.add(pane)
        let inner = model(Definition(), address: 4, in: registry)
        let list = registry.list(of: 1)
        try list.embed(pane.control, in: special.control)
        try list.embed(inner.control, in: pane.control)
        #expect(registry.backgroundOwner(of: inner, forText: false) === special)
        pane.pane.setCallback(0x1000, for: UserPaneCall.background.rawValue)
        #expect(registry.backgroundOwner(of: inner, forText: false) === pane)
        // A pane has no procedure for the text.
        #expect(registry.backgroundOwner(of: inner, forText: true) === special)
        #expect(registry.backgroundOwner(of: special, forText: false) == nil)
    }

    @Test func aResourceIsReadBigEndian() throws {
        let bytes: [UInt8] = [0, 1, 0, 2, 0, 30, 0, 40, 0, 5, 1, 0, 0, 9, 0xFF, 0xFF, 0x20, 0x03, 0, 0, 1, 2, 2, 0x48, 0x69]
        let request = try #require(ControlRequest(resource: bytes))
        #expect(request.bounds == Rect(top: 1, left: 2, bottom: 30, right: 40) && request.value == 5 && request.isVisible)
        #expect(request.maximum == 9 && request.minimum == -1 && request.reference == 0x102 && request.title == "Hi")
        #expect(request.definitionID == 0x200 && request.variation == 3)
        #expect(ControlRequest(resource: Array(bytes.dropLast())) == nil && ControlRequest(resource: []) == nil)
    }

    @Test func aDefinitionIsRegisteredByResourceID() {
        var registry = ControlDefinitionRegistry()
        registry.register(128, procedure: 0x10, conversion: 0x20)
        #expect(registry.entry(for: 128) == .init(procedure: 0x10, conversion: 0x20) && registry.entry(for: 129) == nil)
        registry.register(128, procedure: 0, conversion: 0x20)
        #expect(registry.entry(for: 128) == nil)
    }

    @Test func aDragsMessageFollowsItsTracking() {
        #expect([2, 3, 4, 1].map { ControlDefinitionMessage.forDrag($0) } == [38, 40, 39, nil])
    }
}
