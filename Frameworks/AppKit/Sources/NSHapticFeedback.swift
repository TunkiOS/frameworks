#if os(macOS)
import Foundation
import AppKitPrivate

/// The performer the application shares: it hands each pattern to the platform's trackpad.
private final class TrackpadPerformer: NSObject, NSHapticFeedbackPerformer {
    func perform(_ pattern: NSHapticFeedbackManager.FeedbackPattern, performanceTime: NSHapticFeedbackManager.PerformanceTime) {
        HapticFeedback.perform(pattern: pattern.rawValue, atDrawCompletion: performanceTime == .drawCompleted)
    }
}

nonisolated(unsafe) private let sharedPerformer = TrackpadPerformer()

@objc @implementation
extension NSHapticFeedbackManager {
    /// One performer for the whole application.
    @objc class var defaultPerformer: any NSHapticFeedbackPerformer { sharedPerformer }
}
#endif
