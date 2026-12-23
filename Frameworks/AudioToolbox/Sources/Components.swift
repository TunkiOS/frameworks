import AudioToolboxPrivate
import Foundation

/// An audio component: one of those that are always there, or one that the program registered.
final class ComponentObject: @unchecked Sendable {
    let description: AudioComponentDescription, name: String, version: UInt32
    let kind: UnitKind?, factory: AudioComponentFactoryFunction?

    init(_ kind: UnitKind) {
        let identity = kind.identity
        (self.kind, name, version, factory) = (kind, "Apple: " + identity.name, identity.version, nil)
        description = AudioComponentDescription(componentType: code(identity.type), componentSubType: code(identity.subtype), componentManufacturer: code("appl"), componentFlags: 2, componentFlagsMask: 0)
    }
    init(_ description: AudioComponentDescription, name: String, version: UInt32, factory: @escaping AudioComponentFactoryFunction) {
        (self.description, self.name, self.version, self.factory, kind) = (description, name, version, factory, nil)
    }
    var handle: AudioComponent { OpaquePointer(Unmanaged.passUnretained(self).toOpaque()) }

    /// Zeros in a description mean that anything will do.
    func matches(_ wanted: AudioComponentDescription) -> Bool {
        func fits(_ a: UInt32, _ b: UInt32) -> Bool { a == 0 || a == b }
        return fits(wanted.componentType, description.componentType) && fits(wanted.componentSubType, description.componentSubType)
            && fits(wanted.componentManufacturer, description.componentManufacturer)
            && description.componentFlags & wanted.componentFlagsMask == wanted.componentFlags & wanted.componentFlagsMask
    }
    func isSame(as other: AudioComponentDescription) -> Bool {
        description.componentType == other.componentType && description.componentSubType == other.componentSubType && description.componentManufacturer == other.componentManufacturer
    }
    func make() throws -> ComponentInstance {
        if let kind { return BuiltInUnit(self, kind) }
        return try PlugIn(making: self)
    }

    // They stay for as long as the program runs, which is why their references need not be counted.
    private static let lock = NSLock()
    nonisolated(unsafe) private static var known = UnitKind.allCases.map { ComponentObject($0) }
    static var all: [ComponentObject] { lock.withLock { known } }
    /// Of components that are described alike the newest comes first.
    static func add(_ component: ComponentObject) {
        lock.withLock {
            let place = known.firstIndex { $0.factory != nil && $0.isSame(as: component.description) && $0.version <= component.version }
            known.insert(component, at: place ?? known.count)
        }
    }
    static func find(_ handle: AudioComponent?, or error: AudioError = .parameter) throws -> ComponentObject {
        guard let handle, let found = all.first(where: { $0.handle == handle }) else { throw error }
        return found
    }
}

/// An audio unit, a codec or another thing made from a component. What it can't do is not implemented.
class ComponentInstance {
    let component: ComponentObject
    init(_ component: ComponentObject) { self.component = component }
    var handle: AudioComponentInstance { unsafeBitCast(Unmanaged.passUnretained(self).toOpaque(), to: AudioComponentInstance.self) }

    func close() -> OSStatus { noErr }
    func can(_ selector: Int16) -> Bool { false }
    func initialize() throws { throw AudioError.unimplemented }
    func uninitialize() throws { throw AudioError.unimplemented }
    func reset(_ scope: UInt32, _ element: UInt32) throws { throw AudioError.unimplemented }
    func propertyInfo(_ id: UInt32, _ scope: UInt32, _ element: UInt32) throws -> (size: UInt32, isWritable: Bool) { throw AudioError.unimplemented }
    func property(_ id: UInt32, _ scope: UInt32, _ element: UInt32, _ data: UnsafeMutableRawPointer, _ size: Size) throws { throw AudioError.unimplemented }
    func setProperty(_ id: UInt32, _ scope: UInt32, _ element: UInt32, _ data: UnsafeRawPointer?, _ size: UInt32) throws { throw AudioError.unimplemented }
    func parameter(_ id: UInt32, _ scope: UInt32, _ element: UInt32) throws -> Float { throw AudioError.unimplemented }
    func setParameter(_ id: UInt32, _ scope: UInt32, _ element: UInt32, _ value: Float, _ offset: UInt32) throws { throw AudioError.unimplemented }
    func schedule(_ events: UnsafePointer<AudioUnitParameterEvent>, _ count: UInt32) throws { throw AudioError.unimplemented }
    func addListener(_ id: UInt32, _ function: @escaping AudioUnitPropertyListenerProc, _ context: UnsafeMutableRawPointer?) throws { throw AudioError.unimplemented }
    func removeListener(_ id: UInt32, _ function: @escaping AudioUnitPropertyListenerProc, _ context: UnsafeMutableRawPointer?) throws { throw AudioError.unimplemented }
    func addNotification(_ function: @escaping AURenderCallback, _ context: UnsafeMutableRawPointer?) throws { throw AudioError.unimplemented }
    func removeNotification(_ function: @escaping AURenderCallback, _ context: UnsafeMutableRawPointer?) throws { throw AudioError.unimplemented }
    func render(_ flags: UnsafeMutablePointer<AudioUnitRenderActionFlags>?, _ time: UnsafePointer<AudioTimeStamp>, _ bus: UInt32, _ frames: UInt32,
                _ list: UnsafeMutablePointer<AudioBufferList>) -> OSStatus { AudioError.unimplemented.status }
    func start() throws { throw AudioError.unimplemented }
    func stop() throws { throw AudioError.unimplemented }
    func midi(_ status: UInt32, _ first: UInt32, _ second: UInt32, _ offset: UInt32) throws { throw AudioError.unimplemented }

    /// The value of a property without its scope's name being spelled out, for the use of this framework.
    final func value<Value: BitwiseCopyable>(_ id: UInt32, _ scope: UInt32, _ element: UInt32 = 0, of _: Value.Type) -> Value? {
        withUnsafeTemporaryAllocation(byteCount: MemoryLayout<Value>.size, alignment: 16) { memory in
            var size = UInt32(memory.count)
            guard (try? property(id, scope, element, memory.baseAddress!, &size)) != nil, Int(size) == memory.count else { return nil }
            return memory.baseAddress!.load(as: Value.self)
        }
    }
    final var outputFormat: StreamFormat? { value(8, 2, of: AudioStreamBasicDescription.self).map { StreamFormat($0) } }
}

/// An instance whose methods are a program's own.
final class PlugIn: ComponentInstance {
    let interface: UnsafeMutablePointer<AudioComponentPlugInInterface>, context: UnsafeMutableRawPointer
    init(making component: ComponentObject) throws {
        var description = component.description
        guard let interface = component.factory?(&description) else { throw AudioError("!ins") }
        (self.interface, context) = (interface, UnsafeMutableRawPointer(interface))
        super.init(component)
        try check(interface.pointee.Open(context, handle))
    }
    override func close() -> OSStatus { interface.pointee.Close(context) }
    override func can(_ selector: Int16) -> Bool { interface.pointee.Lookup(selector) != nil }

    /// Calls the method with a number, if there is one.
    func call<Method>(_ selector: Int16, _: Method.Type, _ body: (Method, UnsafeMutableRawPointer) -> OSStatus) throws {
        guard let method = interface.pointee.Lookup(selector) else { throw AudioError.unimplemented }
        try check(body(unsafeBitCast(method, to: Method.self), context))
    }
    override func initialize() throws { try call(1, AudioUnitInitializeProc.self) { $0($1) } }
    override func uninitialize() throws { try call(2, AudioUnitUninitializeProc.self) { $0($1) } }
    override func reset(_ scope: UInt32, _ element: UInt32) throws { try call(9, AudioUnitResetProc.self) { $0($1, scope, element) } }
    override func propertyInfo(_ id: UInt32, _ scope: UInt32, _ element: UInt32) throws -> (size: UInt32, isWritable: Bool) {
        var size: UInt32 = 0, isWritable: DarwinBoolean = false
        try call(3, AudioUnitGetPropertyInfoProc.self) { $0($1, id, scope, element, &size, &isWritable) }
        return (size, isWritable.boolValue)
    }
    override func property(_ id: UInt32, _ scope: UInt32, _ element: UInt32, _ data: UnsafeMutableRawPointer, _ size: Size) throws {
        try call(4, AudioUnitGetPropertyProc.self) { $0($1, id, scope, element, data, size) }
    }
    override func setProperty(_ id: UInt32, _ scope: UInt32, _ element: UInt32, _ data: UnsafeRawPointer?, _ size: UInt32) throws {
        typealias Method = @convention(c) (UnsafeMutableRawPointer, UInt32, UInt32, UInt32, UnsafeRawPointer?, UInt32) -> OSStatus
        try call(5, Method.self) { $0($1, id, scope, element, data, size) }
    }
    override func parameter(_ id: UInt32, _ scope: UInt32, _ element: UInt32) throws -> Float {
        var value: Float = 0
        try call(6, AudioUnitGetParameterProc.self) { $0($1, id, scope, element, &value) }
        return value
    }
    override func setParameter(_ id: UInt32, _ scope: UInt32, _ element: UInt32, _ value: Float, _ offset: UInt32) throws {
        try call(7, AudioUnitSetParameterProc.self) { $0($1, id, scope, element, value, offset) }
    }
    override func schedule(_ events: UnsafePointer<AudioUnitParameterEvent>, _ count: UInt32) throws { try call(17, AudioUnitScheduleParametersProc.self) { $0($1, events, count) } }
    override func addListener(_ id: UInt32, _ function: @escaping AudioUnitPropertyListenerProc, _ context: UnsafeMutableRawPointer?) throws {
        typealias Method = @convention(c) (UnsafeMutableRawPointer, UInt32, AudioUnitPropertyListenerProc, UnsafeMutableRawPointer?) -> OSStatus
        try call(10, Method.self) { $0($1, id, function, context) }
    }
    override func removeListener(_ id: UInt32, _ function: @escaping AudioUnitPropertyListenerProc, _ context: UnsafeMutableRawPointer?) throws {
        try call(18, AudioUnitRemovePropertyListenerWithUserDataProc.self) { $0($1, id, function, context) }
    }
    override func addNotification(_ function: @escaping AURenderCallback, _ context: UnsafeMutableRawPointer?) throws { try call(15, AudioUnitAddRenderNotifyProc.self) { $0($1, function, context) } }
    override func removeNotification(_ function: @escaping AURenderCallback, _ context: UnsafeMutableRawPointer?) throws { try call(16, AudioUnitRemoveRenderNotifyProc.self) { $0($1, function, context) } }
    override func render(_ flags: UnsafeMutablePointer<AudioUnitRenderActionFlags>?, _ time: UnsafePointer<AudioTimeStamp>, _ bus: UInt32, _ frames: UInt32,
                         _ list: UnsafeMutablePointer<AudioBufferList>) -> OSStatus {
        status { try call(14, AudioUnitRenderProc.self) { $0($1, flags, time, bus, frames, list) } }
    }
    override func start() throws { try call(513, AudioOutputUnitStartProc.self) { $0($1) } }
    override func stop() throws { try call(514, AudioOutputUnitStopProc.self) { $0($1) } }
    override func midi(_ status: UInt32, _ first: UInt32, _ second: UInt32, _ offset: UInt32) throws { try call(257, MusicDeviceMIDIEventProc.self) { $0($1, status, first, second, offset) } }
}

/// The reference as one of no particular type: on macOS it points to a structure, on iOS to nothing that is known.
private func opaque(_ handle: AudioComponentInstance?) -> OpaquePointer? { handle.map { unsafeBitCast($0, to: OpaquePointer.self) } }
/// The instance that a reference of C stands for.
func instance(_ handle: AudioComponentInstance?) throws -> ComponentInstance { try object(opaque(handle)) }
/// The method of a program's own instance, and what to give it first. Those that are always there have none that can be called by its number.
@_cdecl("AudioToolboxFindMethod")
func method(_ handle: AudioComponentInstance?, _ selector: Int16, _ context: UnsafeMutablePointer<UnsafeMutableRawPointer?>) -> AudioComponentMethod? {
    guard let plugIn = try? instance(handle) as? PlugIn else { return nil }
    context.pointee = plugIn.context
    return plugIn.interface.pointee.Lookup(selector)
}

@_cdecl("AudioComponentFindNext")
public func nextComponent(_ component: AudioComponent?, _ description: UnsafePointer<AudioComponentDescription>?) -> AudioComponent? {
    guard let description else { return nil }
    let all = ComponentObject.all
    var place = 0
    if let component {
        guard let index = all.firstIndex(where: { $0.handle == component }) else { return nil }
        place = index + 1
    }
    return all[place...].first { $0.matches(description.pointee) }?.handle
}
@_cdecl("AudioComponentCount")
public func componentCount(_ description: UnsafePointer<AudioComponentDescription>?) -> UInt32 {
    guard let description else { return 0 }
    return UInt32(ComponentObject.all.count { $0.matches(description.pointee) })
}
@_cdecl("AudioComponentCopyName")
public func componentName(_ component: AudioComponent?, _ name: UnsafeMutablePointer<Unmanaged<CFString>?>?) -> OSStatus {
    status {
        guard let name else { throw AudioError.parameter }
        name.pointee = .passRetained(try ComponentObject.find(component).name as CFString)
    }
}
@_cdecl("AudioComponentGetDescription")
public func componentDescription(_ component: AudioComponent?, _ description: UnsafeMutablePointer<AudioComponentDescription>?) -> OSStatus {
    status {
        guard let description else { throw AudioError.parameter }
        description.pointee = try ComponentObject.find(component).description
    }
}
@_cdecl("AudioComponentGetVersion")
public func componentVersion(_ component: AudioComponent?, _ version: UnsafeMutablePointer<UInt32>?) -> OSStatus {
    status {
        guard let version else { throw AudioError.parameter }
        version.pointee = try ComponentObject.find(component).version
    }
}
@_cdecl("AudioComponentInstanceNew")
public func newInstance(_ component: AudioComponent?, _ result: UnsafeMutablePointer<AudioComponentInstance?>?) -> OSStatus {
    status {
        guard let result else { throw AudioError.parameter }
        result.pointee = nil
        result.pointee = unsafeBitCast(reference(try ComponentObject.find(component, or: AudioError(-3000)).make()), to: AudioComponentInstance.self)
    }
}
@_cdecl("AudioComponentInstantiate")
public func instantiate(_ component: AudioComponent?, _ options: AudioComponentInstantiationOptions, _ completion: @escaping @convention(block) (AudioComponentInstance?, OSStatus) -> Void) {
    nonisolated(unsafe) let (component, completion) = (component, completion)
    DispatchQueue.global().async {
        var made: AudioComponentInstance?
        let status = newInstance(component, &made)
        completion(made, status)
    }
}
@_cdecl("AudioComponentInstanceDispose")
public func disposeInstance(_ handle: AudioComponentInstance?) -> OSStatus {
    status {
        let instance = try instance(handle)
        let result = instance.close()
        ListenerCenter.shared.forget(instance)
        try dispose(opaque(handle), ComponentInstance.self)
        try check(result)
    }
}
@_cdecl("AudioComponentInstanceGetComponent")
public func componentOfInstance(_ handle: AudioComponentInstance?) -> AudioComponent? { try? instance(handle).component.handle }
@_cdecl("AudioComponentInstanceCanDo")
public func instanceCanDo(_ handle: AudioComponentInstance?, _ selector: Int16) -> DarwinBoolean { DarwinBoolean((try? instance(handle).can(selector)) ?? false) }

@_cdecl("AudioComponentRegister")
public func registerComponent(_ description: UnsafePointer<AudioComponentDescription>?, _ name: CFString?, _ version: UInt32, _ factory: AudioComponentFactoryFunction?) -> AudioComponent? {
    guard let description, let factory else { return nil }
    let component = ComponentObject(description.pointee, name: name as String? ?? "", version: version, factory: factory)
    ComponentObject.add(component)
    let change = Notification.Name(kAudioComponentRegistrationsChangedNotification as String)
    DispatchQueue.main.async { NotificationCenter.default.post(name: change, object: nil) }
    return component.handle
}

/// What a component says of itself without a program having to use it.
private func configuration(_ component: ComponentObject) throws -> CFDictionary {
    let unit = try component.make()
    defer { _ = unit.close() }
    func channels(_ scope: UInt32) -> [UInt32] {
        // The number of its inputs or outputs, and what each starts with.
        let count = unit.value(11, scope, of: UInt32.self) ?? 0
        return (0..<count).map { unit.value(8, scope, $0, of: AudioStreamBasicDescription.self)?.mChannelsPerFrame ?? 0 }
    }
    var out: [String: Any] = [kAudioUnitConfigurationInfo_HasCustomView: false, kAudioUnitConfigurationInfo_MIDIProtocol: 0]
    for (key, channels) in [(kAudioUnitConfigurationInfo_InitialInputs, channels(1)), (kAudioUnitConfigurationInfo_InitialOutputs, channels(2))] where !channels.isEmpty { out[key] = channels }
    var isWritable: [Bool] = []
    for scope in 0..<UInt32(3) { isWritable.append((try? unit.propertyInfo(11, scope, 0).isWritable) ?? false) }
    out[kAudioUnitConfigurationInfo_BusCountWritable] = isWritable
    return out as CFDictionary
}
@_cdecl("AudioComponentCopyConfigurationInfo")
public func componentConfiguration(_ component: AudioComponent?, _ result: UnsafeMutablePointer<Unmanaged<CFDictionary>?>?) -> OSStatus {
    status {
        guard let result else { throw AudioError.parameter }
        result.pointee = .passRetained(try configuration(try ComponentObject.find(component)))
    }
}

/// Whether an instance of a component starts and makes sound out of silence.
private func isValid(_ component: ComponentObject) -> Bool {
    guard let unit = try? component.make() else { return false }
    defer { _ = unit.close() }
    guard (try? unit.initialize()) != nil else { return false }
    guard let format = unit.outputFormat, SampleLayout(format) != nil else { return true }
    var silence = AURenderCallbackStruct(inputProc: { _, _, _, _, _, list in
        if let list { let buffers = Buffers(list); for index in 0..<buffers.count { memset(buffers[index].mData, 0, Int(buffers[index].mDataByteSize)) } }
        return noErr
    }, inputProcRefCon: nil)
    // Those that make their own sound have no input.
    try? unit.setProperty(23, 1, 0, &silence, UInt32(MemoryLayout<AURenderCallbackStruct>.size))
    let sound = SoundBuffers(format, frames: 64)
    var time = AudioTimeStamp()
    time.mFlags = .sampleTimeValid
    return unit.render(nil, &time, 0, 64, sound.buffers.list) == noErr
}
@_cdecl("AudioComponentValidate")
public func validateComponent(_ component: AudioComponent?, _ parameters: CFDictionary?, _ result: UnsafeMutablePointer<AudioComponentValidationResult>?) -> OSStatus {
    status {
        guard let result else { throw AudioError.parameter }
        result.pointee = isValid(try ComponentObject.find(component)) ? .passed : .failed
    }
}
@_cdecl("AudioComponentValidateWithResults")
public func validateComponent(_ component: AudioComponent?, _ parameters: CFDictionary?, _ completion: @escaping @convention(block) (AudioComponentValidationResult, CFDictionary) -> Void) -> OSStatus {
    status {
        let component = try ComponentObject.find(component)
        nonisolated(unsafe) let completion = completion
        DispatchQueue.global().async { completion(isValid(component) ? .passed : .failed, [:] as CFDictionary) }
    }
}
