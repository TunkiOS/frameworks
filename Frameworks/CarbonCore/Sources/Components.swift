// The Component Manager: components that this program registers, and calls to them. Those in component files, which
// the system had in its folders, aren't found.
import CarbonCorePrivate
import CoreFoundation
import Darwin

private let registry = Locked(ComponentRegistry())

/// Whether each thread opens only components that say they are thread-safe.
private let threadMode = ThreadNumber()

private typealias Component = UnsafeMutableRawPointer
private func number(_ pointer: UnsafeRawPointer?) -> UInt { UInt(bitPattern: pointer) }
private func pointer(_ number: UInt?) -> UnsafeMutableRawPointer? { number.flatMap { UnsafeMutableRawPointer(bitPattern: $0) } }

private func descriptor(_ description: UnsafeRawPointer?) -> ComponentDescriptor? {
    description.map { description in
        func word(_ index: Int) -> UInt32 { description.loadUnaligned(fromByteOffset: 4 * index, as: UInt32.self) }
        return ComponentDescriptor(type: word(0), subtype: word(1), manufacturer: word(2), flags: word(3), mask: word(4))
    }
}

// MARK: - Calling components

/// The start of ComponentParameters: flags, the size of the parameters, and the selector. The parameters are 64 bits each, the first
/// the instance.
private enum Parameters { static let size = 1, selector = 2, first = 8 }

private typealias Routine = @convention(c) (UnsafeMutableRawPointer, UnsafeMutablePointer<UnsafeMutableRawPointer?>?) -> Int32

/// Has a component do what a block of parameters asks of it.
private func call(_ instance: UInt, _ parameters: UnsafeMutableRawPointer) -> Int32 {
    let found = registry.with { registry in registry.instances[instance].flatMap { open in registry[instance].map { ($0.routine, open.storage) } } }
    guard let found, let routine = UnsafeRawPointer(bitPattern: found.0) else { return ComponentStatus.badInstance }
    return unsafeBitCast(routine, to: Routine.self)(parameters, UnsafeMutablePointer(bitPattern: found.1))
}

private func call(_ instance: UnsafeRawPointer?, _ selector: Int16, _ arguments: Int...) -> Int32 {
    withUnsafeTemporaryAllocation(byteCount: Parameters.first + 8 * (arguments.count + 1), alignment: 8) { block in
        block.initializeMemory(as: UInt8.self, repeating: 0)
        block.storeBytes(of: UInt8(8 * (arguments.count + 1)), toByteOffset: Parameters.size, as: UInt8.self)
        block.storeBytes(of: selector, toByteOffset: Parameters.selector, as: Int16.self)
        for (index, argument) in ([Int(bitPattern: instance)] + arguments).enumerated() { block.storeBytes(of: argument, toByteOffset: Parameters.first + 8 * index, as: Int.self) }
        return call(number(instance), block.baseAddress!)
    }
}

/// Has the component of the instance in a block of parameters do what the block asks.
@_cdecl("CallComponentDispatch")
public func CallComponentDispatch(_ cp: UnsafeMutableRawPointer?) -> Int32 {
    guard let cp else { return ComponentStatus.badInstance }
    return call(cp.loadUnaligned(fromByteOffset: Parameters.first, as: UInt.self), cp)
}

/// Has another component do what a component was asked.
@_cdecl("DelegateComponentCall")
public func DelegateComponentCall(_ originalParams: UnsafeMutableRawPointer?, _ ci: UnsafeMutableRawPointer?) -> Int32 {
    guard let originalParams else { return ComponentStatus.badInstance }
    return call(number(ci), originalParams)
}

/// The parameters after the instance, as many as a function can have here; 0 for those there aren't.
private func arguments(_ parameters: UnsafeRawPointer) -> [Int] {
    let count = Int(parameters.loadUnaligned(fromByteOffset: Parameters.size, as: UInt8.self)) / 8 - 1
    return (0..<15).map { $0 < count ? parameters.loadUnaligned(fromByteOffset: Parameters.first + 8 * ($0 + 1), as: Int.self) : 0 }
}

private func call(_ function: UnsafeRawPointer?, _ values: [Int]) -> Int32 {
    guard let function else { return ComponentStatus.badSelector }
    typealias Function = @convention(c) (Int, Int, Int, Int, Int, Int, Int, Int, Int, Int, Int, Int, Int, Int, Int, Int) -> Int32
    // What a function doesn't take, it doesn't see.
    let v = values + [Int](repeating: 0, count: 16 - values.count)
    return unsafeBitCast(function, to: Function.self)(v[0], v[1], v[2], v[3], v[4], v[5], v[6], v[7], v[8], v[9], v[10], v[11], v[12], v[13], v[14], v[15])
}

/// Calls a function of a component with the parameters of a block.
@_cdecl("CallComponentFunction")
public func CallComponentFunction(_ params: UnsafeMutableRawPointer?, _ function: UnsafeRawPointer?) -> Int32 {
    params.map { call(function, arguments($0)) } ?? ComponentStatus.badInstance
}

/// Calls a function of a component with the instance's storage and then the parameters of a block.
@_cdecl("CallComponentFunctionWithStorage")
public func CallComponentFunctionWithStorage(_ storage: UnsafeMutablePointer<UnsafeMutableRawPointer?>?, _ params: UnsafeMutableRawPointer?, _ function: UnsafeRawPointer?) -> Int32 {
    params.map { call(function, [Int(bitPattern: storage)] + arguments($0)) } ?? ComponentStatus.badInstance
}

/// Calls a function of a component with the instance's storage and then the parameters of a block. What the function takes needs no telling.
@_cdecl("CallComponentFunctionWithStorageProcInfo")
public func CallComponentFunctionWithStorageProcInfo(_ storage: UnsafeMutablePointer<UnsafeMutableRawPointer?>?, _ params: UnsafeMutableRawPointer?, _ function: UnsafeRawPointer?,
                                                     _ funcProcInfo: UInt) -> Int32 { CallComponentFunctionWithStorage(storage, params, function) }

/// Tells a component that an instance of it opens.
@_cdecl("CallComponentOpen")
public func CallComponentOpen(_ ci: UnsafeMutableRawPointer?, _ `self`: UnsafeMutableRawPointer?) -> Int32 { call(ci, -1, Int(bitPattern: `self`)) }

/// Tells a component that an instance of it closes.
@_cdecl("CallComponentClose")
public func CallComponentClose(_ ci: UnsafeMutableRawPointer?, _ `self`: UnsafeMutableRawPointer?) -> Int32 { call(ci, -2, Int(bitPattern: `self`)) }

/// Whether a component knows a selector.
@_cdecl("CallComponentCanDo")
public func CallComponentCanDo(_ ci: UnsafeMutableRawPointer?, _ ftnNumber: Int16) -> Int32 { call(ci, -3, Int(ftnNumber)) }

/// A component's version.
@_cdecl("CallComponentVersion")
public func CallComponentVersion(_ ci: UnsafeMutableRawPointer?) -> Int32 { call(ci, -4) }

/// Asks a component whether it is to be registered; it says 0 to be.
@_cdecl("CallComponentRegister")
public func CallComponentRegister(_ ci: UnsafeMutableRawPointer?) -> Int32 { call(ci, -5) }

/// Tells a component which instance to call instead of itself.
@_cdecl("CallComponentTarget")
public func CallComponentTarget(_ ci: UnsafeMutableRawPointer?, _ target: UnsafeMutableRawPointer?) -> Int32 { call(ci, -6, Int(bitPattern: target)) }

/// Tells a component that it won't be registered any more.
@_cdecl("CallComponentUnregister")
public func CallComponentUnregister(_ ci: UnsafeMutableRawPointer?) -> Int32 { call(ci, -7) }

/// Gets a component's function for work on several processors.
@_cdecl("CallComponentGetMPWorkFunction")
public func CallComponentGetMPWorkFunction(_ ci: UnsafeMutableRawPointer?, _ workFunction: UnsafeMutableRawPointer?, _ refCon: UnsafeMutableRawPointer?) -> Int32 {
    call(ci, -8, Int(bitPattern: workFunction), Int(bitPattern: refCon))
}

/// Gets a resource that a component gives to others.
@_cdecl("CallComponentGetPublicResource")
public func CallComponentGetPublicResource(_ ci: UnsafeMutableRawPointer?, _ resourceType: UInt32, _ resourceID: Int16, _ resource: UnsafeMutableRawPointer?) -> Int32 {
    call(ci, -10, Int(resourceType), Int(resourceID), Int(bitPattern: resource))
}

// MARK: - The list of components

/// Adds a component of this program: what it is, the procedure that does its work, and its name, information and icon in handles.
///
/// QUIRK: a component that is there already is added again, though registerComponentNoDuplicates asks for it not to be, and one with
/// cmpWantsRegisterMessage isn't asked whether it is to be. Observed on macOS 27.0, which asks only those a program registers before it first
/// looks through the list; pinned by TestComponents.
@_cdecl("RegisterComponent")
public func RegisterComponent(_ cd: UnsafeMutableRawPointer?, _ componentEntryPoint: UnsafeRawPointer?, _ global: Int16, _ componentName: UnsafeMutablePointer<UnsafeMutableRawPointer?>?,
                              _ componentInfo: UnsafeMutablePointer<UnsafeMutableRawPointer?>?, _ componentIcon: UnsafeMutablePointer<UnsafeMutableRawPointer?>?) -> UnsafeMutableRawPointer? {
    guard var descriptor = descriptor(cd), let componentEntryPoint else { return nil }
    descriptor.mask = 0
    let name = handleBytes(componentName) ?? [], info = handleBytes(componentInfo) ?? [], icon = handleBytes(componentIcon) ?? []
    return pointer(registry.with { $0.register(descriptor, routine: number(componentEntryPoint), name: name, info: info, icon: icon, afterExisting: global & 4 != 0) })
}

/// Takes a component off the list, if no instance of it is open.
@_cdecl("UnregisterComponent")
public func UnregisterComponent(_ aComponent: UnsafeMutableRawPointer?) -> Int16 { registry.with { $0.unregister(number(aComponent)) } }

/// The component after another one, or the first, that is what is looked for.
@_cdecl("FindNextComponent")
public func FindNextComponent(_ aComponent: UnsafeMutableRawPointer?, _ looking: UnsafeMutableRawPointer?) -> UnsafeMutableRawPointer? {
    guard let wanted = descriptor(looking) else { return nil }
    return pointer(registry.with { $0.next(after: number(aComponent), wanted) })
}

/// How many components are what is looked for.
@_cdecl("CountComponents")
public func CountComponents(_ looking: UnsafeMutableRawPointer?) -> Int {
    descriptor(looking).map { wanted in registry.with { $0.count(wanted) } } ?? 0
}

/// What a component is, and its name, information and icon in handles that take their size.
///
/// QUIRK: a handle for something the component hasn't stays as it is, and the mask of the flags is a number of the component's own. Observed on
/// macOS 27.0; pinned by TestComponents.
@_cdecl("GetComponentInfo")
public func GetComponentInfo(_ aComponent: UnsafeMutableRawPointer?, _ cd: UnsafeMutableRawPointer?, _ componentName: UnsafeMutablePointer<UnsafeMutableRawPointer?>?,
                             _ componentInfo: UnsafeMutablePointer<UnsafeMutableRawPointer?>?, _ componentIcon: UnsafeMutablePointer<UnsafeMutableRawPointer?>?) -> Int16 {
    let found = registry.with { registry in registry.component(number(aComponent)).flatMap { id in registry[id].map { (id, $0) } } }
    guard let (id, component) = found else { return ComponentStatus.invalidID }
    if let cd {
        let descriptor = component.descriptor
        for (index, word) in [descriptor.type, descriptor.subtype, descriptor.manufacturer, descriptor.flags, UInt32(truncatingIfNeeded: id)].enumerated() {
            cd.storeBytes(of: word, toByteOffset: 4 * index, as: UInt32.self)
        }
    }
    for (handle, bytes) in [(componentName, component.name), (componentInfo, component.info), (componentIcon, component.icon)] where handle != nil && !bytes.isEmpty {
        let status = setHandleBytes(handle, bytes)
        guard status == 0 else { return status }
    }
    return 0
}

/// A number that changes whenever the list of components does.
@_cdecl("GetComponentListModSeed")
public func GetComponentListModSeed() -> Int32 { registry.with { $0.seed } }

/// A number that changes whenever the components of a type do; 0 for a type that never had one.
@_cdecl("GetComponentTypeModSeed")
public func GetComponentTypeModSeed(_ componentType: UInt32) -> Int32 { registry.with { $0.seed(of: componentType) } }

/// A number that a program keeps with a component.
@_cdecl("GetComponentRefcon")
public func GetComponentRefcon(_ aComponent: UnsafeMutableRawPointer?) -> Int { registry.with { $0[number(aComponent)]?.context ?? 0 } }

/// Sets the number that a program keeps with a component.
@_cdecl("SetComponentRefcon")
public func SetComponentRefcon(_ aComponent: UnsafeMutableRawPointer?, _ theRefcon: Int) { registry.with { $0[number(aComponent)]?.context = theRefcon } }

/// Has a component found before those like it; the flags say in what they may differ.
@_cdecl("SetDefaultComponent")
public func SetDefaultComponent(_ aComponent: UnsafeMutableRawPointer?, _ flags: Int16) -> Int16 {
    registry.with { $0.setDefault(number(aComponent), ComponentRegistry.Differences(rawValue: flags)) }
}

/// Hides a component that another one takes the place of. What is returned still opens the hidden one.
@_cdecl("CaptureComponent")
public func CaptureComponent(_ capturedComponent: UnsafeMutableRawPointer?, _ capturingComponent: UnsafeMutableRawPointer?) -> UnsafeMutableRawPointer? {
    registry.with { $0.capture(number(capturedComponent)) } ? capturedComponent : nil
}

/// Has a component that was captured found again.
@_cdecl("UncaptureComponent")
public func UncaptureComponent(_ aComponent: UnsafeMutableRawPointer?) -> Int16 { registry.with { $0.uncapture(number(aComponent)) } }

/// The component that an alias of a component leads to. There are no aliases, so nothing.
@_cdecl("ResolveComponentAlias")
public func ResolveComponentAlias(_ aComponent: UnsafeMutableRawPointer?) -> UnsafeMutableRawPointer? { nil }

// MARK: - Instances

/// Opens an instance of a component, which may refuse. A component that isn't thread-safe isn't opened by a thread that only takes those.
@_cdecl("OpenAComponent")
public func OpenAComponent(_ aComponent: UnsafeMutableRawPointer?, _ ci: UnsafeMutablePointer<UnsafeMutableRawPointer?>?) -> Int16 {
    ci?.pointee = nil
    guard let component = registry.with({ $0[number(aComponent)] }) else { return ComponentStatus.invalidID }
    guard threadMode.value == 0 || component.isThreadSafe else { return ComponentStatus.notThreadSafe }
    guard let instance = pointer(registry.with { $0.open(number(aComponent)) }) else { return ComponentStatus.invalidID }
    let status = CallComponentOpen(instance, instance)
    guard status == 0 else {
        _ = CallComponentClose(instance, instance)
        registry.with { $0.close(number(instance)) }
        return Int16(truncatingIfNeeded: status)
    }
    ci?.pointee = instance
    return 0
}

/// Opens an instance of a component; nothing if that fails.
@_cdecl("OpenComponent")
public func OpenComponent(_ aComponent: UnsafeMutableRawPointer?) -> UnsafeMutableRawPointer? {
    var instance: UnsafeMutableRawPointer?
    return OpenAComponent(aComponent, &instance) == 0 ? instance : nil
}

/// Opens an instance of the first component of a type and subtype.
@_cdecl("OpenADefaultComponent")
public func OpenADefaultComponent(_ componentType: UInt32, _ componentSubType: UInt32, _ ci: UnsafeMutablePointer<UnsafeMutableRawPointer?>?) -> Int16 {
    ci?.pointee = nil
    let wanted = ComponentDescriptor(type: componentType, subtype: componentSubType, manufacturer: 0)
    guard let found = pointer(registry.with { $0.next(after: 0, wanted) }) else { return ComponentStatus.notFound }
    return OpenAComponent(found, ci)
}

/// Opens an instance of the first component of a type and subtype; nothing if that fails.
@_cdecl("OpenDefaultComponent")
public func OpenDefaultComponent(_ componentType: UInt32, _ componentSubType: UInt32) -> UnsafeMutableRawPointer? {
    var instance: UnsafeMutableRawPointer?
    return OpenADefaultComponent(componentType, componentSubType, &instance) == 0 ? instance : nil
}

/// Closes an instance.
@_cdecl("CloseComponent")
public func CloseComponent(_ aComponentInstance: UnsafeMutableRawPointer?) -> Int16 {
    guard registry.with({ $0.instances[number(aComponentInstance)] }) != nil else { return ComponentStatus.invalidID }
    let status = CallComponentClose(aComponentInstance, aComponentInstance)
    registry.with { $0.close(number(aComponentInstance)) }
    return Int16(truncatingIfNeeded: status)
}

/// How many instances of a component are open.
@_cdecl("CountComponentInstances")
public func CountComponentInstances(_ aComponent: UnsafeMutableRawPointer?) -> Int { registry.with { $0.instanceCount(number(aComponent)) } }

/// The storage a component keeps with an instance, which it gets with every call.
@_cdecl("GetComponentInstanceStorage")
public func GetComponentInstanceStorage(_ aComponentInstance: UnsafeMutableRawPointer?) -> UnsafeMutablePointer<UnsafeMutableRawPointer?>? {
    UnsafeMutablePointer(bitPattern: registry.with { $0.instances[number(aComponentInstance)]?.storage ?? 0 })
}

/// Sets the storage a component keeps with an instance.
@_cdecl("SetComponentInstanceStorage")
public func SetComponentInstanceStorage(_ aComponentInstance: UnsafeMutableRawPointer?, _ theStorage: UnsafeMutablePointer<UnsafeMutableRawPointer?>?) {
    registry.with { $0.setStorage(number(theStorage), of: number(aComponentInstance)) }
}

/// An instance's last error. QUIRK: asking for it clears it. Observed on macOS 27.0; pinned by TestComponents.
@_cdecl("GetComponentInstanceError")
public func GetComponentInstanceError(_ aComponentInstance: UnsafeMutableRawPointer?) -> Int16 { registry.with { $0.takeError(of: number(aComponentInstance)) } }

/// Sets an instance's error.
@_cdecl("SetComponentInstanceError")
public func SetComponentInstanceError(_ aComponentInstance: UnsafeMutableRawPointer?, _ theError: Int16) { registry.with { $0.setError(theError, of: number(aComponentInstance)) } }

/// Has this thread open any component, or only those that say they are thread-safe.
@_cdecl("CSSetComponentsThreadMode")
public func CSSetComponentsThreadMode(_ mode: UInt32) { threadMode.value = Int(mode) }

/// Whether this thread opens any component (0) or only those that say they are thread-safe (1).
@_cdecl("CSGetComponentsThreadMode")
public func CSGetComponentsThreadMode() -> UInt32 { UInt32(truncatingIfNeeded: threadMode.value) }

// MARK: - Resources of components

/// The code for a component without a resource; one that a program registered has no file for them.
private func missing(_ component: UnsafeRawPointer?) -> Int16 { registry.with { $0[number(component)] } == nil ? ComponentStatus.invalidID : ResourceStatus.notFound }

/// Would open a component's resource file. A component that a program registered has none.
@_cdecl("OpenAComponentResFile")
public func OpenAComponentResFile(_ aComponent: UnsafeMutableRawPointer?, _ resRef: UnsafeMutablePointer<Int32>?) -> Int16 {
    registry.with { $0[number(aComponent)] } == nil ? ComponentStatus.invalidID : FileCode.parameter
}

/// Would open a component's resource file; -1, since a component that a program registered has none.
@_cdecl("OpenComponentResFile")
public func OpenComponentResFile(_ aComponent: UnsafeMutableRawPointer?) -> Int32 { -1 }

/// Would close a component's resource file. None is ever open.
@_cdecl("CloseComponentResFile")
public func CloseComponentResFile(_ refnum: Int32) -> Int16 { -1 }

/// Would get a resource from a component's file.
@_cdecl("GetComponentResource")
public func GetComponentResource(_ aComponent: UnsafeMutableRawPointer?, _ resType: UInt32, _ resID: Int16, _ theResource: UnsafeMutablePointer<UnsafeMutablePointer<UnsafeMutableRawPointer?>?>?) -> Int16 {
    missing(aComponent)
}

/// Would get a string from a string list in a component's file.
@_cdecl("GetComponentIndString")
public func GetComponentIndString(_ aComponent: UnsafeMutableRawPointer?, _ theString: UnsafeMutablePointer<UInt8>?, _ strListID: Int16, _ index: Int16) -> Int16 { missing(aComponent) }

/// Would get a resource that a component's file gives to others.
@_cdecl("GetComponentPublicResource")
public func GetComponentPublicResource(_ aComponent: UnsafeMutableRawPointer?, _ resourceType: UInt32, _ resourceID: Int16,
                                       _ theResource: UnsafeMutablePointer<UnsafeMutablePointer<UnsafeMutableRawPointer?>?>?) -> Int16 { missing(aComponent) }

/// Would get a string from a string list that a component's file gives to others.
@_cdecl("GetComponentPublicIndString")
public func GetComponentPublicIndString(_ aComponent: UnsafeMutableRawPointer?, _ theString: UnsafeMutablePointer<UInt8>?, _ strListID: Int16, _ index: Int16) -> Int16 { missing(aComponent) }
