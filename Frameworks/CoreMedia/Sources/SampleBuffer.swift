import CoreAudio
import CoreMedia
import CoreMediaPrivate
import CoreVideo
import Foundation

extension MediaSampleTiming {
    init(_ timing: CMSampleTimingInfo) {
        self.init(duration: MediaTime(timing.duration), presentation: MediaTime(timing.presentationTimeStamp), decode: MediaTime(timing.decodeTimeStamp))
    }

    var native: CMSampleTimingInfo {
        CMSampleTimingInfo(duration: duration.native, presentationTimeStamp: presentation.native, decodeTimeStamp: decode.native)
    }
}

extension MediaError {
    static let missingSample = MediaError(kCMSampleBufferError_RequiredParameterMissing)
    fileprivate static let notReady = MediaError(kCMSampleBufferError_DataFailed)
    fileprivate static let alreadyHasData = MediaError(kCMSampleBufferError_AlreadyHasDataBuffer)
    fileprivate static let cannotMakeReady = MediaError(kCMSampleBufferError_BufferNotReady)
    fileprivate static let arrayTooSmall = MediaError(kCMSampleBufferError_ArrayTooSmall)
    fileprivate static let invalid = MediaError(kCMSampleBufferError_Invalidated)
    fileprivate static let wrongMedia = MediaError(kCMSampleBufferError_InvalidMediaTypeForOperation)
}

/// Whether the data of a buffer has come. Buffers that follow another share the other's.
final class SampleReadiness: @unchecked Sendable {
    enum State: Equatable { case waiting, ready, failed(OSStatus) }

    private let lock = NSLock()
    private var ownState: State
    private var tracked: SampleReadiness?
    /// Asks the program for the data.
    private let make: (() -> OSStatus)?
    weak var buffer: SampleBufferObject?

    init(isReady: Bool, make: (() -> OSStatus)?) { (ownState, self.make) = (isReady ? .ready : .waiting, make) }

    var state: State {
        let (state, tracked) = lock.withLock { (ownState, self.tracked) }
        return state == .waiting ? tracked?.state ?? state : state
    }

    func track(_ other: SampleReadiness) { lock.withLock { tracked = other === self ? nil : other } }

    private func change(to state: State) -> Bool {
        lock.withLock {
            guard ownState == .waiting else { return false }
            ownState = state
            return true
        }
    }

    private func tell(_ name: CFString, _ info: [AnyHashable: Any]? = nil) {
        if let buffer { NotificationCenter.default.post(name: Notification.Name(name as String), object: buffer, userInfo: info) }
    }

    func setReady() throws(MediaError) {
        if case .failed(let code) = state { throw MediaError(code) }
        if change(to: .ready) { tell(kCMSampleBufferNotification_DataBecameReady) }
    }

    func setFailed(_ code: OSStatus) throws(MediaError) {
        if state == .ready { throw .alreadyHasData }
        if change(to: .failed(code)) { tell(kCMSampleBufferNotification_DataFailed, [kCMSampleBufferNotificationParameter_OSStatus as String: code]) }
    }

    func makeReady() throws(MediaError) {
        switch state {
        case .ready: return
        case .failed(let code): throw MediaError(code)
        case .waiting: break
        }
        if let tracked = lock.withLock({ tracked }) { return try tracked.makeReady() }
        guard let make else { throw .cannotMakeReady }
        let code = make()
        if code != 0 { throw MediaError(code) }
        try setReady()
    }
}

/// The object behind CMSampleBufferRef.
final class SampleBufferObject: MediaBearer, @unchecked Sendable {
    let format: FormatDescriptionObject?
    let image: CVImageBuffer?
    let group: TaggedBufferGroupObject?
    let timings: MediaSampleTimings
    let sizes: MediaSampleSizes
    let packets: PacketDescriptions?
    private(set) var readiness: SampleReadiness

    private let lock = NSLock()
    private var ownData: BlockBufferObject?
    private var ownSampleAttachments: NSArray?
    private var ownIsValid = true
    private var invalidation: (() -> Void)?
    /// The times a program set, or that a part has from the whole.
    private var ownOutput: (presentation: MediaTime, decode: MediaTime?)?

    init(data: BlockBufferObject? = nil, image: CVImageBuffer? = nil, group: TaggedBufferGroupObject? = nil, format: FormatDescriptionObject?,
         timings: MediaSampleTimings, sizes: MediaSampleSizes, packets: PacketDescriptions? = nil, readiness: SampleReadiness) {
        (ownData, self.image, self.group, self.format, self.timings, self.sizes) = (data, image, group, format, timings, sizes)
        (self.packets, self.readiness) = (packets, readiness)
        super.init()
        readiness.buffer = self
    }

    override class var type: CFTypeID { MediaType.sampleBuffer }

    // MARK: Data

    var data: BlockBufferObject? { lock.withLock { ownData } }

    func setData(_ data: BlockBufferObject) throws(MediaError) {
        let isFree = lock.withLock {
            guard ownData == nil, image == nil, group == nil else { return false }
            ownData = data
            return true
        }
        if !isFree { throw .alreadyHasData }
    }

    var totalSize: Int { image.map(CVPixelBufferGetDataSize) ?? sizes.total }

    // MARK: Validity

    var isValid: Bool { lock.withLock { ownIsValid } }
    func checkValid() throws(MediaError) { if !isValid { throw .invalid } }

    func setInvalidation(_ body: @escaping () -> Void) throws(MediaError) {
        try checkValid()
        let isFirst = lock.withLock {
            defer { if invalidation == nil { invalidation = body } }
            return invalidation == nil
        }
        if !isFirst { throw .missingSample }
    }

    func invalidate() throws(MediaError) {
        try checkValid()
        // The program is told while the buffer can still be used.
        lock.withLock {
            defer { invalidation = nil }
            return invalidation
        }?()
        lock.withLock { ownIsValid = false }
    }

    // MARK: Times on the way out

    private func attachment(_ key: CFString) -> AnyObject? { attachments.value(for: key as String)?.value }

    var output: MediaSampleOutput {
        func trim(_ key: CFString) -> MediaTime? {
            let time = (attachment(key) as? NSDictionary).map { MediaTime($0) }
            return time?.isNumeric == true ? time : nil
        }
        return MediaSampleOutput(trimmedAtStart: trim(kCMSampleBufferAttachmentKey_TrimDurationAtStart),
                                 trimmedAtEnd: trim(kCMSampleBufferAttachmentKey_TrimDurationAtEnd),
                                 speed: (attachment(kCMSampleBufferAttachmentKey_SpeedMultiplier) as? NSNumber)?.doubleValue ?? 1,
                                 isReversed: (attachment(kCMSampleBufferAttachmentKey_Reverse) as? NSNumber)?.boolValue ?? false,
                                 presentation: lock.withLock { ownOutput?.presentation })
    }

    var outputDecode: MediaTime { lock.withLock { ownOutput?.decode } ?? timings.decode }
    func setOutput(_ time: MediaTime) { lock.withLock { ownOutput = time.isValid ? (time, nil) : nil } }

    // MARK: Attachments of the samples

    func sampleAttachments(makes: Bool) -> NSArray? {
        lock.withLock {
            if ownSampleAttachments == nil, makes, timings.count > 0 {
                ownSampleAttachments = (0..<timings.count).map { _ in NSMutableDictionary() } as NSArray
            }
            return ownSampleAttachments
        }
    }

    /// Gives a copy what else this buffer has, which is some of its samples.
    private func finish(_ copy: SampleBufferObject, range: Range<Int>?) {
        for (key, value) in attachments.values(mode: 1) ?? [:] { copy.attachments.set(value, for: key, mode: 1) }
        copy.readiness.track(readiness)
        guard let own = sampleAttachments(makes: false) else { return }
        copy.ownSampleAttachments = own.enumerated().filter { range?.contains($0.offset) ?? true }
            .map { NSMutableDictionary(dictionary: $0.element as! NSDictionary) } as NSArray
    }

    // MARK: Copies

    func copy(timings newTimings: MediaSampleTimings? = nil) -> SampleBufferObject {
        let copy = SampleBufferObject(data: data, image: image, group: group, format: format, timings: newTimings ?? timings, sizes: sizes,
                                      packets: packets, readiness: SampleReadiness(isReady: false, make: nil))
        if newTimings == nil { copy.ownOutput = lock.withLock { ownOutput } }
        finish(copy, range: nil)
        return copy
    }

    func part(from first: Int, count: Int) throws(MediaError) -> SampleBufferObject {
        guard first >= 0, count >= 0, first < timings.count, count <= timings.count - first else { throw MediaSampleTimings.outOfRange }
        if count == 0 {
            let copy = SampleBufferObject(format: format, timings: try MediaSampleTimings(count: 0, entries: []),
                                          sizes: try MediaSampleSizes(count: 0, entries: []), readiness: SampleReadiness(isReady: false, make: nil))
            finish(copy, range: 0..<0)
            return copy
        }
        let (offset, newSizes) = try sizes.part(from: first, count: count)
        var part: BlockBufferObject?
        if let data {
            let buffer = MediaBlockBuffer()
            try buffer.append(data.model, offset: offset, length: newSizes.total, mayBeEmpty: false)
            part = BlockBufferObject(buffer)
        }
        let copy = SampleBufferObject(data: part, format: format, timings: try timings.timings(from: first, count: count), sizes: newSizes,
                                      packets: packets?.part(first..<first + count), readiness: SampleReadiness(isReady: false, make: nil))
        let output = output
        if output.presentation != nil {
            // The whole range has one entry for each sample only if its timings have.
            let all = try MediaSampleTimings(count: timings.count, entries: output.entries(of: timings))
            let own = try all.timings(from: first, count: count)
            copy.ownOutput = (own.presentation, own.decode)
        }
        finish(copy, range: first..<first + count)
        return copy
    }

    /// Calls a body with each sample in a buffer of its own, until it returns something else than 0.
    func forEachSample(_ body: (CMSampleBuffer, Int) -> OSStatus) -> OSStatus {
        status { () throws(MediaError) in
            try checkValid()
            for index in 0..<max(timings.count, 0) {
                let code = body(reference(try part(from: index, count: 1)), index)
                if code != 0 { throw MediaError(code) }
            }
        }
    }
}

// MARK: - What the functions share

func sampleBuffer(_ reference: AnyObject?) throws(MediaError) -> SampleBufferObject {
    guard let buffer = object(reference, as: SampleBufferObject.self) else { throw .missingSample }
    return buffer
}

/// The buffer behind a reference, if it wasn't made invalid.
func valid(_ reference: AnyObject?) -> SampleBufferObject? {
    guard let buffer = object(reference, as: SampleBufferObject.self), buffer.isValid else { return nil }
    return buffer
}

func withValid(_ reference: AnyObject?, _ body: (SampleBufferObject) throws(MediaError) -> Void) -> OSStatus {
    status { () throws(MediaError) in
        let buffer = try sampleBuffer(reference)
        try buffer.checkValid()
        try body(buffer)
    }
}

/// Makes a buffer whose data can be asked for, and hands it out.
func createSampleBuffer(_ out: UnsafeMutablePointer<CMSampleBuffer?>, isReady: Bool, _ make: ((CMSampleBuffer) -> OSStatus)?,
                        _ body: (SampleReadiness) throws(MediaError) -> SampleBufferObject) -> OSStatus {
    create(out, missing: .missingSample) { () throws(MediaError) in
        weak var made: SampleBufferObject?
        let buffer = try body(SampleReadiness(isReady: isReady, make: make.map { make in { made.map { make(reference($0)) } ?? noError } }))
        made = buffer
        return buffer
    }
}

/// The entries that a program gives, of which there are none without a pointer.
private func entries<Entry>(_ start: UnsafePointer<Entry>?, _ count: Int) throws(MediaError) -> [Entry] {
    if count == 0 { return [] }
    guard let start, count > 0 else { throw count < 0 ? MediaSampleTimings.badCount : .missingSample }
    return Array(UnsafeBufferPointer(start: start, count: count))
}

private func handler(_ callback: CMSampleBufferMakeDataReadyCallback?, _ context: UnsafeMutableRawPointer?) -> ((CMSampleBuffer) -> OSStatus)? {
    callback.map { callback in { callback($0, context) } }
}

// MARK: - Making buffers

@c @implementation
public func CMSampleBufferGetTypeID() -> CFTypeID { MediaType.sampleBuffer }

@_cdecl("CMSampleBufferCreateWithMakeDataReadyHandler") @implementation
public func CMSampleBufferCreateWithMakeDataReadyHandler(
    _ allocator: CFAllocator?, _ dataBuffer: CMBlockBuffer?, _ dataReady: Bool, _ formatDescription: CMFormatDescription?, _ numSamples: CMItemCount,
    _ numSampleTimingEntries: CMItemCount, _ sampleTimingArray: UnsafePointer<CMSampleTimingInfo>?, _ numSampleSizeEntries: CMItemCount,
    _ sampleSizeArray: UnsafePointer<Int>?, _ sampleBufferOut: UnsafeMutablePointer<CMSampleBuffer?>,
    _ makeDataReadyHandler: CMSampleBufferMakeDataReadyHandler?) -> OSStatus {
    createSampleBuffer(sampleBufferOut, isReady: dataReady, makeDataReadyHandler) { (readiness) throws(MediaError) in
        SampleBufferObject(data: object(dataBuffer), format: object(formatDescription),
                           timings: try MediaSampleTimings(count: numSamples, entries: try entries(sampleTimingArray, numSampleTimingEntries)
                               .map { MediaSampleTiming($0) }),
                           sizes: try MediaSampleSizes(count: numSamples, entries: try entries(sampleSizeArray, numSampleSizeEntries)),
                           readiness: readiness)
    }
}

@_cdecl("CMSampleBufferCreate") @implementation
public func CMSampleBufferCreate(
    _ allocator: CFAllocator?, _ dataBuffer: CMBlockBuffer?, _ dataReady: Bool, _ makeDataReadyCallback: CMSampleBufferMakeDataReadyCallback?,
    _ makeDataReadyRefcon: UnsafeMutableRawPointer?, _ formatDescription: CMFormatDescription?, _ numSamples: CMItemCount,
    _ numSampleTimingEntries: CMItemCount, _ sampleTimingArray: UnsafePointer<CMSampleTimingInfo>?, _ numSampleSizeEntries: CMItemCount,
    _ sampleSizeArray: UnsafePointer<Int>?, _ sampleBufferOut: UnsafeMutablePointer<CMSampleBuffer?>) -> OSStatus {
    CMSampleBufferCreateWithMakeDataReadyHandler(allocator, dataBuffer, dataReady, formatDescription, numSamples, numSampleTimingEntries,
                                                 sampleTimingArray, numSampleSizeEntries, sampleSizeArray, sampleBufferOut,
                                                 handler(makeDataReadyCallback, makeDataReadyRefcon))
}

@_cdecl("CMSampleBufferCreateReady") @implementation
public func CMSampleBufferCreateReady(
    _ allocator: CFAllocator?, _ dataBuffer: CMBlockBuffer?, _ formatDescription: CMFormatDescription?, _ numSamples: CMItemCount,
    _ numSampleTimingEntries: CMItemCount, _ sampleTimingArray: UnsafePointer<CMSampleTimingInfo>?, _ numSampleSizeEntries: CMItemCount,
    _ sampleSizeArray: UnsafePointer<Int>?, _ sampleBufferOut: UnsafeMutablePointer<CMSampleBuffer?>) -> OSStatus {
    CMSampleBufferCreateWithMakeDataReadyHandler(allocator, dataBuffer, true, formatDescription, numSamples, numSampleTimingEntries, sampleTimingArray,
                                                 numSampleSizeEntries, sampleSizeArray, sampleBufferOut, nil)
}

@_cdecl("CMSampleBufferCreateForImageBufferWithMakeDataReadyHandler") @implementation
public func CMSampleBufferCreateForImageBufferWithMakeDataReadyHandler(
    _ allocator: CFAllocator?, _ imageBuffer: CVImageBuffer, _ dataReady: Bool, _ formatDescription: CMVideoFormatDescription,
    _ sampleTiming: UnsafePointer<CMSampleTimingInfo>, _ sampleBufferOut: UnsafeMutablePointer<CMSampleBuffer?>,
    _ makeDataReadyHandler: CMSampleBufferMakeDataReadyHandler?) -> OSStatus {
    createSampleBuffer(sampleBufferOut, isReady: dataReady, makeDataReadyHandler) { (readiness) throws(MediaError) in
        guard !isMissing(imageBuffer), !isMissing(sampleTiming), let format = format(formatDescription) else { throw .missingSample }
        guard format.describes(imageBuffer) else { throw MediaError(kCMSampleBufferError_InvalidMediaFormat) }
        return SampleBufferObject(image: imageBuffer, format: format,
                                  timings: try MediaSampleTimings(count: 1, entries: [MediaSampleTiming(sampleTiming.pointee)]),
                                  sizes: try MediaSampleSizes(count: 1, entries: []), readiness: readiness)
    }
}

@_cdecl("CMSampleBufferCreateForImageBuffer") @implementation
public func CMSampleBufferCreateForImageBuffer(
    _ allocator: CFAllocator?, _ imageBuffer: CVImageBuffer, _ dataReady: Bool, _ makeDataReadyCallback: CMSampleBufferMakeDataReadyCallback?,
    _ makeDataReadyRefcon: UnsafeMutableRawPointer?, _ formatDescription: CMVideoFormatDescription, _ sampleTiming: UnsafePointer<CMSampleTimingInfo>,
    _ sampleBufferOut: UnsafeMutablePointer<CMSampleBuffer?>) -> OSStatus {
    CMSampleBufferCreateForImageBufferWithMakeDataReadyHandler(allocator, imageBuffer, dataReady, formatDescription, sampleTiming, sampleBufferOut,
                                                               handler(makeDataReadyCallback, makeDataReadyRefcon))
}

@_cdecl("CMSampleBufferCreateReadyWithImageBuffer") @implementation
public func CMSampleBufferCreateReadyWithImageBuffer(_ allocator: CFAllocator?, _ imageBuffer: CVImageBuffer,
                                                     _ formatDescription: CMVideoFormatDescription, _ sampleTiming: UnsafePointer<CMSampleTimingInfo>,
                                                     _ sampleBufferOut: UnsafeMutablePointer<CMSampleBuffer?>) -> OSStatus {
    CMSampleBufferCreateForImageBufferWithMakeDataReadyHandler(allocator, imageBuffer, true, formatDescription, sampleTiming, sampleBufferOut, nil)
}

@_cdecl("CMSampleBufferCreateForTaggedBufferGroup") @implementation
public func __CMSampleBufferCreateForTaggedBufferGroup(_ allocator: CFAllocator?, _ taggedBufferGroup: __CMTaggedBufferGroup, _ sbufPTS: CMTime,
                                                       _ sbufDuration: CMTime, _ formatDescription: CMTaggedBufferGroupFormatDescription,
                                                       _ sBufOut: UnsafeMutablePointer<CMSampleBuffer?>) -> OSStatus {
    createSampleBuffer(sBufOut, isReady: true, nil) { (readiness) throws(MediaError) in
        guard let group = object(taggedBufferGroup, as: TaggedBufferGroupObject.self), let format = format(formatDescription) else {
            throw .missingSample
        }
        if format.mediaType != kCMMediaType_TaggedBufferGroup { throw .wrongMedia }
        let timing = MediaSampleTiming(duration: MediaTime(sbufDuration), presentation: MediaTime(sbufPTS), decode: .invalid)
        return SampleBufferObject(group: group, format: format, timings: try MediaSampleTimings(count: 1, entries: [timing]),
                                  sizes: try MediaSampleSizes(count: 1, entries: []), readiness: readiness)
    }
}

@_cdecl("CMSampleBufferCreateCopy") @implementation
public func CMSampleBufferCreateCopy(_ allocator: CFAllocator?, _ sbuf: CMSampleBuffer,
                                     _ sampleBufferOut: UnsafeMutablePointer<CMSampleBuffer?>) -> OSStatus {
    create(sampleBufferOut, missing: .missingSample) { () throws(MediaError) in try sampleBuffer(sbuf).copy() }
}

@_cdecl("CMSampleBufferCreateCopyWithNewTiming") @implementation
public func CMSampleBufferCreateCopyWithNewTiming(_ allocator: CFAllocator?, _ originalSBuf: CMSampleBuffer, _ numSampleTimingEntries: CMItemCount,
                                                  _ sampleTimingArray: UnsafePointer<CMSampleTimingInfo>?,
                                                  _ sampleBufferOut: UnsafeMutablePointer<CMSampleBuffer?>) -> OSStatus {
    create(sampleBufferOut, missing: .missingSample) { () throws(MediaError) in
        let buffer = try sampleBuffer(originalSBuf), entries = try entries(sampleTimingArray, numSampleTimingEntries).map { MediaSampleTiming($0) }
        return buffer.copy(timings: try MediaSampleTimings(count: buffer.timings.count, entries: entries))
    }
}

@_cdecl("CMSampleBufferCopySampleBufferForRange") @implementation
public func CMSampleBufferCopySampleBufferForRange(_ allocator: CFAllocator?, _ sbuf: CMSampleBuffer, _ sampleRange: CFRange,
                                                   _ sampleBufferOut: UnsafeMutablePointer<CMSampleBuffer?>) -> OSStatus {
    create(sampleBufferOut, missing: .missingSample) { () throws(MediaError) in
        try sampleBuffer(sbuf).part(from: sampleRange.location, count: sampleRange.length)
    }
}

// MARK: - Data

@_cdecl("CMSampleBufferSetDataBuffer") @implementation
public func CMSampleBufferSetDataBuffer(_ sbuf: CMSampleBuffer, _ dataBuffer: CMBlockBuffer) -> OSStatus {
    withValid(sbuf) { (buffer) throws(MediaError) in
        guard let data = object(dataBuffer, as: BlockBufferObject.self) else { throw .missingSample }
        try buffer.setData(data)
    }
}

@_cdecl("CMSampleBufferGetDataBuffer") @implementation
public func CMSampleBufferGetDataBuffer(_ sbuf: CMSampleBuffer) -> Unmanaged<CMBlockBuffer>? { valid(sbuf)?.data.map(borrowed) }

@_cdecl("CMSampleBufferGetImageBuffer") @implementation
public func CMSampleBufferGetImageBuffer(_ sbuf: CMSampleBuffer) -> Unmanaged<CVImageBuffer>? { valid(sbuf)?.image.map(borrowed) }

@_cdecl("CMSampleBufferGetTaggedBufferGroup") @implementation
public func __CMSampleBufferGetTaggedBufferGroup(_ sbuf: CMSampleBuffer) -> Unmanaged<__CMTaggedBufferGroup>? { valid(sbuf)?.group.map(borrowed) }

@_cdecl("CMSampleBufferSetDataReady") @implementation
public func CMSampleBufferSetDataReady(_ sbuf: CMSampleBuffer) -> OSStatus {
    withValid(sbuf) { (buffer) throws(MediaError) in try buffer.readiness.setReady() }
}

@_cdecl("CMSampleBufferDataIsReady") @implementation
public func CMSampleBufferDataIsReady(_ sbuf: CMSampleBuffer) -> Bool { valid(sbuf)?.readiness.state == .ready }

@_cdecl("CMSampleBufferSetDataFailed") @implementation
public func CMSampleBufferSetDataFailed(_ sbuf: CMSampleBuffer, _ status: OSStatus) -> OSStatus {
    withValid(sbuf) { (buffer) throws(MediaError) in try buffer.readiness.setFailed(status) }
}

@_cdecl("CMSampleBufferHasDataFailed") @implementation
public func CMSampleBufferHasDataFailed(_ sbuf: CMSampleBuffer, _ statusOut: UnsafeMutablePointer<OSStatus>?) -> Bool {
    guard case .failed(let code)? = valid(sbuf)?.readiness.state else { return false }
    statusOut?.pointee = code
    return true
}

@_cdecl("CMSampleBufferMakeDataReady") @implementation
public func CMSampleBufferMakeDataReady(_ sbuf: CMSampleBuffer) -> OSStatus {
    withValid(sbuf) { (buffer) throws(MediaError) in try buffer.readiness.makeReady() }
}

@_cdecl("CMSampleBufferTrackDataReadiness") @implementation
public func CMSampleBufferTrackDataReadiness(_ sbuf: CMSampleBuffer, _ sampleBufferToTrack: CMSampleBuffer) -> OSStatus {
    withValid(sbuf) { (buffer) throws(MediaError) in buffer.readiness.track(try sampleBuffer(sampleBufferToTrack).readiness) }
}

@_cdecl("CMSampleBufferInvalidate") @implementation
public func CMSampleBufferInvalidate(_ sbuf: CMSampleBuffer) -> OSStatus {
    withValid(sbuf) { (buffer) throws(MediaError) in try buffer.invalidate() }
}

@_cdecl("CMSampleBufferSetInvalidateCallback") @implementation
public func CMSampleBufferSetInvalidateCallback(_ sbuf: CMSampleBuffer, _ invalidateCallback: CMSampleBufferInvalidateCallback,
                                                _ invalidateRefCon: UInt64) -> OSStatus {
    withValid(sbuf) { (buffer) throws(MediaError) in
        try buffer.setInvalidation { [unowned buffer] in invalidateCallback(reference(buffer), invalidateRefCon) }
    }
}

@_cdecl("CMSampleBufferSetInvalidateHandler") @implementation
public func CMSampleBufferSetInvalidateHandler(_ sbuf: CMSampleBuffer, _ invalidateHandler: @escaping CMSampleBufferInvalidateHandler) -> OSStatus {
    withValid(sbuf) { (buffer) throws(MediaError) in
        try buffer.setInvalidation { [unowned buffer] in invalidateHandler(reference(buffer)) }
    }
}

@_cdecl("CMSampleBufferIsValid") @implementation
public func CMSampleBufferIsValid(_ sbuf: CMSampleBuffer) -> Bool { valid(sbuf) != nil }

// MARK: - Samples

@_cdecl("CMSampleBufferGetNumSamples") @implementation
public func CMSampleBufferGetNumSamples(_ sbuf: CMSampleBuffer) -> CMItemCount { valid(sbuf)?.timings.count ?? 0 }

@_cdecl("CMSampleBufferGetDuration") @implementation
public func CMSampleBufferGetDuration(_ sbuf: CMSampleBuffer) -> CMTime { (valid(sbuf)?.timings.duration ?? .invalid).native }

@_cdecl("CMSampleBufferGetPresentationTimeStamp") @implementation
public func CMSampleBufferGetPresentationTimeStamp(_ sbuf: CMSampleBuffer) -> CMTime { (valid(sbuf)?.timings.presentation ?? .invalid).native }

@_cdecl("CMSampleBufferGetDecodeTimeStamp") @implementation
public func CMSampleBufferGetDecodeTimeStamp(_ sbuf: CMSampleBuffer) -> CMTime { (valid(sbuf)?.timings.decode ?? .invalid).native }

@_cdecl("CMSampleBufferGetOutputDuration") @implementation
public func CMSampleBufferGetOutputDuration(_ sbuf: CMSampleBuffer) -> CMTime {
    (valid(sbuf).map { $0.output.duration(of: $0.timings) } ?? .invalid).native
}

@_cdecl("CMSampleBufferGetOutputPresentationTimeStamp") @implementation
public func CMSampleBufferGetOutputPresentationTimeStamp(_ sbuf: CMSampleBuffer) -> CMTime {
    (valid(sbuf).map { $0.output.presentation(of: $0.timings) } ?? .invalid).native
}

@_cdecl("CMSampleBufferSetOutputPresentationTimeStamp") @implementation
public func CMSampleBufferSetOutputPresentationTimeStamp(_ sbuf: CMSampleBuffer, _ outputPresentationTimeStamp: CMTime) -> OSStatus {
    withValid(sbuf) { $0.setOutput(MediaTime(outputPresentationTimeStamp)) }
}

@_cdecl("CMSampleBufferGetOutputDecodeTimeStamp") @implementation
public func CMSampleBufferGetOutputDecodeTimeStamp(_ sbuf: CMSampleBuffer) -> CMTime { (valid(sbuf)?.outputDecode ?? .invalid).native }

/// Writes a list if there is room for all of it, and tells its length.
private func write<Entry>(_ list: [Entry], to out: UnsafeMutablePointer<Entry>?, _ room: Int, _ needed: UnsafeMutablePointer<Int>?,
                          missing: MediaError) throws(MediaError) {
    needed?.pointee = list.count
    if list.isEmpty { throw missing }
    guard let out else { return }
    if room < list.count { throw .arrayTooSmall }
    for (index, entry) in list.enumerated() { out[index] = entry }
}

@_cdecl("CMSampleBufferGetSampleTimingInfoArray") @implementation
public func CMSampleBufferGetSampleTimingInfoArray(_ sbuf: CMSampleBuffer, _ numSampleTimingEntries: CMItemCount,
                                                   _ timingArrayOut: UnsafeMutablePointer<CMSampleTimingInfo>?,
                                                   _ timingArrayEntriesNeededOut: UnsafeMutablePointer<CMItemCount>?) -> OSStatus {
    withValid(sbuf) { (buffer) throws(MediaError) in
        try write(buffer.timings.entries.map(\.native), to: timingArrayOut, numSampleTimingEntries, timingArrayEntriesNeededOut,
                  missing: MediaSampleTimings.missing)
    }
}

@_cdecl("CMSampleBufferGetOutputSampleTimingInfoArray") @implementation
public func CMSampleBufferGetOutputSampleTimingInfoArray(_ sbuf: CMSampleBuffer, _ timingArrayEntries: CMItemCount,
                                                         _ timingArrayOut: UnsafeMutablePointer<CMSampleTimingInfo>?,
                                                         _ timingArrayEntriesNeededOut: UnsafeMutablePointer<CMItemCount>?) -> OSStatus {
    withValid(sbuf) { (buffer) throws(MediaError) in
        let entries = try buffer.output.entries(of: buffer.timings)
        try write(entries.map(\.native), to: timingArrayOut, timingArrayEntries, timingArrayEntriesNeededOut, missing: MediaSampleTimings.missing)
    }
}

@_cdecl("CMSampleBufferGetSampleTimingInfo") @implementation
public func CMSampleBufferGetSampleTimingInfo(_ sbuf: CMSampleBuffer, _ sampleIndex: CMItemIndex,
                                              _ timingInfoOut: UnsafeMutablePointer<CMSampleTimingInfo>) -> OSStatus {
    withValid(sbuf) { (buffer) throws(MediaError) in
        if isMissing(timingInfoOut) { throw .missingSample }
        timingInfoOut.pointee = try buffer.timings.timing(at: sampleIndex).native
    }
}

@_cdecl("CMSampleBufferGetSampleSizeArray") @implementation
public func CMSampleBufferGetSampleSizeArray(_ sbuf: CMSampleBuffer, _ sizeArrayEntries: CMItemCount, _ sizeArrayOut: UnsafeMutablePointer<Int>?,
                                             _ sizeArrayEntriesNeededOut: UnsafeMutablePointer<CMItemCount>?) -> OSStatus {
    withValid(sbuf) { (buffer) throws(MediaError) in
        try write(buffer.sizes.entries, to: sizeArrayOut, sizeArrayEntries, sizeArrayEntriesNeededOut, missing: MediaSampleSizes.missing)
    }
}

@_cdecl("CMSampleBufferGetSampleSize") @implementation
public func CMSampleBufferGetSampleSize(_ sbuf: CMSampleBuffer, _ sampleIndex: CMItemIndex) -> Int { valid(sbuf)?.sizes.size(at: sampleIndex) ?? 0 }

@_cdecl("CMSampleBufferGetTotalSampleSize") @implementation
public func CMSampleBufferGetTotalSampleSize(_ sbuf: CMSampleBuffer) -> Int { valid(sbuf)?.totalSize ?? 0 }

@_cdecl("CMSampleBufferGetFormatDescription") @implementation
public func CMSampleBufferGetFormatDescription(_ sbuf: CMSampleBuffer) -> Unmanaged<CMFormatDescription>? { valid(sbuf)?.format.map(borrowed) }

@_cdecl("CMSampleBufferGetSampleAttachmentsArray") @implementation
public func CMSampleBufferGetSampleAttachmentsArray(_ sbuf: CMSampleBuffer, _ createIfNecessary: Bool) -> Unmanaged<CFArray>? {
    valid(sbuf)?.sampleAttachments(makes: createIfNecessary).map(borrowed)
}

@_cdecl("CMSampleBufferCallForEachSample") @implementation
public func CMSampleBufferCallForEachSample(_ sbuf: CMSampleBuffer,
                                            _ callback: (@convention(c) (CMSampleBuffer, CMItemCount, UnsafeMutableRawPointer?) -> OSStatus)?,
                                            _ refcon: UnsafeMutableRawPointer?) -> OSStatus {
    guard let callback, let buffer = object(sbuf, as: SampleBufferObject.self) else { return MediaError.missingSample.code }
    return buffer.forEachSample { callback($0, $1, refcon) }
}

// The header's block doesn't outlive the call, which Swift can't say of one that may be missing.
@_cdecl("CMSampleBufferCallBlockForEachSample")
public func callForEachSample(_ sbuf: AnyObject?, _ handler: (@convention(block) (CMSampleBuffer, CMItemCount) -> OSStatus)?) -> OSStatus {
    guard let handler, let buffer = object(sbuf, as: SampleBufferObject.self) else { return MediaError.missingSample.code }
    return buffer.forEachSample(handler)
}
