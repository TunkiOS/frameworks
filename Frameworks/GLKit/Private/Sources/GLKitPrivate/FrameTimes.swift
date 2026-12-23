/// The frames that a controller draws, and when.
public struct FrameTimes {
    public private(set) var framesDisplayed = 0
    private var firstResume: Double?
    private var lastResume: Double?
    private var lastUpdate: Double?
    private var lastDraw: Double?
    /// The time between the last two updates.
    public private(set) var sinceLastUpdate = 0.0

    public init() {}

    public mutating func resume(at time: Double) {
        firstResume = firstResume ?? time
        lastResume = time
        lastUpdate = time
        sinceLastUpdate = 0
    }

    public mutating func update(at time: Double) {
        sinceLastUpdate = time - (lastUpdate ?? time)
        lastUpdate = time
    }

    public mutating func draw(at time: Double) {
        framesDisplayed += 1
        lastDraw = time
    }

    public func sinceFirstResume(at time: Double) -> Double { firstResume.map { time - $0 } ?? 0 }
    public func sinceLastResume(at time: Double) -> Double { lastResume.map { time - $0 } ?? 0 }
    public func sinceLastDraw(at time: Double) -> Double { lastDraw.map { time - $0 } ?? 0 }
}
