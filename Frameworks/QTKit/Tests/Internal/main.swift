// Objects a program cannot make itself: only the framework hands them out. This is compiled
// together with the framework's sources, to reach their initializers.
import AVFAudio
import CoreMedia
import Foundation
import ObjectiveC

func seconds(_ time: QTTime) -> Double {
    var seconds = 0.0
    return QTGetTimeInterval(time, &seconds) ? seconds : .nan
}

/// Packets of `sizes` bytes, a frame of 1/`rate` seconds each, starting at two seconds.
func soundBuffer(_ format: AudioStreamBasicDescription, sizes: [Int]) throws -> CMSampleBuffer {
    var bytes = (0..<sizes.reduce(0, +)).map { UInt8(truncatingIfNeeded: $0) }
    let block = try CMBlockBuffer(length: bytes.count)
    try bytes.withUnsafeMutableBytes { try block.replaceDataBytes(with: UnsafeRawBufferPointer($0)) }
    let rate = CMTimeScale(format.mSampleRate)
    return try CMSampleBuffer(
        dataBuffer: block, formatDescription: CMAudioFormatDescription(audioStreamBasicDescription: format),
        numSamples: sizes.count,
        sampleTimings: [CMSampleTimingInfo(duration: CMTime(value: 1, timescale: rate),
                                           presentationTimeStamp: CMTime(value: 2, timescale: 1), decodeTimeStamp: .invalid)],
        sampleSizes: Set(sizes).count == 1 ? [sizes[0]] : sizes)
}

let pcm = AudioStreamBasicDescription(
    mSampleRate: 48000, mFormatID: kAudioFormatLinearPCM, mFormatFlags: kAudioFormatFlagIsSignedInteger | kAudioFormatFlagIsPacked,
    mBytesPerPacket: 4, mFramesPerPacket: 1, mBytesPerFrame: 4, mChannelsPerFrame: 2, mBitsPerChannel: 16, mReserved: 0)

let samples = QTSampleBuffer(try soundBuffer(pcm, sizes: [4, 4, 4]))!
precondition(samples.numberOfSamples() == 3 && samples.lengthForAllSamples() == 12)
precondition(seconds(samples.presentationTime()) == 2 && seconds(samples.decodeTime()) == 2)
precondition(abs(seconds(samples.duration()) - 3.0 / 48000) < 1e-9)
precondition(samples.bytesForAllSamples()!.load(fromByteOffset: 11, as: UInt8.self) == 11)
precondition(Int(bitPattern: samples.bytesForAllSamples()) % 16 == 0)
let list = samples.audioBufferList(withOptions: 1)!
precondition(list.pointee.mNumberBuffers == 1 && list.pointee.mBuffers.mDataByteSize == 12 && list.pointee.mBuffers.mNumberChannels == 2)
precondition(list == samples.audioBufferList(withOptions: 1))

// Packets all of one size need no descriptions; others are laid end to end.
var packets = [AudioStreamPacketDescription](repeating: .init(mStartOffset: -1, mVariableFramesInPacket: 0, mDataByteSize: 0), count: 2)
precondition(!samples.getAudioStreamPacketDescriptions(&packets, in: NSRange(location: 0, length: 2)) && packets[0].mStartOffset == -1)
var aac = pcm
(aac.mFormatID, aac.mFormatFlags, aac.mBytesPerPacket, aac.mFramesPerPacket) = (kAudioFormatMPEG4AAC, 0, 0, 1024)
(aac.mBytesPerFrame, aac.mBitsPerChannel) = (0, 0)
let compressed = QTSampleBuffer(try soundBuffer(aac, sizes: [5, 7, 9]))!
precondition(compressed.getAudioStreamPacketDescriptions(&packets, in: NSRange(location: 1, length: 2)))
precondition(packets[0].mStartOffset == 5 && packets[0].mDataByteSize == 7 && packets[1].mStartOffset == 12 && packets[1].mDataByteSize == 9)

// The use count starts at one, and the samples go when it reaches zero.
samples.incrementSampleUseCount()
precondition(samples.sampleUseCount() == 2)
samples.decrementSampleUseCount()
precondition(samples.bytesForAllSamples() != nil)
samples.decrementSampleUseCount()
precondition(samples.sampleUseCount() == 0 && samples.numberOfSamples() == 3)

// Formats.
let sound = compressed.formatDescription()!
precondition(sound.mediaType() == QTMediaTypeSound && sound.formatType() == kAudioFormatMPEG4AAC)
precondition(sound.isEqual(to: compressed.formatDescription()!) && !sound.isEqual(to: samples.formatDescription()!))
var stored = AudioStreamBasicDescription()
(sound.attribute(forKey: QTFormatDescriptionAudioStreamBasicDescriptionAttribute) as! NSValue)
    .getValue(&stored, size: MemoryLayout<AudioStreamBasicDescription>.size)
precondition(stored.mSampleRate == 48000 && stored.mChannelsPerFrame == 2)

let picture = QTFormatDescription(try CMVideoFormatDescription(videoCodecType: .h264, width: 1920, height: 1080))
precondition(picture.mediaType() == QTMediaTypeVideo && picture.localizedFormatSummary()!.contains("1920"))
precondition((picture.value(forKey: QTFormatDescriptionVideoEncodedPixelsSizeAttribute) as! NSValue).sizeValue == NSSize(width: 1920, height: 1080))
let description = picture.quickTimeSampleDescription()!
precondition(description.withUnsafeBytes { $0.loadUnaligned(as: UInt32.self) } == UInt32(description.count))
precondition(description.withUnsafeBytes { $0.loadUnaligned(fromByteOffset: 32, as: UInt16.self) } == 1920)

// Metadata.
let title = QTMetadataItem(key: "title" as NSString, keySpace: QTMetadataKeySpaceCommon, locale: Locale(identifier: "en_US"),
                           time: QTMakeTime(1, 2), value: "Hi" as NSString)
let tempo = QTMetadataItem(key: 5 as NSNumber, keySpace: QTMetadataKeySpaceID3, value: "120" as NSString)
precondition(title.stringValue == "Hi" && title.numberValue == nil && title.dateValue == nil && title.dataValue == nil)
precondition(tempo.numberValue == 120 && QTTimeIsIndefinite(tempo.time))
let items: [Any] = [title, tempo]
precondition(QTMetadataItem.metadataItems(from: items, withKey: "title", keySpace: QTMetadataKeySpaceCommon).count == 1)
precondition(QTMetadataItem.metadataItems(from: items, withKey: "title", keySpace: QTMetadataKeySpaceID3).isEmpty)
precondition(QTMetadataItem.metadataItems(from: items, withKey: nil, keySpace: QTMetadataKeySpaceID3).count == 1)
precondition(QTMetadataItem.metadataItems(from: items, with: Locale(identifier: "en_US")).count == 1)
precondition(title.copy() as AnyObject === title)
let changeable = title.mutableCopy() as! QTMetadataItem
precondition(NSStringFromClass(type(of: changeable)) == "QTMutableMetadataItem" && changeable.stringValue == "Hi")
let archive = try NSKeyedArchiver.archivedData(withRootObject: title, requiringSecureCoding: false)
let unarchiver = try NSKeyedUnarchiver(forReadingFrom: archive)
unarchiver.requiresSecureCoding = false
let restored = unarchiver.decodeObject(forKey: NSKeyedArchiveRootObjectKey) as! QTMetadataItem
precondition(restored.key as? String == "title" && restored.locale?.identifier == "en_US" && restored.time.timeScale == 2)

try checkCapture()

print("QTKit objects: all checks passed")
