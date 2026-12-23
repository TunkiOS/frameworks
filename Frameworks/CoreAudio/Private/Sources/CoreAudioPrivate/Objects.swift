/// Which part of an object a property is about.
public struct PropertyAddress: Hashable, Sendable {
    public var selector: FourCharacterCode, scope: FourCharacterCode, element: UInt32
    public init(_ selector: FourCharacterCode, scope: FourCharacterCode = "glob", element: UInt32 = 0) {
        (self.selector, self.scope, self.element) = (selector, scope, element)
    }
    /// Whether something that listens at this address hears of a change of a property. A change is of the whole object.
    public func covers(_ change: FourCharacterCode) -> Bool { selector == change || selector == "****" }
}

/// A property that changed.
public struct PropertyChange: Hashable, Sendable {
    public var object: UInt32, selector: FourCharacterCode
    public init(_ object: UInt32, _ selector: FourCharacterCode) { (self.object, self.selector) = (object, selector) }
}

/// A device that plays or records.
public struct DeviceState: Equatable, Sendable {
    public let id: UInt32, isInput: Bool
    public var format: SoundFormat
    /// How many frames there are to a cycle.
    public var frames = 512
    /// The delay behind the device, in frames.
    public var latency = 0
    public var isRunning = false
    /// The process that has the device to itself, or -1.
    public var owner: Int32 = -1
    var cycleUsage: Float = 1, isStreamActive: UInt32 = 1
    public let rates: [Double]

    public init(id: UInt32, isInput: Bool, format: SoundFormat, latency: Int = 0) {
        (self.id, self.isInput, self.format, self.latency) = (id, isInput, format, latency)
        rates = Set([44100, 48000, format.rate]).sorted()
    }
    /// Each device has one stream.
    public var stream: UInt32 { id + 1 }
    var formats: [SoundFormat] { rates.reversed().map { SoundFormat(rate: $0, channels: format.channels) } }
    var name: String { isInput ? "Audio Input" : "Audio Output" }
    var uid: String { isInput ? "org.tunki.audio.input" : "org.tunki.audio.output" }
}

/// The audio objects of the machine: the system object, up to two devices with a stream each, and this process.
public struct Hardware: Sendable {
    public static let system: UInt32 = 1, output: UInt32 = 2, input: UInt32 = 4, process: UInt32 = 6
    static let frameRange = 64...4096
    public private(set) var devices: [UInt32: DeviceState]
    private let pid: Int32, bundle: String?
    /// The properties of the system object that hold a number a program can change, and nothing here acts on.
    private var switches: [FourCharacterCode: UInt32] = ["stmo": 0, "euid": 0, "pmin": 0, "pmut": 1, "slep": 0, "unld": 0, "hogr": 1, "powh": 0]
    private var runLoop: UInt = 0

    public init(output: SoundFormat, input: SoundFormat?, latency: Int = 0, pid: Int32, bundle: String?) {
        (self.pid, self.bundle) = (pid, bundle)
        devices = [Self.output: DeviceState(id: Self.output, isInput: false, format: output, latency: latency)]
        if let input { devices[Self.input] = DeviceState(id: Self.input, isInput: true, format: input) }
    }

    public enum Kind: Sendable { case system, device, stream, process }
    public func kind(_ object: UInt32) -> Kind? {
        switch object {
        case Self.system: return .system
        case Self.process: return .process
        default: return devices[object] != nil ? .device : devices[object &- 1] != nil ? .stream : nil
        }
    }
    private var sortedDevices: [UInt32] { devices.keys.sorted() }
    private var defaultInput: UInt32 { devices[Self.input] == nil ? 0 : Self.input }

    // MARK: Reading

    /// The value of a property and whether it can be set. The qualifier says which one of several is meant.
    public func property(_ object: UInt32, _ address: PropertyAddress, qualifier: [UInt8] = []) throws -> (value: PropertyValue, isSettable: Bool) {
        guard let kind = kind(object) else { throw HardwareError.badObject }
        if address.selector == "ownd" { return (.objects(owned(by: object, kind, classes: numbers(qualifier) ?? [])), false) }
        if let common = common(object, kind, address.selector) { return (common, false) }
        let found: (PropertyValue, Bool)?
        switch kind {
        case .system: found = systemProperty(address.selector)
        case .device: found = deviceProperty(devices[object]!, address)
        case .stream: found = streamProperty(devices[object - 1]!, address.selector)
        case .process: found = processProperty(address.selector).map { ($0, false) }
        }
        guard let found else { throw HardwareError.unknownProperty }
        return found
    }

    private func common(_ object: UInt32, _ kind: Kind, _ selector: FourCharacterCode) -> PropertyValue? {
        let names: (class: FourCharacterCode, owner: UInt32)
        switch kind {
        case .system: names = ("asys", 0)
        case .device: names = ("adev", Self.system)
        case .stream: names = ("astr", object - 1)
        case .process: names = ("clnt", Self.system)
        }
        switch selector {
        case "clas": return .word(names.class.rawValue)
        // QUIRK: the system object has no base class, as on macOS 27.0; `Tests/main.m` asks for it.
        case "bcls": return kind == .system ? nil : .word(("aobj" as FourCharacterCode).rawValue)
        case "stdv": return .word(names.owner)
        case "oplg": return .text("com.apple.audio.CoreAudio")
        default: return nil
        }
    }
    /// What an object owns, of the classes asked for. All, if none are.
    private func owned(by object: UInt32, _ kind: Kind, classes: [UInt32]) -> [UInt32] {
        let all: [(UInt32, FourCharacterCode)]
        switch kind {
        case .system: all = sortedDevices.map { ($0, "adev") } + [(Self.process, "clnt")]
        case .device: all = [(object + 1, "astr")]
        case .stream, .process: all = []
        }
        return all.filter { classes.isEmpty || classes.contains($0.1.rawValue) || classes.contains(("aobj" as FourCharacterCode).rawValue) }.map(\.0)
    }

    private func systemProperty(_ selector: FourCharacterCode) -> (PropertyValue, Bool)? {
        if let value = switches[selector] { return (.word(value), true) }
        switch selector {
        case "dev#": return (.objects(sortedDevices), false)
        case "dOut", "sOut": return (.word(Self.output), true)
        case "dIn ": return (.word(defaultInput), true)
        case "prs#": return (.objects([Self.process]), false)
        case "plg#", "tmg#", "box#", "clk#", "tps#": return (.objects([]), false)
        // What these find is asked for with a qualifier: see `find`.
        case "uidd", "bidp", "tmbi", "uidb", "uidc", "id2p", "uidt": return (.word(0), false)
        case "duid", "pibi": return (.translation, false)
        case "main", "mast", "user": return (.word(1), false)
        case "inot": return (.word(0), false)
        case "rnlp": return (.pointer(runLoop), true)
        default: return nil
        }
    }

    /// The channels of a scope of a device: none for playing on a device that records.
    private func streams(_ device: DeviceState, _ scope: FourCharacterCode) -> [SoundFormat] {
        switch scope {
        case "inpt": return device.isInput ? [device.format] : []
        case "outp": return device.isInput ? [] : [device.format]
        default: return [device.format]
        }
    }
    private func deviceProperty(_ device: DeviceState, _ address: PropertyAddress) -> (PropertyValue, Bool)? {
        let has = !streams(device, address.scope).isEmpty
        switch address.selector {
        case "lnam": return (.text(device.name), false)
        case "name": return (.characters(device.name), false)
        case "lmak": return (.text("Tunki"), false)
        case "makr": return (.characters("Tunki"), false)
        case "uid ": return (.text(device.uid), false)
        case "muid": return (.text(device.uid + ".model"), false)
        case "tran": return (.word(("bltn" as FourCharacterCode).rawValue), false)
        case "akin": return (.objects([device.id]), false)
        case "clkd", "hidn", "over": return (.word(0), false)
        case "livn", "resc", "resf": return (.word(1), false)
        case "mix?": return (.word(1), false)
        case "goin", "gone": return (.word(device.isRunning ? 1 : 0), false)
        case "dflt": return (.word(has ? 1 : 0), false)
        case "sflt": return device.isInput || address.scope == "inpt" ? nil : (.word(1), false)
        case "ltnc": return (.word(has ? UInt32(device.latency) : 0), false)
        case "saft": return (.word(0), false)
        case "stm#": return (.objects(has ? [device.stream] : []), false)
        case "ctrl": return (.objects([]), false)
        case "nsrt": return (.number(device.format.rate), true)
        case "asrt": return (.number(device.format.rate), false)
        case "nsr#": return (.ranges(device.rates), false)
        case "fsiz": return (.word(UInt32(device.frames)), true)
        case "fsz#": return (.range(Double(Self.frameRange.lowerBound)...Double(Self.frameRange.upperBound)), false)
        case "bsiz": return has ? (.word(UInt32(device.frames * device.format.bytesPerFrame)), true) : nil
        case "bsz#":
            let size = Double(device.format.bytesPerFrame)
            return has ? (.range(Double(Self.frameRange.lowerBound) * size...Double(Self.frameRange.upperBound) * size), false) : nil
        case "slay": return (.buffers(streams(device, address.scope), frames: device.frames), false)
        case "dch2": return has ? (.pair(1, device.format.channels > 1 ? 2 : 1), false) : nil
        case "srnd": return has ? (.layout(channels: device.format.channels), false) : nil
        case "oink": return (.word(UInt32(bitPattern: device.owner)), true)
        case "ncyc": return (.fraction(device.cycleUsage), true)
        case "lcnn", "lccn": return has && address.element > 0 && address.element <= UInt32(device.format.channels) ? (.text("\(address.element)"), false) : nil
        default: return has ? formatProperty(device, address.selector) : nil
        }
    }
    private func formatProperty(_ device: DeviceState, _ selector: FourCharacterCode) -> (PropertyValue, Bool)? {
        switch selector {
        case "sfmt", "pft ": return (.format(device.format), true)
        case "sfm#", "pft#": return (.formats(device.formats), false)
        case "sfma", "pfta": return (.rangedFormats(device.formats), false)
        // These two are asked for with a format: see `match`.
        case "sfm?", "sfmm", "pft?", "pftm": return (.format(device.format), false)
        default: return nil
        }
    }
    private func streamProperty(_ device: DeviceState, _ selector: FourCharacterCode) -> (PropertyValue, Bool)? {
        switch selector {
        case "lnam": return (.text(device.name), false)
        case "lmak": return (.text("Tunki"), false)
        case "sact": return (.word(device.isStreamActive), true)
        case "sdir": return (.word(device.isInput ? 1 : 0), false)
        case "term": return (.word((device.isInput ? "micr" : "spkr" as FourCharacterCode).rawValue), false)
        case "schn": return (.word(1), false)
        case "ltnc": return (.word(0), false)
        default: return formatProperty(device, selector)
        }
    }
    private func processProperty(_ selector: FourCharacterCode) -> PropertyValue? {
        func isRunning(_ kinds: Bool...) -> PropertyValue { .word(devices.values.contains { $0.isRunning && kinds.contains($0.isInput) } ? 1 : 0) }
        switch selector {
        case "ppid": return .word(UInt32(bitPattern: pid))
        case "pbid": return .text(bundle ?? "")
        case "pdv#": return .objects(sortedDevices.filter { devices[$0]!.isRunning })
        case "pir?": return isRunning(true, false)
        case "piri": return isRunning(true)
        case "piro": return isRunning(false)
        default: return nil
        }
    }

    /// The object that a text names, for the properties of the system object that look one up. Zero if there is none.
    public func find(_ selector: FourCharacterCode, _ text: String) -> UInt32 {
        selector == "uidd" || selector == "duid" ? devices.values.first { $0.uid == text }?.id ?? 0 : 0
    }
    /// The object of a process. Only this one has one.
    public func find(process: Int32) -> UInt32 { process == pid ? Self.process : 0 }

    /// Answers the properties that take a format and say whether there is that one, or which is the nearest.
    public func match(_ object: UInt32, _ selector: FourCharacterCode, _ description: [UInt8]) throws -> SoundFormat {
        guard let device = devices[object] ?? devices[object &- 1] else { throw HardwareError.badObject }
        let wanted = SoundFormat(description: description)
        if let wanted, device.formats.contains(wanted) { return wanted }
        if selector == "sfm?" || selector == "pft?" { throw HardwareError.unsupportedFormat }
        let rate = number(description) ?? 0
        return SoundFormat(rate: device.rates.contains(rate) ? rate : device.format.rate, channels: device.format.channels)
    }

    // MARK: Changing

    /// Sets a property, and says what is different then.
    public mutating func set(_ object: UInt32, _ address: PropertyAddress, to data: [UInt8]) throws -> [PropertyChange] {
        let (old, isSettable) = try property(object, address)
        guard isSettable else { throw HardwareError.illegalOperation }
        guard data.count == old.bytes.count else { throw HardwareError.badSize }
        let selector = address.selector, word = numbers(data)![0]
        switch kind(object)! {
        case .system:
            switch selector {
            case "dOut", "sOut", "dIn ":
                // The device that is the default is the only one of its kind.
                guard word == numbers(old.bytes)![0] else { throw devices[word] == nil ? HardwareError.badDevice : HardwareError.illegalOperation }
                return []
            case "rnlp": runLoop = data.withUnsafeBytes { UInt($0.loadUnaligned(as: UInt64.self)) }
            default: switches[selector] = word
            }
        case .device, .stream:
            let id = devices[object] == nil ? object - 1 : object
            var device = devices[id]!
            switch selector {
            case "nsrt":
                guard device.rates.contains(number(data)!) else { throw HardwareError.unsupportedFormat }
                device.format.rate = number(data)!
            case "sfmt", "pft ":
                guard let format = SoundFormat(description: data), device.formats.contains(format) else { throw HardwareError.unsupportedFormat }
                device.format = format
            case "fsiz": device.frames = clamp(Int(word))
            case "bsiz": device.frames = clamp(Int(word) / device.format.bytesPerFrame)
            case "oink":
                guard device.owner == -1 || device.owner == pid else { throw HardwareError.illegalOperation }
                device.owner = device.owner == pid ? -1 : pid
            case "ncyc":
                let usage = Float(bitPattern: word)
                guard usage >= 0, usage <= 1 else { throw HardwareError.illegalOperation }
                device.cycleUsage = usage
            default: device.isStreamActive = word == 0 ? 0 : 1
            }
            return replace(device)
        case .process: throw HardwareError.illegalOperation
        }
        return try property(object, address).value == old ? [] : [PropertyChange(object, selector)]
    }
    private func clamp(_ frames: Int) -> Int { min(max(frames, Self.frameRange.lowerBound), Self.frameRange.upperBound) }

    private mutating func replace(_ device: DeviceState) -> [PropertyChange] {
        let old = devices.updateValue(device, forKey: device.id)!
        var changes: [PropertyChange] = []
        func add(_ object: UInt32, _ selectors: FourCharacterCode...) { changes += selectors.map { PropertyChange(object, $0) } }
        if old.format != device.format {
            add(device.id, "nsrt", "asrt", "sfmt", "pft ")
            add(device.stream, "sfmt", "pft ")
        }
        if old.frames != device.frames { add(device.id, "fsiz", "bsiz", "slay") }
        if old.owner != device.owner { add(device.id, "oink") }
        if old.cycleUsage != device.cycleUsage { add(device.id, "ncyc") }
        if old.isStreamActive != device.isStreamActive { add(device.stream, "sact") }
        if old.isRunning != device.isRunning {
            add(device.id, "goin", "gone")
            add(Self.process, "pir?", device.isInput ? "piri" : "piro", "pdv#")
        }
        return changes
    }
    /// Notes that a device started or stopped.
    public mutating func setRunning(_ id: UInt32, _ isRunning: Bool) -> [PropertyChange] {
        guard var device = devices[id] else { return [] }
        device.isRunning = isRunning
        return replace(device)
    }
}
