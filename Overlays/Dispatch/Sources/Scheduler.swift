import Combine
import Darwin

// DispatchQueue as a Combine scheduler, which the Dispatch overlay has had
// since Combine came: receive(on:), debounce and delay on a queue.

@available(macOS 10.15, iOS 13.0, tvOS 13.0, watchOS 6.0, *)
extension DispatchQueue: Scheduler {
    /// A time on a queue's clock: a DispatchTime.
    public struct SchedulerTimeType: Strideable, Codable, Hashable, Sendable {
        /// The dispatch time.
        public var dispatchTime: DispatchTime

        /// Makes a scheduler time from a dispatch time.
        public init(_ time: DispatchTime) {
            dispatchTime = time
        }

        /// Decodes the time.
        public init(from decoder: any Decoder) throws {
            let container = try decoder.singleValueContainer()
            dispatchTime = DispatchTime(uptimeNanoseconds: try container.decode(UInt64.self))
        }

        /// Encodes the value.
        public func encode(to encoder: any Encoder) throws {
            var container = encoder.singleValueContainer()
            try container.encode(dispatchTime.uptimeNanoseconds)
        }

        /// The stride from this time to another.
        public func distance(to other: SchedulerTimeType) -> Stride {
            let from = dispatchTime.uptimeNanoseconds, to = other.dispatchTime.uptimeNanoseconds
            return Stride(nanoseconds: to >= from ? Int(clamping: to - from) : -Int(clamping: from - to))
        }

        /// This time moved forward by the stride.
        public func advanced(by n: Stride) -> SchedulerTimeType {
            let now = dispatchTime.uptimeNanoseconds
            let moved = n.magnitude >= 0
                ? now.addingReportingOverflow(UInt64(n.magnitude))
                : now.subtractingReportingOverflow(UInt64(-(n.magnitude + 1)) + 1)
            let nanoseconds = moved.overflow ? (n.magnitude >= 0 ? UInt64.max : 0) : moved.partialValue
            return SchedulerTimeType(DispatchTime(uptimeNanoseconds: nanoseconds))
        }

        /// Hashes the value.
        public func hash(into hasher: inout Hasher) {
            hasher.combine(dispatchTime.uptimeNanoseconds)
        }

        /// Whether both are the same time.
        public static func == (lhs: SchedulerTimeType, rhs: SchedulerTimeType) -> Bool {
            lhs.dispatchTime.uptimeNanoseconds == rhs.dispatchTime.uptimeNanoseconds
        }

        /// Whether the first time is earlier.
        public static func < (lhs: SchedulerTimeType, rhs: SchedulerTimeType) -> Bool {
            lhs.dispatchTime.uptimeNanoseconds < rhs.dispatchTime.uptimeNanoseconds
        }

        /// A length of time, in nanoseconds.
        public struct Stride: SchedulerTimeIntervalConvertible, Comparable, SignedNumeric, ExpressibleByFloatLiteral, Hashable, Codable {
            /// Literals are doubles.
            public typealias FloatLiteralType = Double
            /// Literals are integers.
            public typealias IntegerLiteralType = Int
            /// The magnitude is a count of nanoseconds.
            public typealias Magnitude = Int

            /// Nanoseconds.
            public var magnitude: Int

            /// The stride as a dispatch interval.
            public var timeInterval: DispatchTimeInterval { .nanoseconds(magnitude) }

            init(nanoseconds: Int) {
                magnitude = nanoseconds
            }

            /// Makes a stride from a dispatch interval.
            public init(_ timeInterval: DispatchTimeInterval) {
                switch timeInterval {
                case .seconds(let value): magnitude = Stride.scaled(value, by: 1_000_000_000)
                case .milliseconds(let value): magnitude = Stride.scaled(value, by: 1_000_000)
                case .microseconds(let value): magnitude = Stride.scaled(value, by: 1_000)
                case .nanoseconds(let value): magnitude = value
                case .never: magnitude = .max
                @unknown default: magnitude = .max
                }
            }

            /// Makes a stride from a number of seconds.
            public init(floatLiteral value: Double) {
                magnitude = Stride.nanoseconds(seconds: value)
            }

            /// Makes a stride from a number of seconds.
            public init(integerLiteral value: Int) {
                magnitude = Stride.scaled(value, by: 1_000_000_000)
            }

            /// Makes a stride from an integer number of seconds, or nil if it doesn't fit.
            public init?<T>(exactly source: T) where T: BinaryInteger {
                guard let value = Int(exactly: source) else { return nil }
                magnitude = Stride.scaled(value, by: 1_000_000_000)
            }

            private static func scaled(_ value: Int, by factor: Int) -> Int {
                let result = value.multipliedReportingOverflow(by: factor)
                return result.overflow ? (value < 0 ? .min : .max) : result.partialValue
            }

            private static func nanoseconds(seconds: Double) -> Int {
                let value = seconds * 1_000_000_000
                guard value.isFinite else { return value < 0 ? .min : .max }
                return Int(exactly: value.rounded()) ?? (value < 0 ? .min : .max)
            }

            /// Whether the first stride is shorter.
            public static func < (lhs: Stride, rhs: Stride) -> Bool { lhs.magnitude < rhs.magnitude }
            /// Whether both strides are equal.
            public static func == (a: Stride, b: Stride) -> Bool { a.magnitude == b.magnitude }

            /// The product of two strides' magnitudes, saturating.
            public static func * (lhs: Stride, rhs: Stride) -> Stride {
                Stride(nanoseconds: scaled(lhs.magnitude, by: rhs.magnitude))
            }

            /// The sum of two strides, saturating.
            public static func + (lhs: Stride, rhs: Stride) -> Stride {
                let sum = lhs.magnitude.addingReportingOverflow(rhs.magnitude)
                return Stride(nanoseconds: sum.overflow ? (rhs.magnitude < 0 ? .min : .max) : sum.partialValue)
            }

            /// The difference of two strides, saturating.
            public static func - (lhs: Stride, rhs: Stride) -> Stride {
                let difference = lhs.magnitude.subtractingReportingOverflow(rhs.magnitude)
                return Stride(nanoseconds: difference.overflow ? (rhs.magnitude < 0 ? .max : .min) : difference.partialValue)
            }

            /// Subtracts a stride.
            public static func -= (lhs: inout Stride, rhs: Stride) { lhs = lhs - rhs }
            /// Multiplies by a stride.
            public static func *= (lhs: inout Stride, rhs: Stride) { lhs = lhs * rhs }
            /// Adds a stride.
            public static func += (lhs: inout Stride, rhs: Stride) { lhs = lhs + rhs }

            /// A stride of a fractional number of seconds.
            public static func seconds(_ s: Double) -> Stride { Stride(nanoseconds: nanoseconds(seconds: s)) }
            /// A stride of whole seconds.
            public static func seconds(_ s: Int) -> Stride { Stride(nanoseconds: scaled(s, by: 1_000_000_000)) }
            /// A stride of milliseconds.
            public static func milliseconds(_ ms: Int) -> Stride { Stride(nanoseconds: scaled(ms, by: 1_000_000)) }
            /// A stride of microseconds.
            public static func microseconds(_ us: Int) -> Stride { Stride(nanoseconds: scaled(us, by: 1_000)) }
            /// A stride of nanoseconds.
            public static func nanoseconds(_ ns: Int) -> Stride { Stride(nanoseconds: ns) }

            /// Encodes the value.
            public func encode(to encoder: any Encoder) throws {
                var container = encoder.singleValueContainer()
                try container.encode(magnitude)
            }

            /// Decodes the time.
            public init(from decoder: any Decoder) throws {
                magnitude = try decoder.singleValueContainer().decode(Int.self)
            }

            /// Hashes the value.
            public func hash(into hasher: inout Hasher) {
                hasher.combine(magnitude)
            }
        }
    }

    /// How a scheduled action runs: its quality of service, its work item
    /// flags and a group it joins.
    public struct SchedulerOptions: Sendable {
        /// The quality of service the action runs with.
        public var qos: DispatchQoS
        /// The work item flags the action runs with.
        public var flags: DispatchWorkItemFlags
        /// The group the action joins.
        public var group: DispatchGroup?

        /// Makes options.
        public init(qos: DispatchQoS = .unspecified, flags: DispatchWorkItemFlags = [], group: DispatchGroup? = nil) {
            self.qos = qos
            self.flags = flags
            self.group = group
        }
    }

    /// The least leeway a queue accepts, none.
    public var minimumTolerance: SchedulerTimeType.Stride { .nanoseconds(0) }

    /// The current time.
    public var now: SchedulerTimeType { SchedulerTimeType(.now()) }

    /// Runs the action as soon as the queue can.
    public func schedule(options: SchedulerOptions?, _ action: @escaping () -> Void) {
        if let group = options?.group {
            __dispatch_group_async(group, self, action)
        } else {
            __dispatch_async(self, action)
        }
    }

    /// Runs the action once at a time.
    public func schedule(after date: SchedulerTimeType, tolerance: SchedulerTimeType.Stride, options: SchedulerOptions?,
                         _ action: @escaping () -> Void) {
        __dispatch_after(date.dispatchTime.rawValue, self, action)
    }

    /// Runs the action at a time and then every interval; returns a way to stop it.
    public func schedule(after date: SchedulerTimeType, interval: SchedulerTimeType.Stride, tolerance: SchedulerTimeType.Stride,
                         options: SchedulerOptions?, _ action: @escaping () -> Void) -> any Cancellable {
        let timer = __dispatch_source_create(timerSourceType, 0, 0, self)
        __dispatch_source_set_event_handler(timer, action)
        __dispatch_source_set_timer(timer, date.dispatchTime.rawValue, UInt64(max(interval.magnitude, 0)),
                                  UInt64(max(tolerance.magnitude, 0)))
        resumeObject(timer)
        return AnyCancellable { __dispatch_source_cancel(timer) }
    }
}

/// DISPATCH_SOURCE_TYPE_TIMER, a macro over the address of a structure the
/// headers leave incomplete.
private let timerSourceType = OpaquePointer(dlsym(UnsafeMutableRawPointer(bitPattern: -2), "_dispatch_source_type_timer"))!

/// dispatch_resume, which the headers give Swift as a method of the
/// overlay's.
@_silgen_name("dispatch_resume")
private func resumeObject(_ object: AnyObject)
