/// The buttons of the controller bar that a program shows or hides.
public struct ControllerButtons: OptionSet, Sendable {
    public let rawValue: Int
    public init(rawValue: Int) { self.rawValue = rawValue }

    public static let volume = ControllerButtons(rawValue: 1), step = ControllerButtons(rawValue: 2), custom = ControllerButtons(rawValue: 4)
    /// These four are for QuickTime VR.
    public static let back = ControllerButtons(rawValue: 8), zoom = ControllerButtons(rawValue: 16)
    public static let hotSpot = ControllerButtons(rawValue: 32), translate = ControllerButtons(rawValue: 64)

    /// What is shown until a program says otherwise.
    public static let standard: ControllerButtons = [.volume, .step]
}

/// Something in the controller bar.
public enum ControllerPart: Hashable, Sendable, CaseIterable {
    case volume, play
    /// The line the playhead moves along.
    case track
    case back, hotSpot, translate, zoomOut, zoomIn, custom, stepBackward, stepForward
    /// The corner that says the window can be resized. It does nothing itself.
    case resizeIndicator
}

/// Where everything in a controller bar is, for a width and what is shown.
///
/// Places are measured from the bar's top left. The bar is 16 points high, which is what
/// QuickTime's guide to movies in web pages has authors add to a movie's height for it.
public struct ControllerBar: Equatable, Sendable {
    public static let height = 16.0
    private static let buttonWidth = 18.0
    /// The shortest line worth having. Buttons give way to it.
    private static let shortestTrack = 48.0
    /// Half of the playhead, which stays inside the line's ends.
    public static let playheadRadius = 5.0

    public let width: Double
    /// Only what is shown, and has room, is here.
    public private(set) var frames: [ControllerPart: MovieRect] = [:]

    public init(width: Double, buttons: ControllerButtons = .standard, showsResizeIndicator: Bool = false) {
        self.width = max(width, 0)
        var left: [ControllerPart] = [.play], right: [ControllerPart] = []
        if buttons.contains(.volume) { left.insert(.volume, at: 0) }
        if buttons.contains(.back) { right.append(.back) }
        if buttons.contains(.hotSpot) { right.append(.hotSpot) }
        if buttons.contains(.translate) { right.append(.translate) }
        if buttons.contains(.zoom) { right += [.zoomOut, .zoomIn] }
        if buttons.contains(.custom) { right.append(.custom) }
        if buttons.contains(.step) { right += [.stepBackward, .stepForward] }
        if showsResizeIndicator { right.append(.resizeIndicator) }
        // In a narrow bar the buttons farthest from the end go first, and playing last.
        while Double(left.count + right.count) * Self.buttonWidth + Self.shortestTrack > self.width, !(left + right).isEmpty {
            if !right.isEmpty { right.removeFirst() } else { left.removeFirst() }
        }
        func place(_ part: ControllerPart, at x: Double, width: Double = Self.buttonWidth) {
            frames[part] = MovieRect(x: x, y: 0, width: width, height: Self.height)
        }
        for (index, part) in left.enumerated() { place(part, at: Double(index) * Self.buttonWidth) }
        let start = Double(left.count) * Self.buttonWidth, end = self.width - Double(right.count) * Self.buttonWidth
        for (index, part) in right.enumerated() { place(part, at: end + Double(index) * Self.buttonWidth) }
        if end > start { place(.track, at: start, width: end - start) }
    }

    /// What is at a point.
    public func part(atX x: Double, y: Double) -> ControllerPart? { frames.first { $0.value.contains(x: x, y: y) }?.key }

    // MARK: The line

    /// Where the playhead's middle goes: from here to there.
    private var travel: (start: Double, length: Double)? {
        guard let track = frames[.track], track.width > 2 * Self.playheadRadius else { return nil }
        return (track.x + Self.playheadRadius, track.width - 2 * Self.playheadRadius)
    }

    /// Where a time is on the line, in a movie of a duration.
    public func position(of time: MovieTime, in duration: MovieTime) -> Double? {
        guard let travel else { return nil }
        guard let seconds = time.seconds, let all = duration.seconds, all > 0 else { return travel.start }
        return travel.start + travel.length * min(max(seconds / all, 0), 1)
    }

    /// The time at a place on the line, or at the nearest end of it.
    public func time(atX x: Double, in duration: MovieTime) -> MovieTime? {
        guard let travel, duration.isNumeric else { return nil }
        let part = min(max((x - travel.start) / travel.length, 0), 1)
        return MovieTime(value: Int64((part * Double(duration.value)).rounded()), scale: duration.scale)
    }

    // MARK: The volume

    /// The slider that stands on the volume button while it is held.
    public var volumeSlider: MovieRect? {
        frames[.volume].map { MovieRect(x: $0.x, y: -Self.volumeSliderHeight, width: $0.width, height: Self.volumeSliderHeight) }
    }

    private static let volumeSliderHeight = 72.0, volumeSliderMargin = 8.0

    public func position(ofVolume volume: Double) -> Double {
        -Self.volumeSliderMargin - volume * (Self.volumeSliderHeight - 2 * Self.volumeSliderMargin)
    }

    public func volume(atY y: Double) -> Double {
        min(max((-y - Self.volumeSliderMargin) / (Self.volumeSliderHeight - 2 * Self.volumeSliderMargin), 0), 1)
    }
}
