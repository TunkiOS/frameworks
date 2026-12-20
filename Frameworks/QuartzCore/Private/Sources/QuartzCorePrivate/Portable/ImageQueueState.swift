import class Foundation.NSLock

/// A picture a queue shows: 8-bit pixels in the order blue, green, red,
/// alpha, premultiplied, as a bitmap context takes them.
public final class ImageQueueFrame: @unchecked Sendable {
    /// The width in pixels.
    public let width: Int
    /// The height in pixels.
    public let height: Int
    /// The pixels, row after row with no padding.
    public let pixels: [UInt8]

    /// Copies a buffer with a row stride of `stride` bytes; `argb` buffers hold alpha, red, green, blue.
    public init?(source: UnsafeRawPointer, stride: Int, width: Int, height: Int, argb: Bool) {
        guard width > 0, height > 0, stride >= width * 4 else { return nil }
        var out = [UInt8](repeating: 0, count: width * height * 4)
        out.withUnsafeMutableBytes { output in
            for row in 0..<height {
                let input = source + row * stride
                for column in 0..<width {
                    let p = input + column * 4
                    let o = (row * width + column) * 4
                    if argb {
                        output[o] = p.load(fromByteOffset: 3, as: UInt8.self)
                        output[o + 1] = p.load(fromByteOffset: 2, as: UInt8.self)
                        output[o + 2] = p.load(fromByteOffset: 1, as: UInt8.self)
                        output[o + 3] = p.load(fromByteOffset: 0, as: UInt8.self)
                    } else {
                        for k in 0..<4 { output[o + k] = p.load(fromByteOffset: k, as: UInt8.self) }
                    }
                }
            }
        }
        self.width = width
        self.height = height
        self.pixels = out
    }
}

/// A queue of pictures from a producer that supplies buffers of pixels in
/// memory: the latest one submitted is the one shown, and the producer may
/// take a buffer back once its pixels have been copied.
public final class ImageQueueState: @unchecked Sendable {
    /// Called when a submitted picture is collected: the kind, the buffer id and the producer's context.
    public typealias Release = @convention(c) (UInt32, UInt64, UnsafeMutableRawPointer?) -> Void

    private struct Buffer { let bytes: UnsafeRawPointer; let stride, width, height: Int; let argb: Bool }
    private struct Submission { let type: UInt32; let id: UInt64; let release: Release?; let context: UnsafeMutableRawPointer? }

    /// The pixel formats a buffer may be registered in.
    public enum Format: UInt32 { case argb = 0, bgra = 1 }

    private let lock = NSLock()
    private let capacity: Int
    private var nextID: UInt64 = 0
    private var buffers: [UInt64: Buffer] = [:]
    private var latest: ImageQueueFrame?
    private var generation: UInt32 = 0
    private var pending: [Submission] = []

    /// Makes a queue that holds `capacity` pictures not yet collected; 3 for 0.
    public init(capacity: UInt32) { self.capacity = capacity == 0 ? 3 : Int(clamping: capacity) }

    /// Counts the changes to what is shown.
    public var seed: UInt32 { lock.withLock { generation } }

    /// The picture shown, with the number of the change that made it.
    public func currentFrame() -> (frame: ImageQueueFrame, seed: UInt32)? {
        lock.withLock { latest.map { ($0, generation) } }
    }

    /// Registers a buffer for pictures; its id, or 0 when the buffer is no good.
    public func register(bytes: UnsafeRawPointer, stride: Int, width: Int, height: Int, format: UInt32) -> UInt64 {
        guard width > 0, height > 0, width <= Int.max / 4, stride >= width * 4, height <= Int.max / stride,
              let format = Format(rawValue: format) else { return 0 }
        return lock.withLock {
            nextID &+= 1
            buffers[nextID] = Buffer(bytes: bytes, stride: stride, width: width, height: height, argb: format == .argb)
            return nextID
        }
    }

    /// Forgets a buffer.
    public func delete(_ id: UInt64) { lock.withLock { buffers[id] = nil } }

    /// Shows what a registered buffer holds now; false when the queue is full or the buffer unknown.
    public func insert(type: UInt32, id: UInt64, release: Release?, context: UnsafeMutableRawPointer?) -> Bool {
        lock.withLock {
            guard pending.count < capacity, let buffer = buffers[id],
                  let frame = ImageQueueFrame(source: buffer.bytes, stride: buffer.stride, width: buffer.width,
                                              height: buffer.height, argb: buffer.argb) else { return false }
            latest = frame
            generation &+= 1
            pending.append(Submission(type: type, id: id, release: release, context: context))
            return true
        }
    }

    /// Gives back the buffers whose pictures were copied: each one's release is called. How many.
    @discardableResult
    public func collect() -> UInt32 {
        let done = lock.withLock { () -> [Submission] in
            defer { pending.removeAll() }
            return pending
        }
        for submission in done { submission.release?(submission.type, submission.id, submission.context) }
        return UInt32(clamping: done.count)
    }

    /// Shows nothing and collects every buffer.
    public func flush() {
        lock.withLock { latest = nil; generation &+= 1 }
        collect()
    }
}
