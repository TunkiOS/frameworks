import Foundation

/// The arithmetic of status bar items: the bar's thickness, how much room an
/// item takes for its length, and the names items are saved under.
public enum StatusItemLayout {
    /// The length that sizes an item to what it shows.
    public static let variableLength = -1.0
    /// The length that makes an item as wide as the bar is thick.
    public static let squareLength = -2.0

    /// The system status bar's thickness, and its items' height.
    ///
    /// QUIRK: the system bar is 22 points thick and a bar made with -init 20;
    /// observed on macOS 27.0.1 with NSStatusBar.thickness, pinned by StatusBarTests.
    public static let systemThickness = 22.0
    /// The thickness of a status bar that is not the system's.
    public static let otherThickness = 20.0

    /// The room on each side of what a variable-length item shows.
    ///
    /// QUIRK: a variable-length item is its button's intrinsic width plus 16,
    /// 16 when the button shows nothing; observed on macOS 27.0.1 with the
    /// button's frame after setting titles and images, pinned by StatusBarTests.
    public static let variablePadding = 8.0

    /// The width an item takes in a bar of the thickness: the content's width
    /// and padding for a variable length, the thickness for a square one, and
    /// otherwise the length itself (none when negative).
    public static func width(forLength length: Double, contentWidth: Double, thickness: Double) -> Double {
        switch length {
        case variableLength: return max(0, contentWidth) + 2 * variablePadding
        case squareLength: return thickness
        default: return max(0, length)
        }
    }

    /// The name an item is saved under when the app gives none: "Item-" and
    /// the number of items made before it.
    ///
    /// QUIRK: items are named Item-0, Item-1, … in the order they are made,
    /// and setting the name to nil brings this name back; observed on macOS
    /// 27.0.1 with NSStatusItem.autosaveName, pinned by StatusBarTests.
    public static func defaultAutosaveName(serial: Int) -> String { "Item-\(serial)" }

    /// The mask of events that send an item's action until another is set:
    /// the left mouse button going up.
    ///
    /// QUIRK: -sendActionOn: first returns the left mouse up mask (4); observed
    /// on macOS 27.0.1, pinned by StatusBarTests.
    public static let defaultActionMask: UInt64 = 1 << 2
}
