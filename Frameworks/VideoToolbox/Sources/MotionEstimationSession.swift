import CoreVideo
import Foundation
import VideoToolboxPrivate

/// A session that finds how the blocks of a picture moved since another one.
@available(macOS 26.0, iOS 26.0, tvOS 26.0, visionOS 26.0, *)
final class MotionEstimationSession: ReferenceObject, PropertySession, @unchecked Sendable {
    override class var typeID: CFTypeID { 0x56540008 }

    let estimator: MotionEstimator
    let label: String?
    private let queue = DispatchQueue(label: "VideoToolbox.motion-estimation")
    private let lock = NSLock()
    private var isInvalid = false
    /// The last picture and its brightness, if it is to be the next reference. The queue's.
    private var kept: (buffer: CVPixelBuffer, luma: LumaPyramid)?

    init(width: Int, height: Int, blockSize: Int, isExhaustive: Bool, label: String?) throws(Status) {
        estimator = try MotionEstimator(width: width, height: height, blockSize: blockSize, isExhaustive: isExhaustive)
        self.label = label
    }

    func invalidate() {
        lock.lock()
        isInvalid = true
        lock.unlock()
        queue.async { self.kept = nil }
    }

    private func checkValid() throws(Status) {
        lock.lock()
        defer { lock.unlock() }
        guard !isInvalid else { throw .invalidSession }
    }

    /// Returns once every estimate asked for has been given.
    func complete() throws(Status) {
        try checkValid()
        queue.sync {}
    }

    /// The buffers it reads. Others of these formats are scaled.
    func sourceAttributes() throws(Status) -> [String: any Sendable] {
        try checkValid()
        return [
            kCVPixelBufferWidthKey as String: estimator.width,
            kCVPixelBufferHeightKey as String: estimator.height,
            kCVPixelBufferPixelFormatTypeKey as String: [
                kCVPixelFormatType_420YpCbCr8BiPlanarVideoRange, kCVPixelFormatType_420YpCbCr8BiPlanarFullRange,
                kCVPixelFormatType_420YpCbCr10BiPlanarVideoRange, kCVPixelFormatType_420YpCbCr10BiPlanarFullRange,
                kCVPixelFormatType_420YpCbCr8Planar, kCVPixelFormatType_420YpCbCr8PlanarFullRange,
                kCVPixelFormatType_OneComponent8, kCVPixelFormatType_32BGRA,
            ].map { Int($0) },
            kCVPixelBufferBytesPerRowAlignmentKey as String: 64,
            kCVPixelBufferIOSurfacePropertiesKey as String: [String: Int](),
        ]
    }

    /// Estimates on the session's queue, one pair after another, and gives each result there.
    func estimate(
        reference: CVPixelBuffer, current: CVPixelBuffer, keepsCurrent: Bool, _ handler: @escaping (Result<CVPixelBuffer, Status>) -> Void
    ) throws(Status) {
        try checkValid()
        for buffer in [reference, current] where PictureFormat(pixelFormatType: CVPixelBufferGetPixelFormatType(buffer)) == nil {
            throw .pixelTransferNotSupported
        }
        nonisolated(unsafe) let (reference, current, handler) = (reference, current, handler)
        queue.async {
            handler(Result { () throws(Status) in try self.motion(of: current, from: reference, keepsCurrent: keepsCurrent) })
        }
    }

    private func motion(of current: CVPixelBuffer, from reference: CVPixelBuffer, keepsCurrent: Bool) throws(Status) -> CVPixelBuffer {
        let before: LumaPyramid
        if let kept, kept.buffer === reference { before = kept.luma } else { before = try luma(of: reference) }
        let now = try luma(of: current)
        kept = keepsCurrent ? (current, now) : nil

        var made: CVPixelBuffer?
        let attributes = [kCVPixelBufferIOSurfacePropertiesKey: [:] as NSDictionary, kCVPixelBufferBytesPerRowAlignmentKey: 64] as NSDictionary
        CVPixelBufferCreate(nil, estimator.columns, estimator.rows, kCVPixelFormatType_TwoComponent16Half, attributes, &made)
        guard let made, CVPixelBufferLockBaseAddress(made, []) == kCVReturnSuccess else { throw .allocationFailed }
        defer { CVPixelBufferUnlockBaseAddress(made, []) }
        guard let base = CVPixelBufferGetBaseAddress(made) else { throw .allocationFailed }
        let stride = CVPixelBufferGetBytesPerRow(made)
        for (index, vector) in estimator.vectors(of: now, from: before).enumerated() {
            let (row, column) = index.quotientAndRemainder(dividingBy: estimator.columns)
            base.storeBytes(of: vector.halfPrecisionBits.littleEndian, toByteOffset: row * stride + column * 4, as: UInt32.self)
        }
        return made
    }

    private func luma(of buffer: CVPixelBuffer) throws(Status) -> LumaPyramid {
        try withPicture(buffer, readOnly: true) { (picture) throws(Status) in estimator.luma(of: picture) }
    }

    func supportedProperties() throws(Status) -> [String: PropertyDescription] {
        try checkValid()
        return [
            kVTMotionEstimationSessionCreationOption_MotionVectorSize as String: .init(isReadOnly: true),
            kVTMotionEstimationSessionCreationOption_UseMultiPassSearch as String: .init(isReadOnly: true),
            kVTMotionEstimationSessionCreationOption_Label as String: .init(isReadOnly: true),
        ]
    }

    func property(_ key: String) throws(Status) -> AnyObject? {
        try checkValid()
        switch key as CFString {
        case kVTMotionEstimationSessionCreationOption_MotionVectorSize: return estimator.blockSize as NSNumber
        case kVTMotionEstimationSessionCreationOption_UseMultiPassSearch: return estimator.isExhaustive as NSNumber
        case kVTMotionEstimationSessionCreationOption_Label: return label as NSString?
        default: throw .propertyNotSupported
        }
    }

    func setProperty(_ key: String, to value: AnyObject?) throws(Status) {
        try checkValid()
        // QUIRK: setting a property listed as read-only gives the error of one there isn't. Observed
        // with the vector size on macOS 27.0.1; runMotionEstimationTests pins it.
        throw .propertyNotSupported
    }
}

/// The type identifier of motion estimation sessions.
@available(macOS 26.0, iOS 26.0, tvOS 26.0, visionOS 26.0, *)
@c(VTMotionEstimationSessionGetTypeID)
public func motionEstimationSessionGetTypeID() -> CFTypeID {
    MotionEstimationSession.typeID
}

/// Makes a session for pictures of a size; the caller releases it.
@available(macOS 26.0, iOS 26.0, tvOS 26.0, visionOS 26.0, *)
@c(VTMotionEstimationSessionCreate)
public func motionEstimationSessionCreate(
    _ allocator: UnsafeRawPointer?, _ options: UnsafeRawPointer?, _ width: UInt32, _ height: UInt32,
    _ out: UnsafeMutablePointer<UnsafeRawPointer?>?
) -> OSStatus {
    status { () throws(Status) in
        guard let out else { throw .parameter }
        out.pointee = nil
        let options = cfValue(options) as? NSDictionary
        func option(_ key: CFString) -> Any? { options?[key] }
        // QUIRK: a vector size that is neither 4 nor 16 gives vectors for blocks of 16. Observed with
        // 0, 8 and a string on macOS 27.0.1; runMotionEstimationTests pins it.
        out.pointee = retained(try MotionEstimationSession(
            width: Int(width), height: Int(height),
            blockSize: (option(kVTMotionEstimationSessionCreationOption_MotionVectorSize) as? NSNumber)?.intValue ?? 16,
            isExhaustive: (option(kVTMotionEstimationSessionCreationOption_UseMultiPassSearch) as? NSNumber)?.boolValue ?? false,
            label: option(kVTMotionEstimationSessionCreationOption_Label) as? String
        ))
    }
}

/// Copies the attributes of the pixel buffers the session reads best.
@available(macOS 26.0, iOS 26.0, tvOS 26.0, visionOS 26.0, *)
@c(VTMotionEstimationSessionCopySourcePixelBufferAttributes)
public func motionEstimationSessionCopySourcePixelBufferAttributes(
    _ session: UnsafeRawPointer?, _ out: UnsafeMutablePointer<UnsafeRawPointer?>?
) -> OSStatus {
    status { () throws(Status) in
        guard let session = object(session, as: MotionEstimationSession.self), let out else { throw .parameter }
        out.pointee = retained(try session.sourceAttributes() as NSDictionary)
    }
}

/// Ends a session: every later use of it fails.
@available(macOS 26.0, iOS 26.0, tvOS 26.0, visionOS 26.0, *)
@c(VTMotionEstimationSessionInvalidate)
public func motionEstimationSessionInvalidate(_ session: UnsafeRawPointer?) {
    object(session, as: MotionEstimationSession.self)?.invalidate()
}

/// Starts to find how a picture moved from a reference; the handler gets the vectors on another thread.
@available(macOS 26.0, iOS 26.0, tvOS 26.0, visionOS 26.0, *)
@c(VTMotionEstimationSessionEstimateMotionVectors)
public func motionEstimationSessionEstimateMotionVectors(
    _ session: UnsafeRawPointer?, _ reference: UnsafeRawPointer?, _ current: UnsafeRawPointer?, _ flags: UInt32,
    _ frameOptions: UnsafeRawPointer?,
    _ handler: (@convention(block) (OSStatus, UInt32, UnsafeRawPointer?, UnsafeRawPointer?) -> Void)?
) -> OSStatus {
    status { () throws(Status) in
        guard let session = object(session, as: MotionEstimationSession.self), let reference = pixelBuffer(reference),
              let current = pixelBuffer(current), let handler
        else { throw .parameter }
        let keeps = __VTMotionEstimationFrameFlags(rawValue: flags).contains(.currentBufferWillBeNextReferenceBuffer)
        try session.estimate(reference: reference, current: current, keepsCurrent: keeps) { result in
            switch result {
            case .success(let vectors):
                withExtendedLifetime(vectors) { handler(noErr, 0, nil, UnsafeRawPointer(Unmanaged.passUnretained(vectors).toOpaque())) }
            case .failure(let error): handler(error.rawValue, 0, nil, nil)
            }
        }
    }
}

/// Waits for the handlers of every estimate asked for so far.
@available(macOS 26.0, iOS 26.0, tvOS 26.0, visionOS 26.0, *)
@c(VTMotionEstimationSessionCompleteFrames)
public func motionEstimationSessionCompleteFrames(_ session: UnsafeRawPointer?) -> OSStatus {
    status { () throws(Status) in
        guard let session = object(session, as: MotionEstimationSession.self) else { throw .parameter }
        try session.complete()
    }
}
