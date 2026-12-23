import CoreMedia
import CoreMediaPrivate
import Foundation

/// The object behind CMBlockBufferRef.
final class BlockBufferObject: MediaBearer {
    let model: MediaBlockBuffer
    init(_ model: MediaBlockBuffer) { self.model = model }
    override class var type: CFTypeID { MediaType.blockBuffer }
}

private let assuresNow = kCMBlockBufferAssureMemoryNowFlag, alwaysCopies = kCMBlockBufferAlwaysCopyDataFlag
private let permitsEmpty = kCMBlockBufferPermitEmptyReferenceFlag

private func model(_ buffer: CMBlockBuffer?) throws(MediaError) -> MediaBlockBuffer {
    guard let buffer = object(buffer, as: BlockBufferObject.self) else { throw .badPointer }
    return buffer.model
}

/// Memory as the functions that take a block describe it: the block itself or nil, and who allocates and frees it.
private func makeMemory(_ block: UnsafeMutableRawPointer?, size: Int, allocator: CFAllocator?,
                        source: UnsafePointer<CMBlockBufferCustomBlockSource>?) throws(MediaError) -> MediaMemory {
    if let source = source?.pointee {
        let (allocate, release, context) = (source.AllocateBlock, source.FreeBlock, source.refCon)
        guard source.version == kCMBlockBufferCustomBlockSourceVersion, allocate != nil || (block != nil && release != nil) else {
            throw .badBlockSource
        }
        return MediaMemory(start: block, size: size, allocate: { allocate?(context, $0) }, free: { release?(context, $0, $1) })
    }
    let isNull = allocator === kCFAllocatorNull
    if block == nil, isNull { throw .blockAllocationFailed }
    let owner = allocator ?? CFAllocatorGetDefault().takeUnretainedValue()
    return MediaMemory(start: block, size: size, allocate: { CFAllocatorAllocate(owner, $0, 0) },
                       free: isNull ? nil : { memory, _ in CFAllocatorDeallocate(owner, memory) })
}

private func append(_ block: UnsafeMutableRawPointer?, size: Int, allocator: CFAllocator?, source: UnsafePointer<CMBlockBufferCustomBlockSource>?,
                    offset: Int, length: Int, flags: UInt32, to buffer: MediaBlockBuffer) throws(MediaError) {
    try MediaBlockBuffer.checkRange(offset: offset, length: length, of: size)
    let memory = try makeMemory(block, size: size, allocator: allocator, source: source)
    if flags & assuresNow != 0 { try memory.assure() }
    try buffer.append(memory, offset: offset, length: length)
}

@c @implementation
public func CMBlockBufferGetTypeID() -> CFTypeID { MediaType.blockBuffer }

@_cdecl("CMBlockBufferCreateEmpty") @implementation
public func CMBlockBufferCreateEmpty(_ structureAllocator: CFAllocator?, _ subBlockCapacity: UInt32, _ flags: CMBlockBufferFlags,
                                     _ blockBufferOut: UnsafeMutablePointer<CMBlockBuffer?>) -> OSStatus {
    create(blockBufferOut, missing: .badPointer) { () throws(MediaError) in BlockBufferObject(MediaBlockBuffer()) }
}

@_cdecl("CMBlockBufferCreateWithMemoryBlock") @implementation
public func CMBlockBufferCreateWithMemoryBlock(_ structureAllocator: CFAllocator?, _ memoryBlock: UnsafeMutableRawPointer?, _ blockLength: Int,
                                               _ blockAllocator: CFAllocator?, _ customBlockSource: UnsafePointer<CMBlockBufferCustomBlockSource>?,
                                               _ offsetToData: Int, _ dataLength: Int, _ flags: CMBlockBufferFlags,
                                               _ blockBufferOut: UnsafeMutablePointer<CMBlockBuffer?>) -> OSStatus {
    create(blockBufferOut, missing: .badPointer) { () throws(MediaError) in
        let buffer = MediaBlockBuffer()
        try append(memoryBlock, size: blockLength, allocator: blockAllocator, source: customBlockSource, offset: offsetToData, length: dataLength,
                   flags: flags, to: buffer)
        return BlockBufferObject(buffer)
    }
}

@_cdecl("CMBlockBufferCreateWithBufferReference") @implementation
public func CMBlockBufferCreateWithBufferReference(_ structureAllocator: CFAllocator?, _ bufferReference: CMBlockBuffer, _ offsetToData: Int,
                                                   _ dataLength: Int, _ flags: CMBlockBufferFlags,
                                                   _ blockBufferOut: UnsafeMutablePointer<CMBlockBuffer?>) -> OSStatus {
    if !isMissing(blockBufferOut) { blockBufferOut.initialize(to: nil) }
    return create(blockBufferOut, missing: .badPointer) { () throws(MediaError) in
        let buffer = MediaBlockBuffer(), source = try model(bufferReference)
        try buffer.append(source, offset: offsetToData, length: dataLength, mayBeEmpty: flags & permitsEmpty != 0)
        if flags & assuresNow != 0 { try buffer.assure() }
        return BlockBufferObject(buffer)
    }
}

@_cdecl("CMBlockBufferCreateContiguous") @implementation
public func CMBlockBufferCreateContiguous(_ structureAllocator: CFAllocator?, _ sourceBuffer: CMBlockBuffer, _ blockAllocator: CFAllocator?,
                                          _ customBlockSource: UnsafePointer<CMBlockBufferCustomBlockSource>?, _ offsetToData: Int, _ dataLength: Int,
                                          _ flags: CMBlockBufferFlags, _ blockBufferOut: UnsafeMutablePointer<CMBlockBuffer?>) -> OSStatus {
    create(blockBufferOut, missing: .badPointer) { () throws(MediaError) in
        let source = try model(sourceBuffer), copies = flags & alwaysCopies != 0 || customBlockSource != nil
        // A wrong source is told of before anything else.
        if customBlockSource != nil { _ = try makeMemory(nil, size: 0, allocator: blockAllocator, source: customBlockSource) }
        return BlockBufferObject(try source.contiguousBuffer(offset: offsetToData, length: dataLength, alwaysCopies: copies) { size in
            (try? makeMemory(nil, size: size, allocator: blockAllocator, source: customBlockSource))
                ?? MediaMemory(start: nil, size: size, allocate: nil, free: nil)
        })
    }
}

@_cdecl("CMBlockBufferAppendMemoryBlock") @implementation
public func CMBlockBufferAppendMemoryBlock(_ theBuffer: CMBlockBuffer, _ memoryBlock: UnsafeMutableRawPointer?, _ blockLength: Int,
                                           _ blockAllocator: CFAllocator?, _ customBlockSource: UnsafePointer<CMBlockBufferCustomBlockSource>?,
                                           _ offsetToData: Int, _ dataLength: Int, _ flags: CMBlockBufferFlags) -> OSStatus {
    status { () throws(MediaError) in
        try append(memoryBlock, size: blockLength, allocator: blockAllocator, source: customBlockSource, offset: offsetToData, length: dataLength,
                   flags: flags, to: try model(theBuffer))
    }
}

@_cdecl("CMBlockBufferAppendBufferReference") @implementation
public func CMBlockBufferAppendBufferReference(_ theBuffer: CMBlockBuffer, _ targetBBuf: CMBlockBuffer, _ offsetToData: Int, _ dataLength: Int,
                                               _ flags: CMBlockBufferFlags) -> OSStatus {
    status { () throws(MediaError) in
        let buffer = try model(theBuffer), other = try model(targetBBuf)
        try buffer.append(other, offset: offsetToData, length: dataLength, mayBeEmpty: flags & permitsEmpty != 0)
        if flags & assuresNow != 0 { try buffer.assure() }
    }
}

@_cdecl("CMBlockBufferAssureBlockMemory") @implementation
public func CMBlockBufferAssureBlockMemory(_ theBuffer: CMBlockBuffer) -> OSStatus {
    status { () throws(MediaError) in try model(theBuffer).assure() }
}

@_cdecl("CMBlockBufferAccessDataBytes") @implementation
public func CMBlockBufferAccessDataBytes(_ theBuffer: CMBlockBuffer, _ offset: Int, _ length: Int, _ temporaryBlock: UnsafeMutableRawPointer,
                                         _ returnedPointerOut: UnsafeMutablePointer<UnsafeMutablePointer<CChar>?>) -> OSStatus {
    if isMissing(returnedPointerOut) { return MediaError.badPointer.code }
    returnedPointerOut.pointee = nil
    return status { () throws(MediaError) in
        let bytes = try model(theBuffer).accessBytes(offset: offset, length: length, temporary: temporaryBlock)
        returnedPointerOut.pointee = bytes.assumingMemoryBound(to: CChar.self)
    }
}

@_cdecl("CMBlockBufferCopyDataBytes") @implementation
public func CMBlockBufferCopyDataBytes(_ theSourceBuffer: CMBlockBuffer, _ offsetToData: Int, _ dataLength: Int,
                                       _ destination: UnsafeMutableRawPointer) -> OSStatus {
    status { () throws(MediaError) in try model(theSourceBuffer).copyBytes(offset: offsetToData, length: dataLength, to: destination) }
}

@_cdecl("CMBlockBufferReplaceDataBytes") @implementation
public func CMBlockBufferReplaceDataBytes(_ sourceBytes: UnsafeRawPointer, _ destinationBuffer: CMBlockBuffer, _ offsetIntoDestination: Int,
                                          _ dataLength: Int) -> OSStatus {
    status { () throws(MediaError) in try model(destinationBuffer).replaceBytes(offset: offsetIntoDestination, length: dataLength, with: sourceBytes) }
}

@_cdecl("CMBlockBufferFillDataBytes") @implementation
public func CMBlockBufferFillDataBytes(_ fillByte: CChar, _ destinationBuffer: CMBlockBuffer, _ offsetIntoDestination: Int,
                                       _ dataLength: Int) -> OSStatus {
    status { () throws(MediaError) in
        try model(destinationBuffer).fill(offset: offsetIntoDestination, length: dataLength, with: UInt8(bitPattern: fillByte))
    }
}

@_cdecl("CMBlockBufferGetDataPointer") @implementation
public func CMBlockBufferGetDataPointer(_ theBuffer: CMBlockBuffer, _ offset: Int, _ lengthAtOffsetOut: UnsafeMutablePointer<Int>?,
                                        _ totalLengthOut: UnsafeMutablePointer<Int>?,
                                        _ dataPointerOut: UnsafeMutablePointer<UnsafeMutablePointer<CChar>?>?) -> OSStatus {
    lengthAtOffsetOut?.pointee = 0
    dataPointerOut?.pointee = nil
    return status { () throws(MediaError) in
        let buffer = try model(theBuffer)
        totalLengthOut?.pointee = buffer.length
        let bytes = try buffer.contiguousBytes(at: offset)
        lengthAtOffsetOut?.pointee = bytes.count
        dataPointerOut?.pointee = bytes.baseAddress?.assumingMemoryBound(to: CChar.self)
    }
}

@_cdecl("CMBlockBufferGetDataLength") @implementation
public func CMBlockBufferGetDataLength(_ theBuffer: CMBlockBuffer) -> Int { (try? model(theBuffer))?.length ?? 0 }

@_cdecl("CMBlockBufferIsRangeContiguous") @implementation
public func CMBlockBufferIsRangeContiguous(_ theBuffer: CMBlockBuffer, _ offset: Int, _ length: Int) -> Bool {
    (try? model(theBuffer))?.isContiguous(offset: offset, length: length) ?? false
}

@_cdecl("CMBlockBufferIsEmpty") @implementation
public func CMBlockBufferIsEmpty(_ theBuffer: CMBlockBuffer) -> Bool { (try? model(theBuffer))?.isEmpty ?? true }
