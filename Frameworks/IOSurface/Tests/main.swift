import Foundation
import IOSurface
import XPC

// The expected values were observed on macOS 27.0, where this program also passes with the system's framework.

func check(_ condition: Bool, _ what: String = "", line: Int = #line) {
    if !condition { print("line \(line) failed. \(what)"); failures += 1 }
}
nonisolated(unsafe) var failures = 0
let page = Int(vm_page_size)

func make(_ properties: [IOSurfacePropertyKey: Any]) -> IOSurface? { IOSurface(properties: properties) }
func reference(_ surface: IOSurface) -> IOSurfaceRef { unsafeBitCast(surface, to: IOSurfaceRef.self) }

func testLayout() {
    let surface = make([.width: 100, .height: 50, .bytesPerElement: 4, .pixelFormat: 0x42475241])!
    check(surface.width == 100 && surface.height == 50 && surface.bytesPerRow == 512 && surface.bytesPerElement == 4)
    check(surface.allocationSize % page == 0 && surface.allocationSize >= 25600 && surface.pixelFormat == 0x42475241)
    check(surface.elementWidth == 1 && surface.elementHeight == 1 && surface.planeCount == 0 && surface.allowsPixelSizeCasting)
    check(Int(bitPattern: surface.baseAddress) % page == 0)
    let bytes = UnsafeRawBufferPointer(start: surface.baseAddress, count: surface.allocationSize)
    check(bytes.allSatisfy { $0 == 0 }, "New memory is empty.")
    check(make([.width: 10, .height: 10, .offset: 100]).map { Int(bitPattern: $0.baseAddress) % page == 100 } == true)
    check(make([.allocSize: 50001])?.allocationSize == 50001)
    for properties: [IOSurfacePropertyKey: Any] in [[:], [.width: 10], [.width: -1, .height: 5], [.width: "10", .height: 5],
                                                     [.width: 100, .height: 50, .bytesPerRow: 10], [.width: 100, .height: 50, .allocSize: 100]] {
        check(make(properties) == nil, "\(properties)")
    }
}

func testPlanes() {
    let surface = make([.width: 100, .height: 50, .pixelFormat: 0x34323076, .planeInfo: [
        [IOSurfacePropertyKey.planeWidth: 100, .planeHeight: 50],
        [IOSurfacePropertyKey.planeWidth: 50, .planeHeight: 25, .planeBytesPerElement: 2],
    ]])!
    let buffer = reference(surface)
    check(surface.planeCount == 2 && surface.widthOfPlane(at: 1) == 50 && surface.heightOfPlane(at: 1) == 25)
    check(surface.bytesPerElementOfPlane(at: 1) == 2 && surface.bytesPerRowOfPlane(at: 1) == 128 && surface.elementWidthOfPlane(at: 1) == 1)
    check(surface.baseAddressOfPlane(at: 0) == surface.baseAddress && surface.baseAddressOfPlane(at: 1) - surface.baseAddress == page)
    check(IOSurfaceGetWidthOfPlane(buffer, 2) == 0 && IOSurfaceGetNumberOfComponentsOfPlane(buffer, 0) == 0)
    check(complaint("beyond").contains("NSRangeException', reason: '*** -[IOSurface widthOfPlaneAtIndex:]: plane index (1) out of bounds (1)'"))
    let plain = make([.width: 16, .height: 8])!
    check(complaint("plain").contains("NSGenericException', reason: '*** -[IOSurface widthOfPlaneAtIndex:]: surface is not planar'"))
    check(IOSurfaceGetWidthOfPlane(reference(plain), 0) == 16 && IOSurfaceGetPlaneCount(reference(plain)) == 0)
}

func testComponents() {
    let properties: [String: Any] = [
        "IOSurfaceWidth": 16, "IOSurfaceHeight": 8, "IOSurfaceSubsampling": 2,
        kIOSurfacePlaneComponentNames as String: [4, 3], kIOSurfacePlaneComponentTypes as String: [1, 1],
        kIOSurfacePlaneComponentRanges as String: [1, 2], kIOSurfacePlaneComponentBitDepths as String: [8, 6],
        kIOSurfacePlaneComponentBitOffsets as String: [0, 8],
    ]
    let buffer = IOSurfaceCreate(properties as CFDictionary)!
    check(IOSurfaceGetNumberOfComponentsOfPlane(buffer, 0) == 2 && IOSurfaceGetNameOfComponentOfPlane(buffer, 0, 1).rawValue == 3)
    check(IOSurfaceGetBitDepthOfComponentOfPlane(buffer, 0, 1) == 6 && IOSurfaceGetBitOffsetOfComponentOfPlane(buffer, 0, 1) == 8)
    check(IOSurfaceGetTypeOfComponentOfPlane(buffer, 0, 0).rawValue == 1 && IOSurfaceGetRangeOfComponentOfPlane(buffer, 0, 1).rawValue == 2)
    check(IOSurfaceGetSubsampling(buffer).rawValue == 2)
}

func testLocks() {
    let surface = make([.width: 16, .height: 8])!
    var seed: UInt32 = 9
    check(surface.lock(options: [], seed: &seed) == 0 && seed == 1 && surface.seed == 1)
    check(surface.lock(options: .readOnly, seed: &seed) == 0 && seed == 1)
    check(surface.unlock(options: [], seed: nil) == 0 && surface.unlock(options: .readOnly, seed: &seed) == 0 && seed == 1)
    check(UInt32(bitPattern: surface.unlock(options: [], seed: nil)) == 0xe00002c2, "It isn't locked.")
}

func testUse() {
    let surface = make([.width: 16, .height: 8])!, buffer = reference(surface)
    check(!surface.isInUse && surface.localUseCount == 0)
    surface.decrementUseCount()
    surface.incrementUseCount()
    IOSurfaceIncrementUseCount(buffer)
    check(surface.isInUse && surface.localUseCount == 2 && IOSurfaceGetUseCount(buffer) == 2)
    surface.decrementUseCount()
    surface.decrementUseCount()
    check(!surface.isInUse && surface.localUseCount == 0)
    var old: UInt32 = 9
    check(IOSurfaceSetPurgeable(buffer, 1, &old) == 0 && old == 0)
    check(IOSurfaceSetPurgeable(buffer, 3, &old) == 0 && old == 1)
    check(IOSurfaceSetPurgeable(buffer, 0, &old) == 0 && old == 1)
    check(UInt32(bitPattern: IOSurfaceSetPurgeable(buffer, 4, nil)) == 0xe00002c2)
}

func testValues() {
    let surface = make([.width: 16, .height: 8, .name: "first"])!, buffer = reference(surface)
    surface.setAttachment(["a", 1] as [any Sendable], forKey: "x")
    check((surface.attachment(forKey: "x") as? NSArray)?.isEqual(to: ["a", 1]) == true)
    check(surface.attachment(forKey: "none") == nil && surface.attachment(forKey: "IOSurfaceName") as? String == "first")
    IOSurfaceSetValue(buffer, "IOSurfaceWidth" as CFString, 5 as CFNumber)
    check(surface.width == 16)
    surface.setAllAttachments(["y": 1])
    check(surface.allAttachments()?["x"] != nil && IOSurfaceCopyValue(buffer, "y" as CFString) as? Int == 1)
    IOSurfaceRemoveValue(buffer, "y" as CFString)
    IOSurfaceRemoveValue(buffer, "CreationProperties" as CFString)
    check(surface.attachment(forKey: "y") == nil)
    let creation = surface.attachment(forKey: "CreationProperties") as? [String: Any]
    check(creation?.count == 4 && creation?["IOSurfaceHeight"] as? Int == 8 && creation?["IOSurfacePixelSizeCastingAllowed"] as? Int == 1)
    surface.removeAllAttachments()
    check(Set((surface.allAttachments() ?? [:]).keys) == ["CreationProperties", "HorizontalDisparityAdjustment", "IOSurfaceName"])
}

func testLimits() {
    check(IOSurfaceGetPropertyAlignment(kIOSurfaceBytesPerRow) == 128 && IOSurfaceGetPropertyAlignment(kIOSurfacePlaneOffset) == page)
    check(IOSurfaceAlignProperty(kIOSurfaceBytesPerRow, 100) == 128 && IOSurfaceAlignProperty(kIOSurfaceWidth, 100) == 100)
    check(IOSurfaceAlignProperty(kIOSurfaceOffset, 0) == 0 && IOSurfaceGetPropertyMaximum("Foo" as CFString) == 0)
    check(IOSurfaceGetPropertyMaximum(kIOSurfaceWidth) >= 0x4000)
}

func testSharing() {
    let surface = make([.width: 16, .height: 8])!, buffer = reference(surface)
    let first = IOSurfaceCreateMachPort(buffer), second = IOSurfaceCreateMachPort(buffer)
    check(first != 0 && first != second)
    let other = IOSurfaceLookupFromMachPort(first)!
    check(other !== buffer && CFEqual(other, buffer) && CFHash(other) == CFHash(buffer) && IOSurfaceGetID(other) == surface.surfaceID)
    check(IOSurfaceGetBaseAddress(other) == surface.baseAddress)
    IOSurfaceSetValue(other, "k" as CFString, "z" as CFString)
    check(surface.attachment(forKey: "k") as? String == "z")
    check(IOSurfaceLookupFromMachPort(0) == nil && IOSurfaceLookupFromMachPort(mach_task_self_) == nil)
    mach_port_deallocate(mach_task_self_, first)
    mach_port_deallocate(mach_task_self_, second)
    let object = IOSurfaceCreateXPCObject(buffer)
    check(IOSurfaceLookupFromXPCObject(object).map { CFEqual($0, buffer) } == true)
    check(IOSurfaceLookupFromXPCObject(xpc_string_create("no")) == nil)
    check(make([.width: 16, .height: 8]).map { $0.isEqual(surface) } == false)
}

/// Memory whose surface is gone from this program is found again, as another program finds it.
func testMemoryOutlivesObjects() {
    var ports: [mach_port_t] = [], object: xpc_object_t?, number: UInt32 = 0
    autoreleasepool {
        let surface = make([.width: 16, .height: 8, .name: "kept", .pixelFormat: 0x42475241])!
        surface.lock(options: [], seed: nil)
        surface.baseAddress.storeBytes(of: 0x1234, as: UInt32.self)
        surface.unlock(options: [], seed: nil)
        ports = [IOSurfaceCreateMachPort(reference(surface))]
        object = IOSurfaceCreateXPCObject(reference(surface))
        number = surface.surfaceID
    }
    func checkContents(_ buffer: IOSurfaceRef?, line: Int = #line) {
        guard let buffer else { return check(false, "It isn't found.", line: line) }
        check(IOSurfaceGetBaseAddress(buffer).load(as: UInt32.self) == 0x1234 && IOSurfaceGetSeed(buffer) == 1, line: line)
        check(IOSurfaceGetWidth(buffer) == 16 && IOSurfaceGetPixelFormat(buffer) == 0x42475241 && IOSurfaceGetID(buffer) == number, line: line)
        check(IOSurfaceCopyValue(buffer, "IOSurfaceName" as CFString) as? String == "kept", line: line)
    }
    autoreleasepool { checkContents(IOSurfaceLookupFromMachPort(ports[0])) }
    autoreleasepool {
        let buffer = IOSurfaceLookupFromXPCObject(object!)
        checkContents(buffer)
        ports.append(buffer.map { IOSurfaceCreateMachPort($0) } ?? 0)
    }
    object = nil
    mach_port_deallocate(mach_task_self_, ports[0])
    autoreleasepool { checkContents(IOSurfaceLookupFromMachPort(ports[1])) }
    mach_port_deallocate(mach_task_self_, ports[1])
}

func testObjects() {
    let surface = make([.width: 16, .height: 8, .pixelFormat: 0x42475241, .name: "n"])!
    check(CFGetTypeID(surface) == IOSurfaceGetTypeID() && surface.superclass == NSObject.self)
    let lines = surface.description.components(separatedBy: "\n")
    check(lines.count == 6 && lines[2] == "    width =  16 " && lines[4] == "    pixelFormat =  BGRA " && lines[5] == "    name =  n", surface.description)
    check(lines[1] == String(format: "    id =  0x%08x ", surface.surfaceID))
    check(IOSurface.supportsSecureCoding && (try? NSKeyedArchiver.archivedData(withRootObject: surface, requiringSecureCoding: true)) == nil)
}

/// Another program that gets a surface's port sees its contents and changes them. A program inherits the ports that the one
/// that starts it has registered.
func testOtherProgram() {
    let surface = make([.width: 16, .height: 8, .name: "shared"])!
    surface.baseAddress.storeBytes(of: 0x1234, as: UInt32.self)
    var ports = [IOSurfaceCreateMachPort(reference(surface))]
    check(mach_ports_register(mach_task_self_, &ports, 1) == KERN_SUCCESS)
    let process = Process()
    process.executableURL = Bundle.main.executableURL
    process.arguments = ["other"]
    try! process.run()
    process.waitUntilExit()
    check(process.terminationStatus == 0, "The other program doesn't find it.")
    check(surface.baseAddress.load(as: UInt32.self) == 0x5678 && surface.seed == 1)
    mach_ports_register(mach_task_self_, nil, 0)
    mach_port_deallocate(mach_task_self_, ports[0])
    check(!surface.isInUse, "The other program ended its use.")
}

/// What the other program does. Its status is 0 if it finds the surface as it should be.
func runOtherProgram() -> Int32 {
    var ports: mach_port_array_t?, count: mach_msg_type_number_t = 0
    guard mach_ports_lookup(mach_task_self_, &ports, &count) == KERN_SUCCESS, count > 0, let ports else { return 1 }
    guard let buffer = IOSurfaceLookupFromMachPort(ports[0]) else { return 2 }
    let memory = IOSurfaceGetBaseAddress(buffer)
    guard IOSurfaceGetWidth(buffer) == 16, IOSurfaceCopyValue(buffer, "IOSurfaceName" as CFString) as? String == "shared",
          memory.load(as: UInt32.self) == 0x1234 else { return 3 }
    IOSurfaceIncrementUseCount(buffer)
    IOSurfaceLock(buffer, [], nil)
    memory.storeBytes(of: 0x5678, as: UInt32.self)
    IOSurfaceUnlock(buffer, [], nil)
    IOSurfaceDecrementUseCount(buffer)
    return 0
}

/// What another run of this program, which asks for a width that isn't there, says as it ends.
func complaint(_ argument: String) -> String {
    let process = Process(), pipe = Pipe()
    process.executableURL = Bundle.main.executableURL
    process.arguments = [argument]
    process.standardError = pipe
    guard (try? process.run()) != nil else { return "" }
    let text = String(decoding: pipe.fileHandleForReading.readDataToEndOfFile(), as: UTF8.self)
    process.waitUntilExit()
    return process.terminationReason == .uncaughtSignal ? text : ""
}

switch CommandLine.arguments.dropFirst().first {
case "beyond":
    _ = make([.width: 16, .height: 8, .planeInfo: [[IOSurfacePropertyKey.planeWidth: 16, .planeHeight: 8]]])!.widthOfPlane(at: 1)
    exit(0)
case "plain":
    _ = make([.width: 16, .height: 8])!.widthOfPlane(at: 0)
    exit(0)
case "other": exit(runOtherProgram())
default: break
}

testLayout()
testPlanes()
testComponents()
testLocks()
testUse()
testValues()
testLimits()
testSharing()
testMemoryOutlivesObjects()
testOtherProgram()
testObjects()
print(failures == 0 ? "IOSurface: all tests passed" : "IOSurface: \(failures) failed")
exit(failures == 0 ? 0 : 1)
