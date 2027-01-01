// Sound.h's calls that write the header of a sound a program is about to
// record: SetupSndHeader, a format 1 'snd ' resource's, into a handle, and
// SetupAIFFHeader, an AIFF or AIFF-C file's, into an open file. The bytes are
// Graphite's (SampledSound.sndResource, AIFFHeader).
#if !canImport(Darwin) && !_pointerBitWidth(_64)
import Foundation
import GraphiteCore
import GraphiteSound

private let noError: Int16 = 0
private let parameterError: Int16 = -50
/// siInvalidCompression.
private let invalidCompression: Int16 = -223

// CarbonCore's Memory Manager and File Manager.
@_silgen_name("GetHandleSize")
private func handleSize(_ handle: UnsafeMutableRawPointer?) -> Int
@_silgen_name("FSWrite")
private func fileWrite(_ reference: Int16, _ count: UnsafeMutablePointer<Int>?, _ buffer: UnsafeRawPointer?) -> Int16

/// 'NONE': no compression.
private let uncompressed: GraphiteCore.FourCharCode = "NONE"

/// SetupSndHeader: fills a handle with a format 1 'snd ' resource for sampled
/// sound that is to follow it: the sampled synthesizer, one bufferCmd and a
/// sound header, whose length is given in `headerLen`. With no compression,
/// mono 8-bit sound has a standard header and other sound an extended one; a
/// compression type has a compressed one. The header's count is worked out
/// from `numBytes`. siInvalidCompression for a compression type that isn't
/// known, and paramErr for a handle too small for the header, which is not
/// resized.
@c(SetupSndHeader)
public func setupSndHeader(_ sndHandle: UnsafeMutablePointer<UnsafeMutableRawPointer?>?, _ numChannels: Int16, _ sampleRate: UInt32,
                           _ sampleSize: Int16, _ compressionType: UInt32, _ baseFrequency: Int16, _ numBytes: UInt,
                           _ headerLen: UnsafeMutablePointer<Int16>?) -> Int16 {
    guard let sndHandle, let memory = sndHandle.pointee, let headerLen, numChannels >= 1, sampleSize >= 1 else { return parameterError }
    let channels = Int(numChannels), bits = Int(sampleSize), bytes = Int(clamping: numBytes)
    let encoding: SoundEncoding
    let count: Int
    if GraphiteCore.FourCharCode(compressionType) == uncompressed {
        encoding = bits == 8 ? .unsigned8 : .signedBigEndian
        count = bytes / (channels * ((bits + 7) / 8))
    } else if let known = SoundEncoding(compressionType: GraphiteCore.FourCharCode(compressionType)), let packet = known.packet {
        encoding = known
        count = bytes / (channels * packet.bytes)
    } else {
        return invalidCompression
    }
    let sound = SampledSound(encoding: encoding, sampleRate: Double(sampleRate) / 65536, channels: channels,
                             bitsPerSample: encoding.isCompressed ? 16 : bits, count: count, data: [UInt8](),
                             baseNote: Int(baseFrequency))
    let header = sound.sndResource
    guard handleSize(sndHandle) >= header.count else { return parameterError }
    memory.copyMemory(from: header, byteCount: header.count)
    headerLen.pointee = Int16(header.count)
    return noError
}

/// SetupAIFFHeader: writes the start of an AIFF file, or of an AIFF-C file
/// for a compression type, at an open file's position, which is left after
/// it, where the samples go: the form, the common chunk and the sound data
/// chunk's header, whose sizes count `numBytes` of samples to come. A
/// `numFrames` of 0 is worked out from the bytes. siInvalidCompression for a
/// compression type that isn't known, and the File Manager's error for a file
/// that can't be written.
@c(SetupAIFFHeader)
public func setupAIFFHeader(_ fRefNum: Int16, _ numChannels: Int16, _ sampleRate: UInt32, _ sampleSize: Int16, _ compressionType: UInt32,
                            _ numBytes: UInt, _ numFrames: UInt) -> Int16 {
    guard numChannels >= 1, sampleSize >= 1 else { return parameterError }
    let type = GraphiteCore.FourCharCode(compressionType)
    guard let encoding = type == uncompressed ? .signedBigEndian : SoundEncoding(compressionType: type) else { return invalidCompression }
    let header = AIFFHeader.bytes(encoding: encoding, channels: Int(numChannels), sampleRate: Double(sampleRate) / 65536,
                                  bitsPerSample: Int(sampleSize), byteCount: Int(clamping: numBytes),
                                  frames: numFrames == 0 ? nil : Int(clamping: numFrames))
    var count = header.count
    return fileWrite(fRefNum, &count, header)
}
#endif
