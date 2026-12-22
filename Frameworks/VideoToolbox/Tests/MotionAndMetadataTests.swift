import CoreMedia
import CoreVideo
import Foundation
import VideoToolbox

/// Squares of three pixels, each of its own gray, moved by so much.
private func squares(movedBy dx: Int, _ dy: Int) -> CVPixelBuffer {
    var made: CVPixelBuffer?
    let attributes = [kCVPixelBufferIOSurfacePropertiesKey: [:] as NSDictionary] as NSDictionary
    precondition(CVPixelBufferCreate(nil, 256, 128, kCVPixelFormatType_420YpCbCr8BiPlanarVideoRange, attributes, &made) == kCVReturnSuccess)
    let buffer = made!
    CVPixelBufferLockBaseAddress(buffer, [])
    defer { CVPixelBufferUnlockBaseAddress(buffer, []) }
    let luma = CVPixelBufferGetBaseAddressOfPlane(buffer, 0)!, stride = CVPixelBufferGetBytesPerRowOfPlane(buffer, 0)
    for y in 0..<128 {
        for x in 0..<256 {
            var hash = UInt32(truncatingIfNeeded: (x - dx + 300) / 3 &* 374_761_393 &+ (y - dy + 300) / 3 &* 668_265_263)
            hash = (hash ^ (hash >> 13)) &* 1_274_126_177
            luma.storeBytes(of: UInt8(truncatingIfNeeded: hash >> 16), toByteOffset: y * stride + x, as: UInt8.self)
        }
    }
    memset(CVPixelBufferGetBaseAddressOfPlane(buffer, 1)!, 128, CVPixelBufferGetBytesPerRowOfPlane(buffer, 1) * 64)
    return buffer
}

/// The size of a buffer of vectors, and the bits of the one in the middle.
private func middle(_ vectors: CVPixelBuffer) -> [Int] {
    precondition(CVPixelBufferGetPixelFormatType(vectors) == kCVPixelFormatType_TwoComponent16Half)
    CVPixelBufferLockBaseAddress(vectors, .readOnly)
    defer { CVPixelBufferUnlockBaseAddress(vectors, .readOnly) }
    let width = CVPixelBufferGetWidth(vectors), height = CVPixelBufferGetHeight(vectors)
    let offset = height / 2 * CVPixelBufferGetBytesPerRow(vectors) + width / 2 * 4
    return [width, height, Int(CVPixelBufferGetBaseAddress(vectors)!.load(fromByteOffset: offset, as: UInt32.self))]
}

@available(macOS 26.0, macCatalyst 26.0, iOS 26.0, *)
private func session(_ options: [CFString: Any] = [:]) -> __VTMotionEstimationSession {
    var made: __VTMotionEstimationSession?
    precondition(__VTMotionEstimationSessionCreate(nil, options as NSDictionary, 256, 128, &made) == noErr)
    return made!
}

/// What a motion estimation session does, by its C functions and in Swift. The system's passes too.
func runMotionEstimationTests() {
    guard #available(macOS 26.0, macCatalyst 26.0, iOS 26.0, *) else { return }
    // 8 across and -4 down, in half precision.
    let motion = 0xC400_4800
    let sizeKey = kVTMotionEstimationSessionCreationOption_MotionVectorSize!
    for (value, expected) in [(16 as Any, [16, 8, motion]), (4, [64, 32, motion]), (8, [16, 8, motion]), ("x", [16, 8, motion])] {
        let session = session([sizeKey: value])
        precondition(CFGetTypeID(session) == __VTMotionEstimationSessionGetTypeID())
        var found: [Int] = []
        let caller = Thread.current
        precondition(__VTMotionEstimationSessionEstimateMotionVectors(
            session, squares(movedBy: 0, 0), squares(movedBy: -8, 4), [], nil
        ) { status, flags, _, vectors in
            precondition(status == noErr && flags.isEmpty && Thread.current != caller)
            found = middle(vectors!)
        } == noErr)
        precondition(__VTMotionEstimationSessionCompleteFrames(session) == noErr)
        precondition(found == expected)
        __VTMotionEstimationSessionInvalidate(session)
    }

    let made = session()
    var attributes: CFDictionary?
    precondition(__VTMotionEstimationSessionCopySourcePixelBufferAttributes(made, &attributes) == noErr)
    precondition((attributes as! NSDictionary)[kCVPixelBufferWidthKey] as? Int == 256)
    precondition(((attributes as! NSDictionary)[kCVPixelBufferPixelFormatTypeKey] as! [NSNumber])[0].uint32Value == kCVPixelFormatType_420YpCbCr8BiPlanarVideoRange)
    precondition(VTSessionSetProperty(made, key: sizeKey, value: 4 as NSNumber) == kVTPropertyNotSupportedErr)
    var none: __VTMotionEstimationSession?
    for (width, height) in [(0, 0), (1, 64), (64, 1), (16385, 64), (64, 20000)] as [(UInt32, UInt32)] {
        precondition(__VTMotionEstimationSessionCreate(nil, nil, width, height, &none) == kVTParameterErr)
    }

    precondition(VTMotionEstimationSession.BlockSize.blockSize16x16.rawValue == 16 && VTMotionEstimationSession.BlockSize(rawValue: 4) == .blockSize4x4)
    precondition(VTMotionEstimationSession.BlockSize(rawValue: 0) == nil)
    nonisolated(unsafe) let reference = squares(movedBy: 0, 0), first = squares(movedBy: -8, 4), second = squares(movedBy: -16, 8)
    let before = CVReadOnlyPixelBuffer(unsafeBuffer: reference), now = CVReadOnlyPixelBuffer(unsafeBuffer: first)
    let after = CVReadOnlyPixelBuffer(unsafeBuffer: second)
    let done = DispatchSemaphore(value: 0)
    Task.detached {
        let session = try! VTMotionEstimationSession(width: 256, height: 128)
        // The second estimate's reference is the first one's picture.
        let one = try! await session.motion(of: now, comparedTo: before, flags: .currentBufferWillBeNextReferenceBuffer)
        let two = try! await session.motion(of: after, comparedTo: now)
        for found in [one, two] { found.motionVector.withUnsafeBuffer { precondition(middle($0) == [16, 8, motion]) } }
        done.signal()
    }
    done.wait()
    do {
        _ = try VTMotionEstimationSession(width: 0, height: 0)
        preconditionFailure("there is no picture of this size")
    } catch {
        precondition(error as NSError == NSError(domain: NSOSStatusErrorDomain, code: Int(kVTParameterErr)))
    }
}

/// What the system's session doesn't do as documented: it ends the program for one that is
/// invalid, and forgets the size and the search it was made with.
func runMotionEstimationStateTests() {
    guard #available(macOS 26.0, macCatalyst 26.0, iOS 26.0, *) else { return }
    let ended = session([kVTMotionEstimationSessionCreationOption_Label!: "label"])
    var label: CFTypeRef?
    precondition(VTSessionCopyProperty(ended, key: kVTMotionEstimationSessionCreationOption_Label!, allocator: nil, valueOut: &label) == noErr)
    precondition(label as? String == "label")
    __VTMotionEstimationSessionInvalidate(ended)
    precondition(__VTMotionEstimationSessionEstimateMotionVectors(ended, squares(movedBy: 0, 0), squares(movedBy: 0, 0), [], nil) { _, _, _, _ in
        preconditionFailure("an invalid session estimates nothing")
    } == kVTInvalidSessionErr)
    precondition(__VTMotionEstimationSessionCompleteFrames(ended) == kVTInvalidSessionErr)

    let session = try! VTMotionEstimationSession(width: 256, height: 128, motionVectorSize: .blockSize4x4, useMultiPassSearch: true, label: "label")
    precondition(session.label == "label" && session.useMultiPassSearch && (try! session.motionVectorSize) == .blockSize4x4)
    precondition(session.sourcePixelBufferAttributes[kCVPixelBufferHeightKey as String] as? Int == 128)
}

private func code(_ body: () throws -> Void) -> Int {
    do {
        try body()
        return 0
    } catch {
        precondition((error as NSError).domain == NSOSStatusErrorDomain)
        return (error as NSError).code
    }
}

/// That there are no RAW processors, and which frame rates are none. The system's passes too.
func runMetadataTests() {
    precondition(VTHDRPerFrameMetadataGenerationSession.HDRFormat.dolbyVision.rawValue == 1)
    precondition(VTHDRPerFrameMetadataGenerationSession.HDRFormat(rawValue: 0) == nil)
    var hdr: __VTHDRPerFrameMetadataGenerationSession?
    for rate: Float in [0, -1] {
        precondition(__VTHDRPerFrameMetadataGenerationSessionCreate(nil, rate, nil, &hdr) == kVTParameterErr)
        precondition(code { _ = try VTHDRPerFrameMetadataGenerationSession(framesPerSecond: rate) } == Int(kVTParameterErr))
    }
    #if os(macOS)
    var made: CMFormatDescription?
    precondition(CMVideoFormatDescriptionCreate(allocator: nil, codecType: kCMVideoCodecType_AppleProResRAW, width: 1920, height: 1080,
                                                extensions: nil, formatDescriptionOut: &made) == noErr)
    let format = made!
    var raw: VTRAWProcessingSession?, extensions: CFDictionary?
    precondition(__VTRAWProcessingSessionCreate(nil, format, nil, nil, &raw) == kVTCouldNotCreateInstanceErr && raw == nil)
    precondition(__VTCopyRAWProcessorExtensionProperties(format, &extensions) == kVTCouldNotFindExtensionErr && extensions == nil)
    precondition(code { _ = try VTRAWProcessingSession(formatDescription: format, outputPixelBufferAttributes: [:]) } == Int(kVTCouldNotCreateInstanceErr))
    precondition(code { _ = try VTRAWProcessorExtensionProperties(format) } == Int(kVTCouldNotFindExtensionErr))
    #endif
}

/// That nothing here makes HDR metadata, and that what takes a session refuses another object.
func runMissingEngineTests() {
    let object = "not a session" as NSString
    let wrong = Unmanaged.passUnretained(object).toOpaque()
    var hdr: __VTHDRPerFrameMetadataGenerationSession?
    precondition(__VTHDRPerFrameMetadataGenerationSessionCreate(nil, 24, nil, &hdr) == kVTCouldNotCreateInstanceErr && hdr == nil)
    precondition(code { _ = try VTHDRPerFrameMetadataGenerationSession(framesPerSecond: 24) } == Int(kVTCouldNotCreateInstanceErr))
    let notHDR = Unmanaged<__VTHDRPerFrameMetadataGenerationSession>.fromOpaque(wrong).takeUnretainedValue()
    precondition(__VTHDRPerFrameMetadataGenerationSessionAttachMetadata(notHDR, squares(movedBy: 0, 0), false) == kVTParameterErr)
    #if os(macOS)
    let session = Unmanaged<VTRAWProcessingSession>.fromOpaque(wrong).takeUnretainedValue()
    var parameters: CFArray?
    precondition(__VTRAWProcessingSessionProcessFrame(session, squares(movedBy: 0, 0), nil) { _, _ in preconditionFailure("nothing is processed") } == kVTParameterErr)
    precondition(__VTRAWProcessingSessionCompleteFrames(session) == kVTParameterErr)
    precondition(__VTRAWProcessingSessionCopyProcessingParameters(session, &parameters) == kVTParameterErr && parameters == nil)
    precondition(__VTRAWProcessingSessionSetProcessingParameters(session, [:] as NSDictionary) == kVTParameterErr)
    precondition(__VTRAWProcessingSessionSetParameterChangedHander(session, nil) == kVTParameterErr)
    if #available(macOS 26.0, *) { precondition(__VTRAWProcessingSessionSetParameterChangedHandler(session, nil) == kVTParameterErr) }
    precondition(__VTRAWProcessingSessionGetTypeID() != __VTHDRPerFrameMetadataGenerationSessionGetTypeID())
    __VTRAWProcessingSessionInvalidate(session)
    #endif
}
