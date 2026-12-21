import Foundation

/// The arithmetic of a timed animation: how its value follows its progress,
/// which progress marks a step passes, and how often it steps.
public enum AnimationTiming {
    /// The shapes of the value against progress, numbered as the public curve constants are.
    public enum Curve: Int, Sendable {
        /// Slow at both ends: half a cosine wave, from 0 to 1.
        case easeInOut = 0
        /// Slow at the start: the last quarter of a cosine wave.
        case easeIn = 1
        /// Slow at the end: the first quarter of a sine wave.
        case easeOut = 2
        /// The value is the progress.
        case linear = 3
    }

    /// The value at a progress between 0 and 1.
    /// The shapes were measured on macOS 27.0.1: ease in at 0.5 is 0.2929, ease out at 0.5 is 0.7071, and ease in-out at 0.25 is 0.1464.
    public static func value(curve: Curve, progress: Double) -> Double {
        let p = min(max(progress, 0), 1)
        switch curve {
        case .linear: return p
        case .easeIn: return 1 - cos(p * .pi / 2)
        case .easeOut: return sin(p * .pi / 2)
        case .easeInOut: return (1 - cos(p * .pi)) / 2
        }
    }

    /// Progress limited to the range from 0 to 1.
    public static func clamped(_ progress: Double) -> Double { min(max(progress, 0), 1) }

    /// The marks a step from one progress to another passes, in the order it passes them.
    /// A mark is passed when the step reaches it from below; a step that goes back passes none.
    public static func marksPassed(_ marks: [Double], from old: Double, to new: Double) -> [Double] {
        guard new > old else { return [] }
        return marks.filter { $0 > old && $0 <= new }.sorted()
    }

    /// Marks kept in ascending order; the same mark may be there more than once.
    public static func inserting(_ mark: Double, into marks: [Double]) -> [Double] {
        var result = marks
        let index = result.firstIndex { $0 > mark } ?? result.count
        result.insert(mark, at: index)
        return result
    }

    /// The seconds between steps for a frame rate; a rate of zero or less means sixty a second.
    public static func frameInterval(frameRate: Double) -> Double {
        frameRate > 0 ? 1 / frameRate : 1.0 / 60
    }

    /// The progress after some seconds of a run of the duration; a run of no duration is at its end at once.
    public static func progress(elapsed: Double, duration: Double) -> Double {
        duration > 0 ? clamped(elapsed / duration) : 1
    }
}
