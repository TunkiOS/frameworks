import CoreMedia
import CoreMediaPrivate
import Foundation

// The references that Core Media gives out are Objective-C objects of the classes here, which Core Foundation asks for their type.

@_silgen_name("_CFRuntimeRegisterClass")
private func registerRuntimeClass(_ record: UnsafeRawPointer) -> CFTypeID

/// A Core Foundation type with a name.
///
/// Apple's SDK has no header for the registration. The record is as the portable Core Foundation lays it out: a version, a name, and
/// functions, none of which is called for an Objective-C object. The runtime keeps it for good.
private func makeType(_ name: StaticString) -> CFTypeID {
    let record = UnsafeMutableRawPointer.allocate(byteCount: 12 * 8, alignment: 8)
    record.initializeMemory(as: UInt.self, repeating: 0, count: 12)
    record.storeBytes(of: UnsafeRawPointer(name.utf8Start), toByteOffset: 8, as: UnsafeRawPointer.self)
    return registerRuntimeClass(record)
}

enum MediaType {
    static let blockBuffer = makeType("CMBlockBuffer"), simpleQueue = makeType("CMSimpleQueue"), bufferQueue = makeType("CMBufferQueue")
    static let sampleBuffer = makeType("CMSampleBuffer"), formatDescription = makeType("CMFormatDescription")
    static let tagCollection = makeType("CMTagCollection"), taggedBufferGroup = makeType("CMTaggedBufferGroup")
    // QUIRK: these three have names of their own. Observed with CFCopyTypeIDDescription on macOS 27.0; Tests/main.m pins it.
    static let memoryPool = makeType("FigMemoryPool"), clock = makeType("FigClock"), timebase = makeType("FigTimebase")
}

/// An object behind one of the references.
class MediaObject: NSObject {
    class var type: CFTypeID { fatalError("A class of its own names its type.") }
    @objc(_cfTypeID) final func coreFoundationType() -> CFTypeID { Self.type }
}

/// One that values can be attached to.
class MediaBearer: MediaObject {
    final let attachments = MediaAttachments<AnyObject>()
}

/// Whether a program gave NULL where the header doesn't allow it.
@inline(never)
func isMissing<Pointer>(_ pointer: Pointer) -> Bool { withUnsafeBytes(of: pointer) { $0.load(as: UInt.self) } == 0 }

/// The object behind a reference, or nil for NULL and for one of another kind.
func object<Object: NSObject>(_ reference: AnyObject?, as _: Object.Type = Object.self) -> Object? {
    guard let reference, !isMissing(reference) else { return nil }
    return reference as? Object
}

/// An object as the reference that the header declares.
func reference<Reference: AnyObject>(_ object: AnyObject, as _: Reference.Type = Reference.self) -> Reference {
    unsafeBitCast(object, to: Reference.self)
}

/// An object that the caller doesn't release.
func borrowed<Reference: AnyObject>(_ object: AnyObject) -> Unmanaged<Reference> { .passUnretained(unsafeBitCast(object, to: Reference.self)) }

let noError: OSStatus = 0

/// The code of a failure, or that there was none.
func status(_ body: () throws(MediaError) -> Void) -> OSStatus {
    do { try body() } catch { return error.code }
    return noError
}

/// Makes something and hands it out. With nowhere to put it, or if that fails, there is only the code.
func create<Reference: AnyObject>(_ out: UnsafeMutablePointer<Reference?>, missing: MediaError,
                                  _ body: () throws(MediaError) -> NSObject) -> OSStatus {
    if isMissing(out) { return missing.code }
    return status { () throws(MediaError) in
        let object = try body()
        out.initialize(to: reference(object))
    }
}
