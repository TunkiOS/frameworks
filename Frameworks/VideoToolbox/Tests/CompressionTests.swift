import CoreMedia
import CoreVideo
import Foundation
import VideoToolbox

private let software = [kVTVideoEncoderSpecification_EnableHardwareAcceleratedVideoEncoder as String: false] as CFDictionary

private func time(_ value: Int64) -> CMTime { CMTime(value: value, timescale: 30) }

/// A checkerboard, moving three pixels a picture.
private func picture(
    _ index: Int, format: OSType = kCVPixelFormatType_420YpCbCr8BiPlanarVideoRange, width: Int = 320, height: Int = 240
) -> CVPixelBuffer {
    var made: CVPixelBuffer?
    precondition(CVPixelBufferCreate(nil, width, height, format, nil, &made) == kCVReturnSuccess)
    let buffer = made!
    CVPixelBufferLockBaseAddress(buffer, [])
    defer { CVPixelBufferUnlockBaseAddress(buffer, []) }
    let isPlanar = CVPixelBufferIsPlanar(buffer)
    for plane in 0..<max(CVPixelBufferGetPlaneCount(buffer), 1) {
        let base = isPlanar ? CVPixelBufferGetBaseAddressOfPlane(buffer, plane)! : CVPixelBufferGetBaseAddress(buffer)!
        let stride = isPlanar ? CVPixelBufferGetBytesPerRowOfPlane(buffer, plane) : CVPixelBufferGetBytesPerRow(buffer)
        for y in 0..<(isPlanar ? CVPixelBufferGetHeightOfPlane(buffer, plane) : height) {
            for x in 0..<stride {
                let column = isPlanar ? x : x / 4
                let value: UInt8 = plane > 0 ? 128 : ((column + index * 3) / 8 + y / 8) % 2 == 0 ? 40 : 200
                base.storeBytes(of: value, toByteOffset: y * stride + x, as: UInt8.self)
            }
        }
    }
    CVBufferSetAttachment(buffer, kCVImageBufferYCbCrMatrixKey, kCVImageBufferYCbCrMatrix_ITU_R_709_2, .shouldPropagate)
    return buffer
}

/// What a session called back.
private final class Outputs: @unchecked Sendable {
    private let lock = NSLock()
    private var stored: [(status: OSStatus, flags: VTEncodeInfoFlags, sample: CMSampleBuffer?)] = []

    func append(_ status: OSStatus, _ flags: VTEncodeInfoFlags, _ sample: CMSampleBuffer?) {
        lock.withLock { stored.append((status, flags, sample)) }
    }
    var statuses: [OSStatus] { lock.withLock { stored.map(\.status) } }
    var samples: [CMSampleBuffer] { lock.withLock { stored.compactMap(\.sample) } }
}

private func makeSession(
    _ codec: CMVideoCodecType = kCMVideoCodecType_H264, specification: CFDictionary? = software, _ properties: [CFString: CFTypeRef] = [:]
) -> VTCompressionSession {
    var made: VTCompressionSession?
    precondition(VTCompressionSessionCreate(
        allocator: nil, width: 320, height: 240, codecType: codec, encoderSpecification: specification, imageBufferAttributes: nil,
        compressedDataAllocator: nil, outputCallback: nil, refcon: nil, compressionSessionOut: &made
    ) == noErr)
    for (key, value) in properties { precondition(VTSessionSetProperty(made!, key: key, value: value) == noErr, "\(key)") }
    return made!
}

private func encode(
    _ session: VTCompressionSession, count: Int = 12, keyframe: Int? = nil, format: OSType = kCVPixelFormatType_420YpCbCr8BiPlanarVideoRange
) -> [CMSampleBuffer] {
    let outputs = Outputs()
    for index in 0..<count {
        var flags = VTEncodeInfoFlags()
        let options = index == keyframe ? [kVTEncodeFrameOptionKey_ForceKeyFrame as String: true] as CFDictionary : nil
        precondition(VTCompressionSessionEncodeFrame(
            session, imageBuffer: picture(index, format: format), presentationTimeStamp: time(Int64(index)), duration: time(1),
            frameProperties: options, infoFlagsOut: &flags, outputHandler: { outputs.append($0, $1, $2) }
        ) == noErr)
        precondition(flags.contains(.asynchronous) && !flags.contains(.frameDropped))
    }
    precondition(VTCompressionSessionCompleteFrames(session, untilPresentationTimeStamp: .invalid) == noErr)
    precondition(outputs.statuses == Array(repeating: noErr, count: count))
    precondition(outputs.samples.count == count)
    return outputs.samples
}

private func attachment(_ sample: CMSampleBuffer, _ key: CFString) -> Bool? {
    let all = CMSampleBufferGetSampleAttachmentsArray(sample, createIfNecessary: false) as? [[String: Any]]
    return (all?.first?[key as String] as? NSNumber)?.boolValue
}

private func isSync(_ sample: CMSampleBuffer) -> Bool { attachment(sample, kCMSampleAttachmentKey_NotSync) != true }

private func checkSamples(_ codec: CMVideoCodecType) {
    let session = makeSession(codec)
    defer { VTCompressionSessionInvalidate(session) }
    precondition(CFGetTypeID(session) == VTCompressionSessionGetTypeID())
    let samples = encode(session)
    let times = samples.map(CMSampleBufferGetPresentationTimeStamp)
    // In decode order, which isn't the pictures', each decode time the earliest still to come.
    precondition(times != times.sorted() && times.sorted() == (0..<12).map(time))
    precondition(samples.map(CMSampleBufferGetDecodeTimeStamp) == times.sorted())
    precondition(isSync(samples[0]) && attachment(samples[0], kCMSampleAttachmentKey_DependsOnOthers) == false)
    precondition(samples.contains { attachment($0, kCMSampleAttachmentKey_IsDependedOnByOthers) == false })
    let description = CMSampleBufferGetFormatDescription(samples[0])!
    for sample in samples {
        precondition(CMSampleBufferDataIsReady(sample) && CMSampleBufferIsValid(sample) && CMSampleBufferGetNumSamples(sample) == 1)
        precondition(CMSampleBufferGetDuration(sample) == time(1))
        precondition(CMSampleBufferGetFormatDescription(sample) === description)
        if !isSync(sample) { precondition(attachment(sample, kCMSampleAttachmentKey_DependsOnOthers) == true) }
        // NAL units, each after its length.
        let data = CMSampleBufferGetDataBuffer(sample)!
        var bytes = [UInt8](repeating: 0, count: CMBlockBufferGetDataLength(data))
        precondition(bytes.count == CMSampleBufferGetTotalSampleSize(sample))
        precondition(CMBlockBufferCopyDataBytes(data, atOffset: 0, dataLength: bytes.count, destination: &bytes) == noErr)
        var offset = 0
        while offset + 4 < bytes.count { offset += 4 + bytes[offset..<offset + 4].reduce(0) { $0 << 8 | Int($1) } }
        precondition(offset == bytes.count)
    }
    precondition(CMFormatDescriptionGetMediaSubType(description) == codec)
    let size = CMVideoFormatDescriptionGetDimensions(description)
    precondition(size.width == 320 && size.height == 240)
    // CoreMedia finds the parameter sets in the configuration record.
    var count = 0, lengthSize: Int32 = 0, set: UnsafePointer<UInt8>?, setSize = 0
    if codec == kCMVideoCodecType_H264 {
        precondition(CMVideoFormatDescriptionGetH264ParameterSetAtIndex(
            description, parameterSetIndex: 0, parameterSetPointerOut: &set, parameterSetSizeOut: &setSize,
            parameterSetCountOut: &count, nalUnitHeaderLengthOut: &lengthSize) == noErr)
        precondition(count == 2 && set![0] & 0x1F == 7)
    } else {
        precondition(CMVideoFormatDescriptionGetHEVCParameterSetAtIndex(
            description, parameterSetIndex: 0, parameterSetPointerOut: &set, parameterSetSizeOut: &setSize,
            parameterSetCountOut: &count, nalUnitHeaderLengthOut: &lengthSize) == noErr)
        precondition(count >= 3 && set![0] >> 1 & 0x3F == 32)
    }
    precondition(lengthSize == 4 && setSize > 4)
    // The color of the pictures' attachments isn't in the description, but the property's is.
    precondition(CMFormatDescriptionGetExtension(description, extensionKey: kCMFormatDescriptionExtension_YCbCrMatrix) == nil)
    let colored = encode(makeSession(codec, [kVTCompressionPropertyKey_YCbCrMatrix: kCVImageBufferYCbCrMatrix_ITU_R_2020]), count: 1)
    precondition(CMFormatDescriptionGetExtension(
        colored[0].formatDescription!, extensionKey: kCMFormatDescriptionExtension_YCbCrMatrix) as? String == "ITU_R_2020")
}

private func checkKeyframes(_ codec: CMVideoCodecType) {
    let inOrder = encode(makeSession(codec, [kVTCompressionPropertyKey_AllowFrameReordering: kCFBooleanFalse]), keyframe: 6)
    precondition(inOrder.map(\.presentationTimeStamp) == (0..<12).map(time))
    precondition(inOrder.allSatisfy { $0.decodeTimeStamp == $0.presentationTimeStamp })
    precondition(isSync(inOrder[0]) && isSync(inOrder[6]) && !isSync(inOrder[1]) && !isSync(inOrder[7]))
    let often = encode(makeSession(codec, [kVTCompressionPropertyKey_MaxKeyFrameInterval: 4 as CFNumber]))
        .sorted { $0.presentationTimeStamp < $1.presentationTimeStamp }
    var run = 0
    for sample in often {
        run = isSync(sample) ? 0 : run + 1
        precondition(run < 4)
    }
    let all = encode(makeSession(codec, [kVTCompressionPropertyKey_AllowTemporalCompression: kCFBooleanFalse]), count: 4)
    precondition(all.allSatisfy(isSync))
}

private func checkFormats() {
    let formats = [
        kCVPixelFormatType_32BGRA, kCVPixelFormatType_420YpCbCr8Planar, kCVPixelFormatType_420YpCbCr8BiPlanarFullRange,
        kCVPixelFormatType_420YpCbCr10BiPlanarVideoRange,
    ]
    for format in formats {
        let samples = encode(makeSession(kCMVideoCodecType_HEVC), count: 2, format: format)
        let extensions = CMFormatDescriptionGetExtensions(samples[0].formatDescription!) as! [String: Any]
        precondition((extensions["FullRangeVideo"] as? NSNumber)?.boolValue == (format == kCVPixelFormatType_420YpCbCr8BiPlanarFullRange))
        if format == kCVPixelFormatType_420YpCbCr10BiPlanarVideoRange { precondition(extensions["BitsPerComponent"] as? Int == 10) }
    }
    for (profile, number) in [(kVTProfileLevel_H264_Baseline_AutoLevel, 66), (kVTProfileLevel_H264_Main_AutoLevel, 77)] as [(CFString, UInt8)] {
        let description = encode(makeSession(kCMVideoCodecType_H264, [kVTCompressionPropertyKey_ProfileLevel: profile]), count: 3)[0].formatDescription!
        let atoms = CMFormatDescriptionGetExtension(
            description, extensionKey: kCMFormatDescriptionExtension_SampleDescriptionExtensionAtoms) as! [String: Any]
        precondition((atoms["avcC"] as! Data)[1] == number)
    }
    // Codecs without prediction: every sample stands alone, in order, with no decode time.
    for codec in [kCMVideoCodecType_JPEG, kCMVideoCodecType_AppleProRes422] {
        let samples = encode(makeSession(codec), count: 3)
        precondition(samples.map(\.presentationTimeStamp) == (0..<3).map(time))
        precondition(samples.allSatisfy { !$0.decodeTimeStamp.isValid && isSync($0) && $0.totalSampleSize > 100 })
        precondition(CMFormatDescriptionGetMediaSubType(samples[0].formatDescription!) == codec)
    }
}

private func checkCallbacks() {
    let outputs = Outputs()
    var made: VTCompressionSession?
    precondition(VTCompressionSessionCreate(
        allocator: nil, width: 320, height: 240, codecType: kCMVideoCodecType_H264, encoderSpecification: software, imageBufferAttributes: nil,
        compressedDataAllocator: kCFAllocatorDefault,
        outputCallback: { context, frame, status, flags, sample in
            precondition(frame == UnsafeMutableRawPointer(bitPattern: 7))
            Unmanaged<Outputs>.fromOpaque(context!).takeUnretainedValue().append(status, flags, sample)
        },
        refcon: Unmanaged.passUnretained(outputs).toOpaque(), compressionSessionOut: &made
    ) == noErr)
    let session = made!
    precondition(VTCompressionSessionPrepareToEncodeFrames(session) == noErr)
    precondition(VTCompressionSessionEncodeFrame(
        session, imageBuffer: picture(0), presentationTimeStamp: .zero, duration: .invalid, frameProperties: nil,
        sourceFrameRefcon: UnsafeMutableRawPointer(bitPattern: 7), infoFlagsOut: nil) == noErr)
    precondition(VTCompressionSessionCompleteFrames(session, untilPresentationTimeStamp: time(0)) == noErr)
    precondition(outputs.statuses == [noErr] && outputs.samples.count == 1 && !outputs.samples[0].duration.isValid)
    // A session with a callback takes no handler, and one without needs it.
    precondition(VTCompressionSessionEncodeFrame(
        session, imageBuffer: picture(1), presentationTimeStamp: time(1), duration: .invalid, frameProperties: nil, infoFlagsOut: nil
    ) { _, _, _ in } == kVTParameterErr)
    precondition(VTCompressionSessionEncodeFrame(
        makeSession(), imageBuffer: picture(1), presentationTimeStamp: time(1), duration: .invalid, frameProperties: nil,
        sourceFrameRefcon: nil, infoFlagsOut: nil) == kVTParameterErr)

    VTCompressionSessionInvalidate(session)
    precondition(VTCompressionSessionPrepareToEncodeFrames(session) == noErr)
    precondition(VTCompressionSessionCompleteFrames(session, untilPresentationTimeStamp: .invalid) == kVTInvalidSessionErr)
    precondition(VTSessionSetProperty(session, key: kVTCompressionPropertyKey_RealTime, value: kCFBooleanTrue) == kVTInvalidSessionErr)
    precondition(VTCompressionSessionGetPixelBufferPool(session) == nil)
}

private func checkCreation() {
    func create(_ width: Int32, _ codec: CMVideoCodecType, _ specification: [String: Any]? = nil) -> OSStatus {
        var made: VTCompressionSession?
        return VTCompressionSessionCreate(
            allocator: nil, width: width, height: 240, codecType: codec, encoderSpecification: specification as CFDictionary?,
            imageBufferAttributes: nil, compressedDataAllocator: nil, outputCallback: nil, refcon: nil, compressionSessionOut: &made)
    }
    precondition(create(0, kCMVideoCodecType_H264) == kVTParameterErr)
    precondition(create(320, 0x7878_7878) == kVTCouldNotFindVideoEncoderErr)
    precondition(create(320, kCMVideoCodecType_H264, ["EncoderID": "bogus"]) == kVTCouldNotFindVideoEncoderErr)

    let pool = VTCompressionSessionGetPixelBufferPool(makeSession())!
    let attributes = CVPixelBufferPoolGetPixelBufferAttributes(pool) as! [String: Any]
    precondition(attributes["Width"] as? Int == 320 && attributes["Height"] as? Int == 240)
    precondition(attributes["PixelFormatType"] as? UInt32 == kCVPixelFormatType_420YpCbCr8BiPlanarVideoRange)

    var list: CFArray?
    precondition(VTCopyVideoEncoderList(nil, &list) == noErr)
    let encoders = list as! [[String: Any]]
    let found = encoders.first { $0[kVTVideoEncoderList_CodecType as String] as? UInt32 == kCMVideoCodecType_H264 }!
    precondition(found[kVTVideoEncoderList_CodecName as String] as? String == "H.264")
    precondition(create(320, kCMVideoCodecType_H264, ["EncoderID": found[kVTVideoEncoderList_EncoderID as String]!]) == noErr)

    var identifier: CFString?, properties: CFDictionary?
    precondition(VTCopySupportedPropertyDictionaryForEncoder(
        width: 320, height: 240, codecType: kCMVideoCodecType_H264, encoderSpecification: nil, encoderIDOut: &identifier,
        supportedPropertiesOut: &properties) == noErr)
    precondition(identifier != nil)
    let rate = (properties as! [String: [String: Any]])["AverageBitRate"]!
    precondition(rate["PropertyType"] as? String == "Number" && rate["ReadWriteStatus"] as? String == "ReadWrite")
    precondition(VTCopySupportedPropertyDictionaryForEncoder(
        width: 320, height: 240, codecType: 0x7878_7878, encoderSpecification: nil, encoderIDOut: nil, supportedPropertiesOut: nil
    ) == kVTCouldNotFindVideoEncoderErr)
}

private func checkProperties() {
    let session = makeSession()
    func value(_ key: CFString) -> CFTypeRef? {
        var value: CFTypeRef?
        precondition(withUnsafeMutablePointer(to: &value) { VTSessionCopyProperty(session, key: key, allocator: nil, valueOut: $0) } == noErr)
        return value
    }
    precondition(value(kVTCompressionPropertyKey_AllowFrameReordering) as? Bool == true)
    precondition(value(kVTCompressionPropertyKey_MaxKeyFrameInterval) as? Int == 0)
    precondition(value(kVTCompressionPropertyKey_ExpectedFrameRate) as? Int == 30)
    precondition(value(kVTCompressionPropertyKey_NumberOfPendingFrames) as? Int == 0)
    precondition(value(kVTCompressionPropertyKey_ProfileLevel) == nil && value(kVTCompressionPropertyKey_RealTime) == nil)
    let refused: [(CFString, CFTypeRef, OSStatus)] = [
        (kVTCompressionPropertyKey_NumberOfPendingFrames, 1 as CFNumber, kVTPropertyReadOnlyErr),
        ("Bogus" as CFString, kCFBooleanTrue, kVTPropertyNotSupportedErr),
        (kVTCompressionPropertyKey_AverageBitRate, "x" as CFString, kVTParameterErr),
        (kVTCompressionPropertyKey_RealTime, 5 as CFNumber, kVTParameterErr),
        (kVTCompressionPropertyKey_ProfileLevel, kVTProfileLevel_HEVC_Main_AutoLevel, kVTParameterErr),
        (kVTCompressionPropertyKey_DataRateLimits, [1000] as CFArray, kVTParameterErr),
        (kVTCompressionPropertyKey_MultiPassStorage, "x" as CFString, kVTParameterErr),
    ]
    for (key, value, status) in refused { precondition(VTSessionSetProperty(session, key: key, value: value) == status, "\(key)") }
    let aspect = [kCVImageBufferPixelAspectRatioHorizontalSpacingKey as String: 4, kCVImageBufferPixelAspectRatioVerticalSpacingKey as String: 3] as CFDictionary
    for (key, value) in [
        (kVTCompressionPropertyKey_AverageBitRate, 200_000 as CFNumber), (kVTCompressionPropertyKey_ProfileLevel, kVTProfileLevel_H264_High_4_1),
        (kVTCompressionPropertyKey_H264EntropyMode, kVTH264EntropyMode_CABAC), (kVTCompressionPropertyKey_DataRateLimits, [50_000, 1] as CFArray),
        (kVTCompressionPropertyKey_PixelAspectRatio, aspect),
    ] as [(CFString, CFTypeRef)] {
        precondition(VTSessionSetProperty(session, key: key, value: value) == noErr, "\(key)")
    }
    precondition(value(kVTCompressionPropertyKey_ProfileLevel) as? String == "H264_High_4_1")
    let description = encode(session, count: 2)[0].formatDescription!
    let ratio = CMFormatDescriptionGetExtension(description, extensionKey: kCMFormatDescriptionExtension_PixelAspectRatio) as? [String: Int]
    precondition(ratio == ["HorizontalSpacing": 4, "VerticalSpacing": 3])
}

private func checkPasses(bitRate: Int) {
    let session = makeSession()
    precondition(VTCompressionSessionBeginPass(session, flags: [], nil) == kVTInvalidSessionErr)
    var storage: VTMultiPassStorage?
    precondition(VTMultiPassStorageCreate(allocator: nil, fileURL: nil, timeRange: .invalid, options: nil, multiPassStorageOut: &storage) == noErr)
    precondition(CFGetTypeID(storage!) == VTMultiPassStorageGetTypeID())
    if bitRate > 0 {
        precondition(VTSessionSetProperty(session, key: kVTCompressionPropertyKey_AverageBitRate, value: bitRate as CFNumber) == noErr)
    }
    precondition(VTSessionSetProperty(session, key: kVTCompressionPropertyKey_MultiPassStorage, value: storage!) == noErr)
    var count = 0, ranges: UnsafePointer<CMTimeRange>?, wantsMore: DarwinBoolean = false
    precondition(VTCompressionSessionEndPass(session, furtherPassesRequestedOut: nil, nil) == kVTParameterErr)
    precondition(VTCompressionSessionGetTimeRangesForNextPass(session, timeRangeCountOut: &count, timeRangeArrayOut: &ranges) == kVTParameterErr)
    precondition(VTCompressionSessionBeginPass(session, flags: [], nil) == noErr)
    precondition(VTCompressionSessionBeginPass(session, flags: [], nil) == kVTParameterErr)
    _ = encode(session, count: 10)
    precondition(VTCompressionSessionEndPass(session, furtherPassesRequestedOut: &wantsMore, nil) == noErr && wantsMore.boolValue)
    for flags in [[], .beginFinalPass] as [VTCompressionSessionOptionFlags] {
        precondition(VTCompressionSessionGetTimeRangesForNextPass(session, timeRangeCountOut: &count, timeRangeArrayOut: &ranges) == noErr)
        precondition(count == 1 && ranges!.pointee == CMTimeRange(start: time(0), end: time(10)))
        precondition(VTCompressionSessionBeginPass(session, flags: flags, nil) == noErr)
        _ = encode(session, count: 10)
        precondition(VTCompressionSessionEndPass(session, furtherPassesRequestedOut: &wantsMore, nil) == noErr && !wantsMore.boolValue)
    }
    precondition(VTCompressionSessionGetTimeRangesForNextPass(session, timeRangeCountOut: &count, timeRangeArrayOut: &ranges) == noErr && count == 1)
    precondition(VTMultiPassStorageClose(storage!) == noErr)
    precondition(VTMultiPassStorageClose(storage!) == kVTMultiPassStorageInvalidErr)
}

private func checkGroups() {
    let buffers = [
        CMTaggedBuffer(tags: [.videoLayerID(0), .stereoView(.leftEye)], pixelBuffer: picture(0)),
        CMTaggedBuffer(tags: [.videoLayerID(1), .stereoView(.rightEye)], pixelBuffer: picture(0)),
    ]
    let session = makeSession(), outputs = Outputs()
    var flags = VTEncodeInfoFlags()
    precondition(VTCompressionSessionEncodeMultiImageFrame(
        session, taggedBuffers: [], presentationTimeStamp: .zero, duration: .invalid, frameProperties: nil, infoFlagsOut: nil
    ) { outputs.append($0, $1, $2) } == kVTParameterErr)
    precondition(VTCompressionSessionEncodeMultiImageFrame(
        session, taggedBuffers: buffers, presentationTimeStamp: .zero, duration: .invalid, frameProperties: nil, infoFlagsOut: &flags
    ) { outputs.append($0, $1, $2) } == noErr)
    precondition(flags == .asynchronous)
    precondition(VTCompressionSessionCompleteFrames(session, untilPresentationTimeStamp: .invalid) == noErr)
    precondition(outputs.statuses == [-12782] && outputs.samples.isEmpty)
}

/// Encodes with every codec, and has CoreMedia read the samples back.
func runCompressionTests() {
    for codec in [kCMVideoCodecType_H264, kCMVideoCodecType_HEVC] {
        checkSamples(codec)
        checkKeyframes(codec)
    }
    checkFormats()
    checkCallbacks()
    checkCreation()
    checkProperties()
    checkPasses(bitRate: 0)
    checkPasses(bitRate: 400_000)
    checkGroups()
}
