import CoreMedia
import CoreVideo
import Foundation
import VideoToolboxPrivate

/// The object behind a `VTCompressionSessionRef`.
///
/// Samples are called back in decode order, off the thread that encodes, each with its picture's
/// time and duration. Properties take effect when a stream starts: at the session's first picture,
/// and at the first after `VTCompressionSessionCompleteFrames`.
final class CompressionSession: ReferenceObject, PropertySession, @unchecked Sendable {
    override class var typeID: CFTypeID { 0x5654_0002 }

    typealias Callback = @convention(c) (UnsafeMutableRawPointer?, UnsafeMutableRawPointer?, OSStatus, UInt32, UnsafeRawPointer?) -> Void
    typealias Handler = (OSStatus, VTEncodeInfoFlags, CMSampleBuffer?) -> Void

    /// Where a picture's sample goes.
    enum Output {
        /// The session's callback, with the picture's own pointer.
        case callback(UnsafeMutableRawPointer?)
        case handler(Handler)
    }

    private struct Waiting {
        var duration: CMTime
        var output: Output
    }

    private let lock = NSRecursiveLock()
    private let outputs = DispatchQueue(label: "VTCompressionSession.outputs")
    private static let outputsKey = DispatchSpecificKey<ObjectIdentifier>()

    private let width: Int
    private let height: Int
    private let sourceAttributes: [String: Any]
    private let dataAllocator: CFAllocator?
    private let callback: Callback?
    private let callbackContext: UnsafeMutableRawPointer?

    private var properties: EncoderProperties
    /// The properties' values as they were set.
    private var values: [String: AnyObject] = [:]
    private var encoder: PictureEncoder?
    private var formatDescription: CMVideoFormatDescription?
    private var queue = EncodingQueue<CMTime, Waiting>()
    private var keyframes = KeyframeTimer()
    private var passes = EncodingPasses<CMTime>()
    private var passRanges: UnsafeMutablePointer<CMTimeRange>?
    private var pool: CVPixelBufferPool?
    private var isInvalid = false

    init(
        width: Int, height: Int, codec: EncoderCodec, sourceAttributes: [String: Any], dataAllocator: CFAllocator?,
        callback: Callback?, callbackContext: UnsafeMutableRawPointer?
    ) {
        self.width = width
        self.height = height
        self.sourceAttributes = sourceAttributes
        self.dataAllocator = dataAllocator
        self.callback = callback
        self.callbackContext = callbackContext
        properties = EncoderProperties(codec: codec)
        super.init()
        outputs.setSpecific(key: Self.outputsKey, value: ObjectIdentifier(self))
    }

    deinit { passRanges?.deallocate() }

    private func locked<Result>(_ body: () throws(Status) -> Result) throws(Status) -> Result {
        lock.lock()
        defer { lock.unlock() }
        guard !isInvalid else { throw .invalidSession }
        return try body()
    }

    // MARK: Encoding

    func encode(_ image: CVPixelBuffer, at time: CMTime, duration: CMTime, options: [String: Any]?, output: Output) throws(Status) {
        try locked { () throws(Status) in
            try check(output)
            try withPicture(image, readOnly: true) { picture throws(Status) in
                let isForced = (options?[kVTEncodeFrameOptionKey_ForceKeyFrame as String] as? NSNumber)?.boolValue == true
                let isKeyframe = keyframes.isDue(
                    at: time.isNumeric ? time.seconds : 0, maximumDuration: properties.maximumKeyframeDuration, isKeyframe: isForced
                )
                // HEVC's encoder makes such a picture one that others are still predicted across,
                // so its keyframes start a stream of their own.
                if isKeyframe, properties.codec == .hevc, encoder != nil { try finishStream() }
                let encoder = try currentEncoder(for: picture, duration: duration)
                if time.isNumeric { passes.add(from: time, to: duration.isNumeric ? time + duration : time) }
                let number = queue.add(at: time, output: Waiting(duration: duration, output: output))
                do throws(Status) {
                    deliver(try encoder.encode(picture, number: number, keyframe: isKeyframe))
                } catch {
                    queue.cancel(number)
                    throw error
                }
            }
        }
    }

    /// Refuses pictures that go together, such as two eyes', by calling back with why.
    // QUIRK: the call succeeds, and one error comes back whatever the number of pictures, but
    // none at all is a bad parameter. Observed with the software encoders on macOS 27.0.1;
    // checkGroups pins it.
    func encodeGroup(count: Int, output: Output) throws(Status) {
        try locked { () throws(Status) in
            try check(output)
            guard count > 0 else { throw .parameter }
            emit(output, status: -12782, flags: [], sample: nil)
        }
    }

    /// A session with a callback takes no handlers, and one without takes nothing else.
    private func check(_ output: Output) throws(Status) {
        switch output {
        case .callback: guard callback != nil else { throw .parameter }
        case .handler: guard callback == nil else { throw .parameter }
        }
    }

    /// The stream's encoder, made at its first picture.
    private func currentEncoder(for picture: VideoToolboxPrivate.Picture, duration: CMTime) throws(Status) -> PictureEncoder {
        if let encoder { return encoder }
        var color = picture.color
        // RGB is encoded in video range.
        color.isFullRange = picture.format.isYUV && color.isFullRange
        func code(_ key: CFString, _ find: (CFString) -> Int32) -> UInt8? {
            (values[key as String] as? String).flatMap { UInt8(exactly: find($0 as CFString)) }
        }
        color.matrix = code(kVTCompressionPropertyKey_YCbCrMatrix, CVYCbCrMatrixGetIntegerCodePointForString) ?? color.matrix
        color.primaries = code(kVTCompressionPropertyKey_ColorPrimaries, CVColorPrimariesGetIntegerCodePointForString) ?? color.primaries
        color.transferFunction = code(kVTCompressionPropertyKey_TransferFunction, CVTransferFunctionGetIntegerCodePointForString) ?? color.transferFunction
        var settings = properties.settings(
            width: width, height: height, color: color, isTenBit: picture.format == .biplanar420TenBit,
            duration: duration.isNumeric ? duration.seconds : nil
        )
        // What a pass learns guides how the next spends a bit rate, so it needs one.
        if settings.bitRate != nil, let pass = passes.current, let storage {
            settings.pass = storage.statistics.encoderPass(for: pass)
        }
        passes.startStream()
        let made: PictureEncoder
        do throws(Status) {
            made = try PictureEncoder(settings: settings)
        } catch {
            // The pass before may have been over other pictures, which don't suit this one.
            guard settings.pass != nil else { throw error }
            settings.pass = nil
            made = try PictureEncoder(settings: settings)
        }
        formatDescription = try makeFormatDescription(for: made)
        encoder = made
        return made
    }

    /// Ends the stream, with the samples it still holds.
    private func finishStream() throws(Status) {
        guard let encoder else { return }
        self.encoder = nil
        var failure: Status?
        do throws(Status) { deliver(try encoder.finish()) } catch { failure = error }
        for entry in queue.removeAll() {
            if let failure {
                emit(entry.output.output, status: failure.rawValue, flags: [], sample: nil)
            } else {
                emit(entry.output.output, status: noErr, flags: .frameDropped, sample: nil)
            }
        }
    }

    /// Calls back every sample there is, and waits until they have been.
    func completeFrames(until time: CMTime) throws(Status) {
        try locked { () throws(Status) in
            guard !time.isNumeric || queue.holdsPicture(until: time) else { return }
            try finishStream()
        }
        // A callback can't wait for itself.
        if DispatchQueue.getSpecific(key: Self.outputsKey) != ObjectIdentifier(self) { outputs.sync {} }
    }

    func invalidate() {
        lock.lock()
        defer { lock.unlock() }
        isInvalid = true
        encoder = nil
        pool = nil
        values.removeAll()
        _ = queue.removeAll()
    }

    /// A pool of the pixel buffers the encoder takes with least work.
    func pixelBufferPool() -> CVPixelBufferPool? {
        lock.lock()
        defer { lock.unlock() }
        guard !isInvalid else { return nil }
        if let pool { return pool }
        var made: CVPixelBufferPool?
        CVPixelBufferPoolCreate(nil, nil, pixelBufferAttributes.merging(sourceAttributes) { $1 } as CFDictionary, &made)
        pool = made
        return made
    }

    private var pixelBufferAttributes: [String: Any] {
        [
            kCVPixelBufferWidthKey as String: width,
            kCVPixelBufferHeightKey as String: height,
            kCVPixelBufferPixelFormatTypeKey as String: kCVPixelFormatType_420YpCbCr8BiPlanarVideoRange,
            kCVPixelBufferIOSurfacePropertiesKey as String: [String: Any](),
        ]
    }

    // MARK: Samples

    private func deliver(_ pictures: [EncodedPicture]) {
        for picture in pictures {
            guard let (entry, decodeTime) = queue.take(picture.number) else { continue }
            let sample = makeSample(picture, entry: entry, decodeTime: decodeTime)
            emit(entry.output.output, status: sample == nil ? Status.allocationFailed.rawValue : noErr, flags: [], sample: sample)
        }
    }

    private func emit(_ output: Output, status: OSStatus, flags: VTEncodeInfoFlags, sample: CMSampleBuffer?) {
        nonisolated(unsafe) let (output, sample) = (output, sample)
        nonisolated(unsafe) let context = callbackContext
        outputs.async { [callback] in
            switch output {
            case .callback(let frameContext):
                callback?(context, frameContext, status, flags.rawValue, sample.map { UnsafeRawPointer(Unmanaged.passUnretained($0).toOpaque()) })
            case .handler(let handler): handler(status, flags, sample)
            }
        }
    }

    private func makeSample(_ picture: EncodedPicture, entry: EncodingQueue<CMTime, Waiting>.Entry, decodeTime: CMTime) -> CMSampleBuffer? {
        var block: CMBlockBuffer?
        let count = picture.bytes.count
        guard CMBlockBufferCreateWithMemoryBlock(
            allocator: nil, memoryBlock: nil, blockLength: count, blockAllocator: dataAllocator, customBlockSource: nil,
            offsetToData: 0, dataLength: count, flags: kCMBlockBufferAssureMemoryNowFlag, blockBufferOut: &block
        ) == noErr, let block, CMBlockBufferReplaceDataBytes(with: picture.bytes, blockBuffer: block, offsetIntoDestination: 0, dataLength: count) == noErr
        else { return nil }
        let isTemporal = properties.codec.isTemporal
        var timing = CMSampleTimingInfo(
            duration: entry.output.duration, presentationTimeStamp: entry.time, decodeTimeStamp: isTemporal ? decodeTime : .invalid
        )
        var size = count
        var sample: CMSampleBuffer?
        guard CMSampleBufferCreateReady(
            allocator: nil, dataBuffer: block, formatDescription: formatDescription, sampleCount: 1, sampleTimingEntryCount: 1,
            sampleTimingArray: &timing, sampleSizeEntryCount: 1, sampleSizeArray: &size, sampleBufferOut: &sample
        ) == noErr, let sample else { return nil }
        // Every sample of a codec without prediction starts decoding, which needs no saying.
        guard isTemporal, let attachments = CMSampleBufferGetSampleAttachmentsArray(sample, createIfNecessary: true) as? [NSMutableDictionary],
              let attachment = attachments.first else { return sample }
        attachment[kCMSampleAttachmentKey_DependsOnOthers] = !picture.isSync
        if picture.isSync {
            if let type = picture.nalUnitType { attachment[kCMSampleAttachmentKey_HEVCSyncSampleNALUnitType] = Int(type) }
        } else {
            attachment[kCMSampleAttachmentKey_NotSync] = true
        }
        if picture.isDisposable { attachment[kCMSampleAttachmentKey_IsDependedOnByOthers] = false }
        attachment[kCMSampleAttachmentKey_EarlierDisplayTimesAllowed] =
            properties.allowsReordering && !picture.isSync && !picture.isDisposable
        return sample
    }

    private func makeFormatDescription(for encoder: PictureEncoder) throws(Status) -> CMVideoFormatDescription {
        let settings = encoder.settings, codec = settings.codec
        var extensions: [String: Any] = [
            kCMFormatDescriptionExtension_FormatName as String: codec.formatName,
            kCMFormatDescriptionExtension_Depth as String: 24,
            kCMFormatDescriptionExtension_Version as String: 0,
            kCMFormatDescriptionExtension_RevisionLevel as String: 0,
        ]
        if codec.isTemporal || codec == .jpeg { extensions[kCMFormatDescriptionExtension_FieldCount as String] = 1 }
        if codec.isTemporal {
            extensions[kCMFormatDescriptionExtension_FullRangeVideo as String] = settings.color.isFullRange
            extensions[kCMFormatDescriptionExtension_ChromaLocationTopField as String] = kCMFormatDescriptionChromaLocation_Left
            extensions[kCMFormatDescriptionExtension_ChromaLocationBottomField as String] = kCMFormatDescriptionChromaLocation_Left
        }
        if codec == .hevc { extensions[kCMFormatDescriptionExtension_BitsPerComponent as String] = settings.isTenBit ? 10 : 8 }
        if let atom = codec.configurationAtom, let configuration = encoder.configuration {
            extensions[kCMFormatDescriptionExtension_SampleDescriptionExtensionAtoms as String] = [atom: Data(configuration)]
        }
        // QUIRK: the color is the properties' only; that of the pixel buffers' attachments isn't
        // here. Observed with both hardware and software encoders on macOS 27.0.1; checkSamples
        // pins it.
        for (property, key) in [
            (kVTCompressionPropertyKey_YCbCrMatrix, kCMFormatDescriptionExtension_YCbCrMatrix),
            (kVTCompressionPropertyKey_ColorPrimaries, kCMFormatDescriptionExtension_ColorPrimaries),
            (kVTCompressionPropertyKey_TransferFunction, kCMFormatDescriptionExtension_TransferFunction),
            (kVTCompressionPropertyKey_CleanAperture, kCMFormatDescriptionExtension_CleanAperture),
            (kVTCompressionPropertyKey_PixelAspectRatio, kCMFormatDescriptionExtension_PixelAspectRatio),
            (kVTCompressionPropertyKey_MasteringDisplayColorVolume, kCMFormatDescriptionExtension_MasteringDisplayColorVolume),
            (kVTCompressionPropertyKey_ContentLightLevelInfo, kCMFormatDescriptionExtension_ContentLightLevelInfo),
        ] {
            if let value = values[property as String] { extensions[key as String] = value }
        }
        var description: CMVideoFormatDescription?
        guard CMVideoFormatDescriptionCreate(
            allocator: nil, codecType: codec.fourCharacterCode, width: Int32(width), height: Int32(height),
            extensions: extensions as CFDictionary, formatDescriptionOut: &description
        ) == noErr, let description else { throw .couldNotCreateInstance }
        return description
    }

    // MARK: Passes

    private var storage: MultiPassStorage? { values[kVTCompressionPropertyKey_MultiPassStorage as String] as? MultiPassStorage }

    private func lockedWithStorage<Result>(_ body: () throws(Status) -> Result) throws(Status) -> Result {
        try locked { () throws(Status) in
            guard storage != nil else { throw .invalidSession }
            return try body()
        }
    }

    func beginPass(isFinal: Bool) throws(Status) {
        try lockedWithStorage { () throws(Status) in try passes.begin(isFinal: isFinal) }
    }

    /// Ends the pass once its samples are called back, and gives whether another is wanted.
    func endPass() throws(Status) -> Bool {
        try lockedWithStorage { () throws(Status) in
            guard passes.current != nil else { throw .parameter }
        }
        try completeFrames(until: .invalid)
        return try lockedWithStorage { () throws(Status) in try passes.end() }
    }

    /// The times the next pass goes over, in memory the session keeps until they're asked for again.
    func timeRangesForNextPass() throws(Status) -> UnsafeBufferPointer<CMTimeRange> {
        try lockedWithStorage { () throws(Status) in
            guard let (start, end) = try passes.timeForNextPass() else { return UnsafeBufferPointer(start: nil, count: 0) }
            let ranges = passRanges ?? .allocate(capacity: 1)
            ranges.initialize(to: CMTimeRange(start: start, end: end))
            passRanges = ranges
            return UnsafeBufferPointer(start: ranges, count: 1)
        }
    }

    // MARK: Properties

    func supportedProperties() throws(Status) -> [String: PropertyDescription] {
        try locked { () throws(Status) in EncoderProperties.supported(by: properties.codec) }
    }

    func property(_ key: String) throws(Status) -> AnyObject? {
        try locked { () throws(Status) in
            guard EncoderProperties.supported(by: properties.codec)[key] != nil else { throw .propertyNotSupported }
            if key == kVTCompressionPropertyKey_NumberOfPendingFrames as String { return queue.count as NSNumber }
            if key == kVTCompressionPropertyKey_VideoEncoderPixelBufferAttributes as String { return pixelBufferAttributes as NSDictionary }
            if let value = values[key] { return value }
            return switch properties.value(key) {
            case .boolean(let isOn): isOn ? kCFBooleanTrue : kCFBooleanFalse
            case .number(let number): number as NSNumber
            case .text(let text): text as NSString
            case .numbers(let numbers): numbers as NSArray
            default: nil
            }
        }
    }

    func setProperty(_ key: String, to value: AnyObject?) throws(Status) {
        try locked { () throws(Status) in
            try properties.set(key, to: value.map(PropertyValue.init))
            values[key] = value
            if key == kVTCompressionPropertyKey_MultiPassStorage as String { passes = EncodingPasses() }
        }
    }
}

extension PropertyValue {
    init(_ value: AnyObject) {
        self = switch value {
        case is MultiPassStorage: .multiPassStorage
        case let number as NSNumber:
            CFGetTypeID(number) == CFBooleanGetTypeID() ? .boolean(number.boolValue) : .number(number.doubleValue)
        case let text as NSString: .text(text as String)
        case let numbers as NSArray: (numbers as? [NSNumber]).map { .numbers($0.map(\.doubleValue)) } ?? .other
        case let dictionary as NSDictionary:
            .dictionary((dictionary as? [String: Any] ?? [:]).compactMapValues { ($0 as? NSNumber)?.doubleValue })
        case let data as NSData: .data(data.length)
        default: .other
        }
    }
}
