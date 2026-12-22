import Foundation

/// One stream of media on its way into a session from an input, or out of it to an output.
public final class CaptureConnection: @unchecked Sendable {
    /// What can change, and be watched.
    public enum Change: Sendable, Equatable {
        case format
        case mix
    }

    public let media: CaptureMedia
    private let lock = NSLock()
    private var storedFormat: CaptureFormat?
    /// The format of what came last. The one programs see changes when they have been told.
    private var latestFormat: CaptureFormat?
    private var storedEnabled = true
    private var storedMix: CaptureMix
    private var storedLevels = CaptureLevels()
    /// Makes a change of the format and tells who watches just before and just after, now or soon.
    public var announce: ((Change, @escaping () -> Void) -> Void)?

    init(_ media: CaptureMedia, format: CaptureFormat?) {
        (self.media, storedFormat, latestFormat) = (media, format, format)
        storedMix = CaptureMix(channels: 0)
        fit(to: format)
    }

    public var format: CaptureFormat? { lock.withLock { storedFormat } }

    /// Whether media goes through.
    public var isEnabled: Bool {
        get { lock.withLock { storedEnabled } }
        set {
            lock.withLock {
                storedEnabled = newValue
                if !newValue { storedLevels = CaptureLevels(channels: storedMix.volumes.count) }
            }
        }
    }

    public var mix: CaptureMix {
        get { lock.withLock { storedMix } }
        set { lock.withLock { storedMix = newValue } }
    }

    /// How loud what goes through is, after its volumes.
    public var levels: CaptureLevels { lock.withLock { storedLevels } }

    private func fit(to format: CaptureFormat?) {
        guard case .sound(_, let channels)? = format, channels != storedMix.volumes.count else { return }
        storedMix.fit(channels)
        storedLevels = CaptureLevels(channels: channels)
    }

    /// What comes out of the connection when a sample goes in; nil when it is disabled.
    func pass(_ sample: CaptureSample) -> CaptureSample? {
        let format = sample.format
        let (passed, isNew): (CaptureSample?, Bool) = lock.withLock {
            guard storedEnabled else { return (nil, false) }
            let isNew = format != latestFormat
            latestFormat = format
            fit(to: format)
            guard case .sound(let sound) = sample.content else { return (sample, isNew) }
            var changed = sample
            let mixed = storedMix.apply(to: sound)
            storedLevels.listen(to: mixed, at: sample.time.seconds)
            changed.content = .sound(mixed)
            return (changed, isNew)
        }
        if isNew {
            let change = { [self] in lock.withLock { storedFormat = format } }
            if let announce { announce(.format, change) } else { change() }
        }
        return passed
    }
}
