import Foundation
#if canImport(CoreGraphics)
import CoreGraphics
#endif

/// Where a tab bar controller puts its bottom accessory, and how much of the content the bar and the accessory cover.
///
/// The sizes over a compact bar, under a hidden one and in a regular width are the system's, read in a window on Mac
/// Catalyst 27.0. Nothing could be observed of a shrunken bar, which needs a finger on an iPhone: the room beside it
/// is this implementation's.
public struct TabAccessoryLayout: Equatable, Sendable {
    /// The accessory's height, unless it asks for more in a regular width.
    public static let height: CGFloat = 48
    /// The most an accessory gets in a regular width.
    public static let maximumHeight: CGFloat = 64
    /// The gap between the accessory and the bar under it.
    public static let gap: CGFloat = 8
    /// How far the accessory is from the sides over a compact bar.
    public static let barInset: CGFloat = 38
    /// How far the accessory is from the sides and the bottom where no compact bar is under it.
    public static let edge: CGFloat = 10

    /// The room across the container that no sidebar covers.
    public var minX: CGFloat
    public var width: CGFloat
    /// The bottom of the room: the container's without its own safe area.
    public var bottom: CGFloat
    /// The height of the bar at the bottom, zero when none shows.
    public var bar: CGFloat
    /// Whether the width is compact.
    public var compact: Bool

    public init(minX: CGFloat, width: CGFloat, bottom: CGFloat, bar: CGFloat, compact: Bool) {
        self.minX = minX
        self.width = width
        self.bottom = bottom
        self.bar = bar
        self.compact = compact
    }

    /// The most room an accessory can take in a regular width, which it is asked about.
    public var offered: CGSize { CGSize(width: max(0, width - 2 * Self.edge), height: Self.maximumHeight) }

    /// The accessory's frame.
    ///
    /// - Parameter fitting: the size the accessory's view wants, asked for in a regular width; nil when it has none of
    ///   its own, which gives it all the room.
    public func accessory(fitting: CGSize?) -> CGRect {
        let floor = bottom - bar
        guard !compact else {
            let inset = bar > 0 ? Self.barInset : Self.edge, below = bar > 0 ? Self.gap : Self.edge
            return CGRect(x: minX + inset, y: floor - below - Self.height, width: max(0, width - 2 * inset), height: Self.height)
        }
        let wanted = fitting ?? offered
        let size = CGSize(width: min(max(wanted.width, Self.height), max(offered.width, 0)),
                          height: min(max(wanted.height, Self.height), Self.maximumHeight))
        return CGRect(x: minX + (width - size.width) / 2, y: floor - Self.edge - size.height, width: size.width, height: size.height)
    }

    /// How much is covered at the bottom of the room, by the bar and by an accessory at a frame.
    public func covered(accessory: CGRect?) -> CGFloat {
        max(bar, accessory.map { bottom - $0.minY } ?? 0)
    }

    /// The accessory's frame in the row of a shrunken bar, between the tab left in it and the bar's other end, or the
    /// prominent tab there.
    public func inlineAccessory(prominent: Bool) -> CGRect {
        let start = minX + TabBarLayout.minimizedMargin + TabBarLayout.minimizedItem + Self.gap
        let end = minX + width - TabBarLayout.minimizedMargin - (prominent ? TabBarLayout.minimizedItem + Self.gap : 0)
        return CGRect(x: start, y: bottom - bar + (bar - Self.height) / 2, width: max(0, end - start), height: Self.height)
    }
}

/// When a tab bar shrinks to the selected tab. The raw values are those of `UITabBarMinimizeBehavior`.
public enum TabBarMinimizing: Int, Sendable {
    /// The system decides, which here leaves the bar as it is.
    case automatic = 0
    case never = 1
    case onScrollDown = 2
    case onScrollUp = 3

    /// How far a finger goes before its direction counts.
    public static let threshold: CGFloat = 10

    /// Whether the bar is shrunken after a finger moved the content.
    ///
    /// - Parameters:
    ///   - moved: how far down the finger went; the content scrolls the other way.
    ///   - minimized: whether the bar was shrunken.
    public func isMinimized(moved: CGFloat, minimized: Bool) -> Bool {
        guard self == .onScrollDown || self == .onScrollUp else { return false }
        guard abs(moved) >= Self.threshold else { return minimized }
        return (moved < 0) == (self == .onScrollDown)
    }
}
