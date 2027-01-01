/// The style a presentation takes where its own does not fit, with the numbers of `UIModalPresentationStyle`.
public enum PresentationAdaptation {
    public static let none = -1, fullScreen = 0, formSheet = 2, overFullScreen = 5, popover = 7

    /// The style to present in, or `none` for the presentation's own.
    ///
    /// A delegate can have one of a few styles, or no adaptation; any other answer counts for nothing, and then only a popover
    /// adapts, to a form sheet in a compact width. The answers that count are the system's on Mac Catalyst 27.0. That a
    /// popover adapts by itself is documented; the Mac's stays a popover in a compact width.
    ///
    /// - Parameter answer: what the delegate says, nil when it was not asked.
    public static func style(own: Int, answer: Int?, compactWidth: Bool) -> Int {
        if let answer, [none, fullScreen, overFullScreen, formSheet].contains(answer) { return answer }
        return own == popover && compactWidth ? formSheet : none
    }

    /// Whether a presentation is to be shown in another style than its own.
    public static func changes(own: Int, to style: Int) -> Bool { style != none && style != own }
}
