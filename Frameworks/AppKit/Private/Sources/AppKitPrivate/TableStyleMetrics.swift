// The sizes a table view's style gives its rows, headers and insets.

/// The measurements of a table view style.
/// QUIRK: the numbers are those of the system's NSTableViewStyleData for each
/// effective style; observed on macOS 27.0, pinned by PrivateClassTests.
public struct TableStyleMetrics: Equatable, Sendable {
    public var rowHeight = 24.0
    public var headerHeight = 28.0
    public var groupRowHeight = 28.0
    public var selectionMaterial = 0.0
    public var cornerRadius = 0.0
    public var bottomPadding = 0.0
    public var topPadding = 0.0
    public var rowContentInset = 0.0
    public var rowContentPadding = 6.0
    public var rowBackgroundInset = 0.0
    public var indentationPerLevel = 13.0
    public var intercellSpacing = (width: 17.0, height: 0.0)
    public var intergroupSpacing = 20.0
    public var disclosureButtonWidth = 13.0
    public var disclosureButtonLeadingSpacing = 2.0
    public var disclosureButtonTrailingSpacing = 0.0
    public var rowActionButtonSpacing = 0.0
    public var rowActionButtonCornerRadius = 0.0
    public var rowActionsGroupSpacing = 0.0
    public var usesUniformInsets = false

    /// The measurements of an effective style: 0 and 2 full
    /// width, 3 inset, 4 inset at full width, 5 a source list, and any other
    /// plain. Rounder corners go with the newer look.
    public init(effectiveStyle style: Int, newerLook: Bool = false) {
        if ![0, 2, 3, 4, 5].contains(style) {
            (rowHeight, headerHeight, groupRowHeight) = (17, 25, 25)
            (rowContentPadding, indentationPerLevel) = (0, 16)
            intercellSpacing = (3, 2)
            (intergroupSpacing, disclosureButtonWidth, disclosureButtonTrailingSpacing) = (0, 12, 4)
        }
        guard (3...5).contains(style) else { return }
        (bottomPadding, topPadding, rowContentInset, usesUniformInsets) = (10, 5, 10, true)
        if style == 5 {
            (topPadding, usesUniformInsets) = (10, false)
            (groupRowHeight, intergroupSpacing, selectionMaterial) = (19, 13, 4)
        }
        guard style != 4 else { return }
        (cornerRadius, rowBackgroundInset) = (newerLook ? 8 : 5, 10)
        if !newerLook { (rowActionButtonSpacing, rowActionButtonCornerRadius, rowActionsGroupSpacing) = (2, 2, 8) }
    }

    public static func == (a: TableStyleMetrics, b: TableStyleMetrics) -> Bool { a.values == b.values }

    /// The measurements by the names of NSTableViewStyleData's properties.
    public var values: [String: Double] {
        ["rowHeight": rowHeight, "headerHeight": headerHeight, "groupRowHeight": groupRowHeight, "selectionMaterial": selectionMaterial, "cornerRadius": cornerRadius,
         "bottomPadding": bottomPadding, "topPadding": topPadding, "rowContentInset": rowContentInset, "rowContentPadding": rowContentPadding,
         "rowBackgroundInset": rowBackgroundInset, "indentationPerLevel": indentationPerLevel, "intergroupSpacing": intergroupSpacing,
         "disclosureButtonWidth": disclosureButtonWidth, "disclosureButtonLeadingSpacing": disclosureButtonLeadingSpacing,
         "disclosureButtonTrailingSpacing": disclosureButtonTrailingSpacing, "rowActionButtonSpacing": rowActionButtonSpacing,
         "rowActionButtonCornerRadius": rowActionButtonCornerRadius, "rowActionsGroupSpacing": rowActionsGroupSpacing,
         "intercellWidth": intercellSpacing.width, "intercellHeight": intercellSpacing.height]
    }

    /// The table view style an effective style stands for, -1 for none.
    public static func tableViewStyle(effectiveStyle: Int) -> Int { [1: 4, 2: 1, 3: 2, 4: 2, 5: 3][effectiveStyle] ?? -1 }

    /// What a description calls the effective style and the table view style it comes from.
    public static func names(effectiveStyle: Int) -> (style: String, table: String) {
        switch effectiveStyle {
        case 0: ("Unknown", "Private")
        case 1: ("Plain", "Plain")
        case 2: ("FullWidth", "FullWidth")
        case 3: ("Inset", "Inset")
        case 4: ("InsetFullWidth", "Inset")
        case 5: ("SourceList", "SourceList")
        case 6: ("SearchSuggestions", "Private")
        default: ("NSTableViewEffectiveStyle(\(effectiveStyle))", "Private")
        }
    }
}
