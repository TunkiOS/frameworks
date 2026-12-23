/// The sizes of a switch in each of its styles and idioms.
public enum SwitchMetrics {
    /// The side of a check box.
    public static let checkboxSide = 16.0
    /// The space between a check box and its title.
    public static let titleGap = 6.0
    /// The point size of a check box's title.
    public static let titleFontSize = 13.0

    /// The size of a sliding switch: 63 by 28 points, or 68 by 30 in the Mac idiom.
    /// QUIRK: a sliding switch is 68 by 30 in the Mac idiom and 63 by 28 otherwise, whatever frame it is
    /// given; observed on Mac Catalyst 27.0 in both idioms, pinned by switchMetrics and runSwitchTitleTests.
    public static func slidingSize(macIdiom: Bool) -> (width: Double, height: Double) {
        macIdiom ? (68, 30) : (63, 28)
    }

    /// The natural width of a check box with a title of a width, rounded up to half a point; just the box
    /// without a title.
    /// QUIRK: the width is the box, a 6 point gap and the title at 13 points, rounded up to a half point;
    /// observed with four titles on Mac Catalyst 27.0, pinned by switchMetrics and runSwitchTitleTests.
    public static func checkboxWidth(titleWidth: Double) -> Double {
        guard titleWidth > 0 else { return checkboxSide }
        return ((checkboxSide + titleGap + titleWidth) * 2).rounded(.up) / 2
    }
}
