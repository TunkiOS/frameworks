#if os(macOS)
@objc(NSBezierPathDeprecated) @implementation
extension NSBezierPath {
    /// Paths are not cached.
    @objc func cachesBezierPath() -> Bool { false }

    /// The flag is not used.
    @objc(setCachesBezierPath:) func setCaches(_ flag: Bool) {}
}
#endif
