import CoreAudio
import CoreMedia
import CoreMediaPrivate
import Foundation

/// Where the packets of audio are in the data, in memory that programs get a pointer to.
final class PacketDescriptions {
    let list: UnsafeMutableBufferPointer<AudioStreamPacketDescription>

    init(_ packets: some Collection<AudioStreamPacketDescription>) {
        list = .allocate(capacity: packets.count)
        _ = list.initialize(from: packets)
    }

    deinit { list.deallocate() }

    var byteCount: Int { list.count * MemoryLayout<AudioStreamPacketDescription>.stride }

    /// Those of some packets, for data that starts with the first of them.
    func part(_ range: Range<Int>) -> PacketDescriptions {
        var offset: Int64 = 0
        return PacketDescriptions(list[range].map { packet in
            defer { offset += Int64(packet.mDataByteSize) }
            var packet = packet
            packet.mStartOffset = offset
            return packet
        })
    }
}

private let wrongMedia = MediaError(kCMSampleBufferError_InvalidMediaTypeForOperation), notReady = MediaError(kCMSampleBufferError_BufferNotReady)

extension AudioStreamBasicDescription {
    /// How many buffers a list has for this audio: one, or one for each channel if they aren't mixed.
    fileprivate var bufferCount: Int {
        mFormatID == kAudioFormatLinearPCM && mFormatFlags & kAudioFormatFlagIsNonInterleaved != 0 ? max(Int(mChannelsPerFrame), 1) : 1
    }
}

private func stream(of buffer: SampleBufferObject, orThrow error: MediaError) throws(MediaError) -> AudioStreamBasicDescription {
    guard let stream = buffer.format?.audio?.stream.pointee else { throw error }
    return stream
}

private func createAudio(_ out: UnsafeMutablePointer<CMSampleBuffer?>, _ data: CMBlockBuffer?, isReady: Bool, _ make: ((CMSampleBuffer) -> OSStatus)?,
                         _ formatDescription: CMFormatDescription, _ count: Int, _ start: CMTime,
                         _ packets: UnsafePointer<AudioStreamPacketDescription>?) -> OSStatus {
    createSampleBuffer(out, isReady: isReady, make) { (readiness) throws(MediaError) in
        guard let format = format(formatDescription), let stream = format.audio?.stream.pointee, stream.mSampleRate >= 1,
              stream.mSampleRate <= Double(Int32.max), count >= 0, packets != nil || stream.mBytesPerPacket != 0 else { throw .missingSample }
        let duration = MediaTime(value: Int64(max(stream.mFramesPerPacket, 1)), scale: Int32(stream.mSampleRate))
        let timing = MediaSampleTiming(duration: duration, presentation: MediaTime(start), decode: .invalid)
        let list = packets.map { PacketDescriptions(UnsafeBufferPointer(start: $0, count: count)) }
        // Of channels that are apart, no sample has its bytes in one place.
        let sizes = list?.list.map { Int($0.mDataByteSize) } ?? (stream.bufferCount == 1 ? [Int(stream.mBytesPerPacket)] : [])
        return SampleBufferObject(data: object(data), format: format, timings: try MediaSampleTimings(count: count, entries: count == 0 ? [] : [timing]),
                                  sizes: try MediaSampleSizes(count: count, entries: count == 0 ? [] : sizes), packets: list, readiness: readiness)
    }
}

@_cdecl("CMAudioSampleBufferCreateWithPacketDescriptions") @implementation
public func CMAudioSampleBufferCreateWithPacketDescriptions(
    _ allocator: CFAllocator?, _ dataBuffer: CMBlockBuffer?, _ dataReady: Bool, _ makeDataReadyCallback: CMSampleBufferMakeDataReadyCallback?,
    _ makeDataReadyRefcon: UnsafeMutableRawPointer?, _ formatDescription: CMFormatDescription, _ numSamples: CMItemCount,
    _ presentationTimeStamp: CMTime, _ packetDescriptions: UnsafePointer<AudioStreamPacketDescription>?,
    _ sampleBufferOut: UnsafeMutablePointer<CMSampleBuffer?>) -> OSStatus {
    let make = makeDataReadyCallback.map { callback in { (buffer: CMSampleBuffer) in callback(buffer, makeDataReadyRefcon) } }
    return createAudio(sampleBufferOut, dataBuffer, isReady: dataReady, make, formatDescription, numSamples, presentationTimeStamp, packetDescriptions)
}

@_cdecl("CMAudioSampleBufferCreateWithPacketDescriptionsAndMakeDataReadyHandler") @implementation
public func CMAudioSampleBufferCreateWithPacketDescriptionsAndMakeDataReadyHandler(
    _ allocator: CFAllocator?, _ dataBuffer: CMBlockBuffer?, _ dataReady: Bool, _ formatDescription: CMFormatDescription, _ numSamples: CMItemCount,
    _ presentationTimeStamp: CMTime, _ packetDescriptions: UnsafePointer<AudioStreamPacketDescription>?,
    _ sampleBufferOut: UnsafeMutablePointer<CMSampleBuffer?>, _ makeDataReadyHandler: CMSampleBufferMakeDataReadyHandler?) -> OSStatus {
    createAudio(sampleBufferOut, dataBuffer, isReady: dataReady, makeDataReadyHandler, formatDescription, numSamples, presentationTimeStamp,
                packetDescriptions)
}

@_cdecl("CMAudioSampleBufferCreateReadyWithPacketDescriptions") @implementation
public func CMAudioSampleBufferCreateReadyWithPacketDescriptions(
    _ allocator: CFAllocator?, _ dataBuffer: CMBlockBuffer, _ formatDescription: CMFormatDescription, _ numSamples: CMItemCount,
    _ presentationTimeStamp: CMTime, _ packetDescriptions: UnsafePointer<AudioStreamPacketDescription>?,
    _ sampleBufferOut: UnsafeMutablePointer<CMSampleBuffer?>) -> OSStatus {
    if isMissing(dataBuffer) { return MediaError.missingSample.code }
    return createAudio(sampleBufferOut, dataBuffer, isReady: true, nil, formatDescription, numSamples, presentationTimeStamp, packetDescriptions)
}

// MARK: - Lists of buffers

@_cdecl("CMSampleBufferSetDataBufferFromAudioBufferList") @implementation
public func CMSampleBufferSetDataBufferFromAudioBufferList(_ sbuf: CMSampleBuffer, _ blockBufferStructureAllocator: CFAllocator?,
                                                           _ blockBufferBlockAllocator: CFAllocator?, _ flags: UInt32,
                                                           _ bufferList: UnsafePointer<AudioBufferList>) -> OSStatus {
    withValid(sbuf) { (buffer) throws(MediaError) in
        if isMissing(bufferList) { throw .missingSample }
        _ = try stream(of: buffer, orThrow: wrongMedia)
        let parts = UnsafeMutableAudioBufferListPointer(UnsafeMutablePointer(mutating: bufferList))
        let size = parts.reduce(0) { $0 + Int($1.mDataByteSize) }, owner = blockBufferBlockAllocator ?? CFAllocatorGetDefault().takeUnretainedValue()
        // Aligned for vectors, whether the program asks for it or not.
        let memory = MediaMemory(start: nil, size: size, allocate: { CFAllocatorAllocate(owner, $0, 0) }, free: { memory, _ in
            CFAllocatorDeallocate(owner, memory)
        })
        let data = MediaBlockBuffer()
        try data.append(memory, offset: 0, length: size)
        try memory.assure()
        var offset = 0
        for part in parts {
            guard let bytes = part.mData, part.mDataByteSize > 0 else { continue }
            try data.replaceBytes(offset: offset, length: Int(part.mDataByteSize), with: bytes)
            offset += Int(part.mDataByteSize)
        }
        try buffer.setData(BlockBufferObject(data))
        try buffer.readiness.setReady()
    }
}

@_cdecl("CMSampleBufferGetAudioBufferListWithRetainedBlockBuffer") @implementation
public func CMSampleBufferGetAudioBufferListWithRetainedBlockBuffer(
    _ sbuf: CMSampleBuffer, _ bufferListSizeNeededOut: UnsafeMutablePointer<Int>?, _ bufferListOut: UnsafeMutablePointer<AudioBufferList>?,
    _ bufferListSize: Int, _ blockBufferStructureAllocator: CFAllocator?, _ blockBufferBlockAllocator: CFAllocator?, _ flags: UInt32,
    _ blockBufferOut: UnsafeMutablePointer<CMBlockBuffer?>?) -> OSStatus {
    withValid(sbuf) { (buffer) throws(MediaError) in
        let stream = try stream(of: buffer, orThrow: .badFormat), count = stream.bufferCount
        let needed = AudioBufferList.sizeInBytes(maximumBuffers: count)
        bufferListSizeNeededOut?.pointee = needed
        guard let bufferListOut else { return }
        guard let blockBufferOut else { throw .missingSample }
        if bufferListSize < needed { throw MediaError(kCMSampleBufferError_ArrayTooSmall) }
        guard buffer.readiness.state == .ready, let data = buffer.data?.model else { throw notReady }
        let owner = blockBufferBlockAllocator ?? CFAllocatorGetDefault().takeUnretainedValue()
        let mustAlign = flags & kCMSampleBufferFlag_AudioBufferList_Assure16ByteAlignment != 0
        let isAligned = (try? data.contiguousBytes(at: 0)).map { Int(bitPattern: $0.baseAddress) % 16 == 0 } ?? false
        let whole = try data.contiguousBuffer(offset: 0, length: 0, alwaysCopies: mustAlign && !isAligned) { size in
            MediaMemory(start: nil, size: size, allocate: { CFAllocatorAllocate(owner, $0, 0) }, free: { memory, _ in
                CFAllocatorDeallocate(owner, memory)
            })
        }
        let bytes = try whole.contiguousBytes(at: 0), size = whole.length / count
        bufferListOut.pointee.mNumberBuffers = UInt32(count)
        let list = UnsafeMutableAudioBufferListPointer(bufferListOut)
        for index in 0..<count {
            list[index] = AudioBuffer(mNumberChannels: count == 1 ? stream.mChannelsPerFrame : 1, mDataByteSize: UInt32(size),
                                      mData: bytes.baseAddress! + index * size)
        }
        blockBufferOut.initialize(to: reference(BlockBufferObject(whole)))
    }
}

@_cdecl("CMSampleBufferCopyPCMDataIntoAudioBufferList") @implementation
public func CMSampleBufferCopyPCMDataIntoAudioBufferList(_ sbuf: CMSampleBuffer, _ frameOffset: Int32, _ numFrames: Int32,
                                                         _ bufferList: UnsafeMutablePointer<AudioBufferList>) -> OSStatus {
    withValid(sbuf) { (buffer) throws(MediaError) in
        let stream = try stream(of: buffer, orThrow: wrongMedia)
        if stream.mFormatID != kAudioFormatLinearPCM { throw wrongMedia }
        if isMissing(bufferList) { throw .missingSample }
        guard buffer.readiness.state == .ready, let data = buffer.data?.model else { throw notReady }
        guard frameOffset >= 0, numFrames >= 0, Int(frameOffset) + Int(numFrames) <= buffer.timings.count else { throw MediaSampleTimings.outOfRange }
        let list = UnsafeMutableAudioBufferListPointer(bufferList), count = stream.bufferCount
        let size = Int(numFrames) * Int(stream.mBytesPerFrame), start = Int(frameOffset) * Int(stream.mBytesPerFrame)
        guard list.count >= count, list.prefix(count).allSatisfy({ $0.mData != nil && Int($0.mDataByteSize) >= size }) else { throw .missingSample }
        for index in 0..<count {
            if size > 0 { try data.copyBytes(offset: index * (data.length / count) + start, length: size, to: list[index].mData!) }
            list[index].mDataByteSize = UInt32(size)
        }
    }
}

// MARK: - Packets

@_cdecl("CMSampleBufferGetAudioStreamPacketDescriptionsPtr") @implementation
public func CMSampleBufferGetAudioStreamPacketDescriptionsPtr(
    _ sbuf: CMSampleBuffer, _ packetDescriptionsPointerOut: UnsafeMutablePointer<UnsafePointer<AudioStreamPacketDescription>?>?,
    _ packetDescriptionsSizeOut: UnsafeMutablePointer<Int>?) -> OSStatus {
    withValid(sbuf) { (buffer) throws(MediaError) in
        _ = try stream(of: buffer, orThrow: wrongMedia)
        packetDescriptionsPointerOut?.pointee = buffer.packets.map { UnsafePointer($0.list.baseAddress!) }
        packetDescriptionsSizeOut?.pointee = buffer.packets?.byteCount ?? 0
    }
}

@_cdecl("CMSampleBufferGetAudioStreamPacketDescriptions") @implementation
public func CMSampleBufferGetAudioStreamPacketDescriptions(_ sbuf: CMSampleBuffer, _ packetDescriptionsSize: Int,
                                                           _ packetDescriptionsOut: UnsafeMutablePointer<AudioStreamPacketDescription>?,
                                                           _ packetDescriptionsSizeNeededOut: UnsafeMutablePointer<Int>?) -> OSStatus {
    withValid(sbuf) { (buffer) throws(MediaError) in
        _ = try stream(of: buffer, orThrow: wrongMedia)
        let size = buffer.packets?.byteCount ?? 0
        packetDescriptionsSizeNeededOut?.pointee = size
        guard let packetDescriptionsOut, let list = buffer.packets?.list else { return }
        if packetDescriptionsSize < size { throw MediaError(kCMSampleBufferError_ArrayTooSmall) }
        for (index, packet) in list.enumerated() { packetDescriptionsOut[index] = packet }
    }
}
