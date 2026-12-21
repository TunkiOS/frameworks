/// The state of the application's modal loop: whether one is running and the
/// code that ends it. The loop itself, which pumps events, belongs to the
/// application.
public struct ModalLoop {
    /// The code a loop ends with unless something stops it with another.
    public static let abortCode = -1001
    /// The code `stop` uses when none is given.
    public static let stopCode = -1000
    /// The code a session reports while it is still running.
    public static let continueCode = -1002

    /// The identity of the window the running loop is for, or nil when none is running.
    public private(set) var windowID: ObjectIdentifier?
    /// The code the last loop ended with.
    public private(set) var response = ModalLoop.abortCode

    public init() {}

    /// Starts a loop for a window; its response is abort until it is stopped.
    public mutating func begin(windowID: ObjectIdentifier) {
        self.windowID = windowID
        response = ModalLoop.abortCode
    }

    /// Ends the running loop with a code.
    public mutating func stop(code: Int) {
        response = code
        windowID = nil
    }

    /// Whether the loop for a window is the one running.
    public func isRunning(_ id: ObjectIdentifier) -> Bool { windowID == id }

    /// Ends a loop without changing its code.
    public mutating func end() { windowID = nil }
}
