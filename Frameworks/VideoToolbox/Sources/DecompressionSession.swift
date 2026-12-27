import CoreMedia
import CoreVideo
import Foundation
import VideoToolboxPrivate

/// The object behind `VTDecompressionSessionRef`: decodes samples to pixel buffers.
final class DecompressionSession: ReferenceObject, PropertySession {
    override class var typeID: CFTypeID { 0x5654_0001 }

    /// Where a decode's picture goes.
    enum Receiver {
        case callback(frameRefCon: UnsafeMutableRawPointer?)
        case handler((OSStatus, VTDecodeInfoFlags, CVImageBuffer?, CMTime, CMTime) -> Void)
    }

    private struct Request {
        var identifier: Int
        var presentationTime: CMTime
        var duration: CMTime
        var receiver: Receiver
        var wantsPicture: Bool
    }

    /// The size and pixel format of the buffers a pool makes.
    private struct Shape: Equatable {
        var width: Int
        var height: Int
        var pixelFormatType: OSType
    }

    private let callback: VTDecompressionOutputCallbackRecord?
    private let bufferAttributes: [String: Any]
    private let requestedFormats: [OSType]
    private let requestedWidth: Int?
    private let requestedHeight: Int?

    /// Decodes happen on this queue, one after another, and call their receivers from it.
    private let queue = DispatchQueue(label: "VideoToolbox.DecompressionSession")
    private static let queueOwner = DispatchSpecificKey<ObjectIdentifier>()
    /// Used on the queue only.
    private var decoder: PictureDecoder<Request>

    /// Guards what follows, and is never held while a receiver runs.
    private let lock = NSLock()
    private var isInvalid = false
    private var format: CodedVideoFormat
    private var pool: (shape: Shape, minimumCount: Int?, pool: CVPixelBufferPool)?
    private var timesBeingDecoded: [Int: CMTime] = [:]
    private var nextIdentifier = 0
    private var isRealTime = true
    private var threadCount = 0
    private var minimumBufferCount: Int?
    private var selection = FrameSelection.all

    init(
        format: CodedVideoFormat, bufferAttributes: [String: Any], callback: VTDecompressionOutputCallbackRecord?
    ) throws(Status) {
        decoder = try PictureDecoder(format)
        self.format = format
        self.bufferAttributes = bufferAttributes
        self.callback = callback?.decompressionOutputCallback == nil ? nil : callback
        let formats = bufferAttributes[kCVPixelBufferPixelFormatTypeKey as String]
        requestedFormats = ((formats as? [NSNumber]) ?? (formats as? NSNumber).map { [$0] } ?? []).map { OSType(truncating: $0) }
        func dimension(_ key: CFString) -> Int? {
            (bufferAttributes[key as String] as? NSNumber).map(\.intValue).flatMap { $0 > 0 ? $0 : nil }
        }
        requestedWidth = dimension(kCVPixelBufferWidthKey)
        requestedHeight = dimension(kCVPixelBufferHeightKey)
        super.init()
        queue.setSpecific(key: Self.queueOwner, value: ObjectIdentifier(self))
    }

    /// Runs on the queue: at once in a receiver, which already is on it.
    private func onQueue(_ body: () -> Void) {
        if DispatchQueue.getSpecific(key: Self.queueOwner) == ObjectIdentifier(self) { body() } else { queue.sync(execute: body) }
    }

    private func checkValid() throws(Status) {
        if lock.withLock({ isInvalid }) { throw .invalidSession }
    }

    // MARK: Decoding

    func decode(_ buffer: CMSampleBuffer, flags: VTDecodeFrameFlags, to receiver: Receiver) throws(Status) {
        try checkValid()
        // A session answers through its callback, or with none through each decode's handler.
        switch receiver {
        case .callback: guard callback != nil else { throw .parameter }
        case .handler: guard callback == nil else { throw .parameter }
        }
        let count = CMSampleBufferGetNumSamples(buffer)
        guard count > 0, let data = CMSampleBufferGetDataBuffer(buffer) else { throw .parameter }
        if !CMSampleBufferDataIsReady(buffer), CMSampleBufferMakeDataReady(buffer) != noErr { throw .videoDecoderBadData }

        let newFormat = CMSampleBufferGetFormatDescription(buffer).map { CodedVideoFormat($0) }
        let (canContinue, selection) = lock.withLock {
            let canContinue = newFormat.map(format.canContinue) ?? true
            if canContinue, let newFormat { format = newFormat }
            return (canContinue, self.selection)
        }
        guard canContinue else { throw .formatDescriptionChangeNotSupported }

        let attachments = CMSampleBufferGetSampleAttachmentsArray(buffer, createIfNecessary: false) as? [[String: Any]] ?? []
        var work: [(picture: CodedPicture<Request>, isSelected: Bool)] = []
        var offset = 0
        for index in 0..<count {
            var timing = CMSampleTimingInfo()
            if CMSampleBufferGetSampleTimingInfo(buffer, at: index, timingInfoOut: &timing) != noErr {
                timing.presentationTimeStamp = CMSampleBufferGetPresentationTimeStamp(buffer)
                timing.duration = CMSampleBufferGetDuration(buffer)
            }
            let size = CMSampleBufferGetSampleSize(buffer, at: index)
            let length = size > 0 ? size : CMBlockBufferGetDataLength(data) - offset
            // Data that can't be read is none, which decodes to bad data.
            var bytes = [UInt8](repeating: 0, count: max(length, 0))
            if length <= 0 || CMBlockBufferCopyDataBytes(data, atOffset: offset, dataLength: length, destination: &bytes) != noErr { bytes = [] }
            offset += max(length, 0)

            let attachment = attachments.indices.contains(index) ? attachments[index] : [:]
            let isSync = attachment[kCMSampleAttachmentKey_NotSync as String] as? Bool != true
            let isDroppable = attachment[kCMSampleAttachmentKey_IsDependedOnByOthers as String] as? Bool == false
            let time = timing.presentationTimeStamp
            let request = Request(
                identifier: begin(time), presentationTime: time, duration: timing.duration, receiver: receiver,
                wantsPicture: !flags.contains(._DoNotOutputFrame)
            )
            work.append((
                CodedPicture(data: bytes, isSync: isSync, presentationTime: time.isNumeric ? time.seconds : nil, token: request),
                selection.includes(isSync: isSync, isDroppable: isDroppable)
            ))
        }
        if flags.contains(._EnableAsynchronousDecompression) {
            queue.async { self.run(work, format: newFormat) }
        } else {
            onQueue { run(work, format: newFormat) }
        }
    }

    private func run(_ work: [(picture: CodedPicture<Request>, isSelected: Bool)], format: CodedVideoFormat?) {
        if let format, format != decoder.format {
            deliver(decoder.finish())
            if let next = try? PictureDecoder<Request>(format) { decoder = next }
        }
        decoder.threadCount = lock.withLock { threadCount }
        for (picture, isSelected) in work {
            if isSelected {
                deliver(decoder.decode(picture))
            } else {
                answer(picture.token, status: noErr, flags: .frameDropped, image: nil)
            }
        }
    }

    private func deliver(_ outputs: [PictureDecoder<Request>.Output]) {
        for output in outputs {
            guard let picture = output.picture else {
                // QUIRK: data that makes no picture is answered with -8969, not kVTVideoDecoderBadDataErr,
                // which only the hardware decoder gave. Observed by decoding H.264 pictures without their
                // keyframe on macOS 27.0.1; the public tests' runDecompressionPictureTests pins it.
                answer(output.token, status: -8969, flags: [], image: nil)
                continue
            }
            guard output.token.wantsPicture else {
                answer(output.token, status: noErr, flags: [], image: nil)
                continue
            }
            let (status, image) = makeImage(of: picture)
            answer(output.token, status: status, flags: image?.isOwn == true ? .imageBufferModifiable : [], image: image?.buffer)
        }
    }

    /// Calls a decode's receiver, unless the session has ended.
    private func answer(_ request: Request, status: OSStatus, flags: VTDecodeInfoFlags, image: CVImageBuffer?) {
        let isInvalid = lock.withLock {
            timesBeingDecoded[request.identifier] = nil
            return self.isInvalid
        }
        guard !isInvalid else { return }
        switch request.receiver {
        case .callback(let frameRefCon):
            callback?.decompressionOutputCallback?(
                callback?.decompressionOutputRefCon, frameRefCon, status, flags, image, request.presentationTime, request.duration
            )
        case .handler(let handler):
            handler(status, flags, image, request.presentationTime, request.duration)
        }
    }

    private func begin(_ time: CMTime) -> Int {
        lock.withLock {
            nextIdentifier += 1
            timesBeingDecoded[nextIdentifier] = time
            return nextIdentifier
        }
    }

    /// Calls back every decode made so far.
    func finish() throws(Status) {
        try checkValid()
        onQueue { deliver(decoder.finish()) }
    }

    func invalidate() {
        lock.withLock {
            isInvalid = true
            pool = nil
        }
        // Decodes still on the queue then answer nobody.
        onQueue { _ = decoder.finish() }
        lock.withLock { timesBeingDecoded = [:] }
    }

    func accepts(_ description: CMFormatDescription) -> Bool {
        lock.withLock { !isInvalid && format.canContinue(with: CodedVideoFormat(description)) }
    }

    // MARK: Pixel buffers

    /// The buffers for pictures that decode to `native`: that format where the session's maker
    /// lists it or none, or the first of theirs that can be written.
    private func shape(width: Int, height: Int, native: OSType) -> Shape {
        let format = requestedFormats.isEmpty || requestedFormats.contains(native) ? native
            : requestedFormats.first(where: PictureDecoder<Request>.canWrite) ?? requestedFormats[0]
        return Shape(width: requestedWidth ?? width, height: requestedHeight ?? height, pixelFormatType: format)
    }

    private func bufferPool(for shape: Shape) -> (status: CVReturn, pool: CVPixelBufferPool?) {
        lock.withLock {
            if let pool, pool.shape == shape, pool.minimumCount == minimumBufferCount { return (kCVReturnSuccess, pool.pool) }
            var attributes = bufferAttributes
            attributes[kCVPixelBufferWidthKey as String] = shape.width
            attributes[kCVPixelBufferHeightKey as String] = shape.height
            attributes[kCVPixelBufferPixelFormatTypeKey as String] = shape.pixelFormatType
            if attributes[kCVPixelBufferIOSurfacePropertiesKey as String] == nil {
                attributes[kCVPixelBufferIOSurfacePropertiesKey as String] = [String: Any]()
            }
            let poolAttributes = minimumBufferCount.map { [kCVPixelBufferPoolMinimumBufferCountKey as String: $0] }
            var made: CVPixelBufferPool?
            let status = CVPixelBufferPoolCreate(nil, poolAttributes as CFDictionary?, attributes as CFDictionary, &made)
            if let made { pool = (shape, minimumBufferCount, made) }
            return (status, made)
        }
    }

    private func makeBuffer(_ shape: Shape) -> (status: OSStatus, buffer: CVPixelBuffer?) {
        let (status, pool) = bufferPool(for: shape)
        guard let pool else { return (status, nil) }
        var buffer: CVPixelBuffer?
        let created = CVPixelBufferPoolCreatePixelBuffer(nil, pool, &buffer)
        return (created, buffer)
    }

    /// A picture in a buffer, and whether it was converted to what the session's maker asked for,
    /// so that the decoder has no use for the buffer.
    private func makeImage(of picture: DecodedPicture) -> (OSStatus, (buffer: CVPixelBuffer, isOwn: Bool)?) {
        let native = Self.nativeFormat(bitDepth: picture.bitDepth, isFullRange: picture.color.isFullRange)
        let shape = shape(width: picture.width, height: picture.height, native: native)
        let (status, buffer) = makeBuffer(shape)
        guard let buffer else { return (status, nil) }
        do throws(Status) {
            try withPictureMemory(buffer, readOnly: false) { memory throws(Status) in try decoder.write(picture, into: memory) }
        } catch {
            return (error.rawValue, nil)
        }
        let isYUV = (CVPixelFormatDescriptionCreateWithPixelFormatType(nil, shape.pixelFormatType) as? [String: Any])?[
            kCVPixelFormatContainsYCbCr as String
        ] as? Bool == true
        picture.color.attach(to: buffer, isYUV: isYUV)
        return (noErr, (buffer, shape != Shape(width: picture.width, height: picture.height, pixelFormatType: native)))
    }

    /// Bi-planar 4:2:0, in a picture's range and depth.
    private static func nativeFormat(bitDepth: Int, isFullRange: Bool) -> OSType {
        switch (bitDepth > 8, isFullRange) {
        case (false, false): kCVPixelFormatType_420YpCbCr8BiPlanarVideoRange
        case (false, true): kCVPixelFormatType_420YpCbCr8BiPlanarFullRange
        case (true, false): kCVPixelFormatType_420YpCbCr10BiPlanarVideoRange
        case (true, true): kCVPixelFormatType_420YpCbCr10BiPlanarFullRange
        }
    }

    /// The buffers' shape as far as it's known before a picture is decoded.
    private var expectedShape: Shape {
        let format = lock.withLock { self.format }
        return shape(width: format.width, height: format.height, native: Self.nativeFormat(bitDepth: 8, isFullRange: false))
    }

    func blackBuffer() throws(Status) -> CVPixelBuffer {
        try checkValid()
        guard let buffer = makeBuffer(expectedShape).buffer else { throw .allocationFailed }
        try withPictureMemory(buffer, readOnly: false) { memory throws(Status) in try memory.fillWithBlack() }
        return buffer
    }

    // MARK: Properties

    func supportedProperties() throws(Status) -> [String: PropertyDescription] {
        try checkValid()
        return [
            kVTDecompressionPropertyKey_RealTime as String: .init(.boolean),
            kVTDecompressionPropertyKey_ThreadCount as String: .init(.number),
            kVTDecompressionPropertyKey_OnlyTheseFrames as String: .init(.enumeration(FrameSelection.allCases.map(\.rawValue))),
            kVTDecompressionPropertyKey_SuggestedQualityOfServiceTiers as String: .init(isReadOnly: true),
            kVTDecompressionPropertyKey_OutputPoolRequestedMinimumBufferCount as String: .init(.number),
            kVTDecompressionPropertyKey_PixelBufferPool as String: .init(isReadOnly: true),
            kVTDecompressionPropertyKey_PixelBufferPoolIsShared as String: .init(.boolean, isReadOnly: true),
            kVTDecompressionPropertyKey_NumberOfFramesBeingDecoded as String: .init(.number, isReadOnly: true),
            kVTDecompressionPropertyKey_MinOutputPresentationTimeStampOfFramesBeingDecoded as String: .init(isReadOnly: true),
            kVTDecompressionPropertyKey_MaxOutputPresentationTimeStampOfFramesBeingDecoded as String: .init(isReadOnly: true),
        ]
    }

    func property(_ key: String) throws(Status) -> AnyObject? {
        try checkValid()
        func time(_ time: CMTime) -> AnyObject? { CMTimeCopyAsDictionary(time, allocator: nil) }
        switch key as CFString {
        case kVTDecompressionPropertyKey_RealTime: return lock.withLock { isRealTime } as NSNumber
        case kVTDecompressionPropertyKey_ThreadCount: return lock.withLock { threadCount } as NSNumber
        case kVTDecompressionPropertyKey_OnlyTheseFrames: return lock.withLock { selection.rawValue } as NSString
        case kVTDecompressionPropertyKey_SuggestedQualityOfServiceTiers:
            return FrameSelection.allCases.map { [kVTDecompressionPropertyKey_OnlyTheseFrames as String: $0.rawValue] } as NSArray
        case kVTDecompressionPropertyKey_OutputPoolRequestedMinimumBufferCount: return lock.withLock { minimumBufferCount } as NSNumber?
        case kVTDecompressionPropertyKey_PixelBufferPool: return bufferPool(for: expectedShape).pool
        // Pictures are written to the pool's buffers, never decoded in them.
        case kVTDecompressionPropertyKey_PixelBufferPoolIsShared: return false as NSNumber
        case kVTDecompressionPropertyKey_NumberOfFramesBeingDecoded: return lock.withLock { timesBeingDecoded.count } as NSNumber
        // QUIRK: with nothing being decoded, the least time is invalid and the greatest is negative
        // infinity. Observed by reading both from a new session on macOS 27.0.1; the public tests'
        // runDecompressionPropertyTests pins it.
        case kVTDecompressionPropertyKey_MinOutputPresentationTimeStampOfFramesBeingDecoded:
            return time(lock.withLock { timesBeingDecoded.values.min() } ?? .invalid)
        case kVTDecompressionPropertyKey_MaxOutputPresentationTimeStampOfFramesBeingDecoded:
            return time(lock.withLock { timesBeingDecoded.values.max() } ?? .negativeInfinity)
        // UsingHardwareAcceleratedVideoDecoder is one of these: a software decoder hasn't it.
        default: throw .propertyNotSupported
        }
    }

    func setProperty(_ key: String, to value: AnyObject?) throws(Status) {
        try checkValid()
        switch key as CFString {
        case kVTDecompressionPropertyKey_RealTime:
            guard value == nil || CFGetTypeID(value) == CFBooleanGetTypeID() else { throw .invalidPropertyValue }
            lock.withLock { isRealTime = value as? Bool ?? true }
        // QUIRK: the thread count and the choice of frames take a value of the wrong type, and keep
        // the one they had. Observed by setting them on macOS 27.0.1; the public tests'
        // runDecompressionPropertyTests pins it.
        case kVTDecompressionPropertyKey_ThreadCount:
            guard value == nil || value is NSNumber else { return }
            lock.withLock { threadCount = (value as? NSNumber)?.intValue ?? 0 }
        case kVTDecompressionPropertyKey_OnlyTheseFrames:
            guard let value else { return lock.withLock { selection = .all } }
            guard let new = (value as? String).flatMap(FrameSelection.init) else { return }
            lock.withLock { selection = new }
        case kVTDecompressionPropertyKey_OutputPoolRequestedMinimumBufferCount:
            guard value == nil || CFGetTypeID(value) == CFNumberGetTypeID() else { throw .invalidPropertyValue }
            let count = (value as? NSNumber)?.intValue
            guard count ?? 0 >= 0 else { throw .parameter }
            lock.withLock { minimumBufferCount = count }
        case kVTDecompressionPropertyKey_SuggestedQualityOfServiceTiers, kVTDecompressionPropertyKey_PixelBufferPool,
             kVTDecompressionPropertyKey_PixelBufferPoolIsShared, kVTDecompressionPropertyKey_NumberOfFramesBeingDecoded,
             kVTDecompressionPropertyKey_MinOutputPresentationTimeStampOfFramesBeingDecoded,
             kVTDecompressionPropertyKey_MaxOutputPresentationTimeStampOfFramesBeingDecoded: throw .propertyReadOnly
        default: throw .propertyNotSupported
        }
    }
}

extension CodedVideoFormat {
    /// The video a format description describes.
    init(_ description: CMFormatDescription) {
        let codec = CMFormatDescriptionGetMediaSubType(description), size = CMVideoFormatDescriptionGetDimensions(description)
        let atoms = CMFormatDescriptionGetExtension(
            description, extensionKey: kCMFormatDescriptionExtension_SampleDescriptionExtensionAtoms
        ) as? [String: Any] ?? [:]
        for name in Self.configurationAtoms {
            // Several atoms of one kind come as an array.
            guard let payload = atoms[name] as? Data ?? (atoms[name] as? [Data])?.first else { continue }
            self.init(codec: codec, width: Int(size.width), height: Int(size.height), atom: name, payload: [UInt8](payload))
            return
        }
        self.init(codec: codec, width: Int(size.width), height: Int(size.height))
    }
}

/// Runs a body with a pixel buffer's memory in any format, locked while it runs.
func withPictureMemory<Result>(
    _ buffer: CVPixelBuffer, readOnly: Bool, _ body: (PictureMemory) throws(Status) -> Result
) throws(Status) -> Result {
    let flags: CVPixelBufferLockFlags = readOnly ? .readOnly : []
    guard CVPixelBufferLockBaseAddress(buffer, flags) == kCVReturnSuccess else { throw .pixelTransferNotSupported }
    defer { CVPixelBufferUnlockBaseAddress(buffer, flags) }
    var planes: [VideoToolboxPrivate.Picture.Plane] = []
    if CVPixelBufferIsPlanar(buffer) {
        for plane in 0..<CVPixelBufferGetPlaneCount(buffer) {
            guard let base = CVPixelBufferGetBaseAddressOfPlane(buffer, plane) else { throw .pixelTransferNotSupported }
            planes.append(.init(base: base, bytesPerRow: CVPixelBufferGetBytesPerRowOfPlane(buffer, plane)))
        }
    } else {
        guard let base = CVPixelBufferGetBaseAddress(buffer) else { throw .pixelTransferNotSupported }
        planes.append(.init(base: base, bytesPerRow: CVPixelBufferGetBytesPerRow(buffer)))
    }
    let type = CVPixelBufferGetPixelFormatType(buffer)
    let description = CVPixelFormatDescriptionCreateWithPixelFormatType(nil, type) as? [String: Any]
    let isVideoRange = description?[kCVPixelFormatComponentRange as String] as? String == kCVPixelFormatComponentRange_VideoRange as String
    return try body(PictureMemory(
        pixelFormatType: type, width: CVPixelBufferGetWidth(buffer), height: CVPixelBufferGetHeight(buffer), isFullRange: !isVideoRange,
        planes: planes
    ))
}
