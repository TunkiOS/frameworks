import Foundation
import UIKit

// What reflection shows of the list content values, the configuration states and the shadow
// properties: a one-line description and a mirror with no children, so that none of their stored
// fields can be seen. The lines are the ones the system's UIKit prints on Mac Catalyst 27.0
// (String(describing:), String(reflecting:) and Mirror(reflecting:) in a probe), with each address
// replaced. Fonts and symbol configurations describe themselves differently here and there, so
// the checks set or leave out those fields.

extension UIConfigurationStateCustomKey {
    fileprivate static let reflectionTestKey = UIConfigurationStateCustomKey("com.example.reflection")
}

/// A description with every address replaced.
private func line(_ value: Any) -> String {
    String(describing: value).replacingOccurrences(of: "0x[0-9a-fA-F]+", with: "0xADDR", options: .regularExpression)
}

/// Whether a value's mirror has no children and its debug text is its description.
private func opaque(_ value: Any) -> Bool {
    Mirror(reflecting: value).children.isEmpty && line(String(reflecting: value)) == line(value)
}

@MainActor func runListContentReflectionTests() {
    let cellEnd = "Base Style = Cell; directionalLayoutMargins = {15, 16, 15, 8}; axesPreservingSuperviewLayoutMargins = [Horizontal]; imageToTextPadding = 16; textToSecondaryTextVerticalPadding = 4>"

    // A configuration: no stored field shows, and the line names what is set.
    var cell = UIListContentConfiguration.cell()
    check(opaque(cell), "a list configuration's mirror is empty and its debug text is its description")
    check(line(cell) == "<UIListContentConfiguration: 0xADDR; " + cellEnd, "a new cell's description: \(line(cell))")
    cell.text = "ab"
    check(line(cell) == "<UIListContentConfiguration: 0xADDR; text = 'ab'; " + cellEnd, "a short text is written whole: \(line(cell))")
    cell.text = "a'b"
    cell.secondaryText = "sec"
    check(line(cell) == "<UIListContentConfiguration: 0xADDR; text = 'a...b' (length = 3); secondaryText = 's...c' (length = 3); " + cellEnd,
          "longer texts are written by their ends: \(line(cell))")
    cell.attributedText = NSAttributedString(string: "attr")
    cell.secondaryText = ""
    check(line(cell) == "<UIListContentConfiguration: 0xADDR; text = 'a...r' (length = 4); secondaryText = ''; " + cellEnd,
          "an attributed text is written as a text: \(line(cell))")
    // A text is short when it has at most two UTF-16 units; the ends are whole characters.
    cell = .cell()
    cell.text = "😀"
    cell.secondaryText = "e\u{301}"
    check(line(cell) == "<UIListContentConfiguration: 0xADDR; text = '😀'; secondaryText = 'e\u{301}'; " + cellEnd,
          "one emoji and one letter with a mark are written whole: \(line(cell))")
    cell.text = "😀😀"
    cell.secondaryText = "e\u{301}e\u{301}"
    check(line(cell) == "<UIListContentConfiguration: 0xADDR; text = '😀...😀' (length = 4); secondaryText = 'e\u{301}...e\u{301}' (length = 4); " + cellEnd,
          "two emoji and two letters with marks are written by their ends: \(line(cell))")
    cell.text = "a\u{301}\u{302}"
    cell.secondaryText = "a😀"
    check(line(cell) == "<UIListContentConfiguration: 0xADDR; text = 'a\u{301}\u{302}...a\u{301}\u{302}' (length = 3); secondaryText = 'a...😀' (length = 3); " + cellEnd,
          "one character of three units stands at both ends: \(line(cell))")
    cell = .cell()
    cell.image = UIImage()
    cell.text = "abc"
    if #available(iOS 18.0, *) { cell.alpha = 0.25 }
    check(line(cell).hasPrefix("<UIListContentConfiguration: 0xADDR; image = <UIImage") && line(cell).hasSuffix("; text = 'a...c' (length = 3); alpha = 0.25; " + cellEnd),
          "the image comes first and the opacity after the texts: \(line(cell))")

    // The style a configuration was made as.
    let styles: [(String, UIListContentConfiguration)] = [
        ("Cell", .cell()), ("Subtitle Cell", .subtitleCell()), ("Value Cell", .valueCell()),
        ("Header", .header()), ("Footer", .footer()),
        ("Grouped Header", .groupedHeader()), ("Grouped Footer", .groupedFooter()),
        ("Plain Header", .plainHeader()), ("Plain Footer", .plainFooter()),
        ("Grouped Header", .prominentInsetGroupedHeader()), ("Grouped Header", .extraProminentInsetGroupedHeader()),
        ("Sidebar Cell", .sidebarCell()), ("Sidebar Subtitle Cell", .sidebarSubtitleCell()),
        ("Accompanied Sidebar Cell", .accompaniedSidebarCell()),
        ("Accompanied Sidebar Subtitle Cell", .accompaniedSidebarSubtitleCell()), ("Sidebar Header", .sidebarHeader()),
    ]
    for (name, configuration) in styles {
        check(line(configuration).hasPrefix("<UIListContentConfiguration: 0xADDR; Base Style = \(name); directionalLayoutMargins = {"),
              "a configuration names its style, \(name): \(line(configuration))")
    }
    check(line(UIListContentConfiguration.valueCell()) == "<UIListContentConfiguration: 0xADDR; Base Style = Value Cell; directionalLayoutMargins = {15, 16, 15, 8}; axesPreservingSuperviewLayoutMargins = [Horizontal]; prefersSideBySideTextAndSecondaryText = YES; imageToTextPadding = 16; textToSecondaryTextHorizontalPadding = 8; textToSecondaryTextVerticalPadding = 4>",
          "a value cell writes the side by side preference and its padding")

    // Margins, axes and paddings.
    cell = .cell()
    cell.directionalLayoutMargins = .zero
    check(line(cell) == "<UIListContentConfiguration: 0xADDR; Base Style = Cell; axesPreservingSuperviewLayoutMargins = [Horizontal]; imageToTextPadding = 16; textToSecondaryTextVerticalPadding = 4>",
          "zero margins are left out: \(line(cell))")
    cell = .cell()
    cell.axesPreservingSuperviewLayoutMargins = []
    check(line(cell) == "<UIListContentConfiguration: 0xADDR; Base Style = Cell; directionalLayoutMargins = {15, 16, 15, 8}; imageToTextPadding = 16; textToSecondaryTextVerticalPadding = 4>",
          "no axes are left out: \(line(cell))")
    cell.axesPreservingSuperviewLayoutMargins = [.horizontal, .vertical]
    check(line(cell).contains("; axesPreservingSuperviewLayoutMargins = Both; "), "both axes: \(line(cell))")
    cell.axesPreservingSuperviewLayoutMargins = .vertical
    check(line(cell).contains("; axesPreservingSuperviewLayoutMargins = [Vertical]; "), "the vertical axis: \(line(cell))")
    cell = .cell()
    cell.imageToTextPadding = 1.5
    cell.textToSecondaryTextHorizontalPadding = 3
    cell.textToSecondaryTextVerticalPadding = 0
    check(line(cell).hasSuffix("; imageToTextPadding = 1.5; textToSecondaryTextVerticalPadding = 0>"),
          "paddings, without the horizontal one unless the texts sit side by side: \(line(cell))")

    // Single numbers are written to six significant digits, the margins to seventeen.
    cell = .valueCell()
    if #available(iOS 18.0, *) { cell.alpha = 0.123456789012 }
    cell.directionalLayoutMargins = NSDirectionalEdgeInsets(top: 0.123456789012, leading: 1, bottom: 1e-7, trailing: 0.1)
    cell.imageToTextPadding = 1.123456789012345
    cell.textToSecondaryTextHorizontalPadding = 1e-7
    cell.textToSecondaryTextVerticalPadding = 1.0000001
    check(line(cell) == "<UIListContentConfiguration: 0xADDR; alpha = 0.123457; Base Style = Value Cell; directionalLayoutMargins = {0.123456789012, 1, 9.9999999999999995e-08, 0.10000000000000001}; axesPreservingSuperviewLayoutMargins = [Horizontal]; prefersSideBySideTextAndSecondaryText = YES; imageToTextPadding = 1.12346; textToSecondaryTextHorizontalPadding = 1e-07; textToSecondaryTextVerticalPadding = 1>",
          "a configuration's long numbers: \(line(cell))")
    if #available(iOS 18.0, *) {
        cell = .cell()
        cell.alpha = 1.0000001
        check(line(cell) == "<UIListContentConfiguration: 0xADDR; alpha = 1; " + cellEnd, "an opacity just off 1 is written, as 1: \(line(cell))")
    }

    // An image's properties.
    var image = UIListContentConfiguration.cell().imageProperties
    check(opaque(image), "image properties' mirror is empty and their debug text is their description")
    image.preferredSymbolConfiguration = nil
    check(line(image) == "<UIListContentImageProperties: 0xADDR; tintColor = Inherited>", "bare image properties: \(line(image))")
    image.tintColor = .red
    image.tintColorTransformer = UIConfigurationColorTransformer { $0 }
    image.cornerRadius = 3
    image.maximumSize = CGSize(width: 10, height: 20)
    image.reservedLayoutSize = CGSize(width: 5, height: 0)
    image.accessibilityIgnoresInvertColors = true
    check(line(image) == "<UIListContentImageProperties: 0xADDR; tintColor = UIExtendedSRGBColorSpace 1 0 0 1; tintColorTransformer = Custom; cornerRadius = 3; reservedLayoutSize = {5, 0}; maximumSize = {10, 20}; accessibilityIgnoresInvertColors = YES>",
          "set image properties, the reserved size before the largest: \(line(image))")
    image = UIListContentConfiguration.cell().imageProperties
    image.preferredSymbolConfiguration = nil
    image.reservedLayoutSize = CGSize(width: UIListContentConfiguration.ImageProperties.standardDimension, height: 0)
    check(line(image) == "<UIListContentImageProperties: 0xADDR; tintColor = Inherited; reservedLayoutSize = {-1.7976931348623157e+308, 0}>",
          "the standard dimension: \(line(image))")
    if #available(iOS 18.0, *) {
        image = UIListContentConfiguration.cell().imageProperties
        image.preferredSymbolConfiguration = nil
        image.strokeWidth = 2
        check(line(image) == "<UIListContentImageProperties: 0xADDR; tintColor = Inherited>", "a width with the clear color it starts with: \(line(image))")
        image.strokeWidth = 0
        image.strokeColor = .blue
        check(line(image) == "<UIListContentImageProperties: 0xADDR; tintColor = Inherited>", "a stroke color without a width: \(line(image))")
        image.strokeWidth = 2
        check(line(image) == "<UIListContentImageProperties: 0xADDR; tintColor = Inherited; strokeColor = UIExtendedSRGBColorSpace 0 0 1 1; strokeWidth = 2>",
              "a stroke with a color and a width: \(line(image))")
        image.strokeColor = nil
        image.strokeWidth = 1
        check(line(image) == "<UIListContentImageProperties: 0xADDR; tintColor = Inherited; strokeColor = Inherited Tint Color; strokeWidth = 1>",
              "a stroke in the view's tint: \(line(image))")
        // Of the transparent colors, only the one the properties start with leaves the stroke out.
        let bare = "<UIListContentImageProperties: 0xADDR; tintColor = Inherited>"
        image.strokeColor = .clear
        check(line(image) == bare, "a width with the clear color: \(line(image))")
        image.strokeColorTransformer = UIConfigurationColorTransformer { _ in .red }
        check(line(image) == bare, "a width with the clear color and a transformer: \(line(image))")
        image.strokeColorTransformer = nil
        image.strokeColor = UIColor.black.withAlphaComponent(0)
        check(line(image) == bare, "a width with black made transparent: \(line(image))")
        image.strokeColor = UIColor(white: 1, alpha: 0)
        check(line(image) == "<UIListContentImageProperties: 0xADDR; tintColor = Inherited; strokeColor = UIExtendedGrayColorSpace 1 0; strokeWidth = 1>",
              "a width with transparent white: \(line(image))")
        image.strokeColor = UIColor(red: 1, green: 0, blue: 0, alpha: 0)
        check(line(image) == "<UIListContentImageProperties: 0xADDR; tintColor = Inherited; strokeColor = UIExtendedSRGBColorSpace 1 0 0 0; strokeWidth = 1>",
              "a width with transparent red: \(line(image))")
        image.strokeColor = UIColor(red: 0, green: 0, blue: 0, alpha: 0)
        check(line(image) == "<UIListContentImageProperties: 0xADDR; tintColor = Inherited; strokeColor = UIExtendedSRGBColorSpace 0 0 0 0; strokeWidth = 1>",
              "a width with transparent RGB black: \(line(image))")
        image.strokeWidth = -1
        check(line(image) == bare, "a negative width: \(line(image))")
        image.strokeColor = .blue
        image.strokeWidth = 1e-7
        check(line(image).hasSuffix("; strokeColor = UIExtendedSRGBColorSpace 0 0 1 1; strokeWidth = 1e-07>"), "the thinnest stroke: \(line(image))")
        // The radius and the width to six significant digits, the sizes to seventeen.
        image.cornerRadius = 0.123456789012
        image.reservedLayoutSize = CGSize(width: 1e-7, height: 1)
        image.maximumSize = CGSize(width: 1, height: 1.0000001)
        image.strokeWidth = 1.123456789012345
        check(line(image) == "<UIListContentImageProperties: 0xADDR; tintColor = Inherited; cornerRadius = 0.123457; reservedLayoutSize = {9.9999999999999995e-08, 1}; maximumSize = {1, 1.0000001000000001}; strokeColor = UIExtendedSRGBColorSpace 0 0 1 1; strokeWidth = 1.12346>",
              "image properties' long numbers: \(line(image))")
    }

    // A text's properties. The font describes itself; the rest of the line is checked.
    var text = UIListContentConfiguration.cell().textProperties
    check(opaque(text), "text properties' mirror is empty and their debug text is their description")
    text.color = .red
    check(line(text).hasPrefix("<UIListContentTextProperties: 0xADDR; font = \"")
          && line(text).hasSuffix("\"; color = UIExtendedSRGBColorSpace 1 0 0 1; numberOfLines = 0; adjustsFontForContentSizeCategory = YES; showsExpansionTextWhenTruncated = YES>"),
          "a cell's text properties: \(line(text))")
    text.colorTransformer = .grayscale
    text.alignment = .center
    text.lineBreakMode = .byWordWrapping
    text.adjustsFontSizeToFitWidth = true
    text.minimumScaleFactor = 0.5
    text.allowsDefaultTighteningForTruncation = true
    text.adjustsFontForContentSizeCategory = false
    text.showsExpansionTextWhenTruncated = false
    text.transform = .uppercase
    check(line(text).hasSuffix("\"; color = UIExtendedSRGBColorSpace 1 0 0 1; colorTransformer = Custom; alignment = center; numberOfLines = 0; adjustsFontSizeToFitWidth = YES; minimumScaleFactor = 0.5; allowsDefaultTighteningForTruncation = YES; transform = uppercase>"),
          "set text properties, without the line break mode: \(line(text))")
    text = UIListContentConfiguration.cell().textProperties
    text.color = .red
    text.numberOfLines = 2
    text.alignment = .justified
    text.transform = .capitalized
    check(line(text).hasSuffix("\"; color = UIExtendedSRGBColorSpace 1 0 0 1; alignment = justified; numberOfLines = 2; adjustsFontForContentSizeCategory = YES; showsExpansionTextWhenTruncated = YES; transform = capitalized>"),
          "justified, capitalized text of two lines: \(line(text))")
    text.minimumScaleFactor = 0.123456789012
    check(line(text).contains("; numberOfLines = 2; minimumScaleFactor = 0.123457; adjustsFontForContentSizeCategory = YES;"),
          "a text's long scale: \(line(text))")
    check(!line(UIListContentConfiguration.header().textProperties).contains("showsExpansionTextWhenTruncated"),
          "a header's text does not show in full when cut")

    // A content-unavailable state: the traits, then the search text and the custom states.
    let traits = UITraitCollection(userInterfaceIdiom: .phone)
    let traitLine = line(traits)
    var state = UIContentUnavailableConfigurationState(traitCollection: traits)
    check(opaque(state), "a content-unavailable state's mirror is empty and its debug text is its description")
    check(line(state) == "<UIContentUnavailableConfigurationState: 0xADDR; traitCollection = \(traitLine)>", "a new state: \(line(state))")
    state.searchText = "a b"
    check(line(state) == "<UIContentUnavailableConfigurationState: 0xADDR; traitCollection = \(traitLine); searchText = a b>", "a state with a search text: \(line(state))")
    state.searchText = ""
    state[.reflectionTestKey] = 3
    check(line(state) == "<UIContentUnavailableConfigurationState: 0xADDR; traitCollection = \(traitLine); searchText = ; Custom = {\n    \"com.example.reflection\" = 3;\n}>",
          "an empty search text is still written, before the custom states: \(line(state))")

    // The other states and the shadow keep their fields out of sight too.
    check(opaque(UIViewConfigurationState(traitCollection: traits)) && opaque(UICellConfigurationState(traitCollection: traits)),
          "the view and cell states' mirrors are empty")
    if #available(iOS 18.0, *) {
        var shadow = UIBackgroundConfiguration.clear().shadowProperties
        check(opaque(shadow), "shadow properties' mirror is empty and their debug text is their description")
        shadow.color = .red
        shadow.opacity = 0.5
        shadow.radius = 2
        shadow.offset = CGSize(width: 1, height: 2)
        check(line(shadow) == "UIShadowProperties(color = UIExtendedSRGBColorSpace 1 0 0 1;; opacity = 0.5; radius = 2.0; offset = (1.0, 2.0))",
              "a shadow's description, with two semicolons after the color: \(line(shadow))")
        // The path describes itself (its elements too, on the system); only its place is checked.
        // A path's own description follows, on several lines.
        shadow.path = UIBezierPath(rect: CGRect(x: 0, y: 0, width: 3, height: 4))
        check(line(shadow) == "UIShadowProperties(color = UIExtendedSRGBColorSpace 1 0 0 1;; opacity = 0.5; radius = 2.0; offset = (1.0, 2.0); path = <UIBezierPath: 0xADDR; <MoveTo {0, 0}>,\n <LineTo {3, 0}>,\n <LineTo {3, 4}>,\n <LineTo {0, 4}>,\n <Close>)",
              "a shadow's path is written last: \(line(shadow))")
        shadow.path = UIBezierPath()
        check(line(shadow) == "UIShadowProperties(color = UIExtendedSRGBColorSpace 1 0 0 1;; opacity = 0.5; radius = 2.0; offset = (1.0, 2.0); path = <UIBezierPath: 0xADDR;>)",
              "a shadow with an empty path: \(line(shadow))")
        shadow.path = nil
        check(line(shadow).hasSuffix("; offset = (1.0, 2.0))"), "a shadow whose path was taken away: \(line(shadow))")
    }
}
