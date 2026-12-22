/// The four appearances a bar keeps, for the four situations it can be in.
public struct BarAppearanceSet<Appearance> {
    public var standard: Appearance?
    public var compact: Appearance?
    public var scrollEdge: Appearance?
    public var compactScrollEdge: Appearance?

    public init(standard: Appearance? = nil, compact: Appearance? = nil, scrollEdge: Appearance? = nil,
                compactScrollEdge: Appearance? = nil) {
        self.standard = standard
        self.compact = compact
        self.scrollEdge = scrollEdge
        self.compactScrollEdge = compactScrollEdge
    }

    /// Each appearance of this set, or the other set's where this one has none.
    public func over(_ fallback: BarAppearanceSet<Appearance>) -> BarAppearanceSet<Appearance> {
        BarAppearanceSet(standard: standard ?? fallback.standard, compact: compact ?? fallback.compact,
                         scrollEdge: scrollEdge ?? fallback.scrollEdge,
                         compactScrollEdge: compactScrollEdge ?? fallback.compactScrollEdge)
    }
}

/// Which appearance a bar shows, from Apple's documentation of the bars'
/// and navigation items' appearance properties.
public enum BarAppearanceResolution {
    /// The appearance chosen, and whether its background is to be made
    /// transparent (a scroll edge that fell back on the standard appearance).
    public struct Choice<Appearance> {
        public var appearance: Appearance?
        public var transparentBackground: Bool
    }

    /// Chooses the appearance for a bar's situation.
    ///
    /// The top navigation item's appearances, when given, go over the bar's
    /// one by one. Then:
    /// - compact and at the scroll edge: the compact scroll edge appearance,
    ///   else the scroll edge choice;
    /// - at the scroll edge: the scroll edge appearance, else the standard
    ///   one with a transparent background;
    /// - compact: the compact appearance, else the standard one;
    /// - otherwise the standard one.
    ///
    /// A bar no container manages ignores its scroll edge appearances and
    /// takes the compact or standard choice (`managed` false).
    public static func choose<Appearance>(bar: BarAppearanceSet<Appearance>, item: BarAppearanceSet<Appearance>? = nil,
                                          compact: Bool, atScrollEdge: Bool, managed: Bool = true) -> Choice<Appearance> {
        let set = item?.over(bar) ?? bar
        let edge = atScrollEdge && managed
        func standardChoice() -> Choice<Appearance> {
            if compact, let appearance = set.compact { return Choice(appearance: appearance, transparentBackground: false) }
            return Choice(appearance: set.standard, transparentBackground: false)
        }
        func edgeChoice() -> Choice<Appearance> {
            if let appearance = set.scrollEdge { return Choice(appearance: appearance, transparentBackground: false) }
            return Choice(appearance: set.standard, transparentBackground: true)
        }
        if edge && compact {
            if let appearance = set.compactScrollEdge { return Choice(appearance: appearance, transparentBackground: false) }
            return edgeChoice()
        }
        if edge { return edgeChoice() }
        return standardChoice()
    }
}
