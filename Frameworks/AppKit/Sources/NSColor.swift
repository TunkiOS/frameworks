import Foundation
import CoreGraphics

/// The color spaces a color can be in. The names are those the older API gives.
private enum Space {
    case srgb, displayP3, calibratedRGB, deviceRGB, genericGray, calibratedGray, deviceGray, deviceCMYK

    var name: String {
        switch self {
        case .srgb, .displayP3, .genericGray: return "NSCustomColorSpace"
        case .calibratedRGB: return "NSCalibratedRGBColorSpace"
        case .deviceRGB: return "NSDeviceRGBColorSpace"
        case .calibratedGray: return "NSCalibratedWhiteColorSpace"
        case .deviceGray: return "NSDeviceWhiteColorSpace"
        case .deviceCMYK: return "NSDeviceCMYKColorSpace"
        }
    }

    var isRGB: Bool { [.srgb, .displayP3, .calibratedRGB, .deviceRGB].contains(self) }
    var isGray: Bool { [.genericGray, .calibratedGray, .deviceGray].contains(self) }

    /// What a description starts with.
    var label: String {
        switch self {
        case .srgb: return "sRGB IEC61966-2.1 colorspace hdrm(1)"
        case .displayP3: return "Display P3 colorspace hdrm(1)"
        case .genericGray: return "Generic Gray Gamma 2.2 Profile colorspace"
        default: return name
        }
    }
}

/// The light-appearance values of the system colors, as sRGB bytes: red, green, blue, alpha. Measured by reading the components of each system color under the light appearance with the default blue accent on macOS 27.0.1; pinned by ColorTests.
private let catalogValues: [String: (Int, Int, Int, Int)] = [
    "windowBackgroundColor": (255, 255, 255, 255),
    "underPageBackgroundColor": (246, 246, 246, 255),
    "controlBackgroundColor": (255, 255, 255, 255),
    "controlColor": (255, 255, 255, 255),
    "controlTextColor": (0, 0, 0, 216),
    "disabledControlTextColor": (0, 0, 0, 63),
    "labelColor": (0, 0, 0, 216),
    "secondaryLabelColor": (0, 0, 0, 127),
    "tertiaryLabelColor": (0, 0, 0, 66),
    "quaternaryLabelColor": (0, 0, 0, 25),
    "quinaryLabelColor": (0, 0, 0, 12),
    "textColor": (0, 0, 0, 255),
    "textBackgroundColor": (255, 255, 255, 255),
    "textInsertionPointColor": (0, 122, 255, 255),
    "placeholderTextColor": (0, 0, 0, 127),
    "selectedTextColor": (0, 0, 0, 255),
    "selectedTextBackgroundColor": (179, 215, 255, 255),
    "selectedControlColor": (179, 215, 255, 255),
    "selectedControlTextColor": (0, 0, 0, 216),
    "selectedContentBackgroundColor": (0, 100, 225, 255),
    "unemphasizedSelectedContentBackgroundColor": (220, 220, 220, 255),
    "unemphasizedSelectedTextColor": (0, 0, 0, 255),
    "unemphasizedSelectedTextBackgroundColor": (220, 220, 220, 255),
    "alternateSelectedControlTextColor": (255, 255, 255, 255),
    "selectedMenuItemTextColor": (255, 255, 255, 255),
    "headerColor": (170, 170, 170, 255),
    "headerTextColor": (0, 0, 0, 216),
    "gridColor": (230, 230, 230, 255),
    "separatorColor": (0, 0, 0, 25),
    "linkColor": (0, 104, 218, 255),
    "shadowColor": (0, 0, 0, 255),
    "highlightColor": (255, 255, 255, 255),
    "keyboardFocusIndicatorColor": (0, 103, 244, 127),
    "windowFrameColor": (170, 170, 170, 255),
    "windowFrameTextColor": (0, 0, 0, 216),
    "scrollBarColor": (170, 170, 170, 255),
    "knobColor": (153, 153, 187, 255),
    "selectedKnobColor": (102, 102, 153, 255),
    "controlShadowColor": (0, 0, 0, 68),
    "controlDarkShadowColor": (0, 0, 0, 255),
    "controlHighlightColor": (255, 255, 255, 255),
    "controlLightHighlightColor": (255, 255, 255, 255),
    "findHighlightColor": (255, 255, 0, 255),
    "controlAccentColor": (0, 122, 255, 255),
    "systemBlueColor": (0, 136, 255, 255),
    "systemBrownColor": (172, 127, 94, 255),
    "systemGrayColor": (142, 142, 147, 255),
    "systemGreenColor": (52, 199, 89, 255),
    "systemIndigoColor": (97, 85, 245, 255),
    "systemOrangeColor": (255, 141, 40, 255),
    "systemPinkColor": (255, 45, 85, 255),
    "systemPurpleColor": (203, 48, 224, 255),
    "systemRedColor": (255, 56, 60, 255),
    "systemTealColor": (0, 195, 208, 255),
    "systemYellowColor": (255, 204, 0, 255),
    "systemMintColor": (0, 200, 179, 255),
    "systemCyanColor": (0, 192, 232, 255),
    "systemFillColor": (0, 0, 0, 25),
    "secondarySystemFillColor": (0, 0, 0, 20),
    "tertiarySystemFillColor": (0, 0, 0, 12),
    "quaternarySystemFillColor": (0, 0, 0, 7),
    "quinarySystemFillColor": (0, 0, 0, 2),
    "secondarySelectedControlColor": (220, 220, 220, 255),
    "alternateSelectedControlColor": (0, 100, 225, 255),
    "selectedMenuItemColor": (66, 119, 244, 255),
    "alternatingContentBackgroundColor": (244, 245, 245, 255),
    "controlAlternatingRowColor": (244, 245, 245, 255),
]

private enum Shared {
    nonisolated(unsafe) static var catalog: [String: NSColor] = [:]
    nonisolated(unsafe) static var standard: [String: NSColor] = [:]
}

/// Prints a number as a description does: up to six significant digits.
private func format(_ value: CGFloat) -> String { String(format: "%g", Double(value)) }

@objc @implementation
extension NSColor {
    @nonobjc private var colorSpace: Space = .genericGray
    @nonobjc private var colorComponents: [CGFloat] = [0, 1]
    @nonobjc private var cachedCGColor: CGColor?
    private var catalogName: String?
    private var catalogColorName: String?

    /// Makes opaque black in the generic gray space.
    @objc override init() { super.init() }

    private static func make(_ space: Space, _ components: [CGFloat]) -> NSColor { NSColor(space, components) }

    private static func catalog(_ name: String) -> NSColor {
        if let color = Shared.catalog[name] { return color }
        let color = NSColor()
        color.catalogName = "System"
        color.catalogColorName = name
        Shared.catalog[name] = color
        return color
    }

    private static func standard(_ name: String, _ make: () -> NSColor) -> NSColor {
        if let color = Shared.standard[name] { return color }
        let color = make()
        Shared.standard[name] = color
        return color
    }

    // MARK: Factories

    @nonobjc private convenience init(_ space: Space, _ components: [CGFloat]) {
        self.init()
        colorSpace = space
        colorComponents = components
    }

    /// An sRGB color.
    @objc(initWithSRGBRed:green:blue:alpha:) convenience init(srgbRed red: CGFloat, green: CGFloat, blue: CGFloat, alpha: CGFloat) { self.init(.srgb, [red, green, blue, alpha]) }
    @objc(colorWithSRGBRed:green:blue:alpha:) class func color(srgbRed red: CGFloat, green: CGFloat, blue: CGFloat, alpha: CGFloat) -> NSColor { NSColor(srgbRed: red, green: green, blue: blue, alpha: alpha) }
    /// An sRGB color.
    @objc(initWithRed:green:blue:alpha:) convenience init(red: CGFloat, green: CGFloat, blue: CGFloat, alpha: CGFloat) { self.init(.srgb, [red, green, blue, alpha]) }
    @objc(colorWithRed:green:blue:alpha:) class func color(red: CGFloat, green: CGFloat, blue: CGFloat, alpha: CGFloat) -> NSColor { NSColor(red: red, green: green, blue: blue, alpha: alpha) }
    /// A Display P3 color.
    @objc(initWithDisplayP3Red:green:blue:alpha:) convenience init(displayP3Red red: CGFloat, green: CGFloat, blue: CGFloat, alpha: CGFloat) { self.init(.displayP3, [red, green, blue, alpha]) }
    @objc(colorWithDisplayP3Red:green:blue:alpha:) class func color(displayP3Red red: CGFloat, green: CGFloat, blue: CGFloat, alpha: CGFloat) -> NSColor { NSColor(displayP3Red: red, green: green, blue: blue, alpha: alpha) }
    /// A calibrated RGB color.
    @objc(initWithCalibratedRed:green:blue:alpha:) convenience init(calibratedRed red: CGFloat, green: CGFloat, blue: CGFloat, alpha: CGFloat) { self.init(.calibratedRGB, [red, green, blue, alpha]) }
    @objc(colorWithCalibratedRed:green:blue:alpha:) class func color(calibratedRed red: CGFloat, green: CGFloat, blue: CGFloat, alpha: CGFloat) -> NSColor { NSColor(calibratedRed: red, green: green, blue: blue, alpha: alpha) }
    /// A device RGB color.
    @objc(initWithDeviceRed:green:blue:alpha:) convenience init(deviceRed red: CGFloat, green: CGFloat, blue: CGFloat, alpha: CGFloat) { self.init(.deviceRGB, [red, green, blue, alpha]) }
    @objc(colorWithDeviceRed:green:blue:alpha:) class func color(deviceRed red: CGFloat, green: CGFloat, blue: CGFloat, alpha: CGFloat) -> NSColor { NSColor(deviceRed: red, green: green, blue: blue, alpha: alpha) }
    /// A generic gamma 2.2 gray.
    @objc(initWithGenericGamma22White:alpha:) convenience init(genericGamma22White white: CGFloat, alpha: CGFloat) { self.init(.genericGray, [white, alpha]) }
    @objc(colorWithGenericGamma22White:alpha:) class func color(genericGamma22White white: CGFloat, alpha: CGFloat) -> NSColor { NSColor(genericGamma22White: white, alpha: alpha) }
    /// A generic gamma 2.2 gray.
    @objc(initWithWhite:alpha:) convenience init(white: CGFloat, alpha: CGFloat) { self.init(.genericGray, [white, alpha]) }
    @objc(colorWithWhite:alpha:) class func color(white: CGFloat, alpha: CGFloat) -> NSColor { NSColor(white: white, alpha: alpha) }
    /// A calibrated gray.
    @objc(initWithCalibratedWhite:alpha:) convenience init(calibratedWhite white: CGFloat, alpha: CGFloat) { self.init(.calibratedGray, [white, alpha]) }
    @objc(colorWithCalibratedWhite:alpha:) class func color(calibratedWhite white: CGFloat, alpha: CGFloat) -> NSColor { NSColor(calibratedWhite: white, alpha: alpha) }
    /// A device gray.
    @objc(initWithDeviceWhite:alpha:) convenience init(deviceWhite white: CGFloat, alpha: CGFloat) { self.init(.deviceGray, [white, alpha]) }
    @objc(colorWithDeviceWhite:alpha:) class func color(deviceWhite white: CGFloat, alpha: CGFloat) -> NSColor { NSColor(deviceWhite: white, alpha: alpha) }

    /// The red, green and blue of a hue, saturation and brightness.
    private static func rgb(hue: CGFloat, saturation: CGFloat, brightness: CGFloat) -> [CGFloat] {
        if saturation <= 0 { return [brightness, brightness, brightness] }
        let h = (hue - hue.rounded(.down)) * 6
        let sector = Int(h.rounded(.down)) % 6
        let f = h - h.rounded(.down)
        let p = brightness * (1 - saturation)
        let q = brightness * (1 - saturation * f)
        let t = brightness * (1 - saturation * (1 - f))
        switch sector {
        case 0: return [brightness, t, p]
        case 1: return [q, brightness, p]
        case 2: return [p, brightness, t]
        case 3: return [p, q, brightness]
        case 4: return [t, p, brightness]
        default: return [brightness, p, q]
        }
    }
    /// An sRGB color from hue, saturation and brightness.
    @objc(initWithHue:saturation:brightness:alpha:) convenience init(hue: CGFloat, saturation: CGFloat, brightness: CGFloat, alpha: CGFloat) { self.init(.srgb, NSColor.rgb(hue: hue, saturation: saturation, brightness: brightness) + [alpha]) }
    @objc(colorWithHue:saturation:brightness:alpha:) class func color(hue: CGFloat, saturation: CGFloat, brightness: CGFloat, alpha: CGFloat) -> NSColor { NSColor(hue: hue, saturation: saturation, brightness: brightness, alpha: alpha) }
    /// A calibrated color from hue, saturation and brightness.
    @objc(initWithCalibratedHue:saturation:brightness:alpha:) convenience init(calibratedHue hue: CGFloat, saturation: CGFloat, brightness: CGFloat, alpha: CGFloat) { self.init(.calibratedRGB, NSColor.rgb(hue: hue, saturation: saturation, brightness: brightness) + [alpha]) }
    @objc(colorWithCalibratedHue:saturation:brightness:alpha:) class func color(calibratedHue hue: CGFloat, saturation: CGFloat, brightness: CGFloat, alpha: CGFloat) -> NSColor { NSColor(calibratedHue: hue, saturation: saturation, brightness: brightness, alpha: alpha) }
    /// A device color from hue, saturation and brightness.
    @objc(initWithDeviceHue:saturation:brightness:alpha:) convenience init(deviceHue hue: CGFloat, saturation: CGFloat, brightness: CGFloat, alpha: CGFloat) { self.init(.deviceRGB, NSColor.rgb(hue: hue, saturation: saturation, brightness: brightness) + [alpha]) }
    @objc(colorWithDeviceHue:saturation:brightness:alpha:) class func color(deviceHue hue: CGFloat, saturation: CGFloat, brightness: CGFloat, alpha: CGFloat) -> NSColor { NSColor(deviceHue: hue, saturation: saturation, brightness: brightness, alpha: alpha) }
    /// A device CMYK color.
    @objc(initWithDeviceCyan:magenta:yellow:black:alpha:) convenience init(deviceCyan cyan: CGFloat, magenta: CGFloat, yellow: CGFloat, black: CGFloat, alpha: CGFloat) { self.init(.deviceCMYK, [cyan, magenta, yellow, black, alpha]) }
    @objc(colorWithDeviceCyan:magenta:yellow:black:alpha:) class func color(deviceCyan cyan: CGFloat, magenta: CGFloat, yellow: CGFloat, black: CGFloat, alpha: CGFloat) -> NSColor { NSColor(deviceCyan: cyan, magenta: magenta, yellow: yellow, black: black, alpha: alpha) }

    /// The system color with the name, the shared one.
    @objc(colorWithCatalogName:colorName:) class func color(catalogName listName: String, colorName: String) -> NSColor? {
        guard listName == "System", catalogValues[colorName] != nil else { return nil }
        return catalog(colorName)
    }

    /// The system color with the name; a new object for the same catalog entry, equal to the shared one.
    @objc(initWithCatalogName:colorName:) convenience init?(catalogName listName: String, colorName: String) {
        guard listName == "System", catalogValues[colorName] != nil else { return nil }
        self.init()
        catalogName = "System"
        catalogColorName = colorName
    }

    // MARK: Standard colors

    /// Black.
    @objc(blackColor) class var black: NSColor { standard("black") { make(.genericGray, [0, 1]) } }
    /// Dark gray.
    @objc(darkGrayColor) class var darkGray: NSColor { standard("darkGray") { make(.genericGray, [1.0 / 3.0, 1]) } }
    /// Light gray.
    @objc(lightGrayColor) class var lightGray: NSColor { standard("lightGray") { make(.genericGray, [2.0 / 3.0, 1]) } }
    /// White.
    @objc(whiteColor) class var white: NSColor { standard("white") { make(.genericGray, [1, 1]) } }
    /// Gray.
    @objc(grayColor) class var gray: NSColor { standard("gray") { make(.genericGray, [0.5, 1]) } }
    /// Red.
    @objc(redColor) class var red: NSColor { standard("red") { make(.srgb, [1, 0, 0, 1]) } }
    /// Green.
    @objc(greenColor) class var green: NSColor { standard("green") { make(.srgb, [0, 1, 0, 1]) } }
    /// Blue.
    @objc(blueColor) class var blue: NSColor { standard("blue") { make(.srgb, [0, 0, 1, 1]) } }
    /// Cyan.
    @objc(cyanColor) class var cyan: NSColor { standard("cyan") { make(.srgb, [0, 1, 1, 1]) } }
    /// Yellow.
    @objc(yellowColor) class var yellow: NSColor { standard("yellow") { make(.srgb, [1, 1, 0, 1]) } }
    /// Magenta.
    @objc(magentaColor) class var magenta: NSColor { standard("magenta") { make(.srgb, [1, 0, 1, 1]) } }
    /// Orange.
    @objc(orangeColor) class var orange: NSColor { standard("orange") { make(.srgb, [1, 0.5, 0, 1]) } }
    /// Purple.
    @objc(purpleColor) class var purple: NSColor { standard("purple") { make(.srgb, [0.5, 0, 0.5, 1]) } }
    /// Brown.
    @objc(brownColor) class var brown: NSColor { standard("brown") { make(.srgb, [0.6, 0.4, 0.2, 1]) } }
    /// Clear.
    @objc(clearColor) class var clear: NSColor { standard("clear") { make(.genericGray, [0, 0]) } }

    // MARK: System colors

    /// The background of a window.
    @objc(windowBackgroundColor) class var windowBackgroundColor: NSColor { catalog("windowBackgroundColor") }
    /// The background behind a page of content, as in a document viewer.
    @objc(underPageBackgroundColor) class var underPageBackgroundColor: NSColor { catalog("underPageBackgroundColor") }
    /// The background of content areas such as scroll views and tables.
    @objc(controlBackgroundColor) class var controlBackgroundColor: NSColor { catalog("controlBackgroundColor") }
    /// The face of a control such as a button.
    @objc(controlColor) class var controlColor: NSColor { catalog("controlColor") }
    /// The text on a control.
    @objc(controlTextColor) class var controlTextColor: NSColor { catalog("controlTextColor") }
    /// The text on a disabled control.
    @objc(disabledControlTextColor) class var disabledControlTextColor: NSColor { catalog("disabledControlTextColor") }
    /// The primary text of a label.
    @objc(labelColor) class var labelColor: NSColor { catalog("labelColor") }
    /// Text that is less important than a primary label.
    @objc(secondaryLabelColor) class var secondaryLabelColor: NSColor { catalog("secondaryLabelColor") }
    /// Text that is less important than a secondary label.
    @objc(tertiaryLabelColor) class var tertiaryLabelColor: NSColor { catalog("tertiaryLabelColor") }
    /// Text that is the least important, such as a disabled label.
    @objc(quaternaryLabelColor) class var quaternaryLabelColor: NSColor { catalog("quaternaryLabelColor") }
    /// A label color fainter than the quaternary one.
    @objc(quinaryLabelColor) class var quinaryLabel: NSColor { catalog("quinaryLabelColor") }
    /// The text of a document.
    @objc(textColor) class var textColor: NSColor { catalog("textColor") }
    /// The background of document text.
    @objc(textBackgroundColor) class var textBackgroundColor: NSColor { catalog("textBackgroundColor") }
    /// The blinking insertion point in text.
    @objc(textInsertionPointColor) class var textInsertionPointColor: NSColor { catalog("textInsertionPointColor") }
    /// The hint text shown in an empty field.
    @objc(placeholderTextColor) class var placeholderTextColor: NSColor { catalog("placeholderTextColor") }
    /// Selected document text.
    @objc(selectedTextColor) class var selectedTextColor: NSColor { catalog("selectedTextColor") }
    /// The background of selected document text.
    @objc(selectedTextBackgroundColor) class var selectedTextBackgroundColor: NSColor { catalog("selectedTextBackgroundColor") }
    /// The face of a selected control.
    @objc(selectedControlColor) class var selectedControlColor: NSColor { catalog("selectedControlColor") }
    /// The text on a selected control.
    @objc(selectedControlTextColor) class var selectedControlTextColor: NSColor { catalog("selectedControlTextColor") }
    /// The background of selected content such as a table row.
    @objc(selectedContentBackgroundColor) class var selectedContentBackgroundColor: NSColor { catalog("selectedContentBackgroundColor") }
    /// The background of selected content in a window that is not key.
    @objc(unemphasizedSelectedContentBackgroundColor) class var unemphasizedSelectedContentBackgroundColor: NSColor { catalog("unemphasizedSelectedContentBackgroundColor") }
    /// Selected text in a window that is not key.
    @objc(unemphasizedSelectedTextColor) class var unemphasizedSelectedTextColor: NSColor { catalog("unemphasizedSelectedTextColor") }
    /// The background of selected text in a window that is not key.
    @objc(unemphasizedSelectedTextBackgroundColor) class var unemphasizedSelectedTextBackgroundColor: NSColor { catalog("unemphasizedSelectedTextBackgroundColor") }
    /// Text on emphasized selected content.
    @objc(alternateSelectedControlTextColor) class var alternateSelectedControlTextColor: NSColor { catalog("alternateSelectedControlTextColor") }
    /// The text of the highlighted menu item.
    @objc(selectedMenuItemTextColor) class var selectedMenuItemTextColor: NSColor { catalog("selectedMenuItemTextColor") }
    /// The background of a table header cell.
    @objc(headerColor) class var headerColor: NSColor { catalog("headerColor") }
    /// The text of a table header cell.
    @objc(headerTextColor) class var headerTextColor: NSColor { catalog("headerTextColor") }
    /// The lines of a grid in a control.
    @objc(gridColor) class var gridColor: NSColor { catalog("gridColor") }
    /// A line that separates content.
    @objc(separatorColor) class var separatorColor: NSColor { catalog("separatorColor") }
    /// The text of a link.
    @objc(linkColor) class var linkColor: NSColor { catalog("linkColor") }
    /// The color shadows tend toward.
    @objc(shadowColor) class var shadowColor: NSColor { catalog("shadowColor") }
    /// The color highlights tend toward.
    @objc(highlightColor) class var highlightColor: NSColor { catalog("highlightColor") }
    /// The ring around the control that has keyboard focus.
    @objc(keyboardFocusIndicatorColor) class var keyboardFocusIndicatorColor: NSColor { catalog("keyboardFocusIndicatorColor") }
    /// The frame of a window.
    @objc(windowFrameColor) class var windowFrameColor: NSColor { catalog("windowFrameColor") }
    /// Text on the frame of a window.
    @objc(windowFrameTextColor) class var windowFrameTextColor: NSColor { catalog("windowFrameTextColor") }
    /// The track of a scroll bar.
    @objc(scrollBarColor) class var scrollBarColor: NSColor { catalog("scrollBarColor") }
    /// The knob of a scroll bar or slider.
    @objc(knobColor) class var knobColor: NSColor { catalog("knobColor") }
    /// The knob of a scroll bar or slider while it is selected.
    @objc(selectedKnobColor) class var selectedKnobColor: NSColor { catalog("selectedKnobColor") }
    /// The shadow of a control.
    @objc(controlShadowColor) class var controlShadowColor: NSColor { catalog("controlShadowColor") }
    /// The darkest shadow of a control.
    @objc(controlDarkShadowColor) class var controlDarkShadowColor: NSColor { catalog("controlDarkShadowColor") }
    /// The highlight of a control.
    @objc(controlHighlightColor) class var controlHighlightColor: NSColor { catalog("controlHighlightColor") }
    /// The lightest highlight of a control.
    @objc(controlLightHighlightColor) class var controlLightHighlightColor: NSColor { catalog("controlLightHighlightColor") }
    /// The highlight of a find result.
    @objc(findHighlightColor) class var findHighlightColor: NSColor { catalog("findHighlightColor") }
    /// The accent color the user picked for controls.
    @objc(controlAccentColor) class var controlAccentColor: NSColor { catalog("controlAccentColor") }
    /// The system blue.
    @objc(systemBlueColor) class var systemBlue: NSColor { catalog("systemBlueColor") }
    /// The system brown.
    @objc(systemBrownColor) class var systemBrown: NSColor { catalog("systemBrownColor") }
    /// The system gray.
    @objc(systemGrayColor) class var systemGray: NSColor { catalog("systemGrayColor") }
    /// The system green.
    @objc(systemGreenColor) class var systemGreen: NSColor { catalog("systemGreenColor") }
    /// The system indigo.
    @objc(systemIndigoColor) class var systemIndigo: NSColor { catalog("systemIndigoColor") }
    /// The system orange.
    @objc(systemOrangeColor) class var systemOrange: NSColor { catalog("systemOrangeColor") }
    /// The system pink.
    @objc(systemPinkColor) class var systemPink: NSColor { catalog("systemPinkColor") }
    /// The system purple.
    @objc(systemPurpleColor) class var systemPurple: NSColor { catalog("systemPurpleColor") }
    /// The system red.
    @objc(systemRedColor) class var systemRed: NSColor { catalog("systemRedColor") }
    /// The system teal.
    @objc(systemTealColor) class var systemTeal: NSColor { catalog("systemTealColor") }
    /// The system yellow.
    @objc(systemYellowColor) class var systemYellow: NSColor { catalog("systemYellowColor") }
    /// The system mint.
    @objc(systemMintColor) class var systemMint: NSColor { catalog("systemMintColor") }
    /// The system cyan.
    @objc(systemCyanColor) class var systemCyan: NSColor { catalog("systemCyanColor") }
    /// The fill of a thin shape such as a slider track.
    @objc(systemFillColor) class var systemFill: NSColor { catalog("systemFillColor") }
    /// The fill of a medium-sized shape such as a switch.
    @objc(secondarySystemFillColor) class var secondarySystemFill: NSColor { catalog("secondarySystemFillColor") }
    /// The fill of a large shape such as an input field.
    @objc(tertiarySystemFillColor) class var tertiarySystemFill: NSColor { catalog("tertiarySystemFillColor") }
    /// The fill of a large area such as an expanded cell.
    @objc(quaternarySystemFillColor) class var quaternarySystemFill: NSColor { catalog("quaternarySystemFillColor") }
    /// The faintest fill, for the largest areas.
    @objc(quinarySystemFillColor) class var quinarySystemFill: NSColor { catalog("quinarySystemFillColor") }
    /// The face of a selected control in a window that is not key.
    @objc(secondarySelectedControlColor) class var secondarySelectedControlColor: NSColor { catalog("secondarySelectedControlColor") }
    /// The face of emphasized selected content.
    @objc(alternateSelectedControlColor) class var alternateSelectedControlColor: NSColor { catalog("alternateSelectedControlColor") }
    /// The highlight behind the selected menu item.
    @objc(selectedMenuItemColor) class var selectedMenuItemColor: NSColor { catalog("selectedMenuItemColor") }

    /// The two alternating row colors.
    @objc class var alternatingContentBackgroundColors: [NSColor] { [controlBackgroundColor, catalog("alternatingContentBackgroundColor")] }
    /// The two alternating row colors, by the older name.
    @objc class var controlAlternatingRowBackgroundColors: [NSColor] { [controlBackgroundColor, catalog("controlAlternatingRowColor")] }

    // MARK: Reading a color

    /// The value of a catalog color in light-appearance sRGB, as components.
    private final var resolved: (space: Space, components: [CGFloat]) {
        if let name = catalogColorName, let bytes = catalogValues[name] {
            return (.srgb, [CGFloat(bytes.0) / 255, CGFloat(bytes.1) / 255, CGFloat(bytes.2) / 255, CGFloat(bytes.3) / 255])
        }
        return (colorSpace, colorComponents)
    }

    /// The kind of description.
    @objc var type: NSColor.ColorType { catalogColorName == nil ? .componentBased : .catalog }

    /// A color with components, or nil for the other kinds.
    @objc(colorUsingType:) func usingType(_ type: NSColor.ColorType) -> NSColor? {
        switch type {
        case .componentBased:
            if catalogColorName == nil { return self }
            let value = resolved
            return NSColor.make(value.space, value.components)
        case .catalog:
            return catalogColorName == nil ? nil : self
        default:
            return nil
        }
    }

    /// The name of the color space.
    @objc var colorSpaceName: NSColorSpaceName { NSColorSpaceName(rawValue: catalogColorName == nil ? colorSpace.name : "NSNamedColorSpace") }
    /// The catalog of a catalog color.
    @objc var catalogNameComponent: String? { catalogName }
    /// The name of a catalog color.
    @objc var colorNameComponent: String? { catalogColorName }

    /// The count of components.
    @objc var numberOfComponents: Int { catalogColorName == nil ? colorComponents.count : 0 }
    /// Copies the components out.
    @objc(getComponents:) func getComponents(_ components: UnsafeMutablePointer<CGFloat>) {
        for (index, value) in colorComponents.enumerated() where catalogColorName == nil { components[index] = value }
    }
    /// The alpha.
    @objc var alphaComponent: CGFloat { resolved.components.last ?? 1 }

    private func rgbValue(_ index: Int) -> CGFloat {
        let value = resolved
        return value.space.isRGB ? value.components[index] : 0
    }
    /// Red.
    @objc var redComponent: CGFloat { rgbValue(0) }
    /// Green.
    @objc var greenComponent: CGFloat { rgbValue(1) }
    /// Blue.
    @objc var blueComponent: CGFloat { rgbValue(2) }
    /// Reads red, green, blue and alpha.
    @objc(getRed:green:blue:alpha:) func getRed(_ red: UnsafeMutablePointer<CGFloat>?, green: UnsafeMutablePointer<CGFloat>?, blue: UnsafeMutablePointer<CGFloat>?, alpha: UnsafeMutablePointer<CGFloat>?) {
        red?.pointee = redComponent; green?.pointee = greenComponent; blue?.pointee = blueComponent; alpha?.pointee = alphaComponent
    }

    /// Hue, saturation and brightness of the RGB components.
    private final var hsb: (CGFloat, CGFloat, CGFloat) {
        let r = redComponent, g = greenComponent, b = blueComponent
        let high = max(r, g, b), low = min(r, g, b), delta = high - low
        let brightness = high
        guard high > 0, delta > 0 else { return (0, 0, brightness) }
        var hue: CGFloat
        if r == high { hue = (g - b) / delta } else if g == high { hue = 2 + (b - r) / delta } else { hue = 4 + (r - g) / delta }
        hue /= 6
        // QUIRK: a pure red has hue 1, not 0: a computed hue of 0 or less, with color present, gets 1 added. Observed with hueComponent of red and of other colors on macOS 27.0.1; pinned by ColorTests.
        if hue <= 0 { hue += 1 }
        return (hue, delta / high, brightness)
    }
    /// Hue.
    @objc var hueComponent: CGFloat { hsb.0 }
    /// Saturation.
    @objc var saturationComponent: CGFloat { hsb.1 }
    /// Brightness.
    @objc var brightnessComponent: CGFloat { hsb.2 }
    /// Reads hue, saturation, brightness and alpha.
    @objc(getHue:saturation:brightness:alpha:) func getHue(_ hue: UnsafeMutablePointer<CGFloat>?, saturation: UnsafeMutablePointer<CGFloat>?, brightness: UnsafeMutablePointer<CGFloat>?, alpha: UnsafeMutablePointer<CGFloat>?) {
        let value = hsb
        hue?.pointee = value.0; saturation?.pointee = value.1; brightness?.pointee = value.2; alpha?.pointee = alphaComponent
    }

    /// The gray level.
    @objc var whiteComponent: CGFloat { resolved.space.isGray ? resolved.components[0] : 0 }
    /// Reads the gray level and alpha.
    @objc(getWhite:alpha:) func getWhite(_ white: UnsafeMutablePointer<CGFloat>?, alpha: UnsafeMutablePointer<CGFloat>?) {
        white?.pointee = whiteComponent; alpha?.pointee = alphaComponent
    }

    private func cmykValue(_ index: Int) -> CGFloat { resolved.space == .deviceCMYK ? resolved.components[index] : 0 }
    /// Cyan.
    @objc var cyanComponent: CGFloat { cmykValue(0) }
    /// Magenta.
    @objc var magentaComponent: CGFloat { cmykValue(1) }
    /// Yellow.
    @objc var yellowComponent: CGFloat { cmykValue(2) }
    /// Black.
    @objc var blackComponent: CGFloat { cmykValue(3) }
    /// Reads the CMYK components and alpha.
    @objc(getCyan:magenta:yellow:black:alpha:) func getCyan(_ cyan: UnsafeMutablePointer<CGFloat>?, magenta: UnsafeMutablePointer<CGFloat>?, yellow: UnsafeMutablePointer<CGFloat>?, black: UnsafeMutablePointer<CGFloat>?, alpha: UnsafeMutablePointer<CGFloat>?) {
        cyan?.pointee = cyanComponent; magenta?.pointee = magentaComponent; yellow?.pointee = yellowComponent; black?.pointee = blackComponent; alpha?.pointee = alphaComponent
    }

    /// The same color with another alpha.
    @objc(colorWithAlphaComponent:) func withAlphaComponent(_ alpha: CGFloat) -> NSColor {
        let value = resolved
        var components = value.components
        components[components.count - 1] = alpha
        return NSColor.make(value.space, components)
    }

    // MARK: Setting

    /// Sets the fill and stroke of the current context.
    @objc func set() { setFill(); setStroke() }
    /// Sets the fill of the current context.
    @objc func setFill() { NSGraphicsContext.current?._compatSetFill(self) }
    /// Sets the stroke of the current context.
    @objc func setStroke() { NSGraphicsContext.current?._compatSetStroke(self) }

    /// Fills the rectangle with the color, and the upper left half of it with the color made opaque, so the transparency shows against a solid half.
    /// QUIRK: a color with an alpha below 1 is drawn as the color over the rectangle and then the opaque color over the triangle with corners at the minimum x and y, the minimum x and maximum y, and the maximum x and y of the rectangle; observed on macOS 27.0.1 by drawing half transparent red, red and clear swatches over white, pinned by DrawingTests.
    @objc(drawSwatchInRect:) func drawSwatch(in rect: NSRect) {
        guard let context = NSGraphicsContext.current else { return }
        let cg = context.cgContext
        cg.saveGState()
        cg.setFillColor(cgColor)
        cg.fill(rect)
        if alphaComponent < 1 {
            cg.beginPath()
            cg.move(to: CGPoint(x: rect.minX, y: rect.minY))
            cg.addLine(to: CGPoint(x: rect.minX, y: rect.maxY))
            cg.addLine(to: CGPoint(x: rect.maxX, y: rect.maxY))
            cg.closePath()
            cg.setFillColor(withAlphaComponent(1).cgColor)
            cg.fillPath()
        }
        cg.restoreGState()
    }

    // MARK: CoreGraphics

    /// The color as CoreGraphics has it, in the color space of the matching name.
    @objc(CGColor) var cgColor: CGColor {
        @objc(CGColor) get {
            if let cachedCGColor { return cachedCGColor }
            let value = resolved
            let space: CGColorSpace
            switch value.space {
            case .srgb: space = CGColorSpace(name: CGColorSpace.sRGB)!
            case .displayP3: space = CGColorSpace(name: CGColorSpace.displayP3)!
            case .calibratedRGB: space = CGColorSpace(name: "kCGColorSpaceGenericRGB" as CFString) ?? CGColorSpace(name: CGColorSpace.sRGB)!
            case .deviceRGB: space = CGColorSpaceCreateDeviceRGB()
            case .genericGray: space = CGColorSpace(name: CGColorSpace.genericGrayGamma2_2)!
            case .calibratedGray: space = CGColorSpace(name: CGColorSpace.genericGray)!
            case .deviceGray: space = CGColorSpaceCreateDeviceGray()
            case .deviceCMYK: space = CGColorSpaceCreateDeviceCMYK()
            }
            let color = CGColor(colorSpace: space, components: value.components) ?? CGColor(gray: 0, alpha: 1)
            cachedCGColor = color
            return color
        }
    }

    /// A color made from a CoreGraphics color.
    @objc(colorWithCGColor:) class func color(cgColor: CGColor) -> NSColor? { NSColor(cgColor: cgColor) }

    /// A color in the space the CoreGraphics color is in, when that is one this class has: its own space for RGB and gray ones, and sRGB, converted, for any other RGB-like one.
    @objc(initWithCGColor:) convenience init?(cgColor: CGColor) {
        var color = cgColor
        var found: Space?
        func space(of color: CGColor) -> Space? {
            guard let colorSpace = color.colorSpace, let name = colorSpace.name as String? else { return nil }
            switch name {
            case CGColorSpace.sRGB as String: return .srgb
            case CGColorSpace.displayP3 as String: return .displayP3
            case "kCGColorSpaceGenericRGB": return .calibratedRGB
            case CGColorSpace.genericGrayGamma2_2 as String: return .genericGray
            case CGColorSpace.genericGray as String: return .calibratedGray
            default:
                switch colorSpace.model {
                case .rgb where name == "kCGColorSpaceDeviceRGB": return .deviceRGB
                case .monochrome where name == "kCGColorSpaceDeviceGray": return .deviceGray
                case .cmyk where name == "kCGColorSpaceDeviceCMYK": return .deviceCMYK
                default: return nil
                }
            }
        }
        found = space(of: color)
        if found == nil {
            guard let srgb = CGColorSpace(name: CGColorSpace.sRGB), color.colorSpace?.model == .rgb || color.colorSpace?.model == .monochrome,
                  let converted = color.converted(to: srgb, intent: .defaultIntent, options: nil) else { return nil }
            color = converted
            found = .srgb
        }
        guard let kind = found, let components = color.components else { return nil }
        self.init(kind, Array(components))
    }

    // MARK: Identity

    /// Colors are values; a copy is the same object, as the shared ones are.
    @objc(copyWithZone:) func copy(with zone: NSZone?) -> Any { self }

    /// Equal when of the same kind in the same space with equal components, or the same catalog name.
    /// QUIRK: calibrated and device RGB colors with the same numbers are not equal, and a catalog color is never equal to a component color; observed with isEqual: on macOS 27.0.1, pinned by ColorTests.
    @objc public override func isEqual(_ object: Any?) -> Bool {
        guard let other = object as? NSColor else { return false }
        if other === self { return true }
        if catalogColorName != nil || other.catalogColorName != nil {
            return catalogName == other.catalogName && catalogColorName == other.catalogColorName
        }
        return colorSpace == other.colorSpace && colorComponents == other.colorComponents
    }

    /// A hash equal for equal colors.
    @objc public override var hash: Int {
        var hasher = Hasher()
        hasher.combine(catalogColorName)
        if catalogColorName == nil {
            hasher.combine(colorSpace.name)
            for value in colorComponents { hasher.combine(value) }
        }
        return hasher.finalize()
    }

    /// The space or catalog, then the components.
    @objc public override var description: String {
        if let name = catalogColorName { return "Catalog color: \(catalogName ?? "System") \(name)" }
        return ([colorSpace.label] + colorComponents.map(format)).joined(separator: " ")
    }
}
