/// Why a frame processor failed, with the numbers the framework's header gives them.
public enum FrameProcessorFailure: Int, Error, Sendable {
    case sessionNotStarted = -19732
    case initializationFailed = -19736
    case assetDownloadFailed = -19743
}

/// What a frame processor can work on.
public struct FrameProcessorLimits: Sendable {
    /// A picture's size in pixels.
    public struct Size: Equatable, Sendable {
        public var width: Int
        public var height: Int

        public init(width: Int, height: Int) {
            self.width = width
            self.height = height
        }

        /// The size with each side multiplied, down to a whole pixel; a side too large to count is 0.
        public func scaled(by factor: Double) -> Size {
            func side(_ length: Int) -> Int { max(0, Int(exactly: (Double(length) * factor).rounded(.down)) ?? 0) }
            return Size(width: side(width), height: side(height))
        }
    }

    public var minimum: Size
    public var maximum: Size
    /// The pixel formats it takes, as four-character codes.
    public var pixelFormats: [UInt32]
    /// The versions of its algorithm.
    public var revisions: [Int]
    public var scaleFactors: [Float]

    public init(minimum: Size, maximum: Size, pixelFormats: [UInt32], revisions: [Int] = [1], scaleFactors: [Float] = [1]) {
        self.minimum = minimum
        self.maximum = maximum
        self.pixelFormats = pixelFormats
        self.revisions = revisions
        self.scaleFactors = scaleFactors
    }

    /// The limits of a processor with no engine behind it, which takes nothing.
    ///
    /// The system's processors run trained models that are not part of this framework, so each of
    /// them has these limits.
    public static let unavailable = FrameProcessorLimits(
        minimum: Size(width: 0, height: 0), maximum: Size(width: 0, height: 0), pixelFormats: [], revisions: [], scaleFactors: []
    )

    /// Whether there is anything the processor can work on.
    public var isSupported: Bool { !pixelFormats.isEmpty }

    /// Whether the processor takes pictures of a size, with the revision and scale asked for.
    public func accepts(_ size: Size, revision: Int = 1, scaleFactor: Float = 1) -> Bool {
        isSupported && revisions.contains(revision) && scaleFactors.contains(scaleFactor)
            && size.width >= max(1, minimum.width) && size.height >= max(1, minimum.height)
            && size.width <= maximum.width && size.height <= maximum.height
    }
}

/// The checks that decide whether a processor's parameters can be made.
public enum FrameParameterRules {
    /// Whether interpolated frames have one destination for each phase, and there is at least one.
    public static func matches(phaseCount: Int, destinationCount: Int) -> Bool {
        phaseCount > 0 && phaseCount == destinationCount
    }

    /// Whether the frames a processor compares with the source are all in its pixel format.
    public static func sharesFormat(source: UInt32, references: [UInt32?]) -> Bool {
        references.allSatisfy { $0 == nil || $0 == source }
    }

    /// Whether a motion blur's strength is from 1 to 100.
    public static func isBlurStrength(_ strength: Int) -> Bool { (1...100).contains(strength) }

    /// Whether a noise filter's strength is from 0 to 1.
    public static func isFilterStrength(_ strength: Float) -> Bool { (0...1).contains(strength) }
}

/// The state of a frame processor.
public final class FrameProcessorSession: Sendable {
    public init() {}

    /// Starts work with a configuration. No configuration has an engine, so this always fails.
    public func start() throws(FrameProcessorFailure) { throw .initializationFailed }

    /// Makes the frames that parameters ask for. No session can start, so there is never one to do it.
    public func process() throws(FrameProcessorFailure) { throw .sessionNotStarted }

    /// Ends the work, if there is any.
    public func end() {}
}
