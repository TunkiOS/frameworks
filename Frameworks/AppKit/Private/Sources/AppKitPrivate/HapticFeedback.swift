import Foundation

/// Where haptic patterns go: the platform's trackpad. Patterns are numbered as
/// AppKit numbers them: generic, alignment, level change.
public protocol HapticFeedbackSink: AnyObject {
    /// Plays the pattern now, or when the screen next finishes drawing.
    func perform(pattern: Int, atDrawCompletion: Bool)
}

/// The sink used when the platform has installed none: it plays nothing.
public final class SilentHapticFeedbackSink: HapticFeedbackSink {
    /// Makes the sink.
    public init() {}
    /// Plays nothing.
    public func perform(pattern: Int, atDrawCompletion: Bool) {}
}

/// The haptic sink AppKit uses.
public enum HapticFeedback {
    nonisolated(unsafe) private static var installed: HapticFeedbackSink = SilentHapticFeedbackSink()

    /// The sink patterns go to; a silent one until the platform installs its own.
    public static var sink: HapticFeedbackSink {
        get { installed }
        set { installed = newValue }
    }

    /// Hands the pattern to the sink.
    public static func perform(pattern: Int, atDrawCompletion: Bool) {
        installed.perform(pattern: pattern, atDrawCompletion: atDrawCompletion)
    }
}
