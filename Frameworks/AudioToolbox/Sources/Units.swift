import AudioToolboxPrivate
import Foundation

/// How loud something was: on average and at its loudest, in decibels.
struct Level {
    static let silent = Level(average: -160, peak: -160)
    var average: Float, peak: Float
    init(average: Float, peak: Float) { (self.average, self.peak) = (average, peak) }
    init(_ samples: [Double], gain: Double = 1) {
        func decibels(_ value: Double) -> Float { value > 0 ? max(-160, Float(20 * log10(value * abs(gain)))) : -160 }
        average = decibels((samples.reduce(0) { $0 + $1 * $1 } / Double(max(samples.count, 1))).squareRoot())
        peak = decibels(samples.reduce(0) { max($0, abs($1)) })
    }
}

/// One of the units that are always there.
final class BuiltInUnit: ComponentInstance, @unchecked Sendable {
    private enum Source {
        case callback(AURenderCallback, UnsafeMutableRawPointer?)
        case unit(Weak, output: UInt32)
        /// A connection keeps no unit alive.
        final class Weak { weak var unit: ComponentInstance?; init(_ unit: ComponentInstance) { self.unit = unit } }
    }
    private struct Listener { let property: UInt32, function: AudioUnitPropertyListenerProc, context: UnsafeMutableRawPointer? }
    private struct Notification { let function: AURenderCallback, context: UnsafeMutableRawPointer? }
    private struct Place: Hashable { let property: UInt32, scope: UInt32, element: UInt32 }

    let kind: UnitKind
    /// Guards what the program sets while another thread makes sound. The sound itself is made by one thread at a time.
    private let lock = NSRecursiveLock(), soundLock = NSRecursiveLock()
    private var settings: UnitSettings, sources: [Int: Source] = [:], isInitialized = false
    private var maximumFrames: UInt32, lastError = noErr, load: Float = 0
    private var listeners: [Listener] = [], notifications: [Notification] = []
    /// Values that are only kept, and the names that were given out, which stay valid.
    private var kept: [Place: [UInt8]] = [:], names: [String: CFString] = [:], preset = (number: Int32(-1), name: "Untitled" as CFString)
    private var isMetering: Set<Place> = [], levels: [Place: [Level]] = [:]

    private let mixer = UnitMixer(), instrument = Instrument()
    private var pulled: [Int: SoundBuffers] = [:], own: SoundBuffers?
    private var last: (time: Double, frames: UInt32, status: OSStatus, isSilent: Bool, sound: SoundBuffers)?
    // The device units play what comes to their first element, and what their second one hears can be rendered from it.
    private var device: SoundDevice?, links: [DeviceLink] = [], plays: Bool, hears = false, isRunning = false
    private var heardFormat = UnitSettings.usual, heard = HeardSound(), inputCallback: AURenderCallbackStruct?

    init(_ component: ComponentObject, _ kind: UnitKind) {
        (self.kind, settings, maximumFrames, plays) = (kind, UnitSettings(kind), kind.maximumFrames, kind.isDevice)
        super.init(component)
        for (id, value) in Self.words(kind) { kept[Place(property: id, scope: 0, element: 0)] = raw(value) }
        if kind.isDevice { settings.output.format = StreamFormat(pcm: 32, isFloat: true, sampleRate: 44100, channels: 2) }
    }
    /// The numbers that change nothing here, and what they start with.
    private static func words(_ kind: UnitKind) -> [UInt32: UInt32] {
        var words: [UInt32: UInt32] = [:]
        if ![.stereoMixer, .matrixMixer].contains(kind) { words[26] = kind == .varispeed ? 127 : 64 }
        if kind == .converter || kind.isOutput { words[3014] = code("norm") }
        if kind == .varispeed { words[21] = 0 }
        if kind.isDevice { words[2007] = 1 }
        if kind == .voiceOutput { (words[2100], words[2101], words[2103], words[2104]) = (0, 1, 127, 0) }
        return words
    }
    private var hasMicrophone: Bool { [.deviceOutput, .remoteOutput, .voiceOutput].contains(kind) }

    override func close() -> OSStatus {
        try? stop()
        return noErr
    }
    override func can(_ selector: Int16) -> Bool {
        switch selector {
        case 1...7, 9...11, 14...18: true
        case 257...258, 261...262: kind == .instrument
        case 513, 514: kind.isOutput
        default: false
        }
    }

    // MARK: Preparing

    override func initialize() throws {
        try lock.withLock {
            guard !isInitialized else { return }
            for side in settings.inputs + [settings.output] where SampleLayout(side.format) == nil { throw UnitError.format }
            if kind.isDevice {
                let playing = currentDevice(isInput: false)
                if let format = playing?.format(isInput: false) { settings.output.format = format }
                maximumFrames = max(maximumFrames, playing?.bufferFrames ?? 0)
            }
            isInitialized = true
        }
    }
    override func uninitialize() throws {
        try? stop()
        lock.withLock { isInitialized = false }
        forgetSound()
    }
    override func reset(_ scope: UInt32, _ element: UInt32) throws { forgetSound() }
    private func forgetSound() {
        soundLock.withLock {
            mixer.reset()
            instrument.reset()
            (last, own, pulled) = (nil, nil, [:])
        }
    }

    // MARK: Properties

    private func change(_ property: UInt32, _ scope: UInt32, _ element: UInt32) {
        for listener in lock.withLock({ listeners }) where listener.property == property {
            // The context may be null, whatever the type of the function says.
            typealias Function = @convention(c) (UnsafeMutableRawPointer?, AudioUnit, AudioUnitPropertyID, AudioUnitScope, AudioUnitElement) -> Void
            unsafeBitCast(listener.function, to: Function.self)(listener.context, handle, property, scope, element)
        }
    }
    override func addListener(_ id: UInt32, _ function: @escaping AudioUnitPropertyListenerProc, _ context: UnsafeMutableRawPointer?) throws {
        lock.withLock { listeners.append(Listener(property: id, function: function, context: context)) }
    }
    override func removeListener(_ id: UInt32, _ function: @escaping AudioUnitPropertyListenerProc, _ context: UnsafeMutableRawPointer?) throws {
        lock.withLock {
            listeners.removeAll { $0.property == id && unsafeBitCast($0.function, to: Int.self) == unsafeBitCast(function, to: Int.self) && $0.context == context }
        }
    }

    private func side(_ scope: UInt32, _ element: UInt32) throws -> UnitScope {
        // Groups are a scope that nothing here has any of; there are none beyond them.
        guard scope < 4 else { throw UnitError.invalidScope }
        guard let side = UnitScope(rawValue: scope) else { throw UnitError.invalidElement }
        let count = side == .input ? settings.inputs.count : 1
        guard element < count || element == 1 && hasMicrophone && side != .global else { throw UnitError.invalidElement }
        return side
    }
    private func format(_ scope: UnitScope, _ element: UInt32) -> StreamFormat {
        if kind.isDevice, element == 1 { return scope == .output ? heardFormat : currentDevice(isInput: true)?.format(isInput: true) ?? heardFormat }
        if scope == .input { return settings.inputs[Int(element)].format }
        if kind.isDevice, !isInitialized, let format = device?.format(isInput: false) { return format }
        return settings.output.format
    }

    private enum Value { case bytes([UInt8], isWritable: Bool), object(CFTypeRef, isWritable: Bool), writeOnly(Int) }
    private func value(_ id: UInt32, _ scope: UInt32, _ element: UInt32) throws -> Value {
        func isGlobal() throws { guard scope == 0 else { throw scope < 3 ? UnitError.invalidScope : try side(scope, element) == .global ? UnitError.invalidScope : UnitError.invalidScope } }
        switch id {
        case 0:
            try isGlobal()
            return .object(classInfo as CFDictionary, isWritable: true)
        case 1, 23:
            guard try side(scope, element) == .input, element < settings.inputs.count else { throw UnitError.invalidElement }
            return .writeOnly(id == 1 ? MemoryLayout<AudioUnitConnection>.size : MemoryLayout<AURenderCallbackStruct>.size)
        case 2: return .bytes(raw(format(try side(scope, element), element).sampleRate), isWritable: true)
        case 3: return .bytes(kind.parameters(scope == 3 ? .output : try side(scope, 0)).flatMap { raw($0.id) }, isWritable: false)
        case 4:
            guard let info = kind.parameters(try side(scope, 0)).first(where: { $0.id == element }) else { throw UnitError.invalidElement }
            return .bytes(raw(describe(info)), isWritable: false)
        case 6:
            try isGlobal()
            return .bytes(raw(load), isWritable: false)
        case 8: return .bytes(raw(format(try side(scope, element), element).description), isWritable: true)
        case 11:
            let side = try side(scope, 0)
            return .bytes(raw(UInt32(side == .input && !hasMicrophone ? settings.inputs.count : hasMicrophone && side != .global ? 2 : 1)), isWritable: kind.isMixer && side == .input)
        case 12:
            try isGlobal()
            return .bytes(raw(0.0), isWritable: false)
        case 13:
            try isGlobal()
            let pairs: [(Int16, Int16)] = switch kind {
            case .stereoMixer: [(1, 2), (2, 2)]
            case .spatialMixer, .mixer3D: [(1, 1), (1, 2), (2, 2)]
            case .varispeed: [(-1, -1)]
            case .instrument: [(0, 1), (0, 2)]
            default: [(-1, -2)]
            }
            return .bytes(pairs.flatMap { raw($0.0) + raw($0.1) }, isWritable: false)
        case 14:
            try isGlobal()
            return .bytes(raw(maximumFrames), isWritable: true)
        case 20 where [.converter, .varispeed].contains(kind) || kind.isOutput:
            try isGlobal()
            return .bytes(raw(0.0), isWritable: false)
        case 22:
            try isGlobal()
            return .bytes(raw(lastError), isWritable: false)
        case 27:
            try isGlobal()
            return .bytes(kept[Place(property: id, scope: 0, element: 0)] ?? [UInt8](repeating: 0, count: MemoryLayout<HostCallbackInfo>.size), isWritable: true)
        case 28, 36:
            guard kind == .instrument else { throw UnitError.invalidProperty }
            try isGlobal()
            return .bytes(raw(AUPreset(presetNumber: preset.number, presetName: .passUnretained(preset.name))), isWritable: true)
        case 51 where !kind.isMixer:
            guard try side(scope, element) != .global else { throw UnitError.invalidScope }
            return .bytes(kept[Place(property: id, scope: scope, element: element)] ?? raw(UInt32(1)), isWritable: true)
        case 3000 where kind.isSpatial, 3003 where kind.isSpatial, 3005 where kind.isSpatial:
            guard try side(scope, element) == .input else { throw UnitError.invalidProperty }
            return .bytes(kept[Place(property: id, scope: scope, element: element)] ?? raw(UInt32(id == 3003 ? 5 : 0)), isWritable: true)
        case 3010 where kind.isSpatial, 3013 where kind.isSpatial:
            _ = try side(scope, element)
            let rule = settings.distance[Int(element)] ?? DistanceRule()
            return .bytes(id == 3013 ? raw(rule.curve.rawValue) : raw(rule.reference) + raw(rule.maximum) + raw(rule.attenuation), isWritable: true)
        case 3007 where kind.isMixer:
            _ = try side(scope, element)
            return .bytes(raw(UInt32(isMetering.contains(Place(property: id, scope: scope, element: element)) ? 1 : 0)), isWritable: true)
        case 3009 where kind == .matrixMixer:
            try isGlobal()
            return .bytes(raw(channelsIn) + raw(settings.output.format.channels), isWritable: false)
        case 3006 where kind == .matrixMixer:
            try isGlobal()
            // The loudness of each crossing, with that of a channel that comes in at the end of its row and of one that goes out in the last row.
            let (rows, columns) = (channelsIn, settings.output.format.channels)
            return .bytes(try (0...rows).flatMap { row in
                try (0...columns).flatMap { column -> [UInt8] in
                    if row == rows { return raw(column == columns ? try settings.parameter(0, .global, .max) : try settings.parameter(0, .output, column)) }
                    return raw(column == columns ? try settings.parameter(0, .input, row) : try settings.parameter(0, .global, row << 16 | column))
                }
            }, isWritable: true)
        case 1000...1002 where kind == .instrument:
            return .bytes(raw(UInt32(id == 1000 ? 128 : 0)), isWritable: id == 1002)
        default: break
        }
        if kind.isDevice, let value = try deviceValue(id, scope, element) { return value }
        if let bytes = kept[Place(property: id, scope: 0, element: 0)] {
            try isGlobal()
            return .bytes(bytes, isWritable: true)
        }
        throw UnitError.invalidProperty
    }
    private var channelsIn: UInt32 { settings.inputs.reduce(0) { $0 + $1.format.channels } }

    override func propertyInfo(_ id: UInt32, _ scope: UInt32, _ element: UInt32) throws -> (size: UInt32, isWritable: Bool) {
        try lock.withLock {
            switch try value(id, scope, element) {
            case .bytes(let bytes, let isWritable): (UInt32(bytes.count), isWritable)
            case .object(_, let isWritable): (8, isWritable)
            case .writeOnly(let size): (UInt32(size), true)
            }
        }
    }
    override func property(_ id: UInt32, _ scope: UInt32, _ element: UInt32, _ data: UnsafeMutableRawPointer, _ size: Size) throws {
        guard size.pointee > 0 else { throw AudioError.parameter }
        try lock.withLock {
            switch try value(id, scope, element) {
            case .bytes(let bytes, _):
                // Of a list as much is given as there is room for.
                if id == 3 || id == 13 {
                    let step = 4, count = min(bytes.count, Int(size.pointee) / step * step)
                    var room = UInt32(count)
                    try PropertyValue.bytes(Array(bytes.prefix(count))).give(&room, data)
                    size.pointee = room
                } else { try PropertyValue.bytes(bytes).give(size, data, error: UnitError.invalidValue) }
            case .object(let object, _): try PropertyValue.object(object).give(size, data, error: UnitError.invalidValue)
            case .writeOnly: throw UnitError.invalidProperty
            }
            if id == 22 { lastError = noErr }
        }
    }

    override func setProperty(_ id: UInt32, _ scope: UInt32, _ element: UInt32, _ data: UnsafeRawPointer?, _ size: UInt32) throws {
        let given = bytes(data, size)
        func read<Value: BitwiseCopyable>(_: Value.Type = Value.self) throws -> Value { try plain(given, or: UnitError.invalidValue) }
        let isChanged: Bool = try lock.withLock {
            let old = try value(id, scope, element)
            switch id {
            case 0:
                guard data != nil, given.count >= 8 else { throw UnitError.invalidValue }
                try setClassInfo(data!.loadUnaligned(as: Unmanaged<CFTypeRef>.self).takeUnretainedValue())
                return true
            case 1:
                let connection: AudioUnitConnection = try plain(given, or: UnitError.invalidValue)
                return try connect(connection, element)
            case 23:
                let callback: AURenderCallbackStruct = try plain(given, or: UnitError.invalidValue)
                sources[Int(element)] = callback.inputProc.map { .callback($0, callback.inputProcRefCon) }
                return true
            case 2:
                var format = format(try side(scope, element), element)
                format.sampleRate = try read()
                return try setFormat(format, scope, element)
            case 8: return try setFormat(StreamFormat(try read() as AudioStreamBasicDescription), scope, element)
            case 11:
                guard case .bytes(_, isWritable: true) = old else { throw UnitError.notWritable }
                // QUIRK: the multichannel mixer never has fewer than eight inputs. Seen in the count after it was set, on macOS 27.0. Pinned by testMixers.
                let count = max(try read() as UInt32, kind == .multichannelMixer ? 8 : 0)
                guard count <= 65536 else { throw UnitError.invalidValue }
                guard count != settings.inputs.count else { return false }
                settings.setInputCount(Int(count))
                sources = sources.filter { $0.key < Int(count) }
                return true
            case 14:
                let frames: UInt32 = try read()
                guard !isInitialized || kind == .converter || kind.isOutput else { throw UnitError.initialized }
                defer { maximumFrames = frames }
                return frames != maximumFrames
            case 28, 36:
                let given: AUPreset = try read()
                preset = (given.presetNumber, given.presetName?.takeUnretainedValue() ?? "" as CFString)
                return true
            case 3006:
                let values = stride(from: 0, to: given.count - 3, by: 4).map { try! plain(Array(given[$0..<$0 + 4])) as Float }
                let rows = channelsIn, columns = settings.output.format.channels
                guard values.count == Int(rows + 1) * Int(columns + 1) else { throw UnitError.invalidValue }
                for (index, value) in values.enumerated() {
                    let row = UInt32(index) / (columns + 1), column = UInt32(index) % (columns + 1)
                    let place: (UnitScope, UInt32) = row == rows ? column == columns ? (.global, .max) : (.output, column) : column == columns ? (.input, row) : (.global, row << 16 | column)
                    try settings.setParameter(0, place.0, place.1, value)
                }
                return true
            case 3007:
                let place = Place(property: id, scope: scope, element: element)
                if try read() as UInt32 != 0 { isMetering.insert(place) } else { isMetering.remove(place); levels[place] = nil }
                return true
            case 3010:
                let values: (Float, Float, Float) = try read()
                var rule = settings.distance[Int(element)] ?? DistanceRule()
                (rule.reference, rule.maximum, rule.attenuation) = values
                settings.distance[Int(element)] = rule
                return true
            case 3013:
                guard let curve = DistanceRule.Curve(rawValue: try read()) else { throw UnitError.invalidValue }
                settings.distance[Int(element), default: DistanceRule()].curve = curve
                return true
            default: break
            }
            guard case .bytes(let bytes, let isWritable) = old, isWritable else {
                if case .writeOnly(let size) = old, given.count >= size, try setDeviceValue(id, scope, element, given) { return true }
                throw UnitError.notWritable
            }
            guard given.count >= bytes.count else { throw UnitError.invalidValue }
            if kind.isDevice, try setDeviceValue(id, scope, element, given) { return Array(given.prefix(bytes.count)) != bytes }
            // Those of a side are kept for it, and the rest for the whole unit.
            kept[Place(property: id, scope: scope, element: element)] = Array(given.prefix(bytes.count))
            return Array(given.prefix(bytes.count)) != bytes
        }
        if isChanged { change(id, scope, element) }
    }

    private func setFormat(_ format: StreamFormat, _ scope: UInt32, _ element: UInt32) throws -> Bool {
        let side = try side(scope, element)
        guard SampleLayout(format) != nil || kind == .converter || kind == .genericOutput else { throw UnitError.format }
        guard format.channels > 0 || !format.hasPlainSamples, format.channels <= 1024 else { throw UnitError.format }
        if kind.isDevice, element == 1 {
            guard side == .output else { throw UnitError.notWritable }
            defer { heardFormat = format }
            return format != heardFormat
        }
        // The device decides about its own side.
        guard !(kind.isDevice && side != .input) else { throw UnitError.notWritable }
        guard !isInitialized || (kind == .varispeed || kind.isMixer && side != .input) == false else { throw UnitError.notWritable }
        if side == .input {
            defer { settings.setFormat(format, input: Int(element)) }
            return format != settings.inputs[Int(element)].format
        }
        defer { settings.output.format = format }
        return format != settings.output.format
    }
    private func connect(_ connection: AudioUnitConnection, _ element: UInt32) throws -> Bool {
        guard connection.destInputNumber < settings.inputs.count else { throw UnitError.invalidElement }
        let input = Int(connection.destInputNumber)
        guard let handle = connection.sourceAudioUnit else {
            sources[input] = nil
            return true
        }
        let source = try instance(handle), size = UInt32(MemoryLayout<AudioStreamBasicDescription>.size)
        var format = AudioStreamBasicDescription(), room = size
        try source.property(8, 2, connection.sourceOutputNumber, &format, &room)
        sources[input] = .unit(.init(source), output: connection.sourceOutputNumber)
        if StreamFormat(format) != settings.inputs[input].format {
            settings.setFormat(StreamFormat(format), input: input)
            change(8, 1, connection.destInputNumber)
        }
        return true
    }

    private func describe(_ info: ParameterInfo) -> AudioUnitParameterInfo {
        var out = AudioUnitParameterInfo()
        withUnsafeMutableBytes(of: &out.name) { $0.copyBytes(from: info.name.utf8.prefix(51)) }
        let name = names[info.name] ?? info.name as CFString
        names[info.name] = name
        out.cfNameString = .passUnretained(name)
        out.unit = AudioUnitParameterUnit(rawValue: info.unit.rawValue)!
        (out.minValue, out.maxValue, out.defaultValue) = (info.range.lowerBound, info.range.upperBound, info.initial)
        out.flags = AudioUnitParameterOptions(rawValue: info.flags)
        return out
    }

    /// Who made the unit and the values of its parameters, as a property list that can be kept and set again.
    private var classInfo: [String: Any] {
        var data: [UInt8] = []
        func add(_ value: UInt32) { data += (0..<4).map { UInt8(truncatingIfNeeded: value >> (24 - 8 * $0)) } }
        for scope in [UnitScope.global, .input, .output] {
            for element in 0..<UInt32(scope == .input ? settings.inputs.count : 1) {
                for info in kind.parameters(scope) {
                    guard let value = try? settings.parameter(info.id, scope, element), value != info.initial else { continue }
                    for word in [scope.rawValue, element, info.id, value.bitPattern] { add(word) }
                }
            }
        }
        let description = component.description
        return [kAUPresetVersionKey: 0, kAUPresetTypeKey: Int(description.componentType), kAUPresetSubtypeKey: Int(description.componentSubType),
                kAUPresetManufacturerKey: Int(description.componentManufacturer), kAUPresetNameKey: preset.name as String, kAUPresetDataKey: Data(data)]
    }
    private func setClassInfo(_ value: CFTypeRef) throws {
        guard let info = value as? [String: Any], info[kAUPresetSubtypeKey] as? Int == Int(component.description.componentSubType) else { throw UnitError.invalidValue }
        if let name = info[kAUPresetNameKey] as? String { preset = (-1, name as CFString) }
        let bytes = [UInt8](info[kAUPresetDataKey] as? Data ?? Data()), words = stride(from: 0, to: bytes.count & ~15, by: 4).map { at in
            bytes[at..<at + 4].reduce(UInt32(0)) { $0 << 8 | UInt32($1) }
        }
        for at in stride(from: 0, to: words.count, by: 4) {
            guard let scope = UnitScope(rawValue: words[at]) else { continue }
            try? settings.setParameter(words[at + 2], scope, words[at + 1], Float(bitPattern: words[at + 3]))
        }
    }

    // MARK: Parameters

    override func parameter(_ id: UInt32, _ scope: UInt32, _ element: UInt32) throws -> Float {
        try lock.withLock {
            guard scope < 4 else { throw UnitError.invalidScope }
            guard let side = UnitScope(rawValue: scope) else { throw UnitError.invalidElement }
            // Four thousands of numbers are for the levels: before and after the unit's own loudness, the average and the peak of each channel.
            if kind.isMixer, !kind.isSpatial, (1000..<5000).contains(id) {
                let place = Place(property: id / 3000, scope: scope, element: element), channel = Int(id % 1000)
                guard let level = levels[place], channel < level.count else { return -160 }
                return id / 1000 % 2 == 1 ? level[channel].average : level[channel].peak
            }
            return try settings.parameter(id, side, element)
        }
    }
    override func setParameter(_ id: UInt32, _ scope: UInt32, _ element: UInt32, _ value: Float, _ offset: UInt32) throws {
        try lock.withLock {
            guard scope < 4 else { throw UnitError.invalidScope }
            guard let side = UnitScope(rawValue: scope) else { throw UnitError.invalidElement }
            try settings.setParameter(id, side, element, value)
        }
        if kind == .instrument { soundLock.withLock { (instrument.tuning, instrument.gain) = lock.withLock { ((try? settings.parameter(0, .global, 0)) ?? 0, (try? settings.parameter(1, .global, 0)) ?? 0) } } }
    }
    override func schedule(_ events: UnsafePointer<AudioUnitParameterEvent>, _ count: UInt32) throws {
        for index in 0..<Int(count) {
            let event = events[index]
            guard event.eventType == .parameterEvent_Immediate || event.eventType == .parameterEvent_Ramped else { throw AudioError.parameter }
            // A change is always spread over a slice, so that a ramp only has to reach its end.
            let isRamp = event.eventType == .parameterEvent_Ramped
            try setParameter(event.parameter, event.scope, event.element, isRamp ? event.eventValues.ramp.endValue : event.eventValues.immediate.value, 0)
        }
    }
    override func midi(_ status: UInt32, _ first: UInt32, _ second: UInt32, _ offset: UInt32) throws {
        guard kind == .instrument else { throw AudioError.unimplemented }
        if let message = InstrumentMessage(status: UInt8(truncatingIfNeeded: status), UInt8(truncatingIfNeeded: first), UInt8(truncatingIfNeeded: second)) { soundLock.withLock { instrument.send(message, after: Int(offset)) } }
    }

    // MARK: Sound

    override func addNotification(_ function: @escaping AURenderCallback, _ context: UnsafeMutableRawPointer?) throws {
        lock.withLock { notifications.append(Notification(function: function, context: context)) }
    }
    override func removeNotification(_ function: @escaping AURenderCallback, _ context: UnsafeMutableRawPointer?) throws {
        lock.withLock { notifications.removeAll { unsafeBitCast($0.function, to: Int.self) == unsafeBitCast(function, to: Int.self) && $0.context == context } }
    }
    private func notify(_ flags: AudioUnitRenderActionFlags, _ time: UnsafePointer<AudioTimeStamp>, _ bus: UInt32, _ frames: UInt32, _ list: UnsafeMutablePointer<AudioBufferList>) {
        for notification in lock.withLock({ notifications }) {
            var flags = flags
            _ = call(notification.function, notification.context, &flags, time, bus, frames, list)
        }
    }

    override func render(_ flags: UnsafeMutablePointer<AudioUnitRenderActionFlags>?, _ time: UnsafePointer<AudioTimeStamp>, _ bus: UInt32, _ frames: UInt32,
                         _ list: UnsafeMutablePointer<AudioBufferList>) -> OSStatus {
        let status = soundLock.withLock { () -> OSStatus in
            let (isInitialized, settings, maximum) = lock.withLock { (isInitialized, self.settings, maximumFrames) }
            guard isInitialized else { return UnitError.uninitialized.status }
            if bus == 1, hasMicrophone, hears { return AudioToolbox.status { try take(frames, Buffers(list)) } }
            guard bus == 0 else { return UnitError.invalidElement.status }
            guard frames <= maximum else {
                notify([.unitRenderAction_PostRender, .unitRenderAction_PostRenderError], time, bus, frames, list)
                return UnitError.tooManyFrames.status
            }
            let buffers = Buffers(list), format = settings.output.format
            guard prepare(buffers, format, Int(frames)) else { return AudioError.parameter.status }
            notify((flags?.pointee ?? []).union(.unitRenderAction_PreRender), time, bus, frames, list)
            let start = mach_absolute_time()
            // QUIRK: a mixer or a varispeed doesn't ask its sources again for a moment that it had already, so that several units can have its
            // sound. Seen in how often a callback is called, on macOS 27.0. Pinned by testMixers.
            let isShared = kind.isMixer || kind == .varispeed || kind == .instrument
            if isShared, let last, time.pointee.mFlags.contains(.sampleTimeValid), last.time == time.pointee.mSampleTime, last.frames == frames, last.sound.format == format {
                copy(last.sound.buffers, buffers)
                if last.isSilent { flags?.pointee.insert(.unitRenderAction_OutputIsSilence) }
                notify([.unitRenderAction_PostRender, last.isSilent ? .unitRenderAction_OutputIsSilence : []], time, bus, frames, list)
                return last.status
            }
            var isSilent = false
            let status = make(settings, buffers, time, frames, &isSilent)
            if isSilent { flags?.pointee.insert(.unitRenderAction_OutputIsSilence) } else { flags?.pointee.remove(.unitRenderAction_OutputIsSilence) }
            if isShared, time.pointee.mFlags.contains(.sampleTimeValid) {
                let sound = last.flatMap { $0.sound.format == format && $0.sound.capacity >= Int(frames) ? $0.sound : nil } ?? SoundBuffers(format, frames: Int(max(frames, maximum)))
                sound.buffers.setSize(Int(frames) * Int(format.bytesPerFrame))
                copy(buffers, sound.buffers)
                last = (time.pointee.mSampleTime, frames, status, isSilent, sound)
            }
            var done: AudioUnitRenderActionFlags = [.unitRenderAction_PostRender]
            if isSilent { done.insert(.unitRenderAction_OutputIsSilence) }
            if status != noErr { done.insert(.unitRenderAction_PostRenderError) }
            notify(done, time, bus, frames, list)
            let slice = Double(frames) / max(format.sampleRate, 1)
            load = load * 0.9 + 0.1 * Float(HostClock.seconds(mach_absolute_time() &- start) / max(slice, 1e-9))
            return status
        }
        if status != noErr { lock.withLock { if lastError == noErr { lastError = status } } }
        return status
    }
    /// Sees to it that there is room for the frames: a buffer without memory gets the unit's own.
    private func prepare(_ buffers: Buffers, _ format: StreamFormat, _ frames: Int) -> Bool {
        let size = frames * Int(format.bytesPerFrame)
        guard buffers.count >= format.blocks else { return false }
        for block in 0..<format.blocks {
            if buffers[block].mData == nil {
                if own == nil || own!.format != format || own!.capacity < frames { own = SoundBuffers(format, frames: max(frames, Int(maximumFrames))) }
                buffers[block].mData = own!.buffers[block].mData
                buffers[block].mNumberChannels = format.isInterleaved ? format.channels : 1
            } else if Int(buffers[block].mDataByteSize) < size { return false }
            buffers[block].mDataByteSize = UInt32(size)
        }
        return true
    }
    private func copy(_ from: Buffers, _ to: Buffers) {
        for index in 0..<min(from.count, to.count) {
            guard let source = from[index].mData, let target = to[index].mData, source != target else { continue }
            target.copyMemory(from: source, byteCount: Int(min(from[index].mDataByteSize, to[index].mDataByteSize)))
        }
    }

    private func make(_ settings: UnitSettings, _ buffers: Buffers, _ time: UnsafePointer<AudioTimeStamp>, _ frames: UInt32, _ isSilent: inout Bool) -> OSStatus {
        let format = settings.output.format
        if kind == .instrument {
            buffers.write(instrument.render(Int(frames), channels: Int(format.channels), rate: format.sampleRate), format)
            return noErr
        }
        let sources = lock.withLock { self.sources }
        if !kind.isMixer {
            guard let source = sources[0] else { return UnitError.noConnection.status }
            // Nothing has to be done to sound that is as it should be.
            if settings.inputs[0].format == format, settings.step(0) == 1, settings.gains(0)[0][0] == 1 {
                return pull(source, 0, time, frames, time.pointee.mSampleTime, buffers, &isSilent)
            }
        }
        var failure = noErr
        var meters: [Place: [Level]] = [:]
        let (samples, isQuiet) = mixer.mix(settings, frames: Int(frames), at: time.pointee.mSampleTime) { input, count, at in
            guard let source = sources[input], count > 0 else { return nil }
            let format = settings.inputs[input].format
            if pulled[input] == nil || pulled[input]!.format != format || pulled[input]!.capacity < count { pulled[input] = SoundBuffers(format, frames: max(count, Int(maximumFrames))) }
            let room = pulled[input]!
            room.restore(count)
            var isEmpty = false
            let status = pull(source, UInt32(input), time, UInt32(count), at, room.buffers, &isEmpty)
            if status != noErr, failure == noErr { failure = status }
            guard status == noErr, !isEmpty, let samples = room.buffers.samples(format, frames: count) else { return nil }
            if isMetering.contains(Place(property: 3007, scope: 1, element: UInt32(input))) {
                let gains = settings.gains(input)
                meters[Place(property: 0, scope: 1, element: UInt32(input))] = samples.map { Level($0) }
                meters[Place(property: 1, scope: 1, element: UInt32(input))] = samples.enumerated().map { Level($1, gain: Double(gains[$0].max() ?? 0)) }
            }
            return samples.map { $0.count < count ? $0 + [Double](repeating: 0, count: count - $0.count) : $0 }
        }
        // A mixer goes on without an input that fails.
        if failure != noErr, !kind.isMixer { return failure }
        if isMetering.contains(Place(property: 3007, scope: 2, element: 0)) {
            for stage in UInt32(0)...1 { meters[Place(property: stage, scope: 2, element: 0)] = samples.map { Level($0) } }
        }
        lock.withLock { levels = meters }
        isSilent = isQuiet
        buffers.write(samples, format)
        return noErr
    }
    private func pull(_ source: Source, _ input: UInt32, _ base: UnsafePointer<AudioTimeStamp>, _ frames: UInt32, _ at: Double, _ buffers: Buffers, _ isSilent: inout Bool) -> OSStatus {
        var flags = AudioUnitRenderActionFlags(), time = base.pointee
        time.mSampleTime = at
        defer { isSilent = flags.contains(.unitRenderAction_OutputIsSilence) }
        switch source {
        case .callback(let function, let context): return call(function, context, &flags, &time, input, frames, buffers.list)
        case .unit(let reference, let output):
            guard let unit = reference.unit else { return UnitError.noConnection.status }
            return unit.render(&flags, &time, output, frames, buffers.list)
        }
    }

    // MARK: Devices

    private func currentDevice(isInput: Bool) -> SoundDevice? {
        if kind == .deviceOutput, let device { return device }
        return SoundDevice.usual(isInput: isInput, isAlert: kind == .systemOutput)
    }
    private func deviceValue(_ id: UInt32, _ scope: UInt32, _ element: UInt32) throws -> Value? {
        switch id {
        case 2000: return .bytes(raw((device ?? currentDevice(isInput: false))?.id ?? 0), isWritable: true)
        case 2001:
            guard scope == 0 else { throw UnitError.invalidProperty }
            return .bytes(raw(UInt32(isRunning ? 1 : 0)), isWritable: false)
        case 2002:
            guard try side(scope, element) != .global, let map = kept[Place(property: id, scope: scope, element: element)] else { throw UnitError.notInUse }
            return .bytes(map, isWritable: true)
        case 2003 where hasMicrophone, 2006:
            let side = try side(scope, element)
            guard side != .global else { throw UnitError.invalidElement }
            let isOn = id == 2003 ? element == 1 ? hears : plays : side == .output && element == 0
            return .bytes(raw(UInt32(isOn ? 1 : 0)), isWritable: true)
        case 2004: return .writeOnly(MemoryLayout<AudioOutputUnitStartAtTimeParams>.size)
        case 2005 where hasMicrophone: return .writeOnly(MemoryLayout<AURenderCallbackStruct>.size)
        case 0x2020_2020...:
            // What isn't the unit's own is the device's.
            guard let device = currentDevice(isInput: scope == 1) else { throw UnitError.invalidProperty }
            return .bytes(try device.bytes(id, isInput: scope == 0 ? nil : scope == 1), isWritable: true)
        default: return nil
        }
    }
    private func setDeviceValue(_ id: UInt32, _ scope: UInt32, _ element: UInt32, _ given: [UInt8]) throws -> Bool {
        switch id {
        case 2000:
            let wasRunning = isRunning
            if wasRunning { try stop() }
            let wanted: UInt32 = try plain(given)
            device = SoundDevice.find(wanted) ?? currentDevice(isInput: false)
            if isInitialized, let format = device?.format(isInput: false) { settings.output.format = format }
            if wasRunning { try start() }
        case 2003:
            guard !isInitialized else { throw UnitError.initialized }
            let isOn = try plain(given) as UInt32 != 0
            if element == 1 { hears = isOn } else { plays = isOn }
        case 2004: break
        case 2005: inputCallback = try plain(given)
        case 0x2020_2020...:
            guard let device = currentDevice(isInput: scope == 1) else { throw UnitError.invalidProperty }
            try device.set(id, isInput: scope == 0 ? nil : scope == 1, given)
        default: return false
        }
        return true
    }

    override func start() throws {
        guard kind.isOutput else { throw AudioError.unimplemented }
        guard kind.isDevice, !lock.withLock({ isRunning }) else { return }
        guard lock.withLock({ isInitialized }) else { throw UnitError.uninitialized }
        var made: [DeviceLink] = []
        // What is heard comes first, so that it can be played in the same moment.
        if hears, let device = currentDevice(isInput: true), let format = device.format(isInput: true) {
            made.append(try DeviceLink(device, isInput: true, format) { [weak self] list, time in self?.hear(list, format, time) })
        }
        if plays, let device = currentDevice(isInput: false) {
            let format = settings.output.format
            made.append(try DeviceLink(device, isInput: false, format) { [weak self] list, time in self?.play(list, format, time) })
        }
        lock.withLock { (links, isRunning) = (made, true) }
        change(2001, 0, 0)
    }
    override func stop() throws {
        guard kind.isOutput else { throw AudioError.unimplemented }
        guard kind.isDevice, lock.withLock({ isRunning }) else { return }
        let links = lock.withLock { () -> [DeviceLink] in
            defer { (self.links, isRunning) = ([], false) }
            return self.links
        }
        for link in links { link.stop() }
        change(2001, 0, 0)
    }

    /// Fills the buffers of a device, in as many slices as it takes.
    private func play(_ list: UnsafeMutablePointer<AudioBufferList>, _ format: StreamFormat, _ time: UnsafePointer<AudioTimeStamp>) {
        let whole = Buffers(list), frames = whole.frames(of: format), part = Buffers.allocate(whole.count)
        defer { part.free() }
        var done = 0, moment = time.pointee
        while done < frames {
            let count = min(frames - done, Int(maximumFrames)), offset = done * Int(format.bytesPerFrame)
            guard count > 0 else { break }
            for index in 0..<whole.count {
                part[index] = whole[index]
                part[index].mData = whole[index].mData.map { $0 + offset }
                part[index].mDataByteSize = UInt32(count * Int(format.bytesPerFrame))
            }
            var flags = AudioUnitRenderActionFlags()
            let status = render(&flags, &moment, 0, UInt32(count), part.list)
            for index in 0..<whole.count {
                guard let target = whole[index].mData.map({ $0 + offset }) else { continue }
                if status != noErr || flags.contains(.unitRenderAction_OutputIsSilence) {
                    memset(target, 0, count * Int(format.bytesPerFrame))
                } else if let source = part[index].mData, source != target { target.copyMemory(from: source, byteCount: count * Int(format.bytesPerFrame)) }
            }
            moment.mSampleTime += Double(count)
            moment.mFlags.remove(.hostTimeValid)
            done += count
        }
    }
    private func hear(_ list: UnsafeMutablePointer<AudioBufferList>, _ format: StreamFormat, _ time: UnsafePointer<AudioTimeStamp>) {
        let buffers = Buffers(list)
        guard let samples = buffers.samples(format, frames: buffers.frames(of: format)) else { return }
        let (wanted, callback) = lock.withLock { (heardFormat, inputCallback) }
        let frames = heard.add(samples, format, as: wanted)
        guard let callback, let function = callback.inputProc, frames > 0 else { return }
        var flags = AudioUnitRenderActionFlags(), moment = time.pointee
        // There is no sound to look at yet: the callback renders it from the second element.
        typealias Function = @convention(c) (UnsafeMutableRawPointer?, UnsafeMutablePointer<AudioUnitRenderActionFlags>, UnsafePointer<AudioTimeStamp>, UInt32, UInt32, UnsafeMutablePointer<AudioBufferList>?) -> OSStatus
        _ = unsafeBitCast(function, to: Function.self)(callback.inputProcRefCon, &flags, &moment, 1, UInt32(frames), nil)
    }
    private func take(_ frames: UInt32, _ buffers: Buffers) throws {
        let format = lock.withLock { heardFormat }
        guard prepare(buffers, format, Int(frames)) else { throw AudioError.parameter }
        buffers.write(heard.take(Int(frames), channels: Int(format.channels)), format)
    }
}

/// Calls a function that makes sound. Its context may be null, whatever its type says.
func call(_ function: AURenderCallback, _ context: UnsafeMutableRawPointer?, _ flags: UnsafeMutablePointer<AudioUnitRenderActionFlags>, _ time: UnsafePointer<AudioTimeStamp>,
          _ bus: UInt32, _ frames: UInt32, _ list: UnsafeMutablePointer<AudioBufferList>?) -> OSStatus {
    typealias Function = @convention(c) (UnsafeMutableRawPointer?, UnsafeMutablePointer<AudioUnitRenderActionFlags>, UnsafePointer<AudioTimeStamp>, UInt32, UInt32, UnsafeMutablePointer<AudioBufferList>?) -> OSStatus
    return unsafeBitCast(function, to: Function.self)(context, flags, time, bus, frames, list)
}

/// What a device heard and nobody took yet: at most a second of it, at the rate it is wanted in.
final class HeardSound: @unchecked Sendable {
    private let lock = NSLock()
    private var held: [[Double]] = [], resampler: Resampler?, formats: (StreamFormat, StreamFormat)?
    /// Adds some, and says how much there is for whoever takes it.
    func add(_ samples: [[Double]], _ format: StreamFormat, as wanted: StreamFormat) -> Int {
        lock.withLock {
            if formats == nil || formats! != (format, wanted) {
                formats = (format, wanted)
                resampler = Resampler(channels: samples.count, step: wanted.sampleRate > 0 && format.sampleRate > 0 ? format.sampleRate / wanted.sampleRate : 1)
                held = silence(samples.count, 0)
            }
            resampler!.push(samples)
            let more = resampler!.pull(.max), limit = Int(max(wanted.sampleRate, 8000))
            for channel in held.indices { held[channel] = Array((held[channel] + more[channel]).suffix(limit)) }
            return held.first?.count ?? 0
        }
    }
    /// The next frames. What didn't come yet is silent; one channel is heard in all that are wanted.
    func take(_ frames: Int, channels: Int) -> [[Double]] {
        lock.withLock {
            let count = min(frames, held.first?.count ?? 0)
            let taken = held.map { Array($0.prefix(count)) + [Double](repeating: 0, count: frames - count) }
            for channel in held.indices { held[channel].removeFirst(count) }
            return (0..<channels).map { $0 < taken.count ? taken[$0] : taken.count == 1 ? taken[0] : [Double](repeating: 0, count: frames) }
        }
    }
}

/// The clock that the times of the host count.
enum HostClock {
    private static let scale: Double = {
        var info = mach_timebase_info_data_t()
        mach_timebase_info(&info)
        return Double(info.numer) / Double(info.denom) / 1e9
    }()
    static func seconds(_ ticks: UInt64) -> Double { Double(ticks) * scale }
    static func ticks(_ seconds: Double) -> UInt64 { seconds > 0 ? UInt64(seconds / scale) : 0 }
    static var now: UInt64 { mach_absolute_time() }
}

// MARK: The functions

@_cdecl("AudioUnitInitialize") public func initialize(_ unit: AudioUnit?) -> OSStatus { status { try instance(unit).initialize() } }
@_cdecl("AudioUnitUninitialize") public func uninitialize(_ unit: AudioUnit?) -> OSStatus { status { try instance(unit).uninitialize() } }
@_cdecl("AudioUnitReset") public func reset(_ unit: AudioUnit?, _ scope: UInt32, _ element: UInt32) -> OSStatus { status { try instance(unit).reset(scope, element) } }

@_cdecl("AudioUnitGetPropertyInfo")
public func unitPropertyInfo(_ unit: AudioUnit?, _ id: UInt32, _ scope: UInt32, _ element: UInt32, _ size: UnsafeMutablePointer<UInt32>?, _ isWritable: UnsafeMutablePointer<DarwinBoolean>?) -> OSStatus {
    status {
        let info = try instance(unit).propertyInfo(id, scope, element)
        size?.pointee = info.size
        isWritable?.pointee = DarwinBoolean(info.isWritable)
    }
}
@_cdecl("AudioUnitGetProperty")
public func unitProperty(_ unit: AudioUnit?, _ id: UInt32, _ scope: UInt32, _ element: UInt32, _ data: UnsafeMutableRawPointer?, _ size: UnsafeMutablePointer<UInt32>?) -> OSStatus {
    status {
        let unit = try instance(unit)
        guard let size else { throw AudioError.parameter }
        guard let data else {
            size.pointee = try unit.propertyInfo(id, scope, element).size
            return
        }
        try unit.property(id, scope, element, data, size)
    }
}
@_cdecl("AudioUnitSetProperty")
public func setUnitProperty(_ unit: AudioUnit?, _ id: UInt32, _ scope: UInt32, _ element: UInt32, _ data: UnsafeRawPointer?, _ size: UInt32) -> OSStatus {
    status { try instance(unit).setProperty(id, scope, element, data, size) }
}
@_cdecl("AudioUnitAddPropertyListener")
public func addListener(_ unit: AudioUnit?, _ id: UInt32, _ function: AudioUnitPropertyListenerProc?, _ context: UnsafeMutableRawPointer?) -> OSStatus {
    status {
        guard let function else { throw AudioError.parameter }
        try instance(unit).addListener(id, function, context)
    }
}
@_cdecl("AudioUnitRemovePropertyListenerWithUserData")
public func removeListener(_ unit: AudioUnit?, _ id: UInt32, _ function: AudioUnitPropertyListenerProc?, _ context: UnsafeMutableRawPointer?) -> OSStatus {
    status {
        guard let function else { throw AudioError.parameter }
        try instance(unit).removeListener(id, function, context)
    }
}
@_cdecl("AudioUnitAddRenderNotify")
public func addNotification(_ unit: AudioUnit?, _ function: AURenderCallback?, _ context: UnsafeMutableRawPointer?) -> OSStatus {
    status {
        guard let function else { throw AudioError.parameter }
        try instance(unit).addNotification(function, context)
    }
}
@_cdecl("AudioUnitRemoveRenderNotify")
public func removeNotification(_ unit: AudioUnit?, _ function: AURenderCallback?, _ context: UnsafeMutableRawPointer?) -> OSStatus {
    status {
        guard let function else { throw AudioError.parameter }
        try instance(unit).removeNotification(function, context)
    }
}
@_cdecl("AudioUnitGetParameter")
public func unitParameter(_ unit: AudioUnit?, _ id: UInt32, _ scope: UInt32, _ element: UInt32, _ value: UnsafeMutablePointer<Float>?) -> OSStatus {
    status {
        let unit = try instance(unit)
        guard let value else { throw AudioError.parameter }
        value.pointee = try unit.parameter(id, scope, element)
    }
}
@_cdecl("AudioUnitSetParameter")
public func setUnitParameter(_ unit: AudioUnit?, _ id: UInt32, _ scope: UInt32, _ element: UInt32, _ value: Float, _ offset: UInt32) -> OSStatus {
    status { try instance(unit).setParameter(id, scope, element, value, offset) }
}
@_cdecl("AudioUnitScheduleParameters")
public func scheduleParameters(_ unit: AudioUnit?, _ events: UnsafePointer<AudioUnitParameterEvent>?, _ count: UInt32) -> OSStatus {
    status {
        guard let events else { throw AudioError.parameter }
        try instance(unit).schedule(events, count)
    }
}
@_cdecl("AudioUnitRender")
public func render(_ unit: AudioUnit?, _ flags: UnsafeMutablePointer<AudioUnitRenderActionFlags>?, _ time: UnsafePointer<AudioTimeStamp>?, _ bus: UInt32, _ frames: UInt32,
                   _ list: UnsafeMutablePointer<AudioBufferList>?) -> OSStatus {
    guard let time, let list, let unit = try? instance(unit) else { return AudioError.parameter.status }
    return unit.render(flags, time, bus, frames, list)
}
@_cdecl("AudioOutputUnitStart") public func startOutput(_ unit: AudioUnit?) -> OSStatus { status { try instance(unit).start() } }
@_cdecl("AudioOutputUnitStop") public func stopOutput(_ unit: AudioUnit?) -> OSStatus { status { try instance(unit).stop() } }
@_cdecl("MusicDeviceMIDIEvent")
public func sendMIDI(_ unit: AudioUnit?, _ message: UInt32, _ first: UInt32, _ second: UInt32, _ offset: UInt32) -> OSStatus {
    status { try instance(unit).midi(message, first, second, offset) }
}
