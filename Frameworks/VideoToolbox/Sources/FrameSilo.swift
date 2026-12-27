import CoreMedia
import Foundation
import VideoToolboxPrivate

/// The object behind a `VTFrameSiloRef`. The samples stay in memory, whether or not it has a file.
final class FrameSilo: ReferenceObject, @unchecked Sendable {
    override class var typeID: CFTypeID { 0x5654_0005 }

    private let lock = NSLock()
    private let store: FrameStore<CMSampleBuffer>
    private let claim: FileClaim?

    init(span: FrameStore<CMSampleBuffer>.Span?, claim: FileClaim?) {
        store = FrameStore(span: span)
        self.claim = claim
    }

    func locked<Result>(_ body: (FrameStore<CMSampleBuffer>) throws(Status) -> Result) throws(Status) -> Result {
        lock.lock()
        defer { lock.unlock() }
        return try body(store)
    }
}

extension Moment {
    /// A time; nil for one that is no number.
    init?(_ time: CMTime) {
        guard time.isNumeric else { return nil }
        self.init(value: time.value, timescale: time.timescale)
    }
}

extension FrameStore.Span {
    /// A range of time; nil for one that isn't valid.
    init?(_ range: CMTimeRange) {
        guard range.isValid, let start = Moment(range.start) else { return nil }
        self.init(start: start, end: Moment(range.end) ?? Moment(value: .max, timescale: 1))
    }
}

private func silo(_ reference: UnsafeRawPointer?) throws(Status) -> FrameSilo {
    guard let silo = object(reference, as: FrameSilo.self) else { throw .parameter }
    return silo
}

/// The type of frame silos.
@c(VTFrameSiloGetTypeID)
public func frameSiloGetTypeID() -> UInt { FrameSilo.typeID }

/// Creates a silo for the samples of a range of time, or of any for one that isn't valid, for the
/// caller to release. A file is made at the URL, where there must be none, and goes with the silo.
@c(VTFrameSiloCreate)
public func frameSiloCreate(
    _ allocator: UnsafeRawPointer?, _ url: UnsafeRawPointer?, _ range: CMTimeRange, _ options: UnsafeRawPointer?,
    _ out: UnsafeMutablePointer<UnsafeRawPointer?>?
) -> OSStatus {
    status { () throws(Status) in
        guard let out else { throw .parameter }
        out.pointee = retained(FrameSilo(span: FrameStore.Span(range), claim: try fileClaim(url)))
    }
}

/// Adds a sample of the current pass, which must be decoded after the one before.
@c(VTFrameSiloAddSampleBuffer)
public func frameSiloAddSampleBuffer(_ reference: UnsafeRawPointer?, _ sample: UnsafeRawPointer?) -> OSStatus {
    status { () throws(Status) in
        guard let value = cfValue(sample), CFGetTypeID(value) == CMSampleBufferGetTypeID() else { throw .parameter }
        let sample = unsafeDowncast(value, to: CMSampleBuffer.self)
        try silo(reference).locked { store throws(Status) in
            try store.add(sample, presentation: Moment(CMSampleBufferGetPresentationTimeStamp(sample)), decode: Moment(CMSampleBufferGetDecodeTimeStamp(sample)))
        }
    }
}

/// Starts a pass over some times, in order and apart, and removes the samples in them.
@c(VTFrameSiloSetTimeRangesForNextPass)
public func frameSiloSetTimeRangesForNextPass(_ reference: UnsafeRawPointer?, _ count: Int, _ ranges: UnsafePointer<CMTimeRange>?) -> OSStatus {
    status { () throws(Status) in
        let silo = try silo(reference)
        guard let ranges, count >= 0 else { throw .parameter }
        let spans = UnsafeBufferPointer(start: ranges, count: count).compactMap { FrameStore<CMSampleBuffer>.Span($0) }
        guard spans.count == count else { throw .frameSiloInvalidTimeRange }
        try silo.locked { store throws(Status) in try store.startPass(over: spans) }
    }
}

/// Gives how far through its times the pass is, from 0 to 1.
@c(VTFrameSiloGetProgressOfCurrentPass)
public func frameSiloGetProgressOfCurrentPass(_ reference: UnsafeRawPointer?, _ out: UnsafeMutablePointer<Float>?) -> OSStatus {
    status { () throws(Status) in
        let silo = try silo(reference)
        guard let out else { throw .parameter }
        out.pointee = try silo.locked { store throws(Status) in try store.progress() }
    }
}

/// Calls a body with each sample in a range of time, until it gives an error, which is the result.
private func forEachSample(_ reference: UnsafeRawPointer?, _ range: CMTimeRange, _ body: (UnsafeRawPointer?) -> OSStatus) -> OSStatus {
    var result = noErr
    let failure = status { () throws(Status) in
        let samples = try silo(reference).locked { store throws(Status) in store.samples(in: FrameStore.Span(range)) }
        for sample in samples {
            result = withExtendedLifetime(sample) { body(UnsafeRawPointer(Unmanaged.passUnretained(sample).toOpaque())) }
            if result != noErr { return }
        }
    }
    return failure == noErr ? result : failure
}

/// Calls a function with each sample in a range of time, or with all for one that isn't valid.
@c(VTFrameSiloCallFunctionForEachSampleBuffer)
public func frameSiloCallFunctionForEachSampleBuffer(
    _ reference: UnsafeRawPointer?, _ range: CMTimeRange, _ context: UnsafeMutableRawPointer?,
    _ callback: (@convention(c) (UnsafeMutableRawPointer?, UnsafeRawPointer?) -> OSStatus)?
) -> OSStatus {
    guard let callback else { return Status.parameter.rawValue }
    return forEachSample(reference, range) { callback(context, $0) }
}

/// Calls a block with each sample in a range of time, or with all for one that isn't valid.
@c(VTFrameSiloCallBlockForEachSampleBuffer)
public func frameSiloCallBlockForEachSampleBuffer(
    _ reference: UnsafeRawPointer?, _ range: CMTimeRange, _ handler: (@convention(block) (UnsafeRawPointer?) -> OSStatus)?
) -> OSStatus {
    guard let handler else { return Status.parameter.rawValue }
    return forEachSample(reference, range, handler)
}
