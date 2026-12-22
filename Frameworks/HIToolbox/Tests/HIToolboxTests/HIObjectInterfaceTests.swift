import CoreFoundation
import HIToolbox
import HIToolboxHeaders
import Testing

// HIObject, coordinate conversion and menu tracking through the C interface,
// on every platform the package builds. HIObjectABI.c and GeometryABI.c hold
// the same expectations against the system's Carbon on macOS.

private func identifier(_ text: String) -> CFString {
    CFStringCreateWithCString(nil, text, CFStringBuiltInEncodings.UTF8.rawValue)
}

/// Stores a fixed instance pointer on construct; passes initialize on.
private let handler: EventHandlerUPP = { call, event, _ in
    if GetEventKind(event) == UInt32(kEventHIObjectConstruct) {
        var instance = UnsafeMutableRawPointer(bitPattern: 0x5150)
        return SetEventParameter(event, EventParamName(kEventParamHIObjectInstance), EventParamType(typeVoidPtr),
                                 MemoryLayout<UnsafeMutableRawPointer?>.size, &instance)
    }
    if GetEventKind(event) == UInt32(kEventHIObjectInitialize) { return CallNextEventHandler(call, event) }
    return OSStatus(eventNotHandledErr)
}

@Test func objectsAreMadeOfRegisteredClasses() throws {
    var events = [
        EventTypeSpec(eventClass: OSType(kEventClassHIObject), eventKind: UInt32(kEventHIObjectConstruct)),
        EventTypeSpec(eventClass: OSType(kEventClassHIObject), eventKind: UInt32(kEventHIObjectInitialize)),
        EventTypeSpec(eventClass: OSType(kEventClassHIObject), eventKind: UInt32(kEventHIObjectDestruct)),
    ]
    let name = identifier("org.example.portable")
    // HIObjectRef and HIObjectClassRef come in as Core Foundation types.
    var type: Unmanaged<HIObjectClass>?
    #expect(HIObjectRegisterSubclass(name, nil, 0, handler, 3, &events, nil, &type) == 0)
    #expect(HIObjectRegisterSubclass(name, nil, 0, handler, 3, &events, nil, nil) == OSStatus(hiObjectClassExistsErr))
    let registered = try #require(type).takeUnretainedValue()
    var object: Unmanaged<HIObject>?
    #expect(HIObjectCreate(name, nil, &object) == 0)
    let reference = try #require(object)
    do {
        // A Swift reference to the object holds a reference of its own on
        // Linux, so it ends before the object is released.
        let created = reference.takeUnretainedValue()
        #expect(HIObjectIsOfClass(created, name))
        #expect(HIObjectDynamicCast(created, name) == UnsafeMutableRawPointer(bitPattern: 0x5150))
        let target = try #require(HIObjectGetEventTarget(created))
        #expect(HIObjectFromEventTarget(target)?.takeUnretainedValue() === created)
        #expect(HIObjectUnregisterClass(registered) == OSStatus(hiObjectClassHasInstancesErr))
    }
    // The last release destroys the object, which frees its class.
    reference.release()
    #expect(HIObjectUnregisterClass(registered) == 0)
}

@Test func spacesNothingPlacesLeaveValuesAlone() {
    var point = HIPoint(x: 10.5, y: 20.25)
    HIPointConvert(&point, HICoordinateSpace(kHICoordSpaceWindow), nil, HICoordinateSpace(kHICoordSpace72DPIGlobal), nil)
    #expect(point.x == 10.5 && point.y == 20.25)
    var size = HISize(width: 3, height: 4)
    HISizeConvert(&size, HICoordinateSpace(kHICoordSpace72DPIGlobal), nil, HICoordinateSpace(kHICoordSpaceScreenPixel), nil)
    #expect(size.width == 3 && size.height == 4)
    var data = MenuTrackingData()
    // menuNotFoundErr, from MacErrors.h.
    #expect(GetMenuTrackingData(nil, &data) == -5620)
}
