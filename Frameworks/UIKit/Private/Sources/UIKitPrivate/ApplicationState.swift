import struct Foundation.CGFloat

/// The application's background tasks: identifiers handed out by `begin`, and
/// the ones that have not ended yet.
///
/// An identifier is never zero, because zero is `UIBackgroundTaskInvalid`, and
/// is never handed out twice.
public struct BackgroundTaskLedger {
    /// The task's name and the work to run if its time runs out.
    public struct Task {
        public var name: String?
        public var expiration: (() -> Void)?
    }

    private var last: UInt = 0
    private var running: [UInt: Task] = [:]

    public init() {}

    /// Starts a task and answers its identifier.
    public mutating func begin(name: String?, expiration: (() -> Void)?) -> UInt {
        last += 1
        running[last] = Task(name: name, expiration: expiration)
        return last
    }

    /// Ends a task. False if the identifier is not one of a running task.
    @discardableResult
    public mutating func end(_ identifier: UInt) -> Bool {
        running.removeValue(forKey: identifier) != nil
    }

    /// The identifiers of the tasks still running, in the order they began.
    public var active: [UInt] { running.keys.sorted() }

    /// The running task with this identifier.
    public func task(_ identifier: UInt) -> Task? { running[identifier] }

    /// Ends every running task, calling the expiration work of each in the
    /// order they began, and answers how many there were.
    @discardableResult
    public mutating func expireAll() -> Int {
        let ending = active
        for identifier in ending {
            let task = running.removeValue(forKey: identifier)
            task?.expiration?()
        }
        return ending.count
    }
}

/// What a program sets on the status bar, kept as values: nothing here draws
/// one.
public struct StatusBarState: Equatable {
    /// `UIStatusBarStyle`: default 0, light content 1, dark content 3.
    public var style = 0
    public var hidden = false
    /// `UIInterfaceOrientation`: portrait is 1.
    public var orientation = 1

    public init() {}

    /// The bar's rectangle on a screen of this width: a strip at the top of
    /// the given height, or empty while the bar is hidden.
    public func frame(screenWidth: CGFloat, height: CGFloat) -> (x: CGFloat, y: CGFloat, width: CGFloat, height: CGFloat) {
        hidden ? (0, 0, 0, 0) : (0, 0, screenWidth, height)
    }
}

/// Interface orientations and the masks of them, with the values of
/// `UIInterfaceOrientation` and `UIInterfaceOrientationMask`.
public enum InterfaceOrientations {
    /// The bit of an orientation: one shifted left by its value.
    public static func mask(of orientation: Int) -> UInt {
        guard (1...4).contains(orientation) else { return 0 }
        return 1 << UInt(orientation)
    }

    /// The mask that the orientation names an `Info.plist` lists stand for.
    /// Unknown names count for nothing.
    public static func mask(names: [String]) -> UInt {
        let values = [
            "UIInterfaceOrientationPortrait": 1,
            "UIInterfaceOrientationPortraitUpsideDown": 2,
            "UIInterfaceOrientationLandscapeRight": 3,
            "UIInterfaceOrientationLandscapeLeft": 4,
        ]
        return names.reduce(0) { $0 | mask(of: values[$1] ?? 0) }
    }

    /// Every orientation but upside down, which is what an app supports when
    /// it says nothing.
    public static let allButUpsideDown: UInt = mask(of: 1) | mask(of: 3) | mask(of: 4)
}
