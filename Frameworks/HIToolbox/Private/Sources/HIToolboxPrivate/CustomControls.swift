// Controls with a definition function of the program's own, as the Control
// Manager's reference describes it (ControlDefProcPtr): which messages are
// sent, for which feature, and what the starting values in a collection
// say. The C interface calls the function and fills the records in.

import GraphiteCore
import GraphiteControls

/// A control definition function's messages.
public enum ControlDefinitionMessage {
    public static let draw: Int16 = 0
    public static let test: Int16 = 1
    public static let initialize: Int16 = 3
    public static let dispose: Int16 = 4
    public static let position: Int16 = 5
    public static let thumb: Int16 = 6
    public static let drag: Int16 = 7
    public static let autoTrack: Int16 = 8
    public static let controlRegion: Int16 = 10
    public static let thumbRegion: Int16 = 11
    public static let bestRect: Int16 = 14
    public static let handleTracking: Int16 = 15
    public static let focus: Int16 = 16
    public static let keyDown: Int16 = 17
    public static let idle: Int16 = 18
    public static let getFeatures: Int16 = 19
    public static let setData: Int16 = 20
    public static let getData: Int16 = 21
    public static let activate: Int16 = 22
    public static let setUpBackground: Int16 = 23
    public static let testNewMessages: Int16 = 27
    public static let subControlAdded: Int16 = 28
    public static let subControlRemoved: Int16 = 29
    public static let applyTextColor: Int16 = 30
    public static let getRegion: Int16 = 31
    public static let setCursor: Int16 = 33
    public static let dragEnter: Int16 = 38
    public static let dragLeave: Int16 = 39
    public static let dragWithin: Int16 = 40
    public static let dragReceive: Int16 = 41
    public static let contextualMenuClick: Int16 = 47
    public static let clickActivation: Int16 = 48

    /// What a definition answers `testNewMessages` with if it knows the
    /// messages after the classic ones: ' ok '.
    public static let supportsNewMessages: Int32 = 0x206F_6B20

    /// The message for a drag over a control: kDragTrackingEnterControl,
    /// kDragTrackingInControl or kDragTrackingLeaveControl; nil for
    /// another.
    public static func forDrag(_ tracking: Int16) -> Int16? {
        switch tracking {
        case 2: return dragEnter
        case 3: return dragWithin
        case 4: return dragLeave
        default: return nil
        }
    }

    /// A point as a message's parameter: v in the high word, h in the low.
    public static func parameter(_ point: Point) -> Int {
        Int(Int32(bitPattern: UInt32(UInt16(bitPattern: point.v)) << 16 | UInt32(UInt16(bitPattern: point.h))))
    }
}

/// The features a definition answers with that some message needs.
public enum ControlFeature {
    public static let embedding: UInt32 = 1 << 1
    public static let focus: UInt32 = 1 << 2
    public static let idle: UInt32 = 1 << 3
    public static let activate: UInt32 = 1 << 4
    public static let tracking: UInt32 = 1 << 5
    public static let dataAccess: UInt32 = 1 << 6
    public static let specialBackground: UInt32 = 1 << 7
    public static let focusOnClick: UInt32 = 1 << 8
    public static let bestRect: UInt32 = 1 << 9
    public static let dragAndDrop: UInt32 = 1 << 12
    public static let getRegion: UInt32 = 1 << 17
    public static let setCursor: UInt32 = 1 << 20
    public static let contextualMenus: UInt32 = 1 << 21
    public static let clickActivation: UInt32 = 1 << 22
}

/// A control's definition function.
public final class CustomControl {

    /// The variation code the function is given.
    public var variation: Int16
    /// The features of a view of the program's class, which gets the messages
    /// as events; nil for a definition function.
    public internal(set) var viewFeatures: UInt32?
    private let send: (CustomControl, Int16, Int) -> Int
    private var isDisposed = false
    /// Whether the definition is still told anything.
    private var isLive = true

    /// `send` calls the function with a message and its parameter.
    public init(variation: Int16 = 0, viewFeatures: UInt32? = nil, send: @escaping (CustomControl, Int16, Int) -> Int) {
        self.variation = variation
        self.viewFeatures = viewFeatures
        self.send = send
    }

    /// Sends a message; 0 without sending it once the control is gone.
    @discardableResult
    public func tell(_ message: Int16, _ parameter: Int = 0) -> Int { isLive ? send(self, message, parameter) : 0 }

    /// The features the definition says it has; nil for one that knows the
    /// classic messages only.
    public var features: UInt32? {
        if let viewFeatures { return viewFeatures | CustomViewFeatures.answered }
        guard Int32(truncatingIfNeeded: tell(ControlDefinitionMessage.testNewMessages)) == ControlDefinitionMessage.supportsNewMessages
        else { return nil }
        return UInt32(truncatingIfNeeded: tell(ControlDefinitionMessage.getFeatures))
    }

    public func supports(_ feature: UInt32) -> Bool { (features ?? 0) & feature != 0 }

    /// The control is going: the definition is told, once, and nothing
    /// after that.
    public func dispose() {
        guard !isDisposed else { return }
        isDisposed = true
        tell(ControlDefinitionMessage.dispose)
        isLive = false
    }

    /// The control was never made, so its definition isn't told it goes.
    public func abandon() {
        isDisposed = true
        isLive = false
    }
}

public extension ControlModel {

    /// kControlIndicatorPart.
    private static var indicator: Int16 { 129 }

    /// Makes the control one of the definition's. It takes the keyboard
    /// focus as the definition says.
    func setDefinition(_ definition: CustomControl) {
        custom = definition
        control.focusHandler = { [unowned definition] part in
            ControlPart(rawValue: Int16(truncatingIfNeeded: definition.tell(ControlDefinitionMessage.focus, Int(part.rawValue))))
        }
    }

    /// Asks the definition whether the control holds others and takes the
    /// focus. Nothing for a standard control.
    func updateDefinitionFeatures() {
        guard let features = custom?.features else { return }
        control.supportsEmbedding = features & ControlFeature.embedding != 0
        control.takesFocus = features & ControlFeature.focus != 0
    }

    /// Which message asks for a part's region, and its feature; nil for a
    /// part the definition can't be asked about.
    func regionMessage(forPart part: Int16) -> Int16? {
        guard let custom else { return nil }
        if custom.supports(ControlFeature.getRegion) { return ControlDefinitionMessage.getRegion }
        switch part {
        case -1, -2: return ControlDefinitionMessage.controlRegion
        case Self.indicator: return ControlDefinitionMessage.thumbRegion
        default: return nil
        }
    }

    /// The starting values CreateCustomControl reads from a collection, by
    /// tag, before the definition is told to initialize the control. The
    /// visible state isn't one of them. `item` answers a tag's bytes, as
    /// they are in memory.
    func takeInitialValues(_ item: (UInt32) -> [UInt8]?) {
        func value<Value: BitwiseCopyable>(_ tag: UInt32, _ type: Value.Type) -> Value? {
            guard let bytes = item(tag), bytes.count >= MemoryLayout<Value>.size else { return nil }
            return bytes.withUnsafeBytes { $0.loadUnaligned(as: type) }
        }
        if let bytes = item(0x626F_756E), bytes.count >= 8 { // 'boun'
            let edges = bytes.withUnsafeBytes { raw in
                stride(from: 0, to: 8, by: 2).map { raw.loadUnaligned(fromByteOffset: $0, as: Int16.self) }
            }
            control.move(h: edges[1], v: edges[0])
            control.size(width: edges[3] &- edges[1], height: edges[2] &- edges[0])
        }
        // The range before the value it pins.
        if let minimum = value(0x6D69_6E20, Int32.self) { control.minimum = minimum } // 'min '
        if let maximum = value(0x6D61_7820, Int32.self) { control.maximum = maximum } // 'max '
        if let setting = value(0x7661_6C75, Int32.self) { control.value = setting } // 'valu'
        if let size = value(0x7669_6577, Int32.self) { viewSize = size } // 'view'
        if let constant = value(0x7265_6663, UInt.self) { reference = constant } // 'refc'
        if let title = item(0x7469_746C) { control.title = PascalString(bytes: title.prefix(PascalString.maximumLength)) } // 'titl'
        if let title = item(0x7574_746C).flatMap(Self.text(externalRepresentation:)) { // 'uttl'
            let bytes = title.flatMap { MacRoman.encode(String($0)) ?? [UInt8(ascii: "?")] }
            control.title = PascalString(bytes: bytes.prefix(PascalString.maximumLength))
        }
        let signature = value(0x6964_7369, UInt32.self), id = value(0x6964_6964, Int32.self) // 'idsi', 'idid'
        if signature != nil || id != nil { control.identifier = (GraphiteCore.FourCharCode(rawValue: signature ?? 0), id ?? 0) }
        if let command = value(0x636D_6420, UInt32.self) { control.commandID = GraphiteCore.FourCharCode(rawValue: command) } // 'cmd '
        if let variation = value(0x7661_7263, Int16.self) { custom?.variation = variation } // 'varc'
    }

    /// The text of a Unicode external representation, which starts with a
    /// byte order mark; nil without one.
    private static func text(externalRepresentation bytes: [UInt8]) -> String? {
        let isBig: Bool
        switch (bytes.first, bytes.dropFirst().first) {
        case (0xFE, 0xFF): isBig = true
        case (0xFF, 0xFE): isBig = false
        default: return nil
        }
        let units = stride(from: 2, to: bytes.count - 1, by: 2).map { index -> UInt16 in
            let first = UInt16(bytes[index]), second = UInt16(bytes[index + 1])
            return isBig ? first << 8 | second : second << 8 | first
        }
        return String(decoding: units, as: UTF16.self)
    }

    /// What NewControl was told, for a control with a definition of the
    /// program's: the same as for a standard one.
    func take(_ request: ControlRequest) {
        control.title = request.title
        control.minimum = Int32(request.minimum)
        control.maximum = Int32(request.maximum)
        control.value = Int32(request.value)
        reference = request.reference
        if !request.isVisible { control.hide() }
    }
}

public extension ControlRegistry {

    /// The controls to tell they go before a control does, or a window's:
    /// those with a definition of the program's, embedded ones first.
    func definitionsToDispose(_ models: [ControlModel]) -> [ControlModel] {
        models.reversed().filter { $0.custom != nil }
    }

    /// Who sets the background up for a control: the nearest container
    /// with a special one, a control of the program's definition or, for
    /// the background alone, a user pane with a procedure for it.
    func backgroundOwner(of model: ControlModel, forText: Bool) -> ControlModel? {
        var each = model.control.superControl
        while let control = each {
            if let found = self.model(of: control) {
                if found.custom?.supports(ControlFeature.specialBackground) == true { return found }
                if !forText, found.paneProcedure(.background) != nil { return found }
            }
            each = control.superControl
        }
        return nil
    }
}

/// What NewControl is given, or a 'CNTL' resource holds.
public struct ControlRequest {
    public var bounds: Rect
    public var value: Int16
    public var isVisible: Bool
    public var maximum: Int16
    public var minimum: Int16
    public var procID: Int16
    public var reference: UInt
    public var title: PascalString

    public init(bounds: Rect, value: Int16, isVisible: Bool, maximum: Int16, minimum: Int16, procID: Int16, reference: UInt,
                title: PascalString) {
        self.bounds = bounds
        self.value = value
        self.isVisible = isVisible
        self.maximum = maximum
        self.minimum = minimum
        self.procID = procID
        self.reference = reference
        self.title = title
    }

    /// A 'CNTL' resource's; nil if it is too short.
    public init?(resource bytes: [UInt8]) {
        guard bytes.count >= 23, bytes.count >= 23 + Int(bytes[22]) else { return nil }
        func word(_ offset: Int) -> Int16 { Int16(bitPattern: UInt16(bytes[offset]) << 8 | UInt16(bytes[offset + 1])) }
        let reference = Int32(word(18)) << 16 | Int32(UInt16(bitPattern: word(20)))
        self.init(bounds: Rect(top: word(0), left: word(2), bottom: word(4), right: word(6)), value: word(8),
                  isVisible: bytes[10] != 0, maximum: word(12), minimum: word(14), procID: word(16),
                  reference: UInt(bitPattern: Int(reference)), title: PascalString(bytes: bytes[23 ..< 23 + Int(bytes[22])]))
    }

    /// The control definition's resource ID, the high 12 bits.
    public var definitionID: Int16 { Int16(UInt16(bitPattern: procID) >> 4) }
    /// The variation code, the low 4.
    public var variation: Int16 { procID & 0xF }
}

/// RegisterControlDefinition's definitions, by the resource ID that names
/// them: the addresses of the function and of the one that makes a
/// collection of NewControl's arguments, 0 for none.
public struct ControlDefinitionRegistry {
    public struct Entry: Equatable, Sendable {
        public let procedure: UInt
        public let conversion: UInt
    }

    private var entries: [Int16: Entry] = [:]

    public init() {}

    public func entry(for id: Int16) -> Entry? { entries[id] }

    /// Registers a function, or forgets the one of the ID for 0.
    public mutating func register(_ id: Int16, procedure: UInt, conversion: UInt) {
        entries[id] = procedure == 0 ? nil : Entry(procedure: procedure, conversion: conversion)
    }
}
