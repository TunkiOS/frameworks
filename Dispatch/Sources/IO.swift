import Darwin

// DispatchIO's Swift API: channels and the one-shot read and write.

extension DispatchIO {
    /// How a channel's data is accessed.
    public enum StreamType: UInt, Sendable {
        /// Bytes in order, as a pipe or socket gives them.
        case stream = 0
        /// Bytes at offsets, as a file gives them.
        case random = 1
    }

    /// Options for closing a channel.
    public struct CloseFlags: OptionSet, RawRepresentable, Sendable {
        /// The bits of the option set.
        public let rawValue: UInt
        /// Makes the option set from its raw bits.
        public init(rawValue: UInt) { self.rawValue = rawValue }
        /// Cancels outstanding operations rather than letting them finish.
        public static let stop = CloseFlags(rawValue: 1)
    }

    /// Options for a channel's interval.
    public struct IntervalFlags: OptionSet, RawRepresentable, Sendable {
        /// The bits of the option set.
        public let rawValue: UInt
        /// Makes the option set from its raw bits.
        public init(rawValue: UInt) { self.rawValue = rawValue }
        /// Makes empty flags.
        public init(nilLiteral: ()) { self.rawValue = 0 }
        /// Delivers data exactly at the interval.
        public static let strictInterval = IntervalFlags(rawValue: 1)
    }

    /// Reads up to `maxLength` bytes from a descriptor and calls the handler on a queue.
    public class func read(fromFileDescriptor: Int32, maxLength: Int, runningHandlerOn queue: DispatchQueue,
                           handler: @escaping (_ data: DispatchData, _ error: Int32) -> Void) {
        __dispatch_read(fromFileDescriptor, maxLength, queue) { data, error in
            handler(DispatchData(data: data), error)
        }
    }

    /// Writes data to a descriptor and calls the handler on a queue.
    public class func write(toFileDescriptor: Int32, data: DispatchData, runningHandlerOn queue: DispatchQueue,
                            handler: @escaping (_ data: DispatchData?, _ error: Int32) -> Void) {
        __dispatch_write(toFileDescriptor, data.__wrapped, queue) { data, error in
            handler(data.map { DispatchData(data: $0) }, error)
        }
    }

    /// Makes a channel over a file descriptor.
    public convenience init(type: StreamType, fileDescriptor: Int32, queue: DispatchQueue,
                            cleanupHandler: @escaping (_ error: Int32) -> Void) {
        self.init(__type: type.rawValue, fd: fileDescriptor, queue: queue, handler: cleanupHandler)
    }

    /// Makes a channel by opening a path.
    @available(swift, obsoleted: 4)
    public convenience init(type: StreamType, path: UnsafePointer<Int8>, oflag: Int32, mode: mode_t, queue: DispatchQueue,
                            cleanupHandler: @escaping (_ error: Int32) -> Void) {
        self.init(__type: type.rawValue, path: path, oflag: oflag, mode: mode, queue: queue, handler: cleanupHandler)
    }

    /// Makes a channel by opening a path, or nil if it can't be opened.
    @available(swift 4)
    public convenience init?(type: StreamType, path: UnsafePointer<Int8>, oflag: Int32, mode: mode_t, queue: DispatchQueue,
                             cleanupHandler: @escaping (_ error: Int32) -> Void) {
        self.init(__type: type.rawValue, path: path, oflag: oflag, mode: mode, queue: queue, handler: cleanupHandler)
    }

    /// Makes a channel sharing another channel's descriptor.
    public convenience init(type: StreamType, io: DispatchIO, queue: DispatchQueue,
                            cleanupHandler: @escaping (_ error: Int32) -> Void) {
        self.init(__type: type.rawValue, io: io, queue: queue, handler: cleanupHandler)
    }

    /// Reads up to `length` bytes from `offset` and calls the handler with the data.
    public func read(offset: off_t, length: Int, queue: DispatchQueue,
                     ioHandler: @escaping (_ done: Bool, _ data: DispatchData?, _ error: Int32) -> Void) {
        __dispatch_io_read(self, offset, length, queue) { done, data, error in
            ioHandler(done, data.map { DispatchData(data: $0) }, error)
        }
    }

    /// Writes data at `offset` and calls the handler when done.
    public func write(offset: off_t, data: DispatchData, queue: DispatchQueue,
                      ioHandler: @escaping (_ done: Bool, _ data: DispatchData?, _ error: Int32) -> Void) {
        __dispatch_io_write(self, offset, data.__wrapped, queue) { done, data, error in
            ioHandler(done, data.map { DispatchData(data: $0) }, error)
        }
    }

    /// Sets how often the channel hands data to its handlers.
    public func setInterval(interval: DispatchTimeInterval, flags: IntervalFlags = []) {
        __dispatch_io_set_interval(self, UInt64(max(0, interval.rawValue)), flags.rawValue)
    }

    /// Closes the channel to new operations.
    public func close(flags: CloseFlags = []) {
        __dispatch_io_close(self, flags.rawValue)
    }
}
