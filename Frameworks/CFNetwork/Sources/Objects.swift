import Foundation

// The references that the C functions give out are Objective-C objects of classes here, which Core Foundation asks for their type.

@_silgen_name("_CFRuntimeRegisterClass")
private func registerRuntimeClass(_ record: UnsafeRawPointer) -> CFTypeID

/// Makes a Core Foundation type with a name, which has to be there for good.
///
/// Apple's SDK has no header for the registration. The record is as the portable Core Foundation lays it out: a version, a name, and
/// functions, none of which is called for an Objective-C object. The runtime keeps it for good.
@_cdecl("CFNMakeType")
func makeType(_ name: UnsafePointer<CChar>) -> CFTypeID {
    let record = UnsafeMutableRawPointer.allocate(byteCount: 12 * 8, alignment: 8)
    record.initializeMemory(as: UInt.self, repeating: 0, count: 12)
    record.storeBytes(of: UnsafeRawPointer(name), toByteOffset: 8, as: UnsafeRawPointer.self)
    return registerRuntimeClass(record)
}

/// An object that the caller releases.
func owned(_ object: AnyObject?) -> Unmanaged<AnyObject>? { object.map(Unmanaged.passRetained) }

/// Fills in a `CFStreamError`: a domain, and a number of 32 bits.
func setError(_ place: UnsafeMutableRawPointer?, _ domain: Int, _ code: Int32) {
    place?.storeBytes(of: domain, as: Int.self)
    place?.storeBytes(of: code, toByteOffset: 8, as: Int32.self)
}
