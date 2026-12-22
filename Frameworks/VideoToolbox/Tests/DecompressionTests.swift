import CoreMedia
import CoreVideo
import Foundation
import VideoToolbox

// These run against the system's framework too: where it answers otherwise, a comment says so.

/// Five H.264 pictures of 64 by 32: a checkerboard of luma 40 and 200 in 8-pixel squares, which
/// moves three pixels a picture. Only the first is a keyframe.
private enum Stream {
    static let configuration = Data(base64Encoded: "AWQACv/hABtnZAAKrLIItgLUCAgFAAADAAEAAAMAPA8SJkgBAAZo68PLIsD9+PgA")!
    static let pictures = [
        "AAAAKWWIhBn//RS/+ZX0WAJ/QZQoOG5BXWSvB0rivMoR56u/J2oJVUT7iS5H",
        "AAAANEGaOxCX2StH6xsDDZKCNGOaHxN/RjMEKkb3q9aOv01Db9Bhv14lMTFfLaghSkXdJjFyp1A=",
        "AAAAD0GaTwhkymELf9lUZxHeuQ==",
        "AAAAMUGacnhDyZTAhb/ZVGdJt0s8E/T4E34p+iUPq8XEHIYhApUm8PrPE2mGtAM/cvqvPHw=",
        "AAAAEEGaknhDyZTAhj/dRgEbKXE=",
    ].map { Data(base64Encoded: $0)! }

    static func description(
        codec: CMVideoCodecType = kCMVideoCodecType_H264, width: Int32 = 64, configuration: Data? = configuration
    ) -> CMVideoFormatDescription {
        let extensions = configuration.map { [kCMFormatDescriptionExtension_SampleDescriptionExtensionAtoms: ["avcC": $0]] as CFDictionary }
        var made: CMVideoFormatDescription?
        precondition(CMVideoFormatDescriptionCreate(
            allocator: nil, codecType: codec, width: width, height: 32, extensions: extensions, formatDescriptionOut: &made
        ) == noErr)
        return made!
    }

    /// A buffer of some of the pictures, each shown for a thirtieth of a second.
    static func sample(_ indices: ClosedRange<Int>, _ description: CMVideoFormatDescription = description()) -> CMSampleBuffer {
        let data = indices.reduce(Data()) { $0 + pictures[$1] }
        var block: CMBlockBuffer?
        precondition(CMBlockBufferCreateWithMemoryBlock(
            allocator: nil, memoryBlock: nil, blockLength: data.count, blockAllocator: nil, customBlockSource: nil, offsetToData: 0,
            dataLength: data.count, flags: kCMBlockBufferAssureMemoryNowFlag, blockBufferOut: &block
        ) == noErr)
        data.withUnsafeBytes {
            precondition(CMBlockBufferReplaceDataBytes(with: $0.baseAddress!, blockBuffer: block!, offsetIntoDestination: 0, dataLength: data.count) == noErr)
        }
        let timings = indices.map { CMSampleTimingInfo(duration: time(1), presentationTimeStamp: time($0), decodeTimeStamp: time($0)) }
        let sizes = indices.map { pictures[$0].count }
        var made: CMSampleBuffer?
        precondition(CMSampleBufferCreateReady(
            allocator: nil, dataBuffer: block, formatDescription: description, sampleCount: indices.count, sampleTimingEntryCount: timings.count,
            sampleTimingArray: timings, sampleSizeEntryCount: sizes.count, sampleSizeArray: sizes, sampleBufferOut: &made
        ) == noErr)
        let attachments = CMSampleBufferGetSampleAttachmentsArray(made!, createIfNecessary: true) as! [NSMutableDictionary]
        for (attachment, index) in zip(attachments, indices) where index > 0 { attachment[kCMSampleAttachmentKey_NotSync] = true }
        return made!
    }

    static func time(_ picture: Int) -> CMTime { CMTime(value: CMTimeValue(picture), timescale: 30) }

    static func luma(x: Int, picture: Int) -> Int { (x + picture * 3) / 8 % 2 == 0 ? 40 : 200 }

    /// Whether a buffer's first row of luma is a picture's, away from the squares' edges.
    static func isPicture(_ picture: Int, _ buffer: CVPixelBuffer) -> Bool {
        CVPixelBufferLockBaseAddress(buffer, .readOnly)
        defer { CVPixelBufferUnlockBaseAddress(buffer, .readOnly) }
        let row = CVPixelBufferGetBaseAddressOfPlane(buffer, 0)!.assumingMemoryBound(to: UInt8.self)
        return (2..<62).allSatisfy { x in
            let expected = luma(x: x, picture: picture)
            guard luma(x: x - 2, picture: picture) == expected, luma(x: x + 2, picture: picture) == expected else { return true }
            return abs(Int(row[x]) - expected) <= 10
        }
    }
}

private struct Output {
    var status: OSStatus
    var flags: VTDecodeInfoFlags
    var image: CVImageBuffer?
    var time: CMTime
    var duration: CMTime
}

private final class Outputs: @unchecked Sendable {
    private let lock = NSLock()
    private var stored: [Output] = []
    var all: [Output] { lock.withLock { stored } }
    func append(_ output: Output) { lock.withLock { stored.append(output) } }
}

private func makeSession(_ attributes: [CFString: Any]? = nil) -> VTDecompressionSession {
    var session: VTDecompressionSession?
    precondition(VTDecompressionSessionCreate(
        allocator: nil, formatDescription: Stream.description(), decoderSpecification: nil, imageBufferAttributes: attributes as CFDictionary?,
        outputCallback: nil, decompressionSessionOut: &session
    ) == noErr)
    precondition(CFGetTypeID(session!) == VTDecompressionSessionGetTypeID())
    return session!
}

@discardableResult
private func decode(_ session: VTDecompressionSession, _ sample: CMSampleBuffer, _ flags: VTDecodeFrameFlags = [], to outputs: Outputs) -> OSStatus {
    VTDecompressionSessionDecodeFrame(session, sampleBuffer: sample, flags: flags, infoFlagsOut: nil) {
        outputs.append(Output(status: $0, flags: $1, image: $2, time: $3, duration: $4))
    }
}

private func runDecompressionPictureTests() {
    let session = makeSession(), outputs = Outputs()
    for index in 0..<5 {
        var flags = VTDecodeInfoFlags.frameDropped
        precondition(VTDecompressionSessionDecodeFrame(session, sampleBuffer: Stream.sample(index...index), flags: [], infoFlagsOut: &flags) {
            outputs.append(Output(status: $0, flags: $1, image: $2, time: $3, duration: $4))
        } == noErr)
        precondition(flags == [] && outputs.all.count == index + 1)
        let output = outputs.all[index]
        precondition(output.status == noErr && output.flags == [] && output.time == Stream.time(index) && output.duration == Stream.time(1))
        precondition(CVPixelBufferGetPixelFormatType(output.image!) == kCVPixelFormatType_420YpCbCr8BiPlanarVideoRange)
        precondition(CVPixelBufferGetWidth(output.image!) == 64 && CVPixelBufferGetHeight(output.image!) == 32)
        precondition(CVPixelBufferGetIOSurface(output.image!) != nil)
        // The stream says no color, so it's what video of its size usually has.
        let matrix = CVBufferCopyAttachment(output.image!, kCVImageBufferYCbCrMatrixKey, nil) as? String
        precondition(matrix == kCVImageBufferYCbCrMatrix_ITU_R_601_4 as String)
        precondition(Stream.isPicture(index, output.image!))
    }
    precondition(VTDecompressionSessionFinishDelayedFrames(session) == noErr)
    precondition(VTDecompressionSessionWaitForAsynchronousFrames(session) == noErr && outputs.all.count == 5)
    VTDecompressionSessionInvalidate(session)

    // Several samples in one buffer.
    let several = Outputs()
    precondition(decode(makeSession(), Stream.sample(0...4), to: several) == noErr)
    precondition(several.all.map(\.time) == (0..<5).map(Stream.time) && several.all.allSatisfy { $0.image != nil })

    // On another thread, or the caller's, and all done after waiting.
    let asynchronous = Outputs(), later = makeSession()
    for index in 0..<5 { precondition(decode(later, Stream.sample(index...index), ._EnableAsynchronousDecompression, to: asynchronous) == noErr) }
    precondition(VTDecompressionSessionWaitForAsynchronousFrames(later) == noErr)
    precondition(asynchronous.all.map(\.time) == (0..<5).map(Stream.time))
    precondition(asynchronous.all.enumerated().allSatisfy { Stream.isPicture($0.offset, $0.element.image!) })

    let silent = Outputs()
    precondition(decode(makeSession(), Stream.sample(0...0), ._DoNotOutputFrame, to: silent) == noErr)
    precondition(silent.all.count == 1 && silent.all[0].status == noErr && silent.all[0].image == nil)

    // Pictures whose keyframe the session hasn't seen.
    let lost = Outputs(), unprepared = makeSession()
    for index in 1...2 { precondition(decode(unprepared, Stream.sample(index...index), to: lost) == noErr) }
    VTDecompressionSessionWaitForAsynchronousFrames(unprepared)
    precondition(lost.all.count == 2 && lost.all.allSatisfy { $0.status == -8969 && $0.image == nil })
}

private func runDecompressionFormatTests() {
    func first(_ attributes: [CFString: Any]) -> Output {
        let outputs = Outputs()
        precondition(decode(makeSession(attributes), Stream.sample(0...0), to: outputs) == noErr)
        return outputs.all[0]
    }
    let bgra = first([kCVPixelBufferPixelFormatTypeKey: kCVPixelFormatType_32BGRA])
    precondition(bgra.status == noErr && bgra.flags == .imageBufferModifiable)
    precondition(CVPixelBufferGetPixelFormatType(bgra.image!) == kCVPixelFormatType_32BGRA)
    CVPixelBufferLockBaseAddress(bgra.image!, .readOnly)
    let pixels = CVPixelBufferGetBaseAddress(bgra.image!)!.assumingMemoryBound(to: UInt8.self)
    // Video range's 40 and 200, in full range.
    precondition(abs(Int(pixels[4 * 4]) - 28) <= 10 && pixels[4 * 4 + 3] == 255 && abs(Int(pixels[12 * 4 + 1]) - 214) <= 10)
    CVPixelBufferUnlockBaseAddress(bgra.image!, .readOnly)

    let small = first([kCVPixelBufferWidthKey: 32, kCVPixelBufferHeightKey: 16])
    precondition(small.flags == .imageBufferModifiable && CVPixelBufferGetWidth(small.image!) == 32 && CVPixelBufferGetHeight(small.image!) == 16)
    let narrow = first([kCVPixelBufferWidthKey: 32])
    precondition(CVPixelBufferGetWidth(narrow.image!) == 32 && CVPixelBufferGetHeight(narrow.image!) == 32)
    // Of several formats, the stream's own.
    let own = kCVPixelFormatType_420YpCbCr8BiPlanarVideoRange
    let listed = first([kCVPixelBufferPixelFormatTypeKey: [kCVPixelFormatType_32BGRA, own]])
    precondition(listed.flags == [] && CVPixelBufferGetPixelFormatType(listed.image!) == own)
    for type in [
        kCVPixelFormatType_32ARGB, kCVPixelFormatType_422YpCbCr8, kCVPixelFormatType_422YpCbCr8_yuvs, kCVPixelFormatType_422YpCbCr8BiPlanarVideoRange,
        kCVPixelFormatType_444YpCbCr8BiPlanarVideoRange, kCVPixelFormatType_OneComponent8, kCVPixelFormatType_24RGB,
        kCVPixelFormatType_420YpCbCr10BiPlanarVideoRange, kCVPixelFormatType_420YpCbCr8BiPlanarFullRange,
    ] {
        let output = first([kCVPixelBufferPixelFormatTypeKey: type])
        precondition(output.status == noErr && output.flags == .imageBufferModifiable && CVPixelBufferGetPixelFormatType(output.image!) == type)
    }
    let unknown = first([kCVPixelBufferPixelFormatTypeKey: 0x6162_6364])
    precondition(unknown.status == kCVReturnInvalidPixelFormat && unknown.image == nil)

    var black: CVPixelBuffer?
    precondition(VTDecompressionSessionCopyBlackPixelBuffer(makeSession(), pixelBufferOut: &black) == noErr)
    precondition(CVPixelBufferGetPixelFormatType(black!) == own && CVPixelBufferGetWidth(black!) == 64 && CVPixelBufferGetHeight(black!) == 32)
    CVPixelBufferLockBaseAddress(black!, .readOnly)
    precondition(CVPixelBufferGetBaseAddressOfPlane(black!, 0)!.load(as: UInt8.self) == 16)
    precondition(CVPixelBufferGetBaseAddressOfPlane(black!, 1)!.load(as: UInt8.self) == 128)
    CVPixelBufferUnlockBaseAddress(black!, .readOnly)

    let session = makeSession()
    precondition(VTDecompressionSessionCanAcceptFormatDescription(session, formatDescription: Stream.description()))
    precondition(!VTDecompressionSessionCanAcceptFormatDescription(session, formatDescription: Stream.description(width: 128)))
    precondition(!VTDecompressionSessionCanAcceptFormatDescription(session, formatDescription: Stream.description(configuration: nil)))
    precondition(!VTDecompressionSessionCanAcceptFormatDescription(session, formatDescription: Stream.description(codec: kCMVideoCodecType_HEVC)))
    let other = Stream.sample(0...0, Stream.description(configuration: nil))
    precondition(decode(session, other, to: Outputs()) == kVTFormatDescriptionChangeNotSupportedErr)
}

private func runDecompressionReceiverTests() {
    let outputs = Outputs()
    var record = VTDecompressionOutputCallbackRecord(
        decompressionOutputCallback: { refCon, frameRefCon, status, flags, image, time, duration in
            precondition(Int(bitPattern: frameRefCon) == 42)
            Unmanaged<Outputs>.fromOpaque(refCon!).takeUnretainedValue().append(Output(status: status, flags: flags, image: image, time: time, duration: duration))
        },
        decompressionOutputRefCon: Unmanaged.passUnretained(outputs).toOpaque()
    )
    var made: VTDecompressionSession?
    precondition(VTDecompressionSessionCreate(
        allocator: nil, formatDescription: Stream.description(), decoderSpecification: nil, imageBufferAttributes: nil, outputCallback: &record,
        decompressionSessionOut: &made
    ) == noErr)
    let session = made!, frame = UnsafeMutableRawPointer(bitPattern: 42)
    precondition(VTDecompressionSessionDecodeFrame(session, sampleBuffer: Stream.sample(0...0), flags: [], frameRefcon: frame, infoFlagsOut: nil) == noErr)
    precondition(VTDecompressionSessionDecodeFrame(
        session, sampleBuffer: Stream.sample(1...1), flags: [], frameOptions: [:] as CFDictionary, frameRefcon: frame, infoFlagsOut: nil
    ) == noErr)
    precondition(outputs.all.map(\.time) == [Stream.time(0), Stream.time(1)] && Stream.isPicture(1, outputs.all[1].image!))
    // A session with a callback takes no handler, and one without needs one.
    precondition(decode(session, Stream.sample(2...2), to: outputs) == kVTParameterErr)
    let handled = makeSession()
    precondition(VTDecompressionSessionDecodeFrame(handled, sampleBuffer: Stream.sample(0...0), flags: [], frameRefcon: nil, infoFlagsOut: nil) == kVTParameterErr)

    precondition(VTDecompressionSessionDecodeFrame(handled, sampleBuffer: Stream.sample(0...0), flags: [], frameOptions: nil, infoFlagsOut: nil) {
        outputs.append(Output(status: $0, flags: $1, image: $2, time: $3, duration: $4))
    } == noErr)
    precondition(outputs.all.count == 3 && Stream.isPicture(0, outputs.all[2].image!))
    // The handler that takes groups gets one picture as one.
    precondition(VTDecompressionSessionDecodeFrame(handled, sampleBuffer: Stream.sample(1...1), flags: [], infoFlagsOut: nil, completionHandler: {
        precondition($3 == nil)
        outputs.append(Output(status: $0, flags: $1, image: $2, time: $4, duration: $5))
    }) == noErr)
    precondition(outputs.all.count == 4 && Stream.isPicture(1, outputs.all[3].image!) && outputs.all[3].duration == Stream.time(1))
    precondition(__VTDecompressionSessionDecodeFrameWithMultiImageCapableOutputHandler(handled, Stream.sample(2...2), [], nil) {
        precondition($3 == nil)
        outputs.append(Output(status: $0, flags: $1, image: $2, time: $4, duration: $5))
    } == noErr)
    precondition(outputs.all.count == 5 && outputs.all[4].time == Stream.time(2) && Stream.isPicture(2, outputs.all[4].image!))

    var second: VTDecompressionSession?
    precondition(VTDecompressionSessionCreate(
        allocator: nil, formatDescription: Stream.description(), decoderSpecification: nil, imageBufferAttributes: nil, decompressionSessionOut: &second
    ) == noErr)
    precondition(decode(second!, Stream.sample(0...0), to: outputs) == noErr && outputs.all.count == 6)
}

private func copy(_ session: VTDecompressionSession, _ key: CFString) -> (status: OSStatus, value: CFTypeRef?) {
    var value: CFTypeRef?
    let status = withUnsafeMutablePointer(to: &value) { VTSessionCopyProperty(session, key: key, allocator: nil, valueOut: $0) }
    return (status, value)
}

private func runDecompressionPropertyTests(isSystem: Bool) {
    let session = makeSession()
    func set(_ key: CFString, _ value: CFTypeRef?) -> OSStatus { VTSessionSetProperty(session, key: key, value: value) }
    let realTime = kVTDecompressionPropertyKey_RealTime
    precondition(copy(session, realTime).value as? Bool == true && set(realTime, kCFBooleanFalse) == noErr)
    precondition(copy(session, realTime).value as? Bool == false)
    precondition(set(realTime, "x" as CFString) == -12780 && set(realTime, 2 as CFNumber) == -12780)

    let count = kVTDecompressionPropertyKey_OutputPoolRequestedMinimumBufferCount
    precondition(copy(session, count).status == noErr && copy(session, count).value == nil)
    precondition(set(count, 5 as CFNumber) == noErr && copy(session, count).value as? Int == 5)
    precondition(set(count, "x" as CFString) == -12780 && set(count, -1 as CFNumber) == kVTParameterErr)

    let pool = copy(session, kVTDecompressionPropertyKey_PixelBufferPool)
    precondition(pool.status == noErr && CFGetTypeID(pool.value) == CVPixelBufferPoolGetTypeID())
    let attributes = CVPixelBufferPoolGetPixelBufferAttributes(pool.value as! CVPixelBufferPool) as! [String: Any]
    precondition(attributes["Width"] as? Int == 64 && attributes["Height"] as? Int == 32)
    precondition(set(kVTDecompressionPropertyKey_PixelBufferPool, nil) == kVTPropertyReadOnlyErr)

    precondition(copy(session, kVTDecompressionPropertyKey_NumberOfFramesBeingDecoded).value as? Int == 0)
    func time(_ key: CFString) -> CMTime { CMTimeMakeFromDictionary((copy(session, key).value as! CFDictionary)) }
    precondition(!time(kVTDecompressionPropertyKey_MinOutputPresentationTimeStampOfFramesBeingDecoded).isValid)
    precondition(time(kVTDecompressionPropertyKey_MaxOutputPresentationTimeStampOfFramesBeingDecoded) == .negativeInfinity)

    let only = kVTDecompressionPropertyKey_OnlyTheseFrames
    precondition(copy(session, only).value as? String == "AllFrames" && set(only, kVTDecompressionProperty_OnlyTheseFrames_KeyFrames) == noErr)
    precondition(set(only, "x" as CFString) == noErr && copy(session, only).value as? String == "KeyFrames")
    let outputs = Outputs()
    for index in 0...1 { precondition(decode(session, Stream.sample(index...index), to: outputs) == noErr) }
    VTDecompressionSessionWaitForAsynchronousFrames(session)
    precondition(outputs.all.count == 2 && outputs.all[0].image != nil)
    precondition(outputs.all[1].status == noErr && outputs.all[1].flags == .frameDropped && outputs.all[1].image == nil)

    precondition(copy(session, "Bogus" as CFString).status == kVTPropertyNotSupportedErr && set("Bogus" as CFString, nil) == kVTPropertyNotSupportedErr)
    var supported: CFDictionary?
    precondition(VTSessionCopySupportedPropertyDictionary(session, supportedPropertyDictionaryOut: &supported) == noErr)
    for key in [realTime, count, only, kVTDecompressionPropertyKey_PixelBufferPool, kVTDecompressionPropertyKey_NumberOfFramesBeingDecoded] {
        precondition((supported as! [String: Any])[key as String] != nil)
    }
    // The system's default decoder is hardware, which has no threads to count.
    guard !isSystem else { return }
    let threads = kVTDecompressionPropertyKey_ThreadCount
    precondition(copy(session, threads).value as? Int == 0 && set(threads, 2 as CFNumber) == noErr && set(threads, "x" as CFString) == noErr)
    precondition(copy(session, threads).value as? Int == 2 && set(threads, nil) == noErr && copy(session, threads).value as? Int == 0)
    precondition(copy(session, kVTDecompressionPropertyKey_UsingHardwareAcceleratedVideoDecoder).status == kVTPropertyNotSupportedErr)
}

private func runDecompressionArgumentTests() {
    for codec in [0x6162_6364, kCVPixelFormatType_32BGRA] {
        var none: VTDecompressionSession?
        precondition(VTDecompressionSessionCreate(
            allocator: nil, formatDescription: Stream.description(codec: codec, configuration: nil), decoderSpecification: nil, imageBufferAttributes: nil,
            outputCallback: nil, decompressionSessionOut: &none
        ) == kVTCouldNotFindVideoDecoderErr && none == nil)
    }
    let session = makeSession(), outputs = Outputs()
    var empty: CMSampleBuffer?
    precondition(CMSampleBufferCreateReady(
        allocator: nil, dataBuffer: nil, formatDescription: Stream.description(), sampleCount: 0, sampleTimingEntryCount: 0, sampleTimingArray: nil,
        sampleSizeEntryCount: 0, sampleSizeArray: nil, sampleBufferOut: &empty
    ) == noErr)
    precondition(decode(session, empty!, to: outputs) == kVTParameterErr)
    VTDecompressionSessionInvalidate(session)
    VTDecompressionSessionInvalidate(session)
    precondition(decode(session, Stream.sample(0...0), to: outputs) == kVTInvalidSessionErr && outputs.all.isEmpty)
    precondition(VTDecompressionSessionWaitForAsynchronousFrames(session) == kVTInvalidSessionErr)
    precondition(VTDecompressionSessionFinishDelayedFrames(session) == kVTInvalidSessionErr)
    precondition(!VTDecompressionSessionCanAcceptFormatDescription(session, formatDescription: Stream.description()))
    precondition(copy(session, kVTDecompressionPropertyKey_RealTime).status == kVTInvalidSessionErr)
    var black: CVPixelBuffer?
    precondition(VTDecompressionSessionCopyBlackPixelBuffer(session, pixelBufferOut: &black) == kVTInvalidSessionErr && black == nil)

    // Arguments Swift's declarations don't allow, by the symbols.
    typealias Wait = @convention(c) (UnsafeRawPointer?) -> OSStatus
    typealias SetCallback = @convention(c) (UnsafeRawPointer?, UnsafeRawPointer?, UnsafeRawPointer?) -> OSStatus
    func symbol(_ name: String) -> UnsafeMutableRawPointer { dlsym(UnsafeMutableRawPointer(bitPattern: -2), name)! }
    let wait = unsafeBitCast(symbol("VTDecompressionSessionWaitForAsynchronousFrames"), to: Wait.self)
    let string = "not a session" as CFString
    precondition(wait(nil) == kVTParameterErr && wait(Unmanaged.passUnretained(string).toOpaque()) == kVTInvalidSessionErr)
    let setCallback = unsafeBitCast(symbol("VTDecompressionSessionSetMultiImageCallback"), to: SetCallback.self)
    let live = makeSession(), callback = UnsafeRawPointer(symbol("VTDecompressionSessionWaitForAsynchronousFrames"))
    let reference = Unmanaged.passUnretained(live as AnyObject).toOpaque()
    precondition(setCallback(reference, callback, nil) == noErr && setCallback(reference, nil, nil) == kVTParameterErr)
    precondition(setCallback(nil, callback, nil) == kVTInvalidSessionErr)
    precondition(setCallback(Unmanaged.passUnretained(session as AnyObject).toOpaque(), callback, nil) == noErr)
}

func runDecompressionTests() {
    let isSystem = Bundle(identifier: "com.apple.VideoToolbox")?.bundlePath.hasPrefix("/System") == true
    runDecompressionPictureTests()
    runDecompressionFormatTests()
    runDecompressionReceiverTests()
    runDecompressionPropertyTests(isSystem: isSystem)
    runDecompressionArgumentTests()
    precondition(!VTIsHardwareDecodeSupported(0x6162_6364))
    if !isSystem { precondition(!VTIsHardwareDecodeSupported(kCMVideoCodecType_H264) && !VTIsStereoMVHEVCDecodeSupported()) }
}
