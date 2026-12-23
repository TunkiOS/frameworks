/// What a page shows while it loads.
///
/// A navigation is asked about, started, and then ends. A new one takes the place of one that hasn't ended, which isn't heard of again.
///
/// QUIRK: the address changes when the navigation is asked for, and goes back if it ends without a page. The progress goes to a tenth, and to
/// all of it when somebody refuses, or once everybody heard of the failure. Observed on macOS 27.0 with WKWebView; `PageLoadTests` pins it.
public struct PageLoad: Equatable, Sendable {
    public private(set) var address: String?
    public private(set) var isLoading = false
    public private(set) var progress = 0.0
    /// The address of the page that is there.
    private var shown: String?
    private var last = 0
    private var hasStarted = false
    /// Whether the last one was stopped after its start.
    public private(set) var isStopped = false

    public init() {}

    /// Begins a navigation, and gives its number.
    public mutating func begin(_ address: String?) -> Int {
        last += 1
        (self.address, isLoading, progress, hasStarted, isStopped) = (address, true, 0.1, false, false)
        return last
    }
    /// Takes the answer whether it may start. It is whether it does.
    public mutating func answer(_ number: Int, isAllowed: Bool) -> Bool {
        guard number == last, isLoading, !hasStarted else { return false }
        guard isAllowed else {
            (address, isLoading, progress) = (shown, false, 1)
            return false
        }
        hasStarted = true
        return true
    }
    /// Ends it without a page. It is whether it was under way.
    public mutating func fail(_ number: Int) -> Bool {
        guard number == last, isLoading, hasStarted else { return false }
        (address, isLoading) = (shown, false)
        return true
    }
    /// Takes note that everybody heard of its end.
    public mutating func settle(_ number: Int) {
        if number == last, !isLoading { progress = 1 }
    }
    /// Stops the one that is under way. If it had started, somebody has to end it.
    public mutating func stop() {
        guard isLoading else { return }
        isStopped = hasStarted
        if !hasStarted { (address, isLoading, progress) = (shown, false, 1) }
    }
}
