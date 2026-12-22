import MediaLog

/// What the engine's libraries have to say, which they write to the standard error of the
/// program that uses QTKit.
enum EngineLog {
    /// Keeps them quiet, once. What goes wrong is told as errors instead. The level is the whole
    /// program's: one it has chosen for itself stays.
    static func quiet() { _ = quieted }

    private static let quieted: Void = {
        if MediaLog.level == .info { MediaLog.level = .fatal }
    }()
}
