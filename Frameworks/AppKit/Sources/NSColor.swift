import AppKitPrivate
#if os(macOS)
import CoreGraphics
import Foundation
import CoreImage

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

private enum Shared {
    nonisolated(unsafe) static var catalog: [String: NSColor] = [:]
    nonisolated(unsafe) static var standard: [String: NSColor] = [:]
    nonisolated(unsafe) static var ignoresAlpha = false
}

/// Prints a number as a description does: up to six significant digits.
private func format(_ value: CGFloat) -> String { String(format: "%g", Double(value)) }

@objc @implementation
extension NSColor {
    @nonobjc private var componentSpace: Space = .genericGray
    @nonobjc private var explicitColorSpace: NSColorSpace?
    @nonobjc private var colorComponents: [CGFloat] = [0, 1]
    private var catalogName: String?
    private var catalogColorName: String?
    @nonobjc private var dynamicProvider: ((NSAppearance) -> NSColor)?
    @nonobjc private var headroom: CGFloat = 1
    /// The image a pattern color tiles.
    @nonobjc private var pattern: NSImage?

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
        componentSpace = space
        colorComponents = components
    }

    @nonobjc private static func componentKind(_ space: NSColorSpace) -> Space {
        switch space.colorSpaceModel {
        case .gray: return .genericGray
        case .cmyk: return .deviceCMYK
        default: return .srgb
        }
    }

    /// Creates a color in an explicit component color space.
    @nonobjc public convenience init(colorSpace space: NSColorSpace, components: UnsafePointer<CGFloat>, count: Int) {
        guard count == space.numberOfColorComponents + 1, count > 1 else {
            NSException(name: .invalidArgumentException, reason: "Component count does not match the color space", userInfo: nil).raise()
            self.init()
            return
        }
        self.init(Self.componentKind(space), Array(UnsafeBufferPointer(start: components, count: count)))
        explicitColorSpace = space
    }

    @objc(colorWithColorSpace:components:count:) class func color(colorSpace space: NSColorSpace, components: UnsafePointer<CGFloat>, count: Int) -> NSColor {
        NSColor(colorSpace: space, components: components, count: count)
    }

    /// Creates an HSB color in the given RGB color space.
    @nonobjc public convenience init(colorSpace space: NSColorSpace, hue: CGFloat, saturation: CGFloat, brightness: CGFloat, alpha: CGFloat) {
        guard space.colorSpaceModel == .rgb else {
            NSException(name: .invalidArgumentException, reason: "An RGB color space is required", userInfo: nil).raise()
            self.init()
            return
        }
        let rgb = AppKitPrivate.rgb(hue: hue, saturation: saturation, brightness: brightness)
        self.init(Self.componentKind(space), rgb + [alpha])
        explicitColorSpace = space
    }

    @objc(colorWithColorSpace:hue:saturation:brightness:alpha:) class func color(colorSpace space: NSColorSpace, hue: CGFloat, saturation: CGFloat, brightness: CGFloat, alpha: CGFloat) -> NSColor {
        NSColor(colorSpace: space, hue: hue, saturation: saturation, brightness: brightness, alpha: alpha)
    }

    /// Wraps a Core Graphics color in an AppKit color.
    @nonobjc public convenience init?(cgColor: CGColor) {
        guard let cgSpace = cgColor.colorSpace, let space = NSColorSpace(cgColorSpace: cgSpace),
              let components = cgColor.components else { return nil }
        self.init(Self.componentKind(space), components)
        explicitColorSpace = space
        if #available(macOS 26.0, *) { headroom = max(1, CGFloat(cgColor.contentHeadroom)) }
    }

    @objc(colorWithCGColor:) class func color(cgColor: CGColor) -> NSColor? { NSColor(cgColor: cgColor) }

    /// An sRGB color.
    @objc(initWithSRGBRed:green:blue:alpha:) convenience init(srgbRed red: CGFloat, green: CGFloat, blue: CGFloat, alpha: CGFloat) { self.init(.srgb, [red, green, blue, alpha]) }
    @objc(colorWithSRGBRed:green:blue:alpha:) class func color(srgbRed red: CGFloat, green: CGFloat, blue: CGFloat, alpha: CGFloat) -> NSColor { NSColor(srgbRed: red, green: green, blue: blue, alpha: alpha) }
    /// An sRGB color.
    @objc(initWithRed:green:blue:alpha:) convenience init(red: CGFloat, green: CGFloat, blue: CGFloat, alpha: CGFloat) {
        self.init(.srgb, [red, green, blue, alpha])
        if [red, green, blue].contains(where: { $0 < 0 || $0 > 1 }) { explicitColorSpace = .extendedSRGB }
    }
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
    @objc(initWithWhite:alpha:) convenience init(white: CGFloat, alpha: CGFloat) {
        self.init(.genericGray, [white, alpha])
        if white < 0 || white > 1 { explicitColorSpace = .extendedGenericGamma22Gray }
    }
    @objc(colorWithWhite:alpha:) class func color(white: CGFloat, alpha: CGFloat) -> NSColor { NSColor(white: white, alpha: alpha) }
    /// A calibrated gray.
    @objc(initWithCalibratedWhite:alpha:) convenience init(calibratedWhite white: CGFloat, alpha: CGFloat) { self.init(.calibratedGray, [white, alpha]) }
    @objc(colorWithCalibratedWhite:alpha:) class func color(calibratedWhite white: CGFloat, alpha: CGFloat) -> NSColor { NSColor(calibratedWhite: white, alpha: alpha) }
    /// A device gray.
    @objc(initWithDeviceWhite:alpha:) convenience init(deviceWhite white: CGFloat, alpha: CGFloat) { self.init(.deviceGray, [white, alpha]) }
    @objc(colorWithDeviceWhite:alpha:) class func color(deviceWhite white: CGFloat, alpha: CGFloat) -> NSColor { NSColor(deviceWhite: white, alpha: alpha) }

    /// An sRGB color from hue, saturation and brightness.
    @objc(initWithHue:saturation:brightness:alpha:) convenience init(hue: CGFloat, saturation: CGFloat, brightness: CGFloat, alpha: CGFloat) { self.init(.srgb, AppKitPrivate.rgb(hue: hue, saturation: saturation, brightness: brightness) + [alpha]) }
    @objc(colorWithHue:saturation:brightness:alpha:) class func color(hue: CGFloat, saturation: CGFloat, brightness: CGFloat, alpha: CGFloat) -> NSColor { NSColor(hue: hue, saturation: saturation, brightness: brightness, alpha: alpha) }
    /// A calibrated color from hue, saturation and brightness.
    @objc(initWithCalibratedHue:saturation:brightness:alpha:) convenience init(calibratedHue hue: CGFloat, saturation: CGFloat, brightness: CGFloat, alpha: CGFloat) { self.init(.calibratedRGB, AppKitPrivate.rgb(hue: hue, saturation: saturation, brightness: brightness) + [alpha]) }
    @objc(colorWithCalibratedHue:saturation:brightness:alpha:) class func color(calibratedHue hue: CGFloat, saturation: CGFloat, brightness: CGFloat, alpha: CGFloat) -> NSColor { NSColor(calibratedHue: hue, saturation: saturation, brightness: brightness, alpha: alpha) }
    /// A device color from hue, saturation and brightness.
    @objc(initWithDeviceHue:saturation:brightness:alpha:) convenience init(deviceHue hue: CGFloat, saturation: CGFloat, brightness: CGFloat, alpha: CGFloat) { self.init(.deviceRGB, AppKitPrivate.rgb(hue: hue, saturation: saturation, brightness: brightness) + [alpha]) }
    @objc(colorWithDeviceHue:saturation:brightness:alpha:) class func color(deviceHue hue: CGFloat, saturation: CGFloat, brightness: CGFloat, alpha: CGFloat) -> NSColor { NSColor(deviceHue: hue, saturation: saturation, brightness: brightness, alpha: alpha) }
    /// A device CMYK color.
    @objc(initWithDeviceCyan:magenta:yellow:black:alpha:) convenience init(deviceCyan cyan: CGFloat, magenta: CGFloat, yellow: CGFloat, black: CGFloat, alpha: CGFloat) { self.init(.deviceCMYK, [cyan, magenta, yellow, black, alpha]) }
    @objc(colorWithDeviceCyan:magenta:yellow:black:alpha:) class func color(deviceCyan cyan: CGFloat, magenta: CGFloat, yellow: CGFloat, black: CGFloat, alpha: CGFloat) -> NSColor { NSColor(deviceCyan: cyan, magenta: magenta, yellow: yellow, black: black, alpha: alpha) }

    /// The system color with the name, the shared one.
    @objc(colorWithCatalogName:colorName:) class func color(catalogName listName: String, colorName: String) -> NSColor? {
        guard listName == "System", SystemColorPalette.contains(colorName) else { return nil }
        return catalog(colorName)
    }

    /// The system color with the name; a new object for the same catalog entry, equal to the shared one.
    @objc(initWithCatalogName:colorName:) convenience init?(catalogName listName: String, colorName: String) {
        guard listName == "System", SystemColorPalette.contains(colorName) else { return nil }
        self.init()
        catalogName = "System"
        catalogColorName = colorName
    }

    @objc(colorWithName:dynamicProvider:) class func color(name: String?, dynamicProvider: @escaping (NSAppearance) -> NSColor) -> NSColor {
        let color = NSColor()
        color.catalogName = "#$customDynamic"
        color.catalogColorName = name ?? UUID().uuidString
        color.dynamicProvider = dynamicProvider
        return color
    }

    @available(macOS 26.0, *)
    @objc(colorWithRed:green:blue:alpha:exposure:) class func color(red: CGFloat, green: CGFloat, blue: CGFloat, alpha: CGFloat, exposure: CGFloat) -> NSColor {
        color(red: red, green: green, blue: blue, alpha: alpha, linearExposure: CGFloat(ColorEffects.linearExposure(Double(exposure))))
    }

    @available(macOS 26.0, *)
    @objc(colorWithRed:green:blue:alpha:linearExposure:) class func color(red: CGFloat, green: CGFloat, blue: CGFloat, alpha: CGFloat, linearExposure: CGFloat) -> NSColor {
        let exposure = max(1, linearExposure)
        let components = [red, green, blue].map { CGFloat(ColorEffects.exposedComponent(Double($0), multiplier: Double(exposure))) }
        let color = NSColor(.srgb, components + [exposure > 1 ? max(0, min(1, alpha)) : alpha])
        if exposure > 1 || components.contains(where: { $0 < 0 || $0 > 1 }) { color.explicitColorSpace = .extendedSRGB }
        color.headroom = exposure
        return color
    }

    @available(macOS 26.0, *)
    @objc(colorByApplyingContentHeadroom:) func applyingContentHeadroom(_ contentHeadroom: CGFloat) -> NSColor {
        guard let base = usingType(.componentBased), let space = base.colorSpace.cgColorSpace else { return self }
        let extended: NSColorSpace
        switch space.name as String? {
        case "kCGColorSpaceSRGB", "kCGColorSpaceExtendedSRGB": extended = .extendedSRGB
        case "kCGColorSpaceDisplayP3", "kCGColorSpaceExtendedDisplayP3":
            guard let cgSpace = CGColorSpace(name: "kCGColorSpaceExtendedDisplayP3" as CFString),
                  let colorSpace = NSColorSpace(cgColorSpace: cgSpace) else { return self }
            extended = colorSpace
        default: return self
        }
        let color = NSColor(base.componentSpace, base.colorComponents)
        color.explicitColorSpace = extended
        color.headroom = max(1, contentHeadroom)
        return color
    }

    @available(macOS 26.0, *)
    @objc var linearExposure: CGFloat { usingType(.componentBased)?.headroom ?? 1 }

    @available(macOS 26.0, *)
    @objc(standardDynamicRangeColor) var standardDynamicRange: NSColor {
        guard let base = usingType(.componentBased), let space = base.colorSpace.cgColorSpace,
              base.componentSpace.isRGB, ((space.name as String?)?.contains("Extended") == true) else { return self }
        let components = base.colorComponents.dropLast().map {
            max(0, min(1, CGFloat(ColorEffects.exposedComponent(Double($0), multiplier: 1 / Double(base.headroom)))))
        } + [max(0, min(1, base.alphaComponent))]
        let color = NSColor(base.componentSpace, components)
        if space.name as String? == "kCGColorSpaceExtendedDisplayP3" { color.explicitColorSpace = .displayP3 }
        return color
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
    /// The background of content such as documents, a color of its own in the catalog.
    /// QUIRK: no header declares it. It has the components of the control background color but is not equal to it; observed on macOS 27.0.1, pinned by PrivateMemberTests.
    @objc(contentBackgroundColor) private class var contentBackground: NSColor { catalog("contentBackgroundColor") }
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
    @objc(quinaryLabelColor) class var quinaryLabelColor: NSColor { catalog("quinaryLabelColor") }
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

    @objc class var currentControlTint: NSControlTint { NSControlTint(rawValue: 1)! }

    @objc(colorForControlTint:) class func color(for controlTint: NSControlTint) -> NSColor {
        catalog(ColorEffects.tintName(controlTint.rawValue))
    }

    @objc class var ignoresAlpha: Bool {
        get { Shared.ignoresAlpha }
        set { Shared.ignoresAlpha = newValue }
    }

    @objc(blendedColorWithFraction:ofColor:) func blendedColor(withFraction fraction: CGFloat, of color: NSColor) -> NSColor? {
        guard let first = usingColorSpaceName(.calibratedRGB), let second = color.usingColorSpaceName(.calibratedRGB) else { return nil }
        return NSColor(.calibratedRGB, ColorEffects.blend(first.colorComponents, second.colorComponents, fraction: fraction))
    }

    @objc(highlightWithLevel:) func highlight(withLevel level: CGFloat) -> NSColor? {
        blendedColor(withFraction: level, of: NSColor.highlightColor)
    }

    @objc(shadowWithLevel:) func shadow(withLevel level: CGFloat) -> NSColor? {
        blendedColor(withFraction: level, of: NSColor.shadowColor)
    }

    @objc(colorWithSystemEffect:) func withSystemEffect(_ systemEffect: NSColorSystemEffect) -> NSColor {
        let color = NSColor()
        color.catalogName = "#$dynamic"
        color.catalogColorName = description + "+systemEffect(\(systemEffect.rawValue))"
        color.dynamicProvider = { appearance in
            guard let base = self.usingType(.componentBased) else { return self }
            if systemEffect.rawValue == 0 { return base }
            guard let rgb = base.usingColorSpace(.sRGB) else { return base }
            let components = ColorEffects.systemEffect(systemEffect.rawValue, color: rgb.colorComponents.map(Double.init), appearanceName: appearance.name.rawValue)
            return NSColor(.srgb, components.map { CGFloat($0) })
        }
        return color
    }

    // MARK: Reading a color

    /// Resolves a catalog color in the current drawing appearance.
    private final var resolved: (space: Space, components: [CGFloat]) {
        if let color = resolvedDynamicColor { return color.resolved }
        if let name = catalogColorName,
           let value = SystemColorPalette.color(named: name, appearanceName: NSAppearance.currentDrawing.name.rawValue) {
            return (.srgb, [CGFloat(value.red), CGFloat(value.green), CGFloat(value.blue), CGFloat(value.alpha)])
        }
        return (componentSpace, colorComponents)
    }

    private var resolvedDynamicColor: NSColor? {
        guard let color = dynamicProvider?(NSAppearance.currentDrawing), color !== self else { return nil }
        return color
    }

    /// The kind of description.
    @objc var type: NSColor.ColorType { pattern != nil ? .pattern : catalogColorName == nil ? .componentBased : .catalog }

    /// A color with components, or nil for the other kinds.
    @objc(colorUsingType:) func usingType(_ type: NSColor.ColorType) -> NSColor? {
        if pattern != nil { return type == .pattern ? self : nil }
        switch type {
        case .componentBased:
            if catalogColorName == nil { return self }
            if let color = resolvedDynamicColor { return color.usingType(.componentBased) }
            let value = resolved
            return NSColor.make(value.space, value.components)
        case .catalog:
            return catalogColorName == nil ? nil : self
        default:
            return nil
        }
    }

    /// The component color space, resolving catalog colors to their sRGB value.
    @objc var colorSpace: NSColorSpace {
        if let color = resolvedDynamicColor { return color.colorSpace }
        if let explicitColorSpace { return explicitColorSpace }
        switch resolved.space {
        case .srgb: return .sRGB
        case .displayP3: return .displayP3
        case .calibratedRGB: return .genericRGB
        case .deviceRGB: return .deviceRGB
        case .genericGray: return .genericGamma22Gray
        case .calibratedGray: return .genericGray
        case .deviceGray: return .deviceGray
        case .deviceCMYK: return .deviceCMYK
        }
    }

    /// A Core Graphics representation of the color's components.
    @objc(CGColor) var cgColor: CGColor {
        if let pattern, let color = PatternTile.color(tiling: pattern) { return color }
        if let color = resolvedDynamicColor { return color.cgColor }
        if let space = colorSpace.cgColorSpace {
            let value = resolved.components
            if #available(macOS 26.0, *), headroom > 1, value.count == 4,
               let color = CGColor(headroom: Float(headroom), colorSpace: space, red: value[0], green: value[1], blue: value[2], alpha: value[3]) { return color }
            if let color = CGColor(colorSpace: space, components: value) { return color }
        }
        return CGColor(red: 0, green: 0, blue: 0, alpha: alphaComponent)
    }

    /// Converts components into the requested color space.
    @objc(colorUsingColorSpace:) func usingColorSpace(_ space: NSColorSpace) -> NSColor? {
        guard let destination = space.cgColorSpace else { return nil }
        if catalogColorName == nil, colorSpace.cgColorSpace == destination { return self }
        guard let result = cgColor.converted(to: destination, intent: .defaultIntent, options: nil),
              let components = result.components else { return nil }
        let color = NSColor(Self.componentKind(space), components)
        color.explicitColorSpace = space
        color.headroom = headroom
        return color
    }

    @objc(colorUsingColorSpaceName:device:) func usingColorSpaceName(_ name: NSColorSpaceName?, device: [AnyHashable: Any]?) -> NSColor? {
        let name = name?.rawValue ?? "NSDeviceRGBColorSpace"
        if name == colorSpaceName.rawValue { return self }
        let target: (Space, NSColorSpace)
        switch name {
        case "NSCustomColorSpace":
            return usingType(.componentBased)
        case "NSCalibratedRGBColorSpace": target = (.calibratedRGB, .genericRGB)
        case "NSDeviceRGBColorSpace": target = (.deviceRGB, .deviceRGB)
        case "NSCalibratedWhiteColorSpace": target = (.calibratedGray, .genericGray)
        case "NSDeviceWhiteColorSpace": target = (.deviceGray, .deviceGray)
        case "NSDeviceCMYKColorSpace": target = (.deviceCMYK, .deviceCMYK)
        default: return nil
        }
        guard let color = usingColorSpace(target.1) else { return nil }
        return NSColor(target.0, color.colorComponents)
    }

    @objc(colorUsingColorSpaceName:) func usingColorSpaceName(_ name: NSColorSpaceName) -> NSColor? {
        usingColorSpaceName(name, device: nil)
    }

    /// The name of the color space.
    @objc var colorSpaceName: NSColorSpaceName { NSColorSpaceName(rawValue: pattern != nil ? "NSPatternColorSpace" : catalogColorName == nil ? (explicitColorSpace == nil ? componentSpace.name : "NSCustomColorSpace") : "NSNamedColorSpace") }
    /// The catalog of a catalog color.
    @objc var catalogNameComponent: String? { catalogName }
    /// The name of a catalog color.
    @objc var colorNameComponent: String? { catalogColorName }
    @objc var localizedCatalogNameComponent: String? { catalogName == "System" ? "Developer" : catalogName }
    @objc var localizedColorNameComponent: String? { catalogColorName }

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
        return value.space.isRGB && value.components.indices.contains(index) ? value.components[index] : 0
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
        AppKitPrivate.hsb(red: redComponent, green: greenComponent, blue: blueComponent)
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
        let color = NSColor.make(value.space, components)
        color.explicitColorSpace = explicitColorSpace
        color.headroom = headroom
        return color
    }

    // MARK: Setting

    /// Sets the fill and stroke of the current context.
    @objc func set() { setFill(); setStroke() }
    /// Sets the fill of the current context.
    @objc func setFill() { NSGraphicsContext.current?._compatSetFill(self) }
    /// Sets the stroke of the current context.
    @objc func setStroke() { NSGraphicsContext.current?._compatSetStroke(self) }

    /// Fills the rectangle with the color; behind a color that is not opaque the upper left half is made black first, so the transparency shows.
    /// QUIRK: for an alpha below 1, the triangle with corners at the minimum x and y, the minimum x and maximum y, and the maximum x and y is filled with black and then the whole rectangle with the color; observed on macOS 27.0.1 by drawing half transparent red, red and clear swatches over white, pinned by DrawingTests.
    @objc(drawSwatchInRect:) func drawSwatch(in rect: NSRect) {
        guard let context = NSGraphicsContext.current else { return }
        let cg = context.cgContext
        cg.saveGState()
        if alphaComponent < 1 {
            cg.beginPath()
            cg.move(to: CGPoint(x: rect.minX, y: rect.minY))
            cg.addLine(to: CGPoint(x: rect.minX, y: rect.maxY))
            cg.addLine(to: CGPoint(x: rect.maxX, y: rect.maxY))
            cg.closePath()
            cg.setFillColor(NSColor.black.cgColor)
            cg.fillPath()
        }
        cg.setFillColor(cgColor)
        cg.fill(rect)
        cg.restoreGState()
    }

    // MARK: Coding

    /// Colors archive under the keys of NSColorSpace (the layout), and by layout NSRGB, NSWhite, NSCMYK, the names of a catalog color or the NSComponents of a color with a space of its own.
    @objc class var supportsSecureCoding: Bool { true }

    /// Reads a color from a keyed archive; archives that are not keyed give nil.
    @objc(initWithCoder:) public required convenience init?(coder: NSCoder) {
        guard coder.allowsKeyedCoding else { return nil }
        func numbers(_ key: String) -> [CGFloat] {
            var length = 0
            guard let bytes = coder.decodeBytes(forKey: key, returnedLength: &length) else { return [] }
            return ColorArchive.numbers(Array(UnsafeBufferPointer(start: bytes, count: length))).map { CGFloat($0) }
        }
        let components = numbers("NSComponents")
        if components.count >= 2, let space = coder.decodeObject(of: NSColorSpace.self, forKey: "NSCustomColorSpace"),
           components.count == space.numberOfColorComponents + 1 {
            self.init(Self.componentKind(space), components)
            explicitColorSpace = space
            return
        }
        guard let layout = ColorArchive.Layout(rawValue: coder.decodeInteger(forKey: "NSColorSpace")) else { return nil }
        switch layout {
        case .calibratedRGB, .deviceRGB:
            let v = numbers("NSRGB")
            guard v.count >= 3 else { return nil }
            self.init(layout == .calibratedRGB ? .calibratedRGB : .deviceRGB, [v[0], v[1], v[2], v.count > 3 ? v[3] : 1])
        case .calibratedWhite, .deviceWhite:
            let v = numbers("NSWhite")
            guard let white = v.first else { return nil }
            self.init(layout == .calibratedWhite ? .calibratedGray : .deviceGray, [white, v.count > 1 ? v[1] : 1])
        case .cmyk:
            let v = numbers("NSCMYK")
            guard v.count >= 4 else { return nil }
            self.init(.deviceCMYK, [v[0], v[1], v[2], v[3], v.count > 4 ? v[4] : 1])
        case .catalog:
            guard let list = coder.decodeObject(of: NSString.self, forKey: "NSCatalogName") as String?,
                  let name = coder.decodeObject(of: NSString.self, forKey: "NSColorName") as String? else { return nil }
            if list == "System" {
                self.init()
                catalogName = list
                catalogColorName = name
            } else if let value = coder.decodeObject(of: NSColor.self, forKey: "NSColor") {
                self.init(value.componentSpace, value.colorComponents)
                explicitColorSpace = value.explicitColorSpace
            } else {
                return nil
            }
        }
    }

    /// Writes the color in the layout of its space; a catalog color is written by its names with its current value, and a color of another space with its components, a space of its own and its value in calibrated RGB.
    @objc(encodeWithCoder:) func encode(with coder: NSCoder) {
        func put(_ values: [CGFloat], _ key: String) { ColorArchive.bytes(values.map { Double($0) }).withUnsafeBufferPointer { coder.encodeBytes($0.baseAddress, length: $0.count, forKey: key) } }
        if let catalogColorName {
            coder.encode(ColorArchive.Layout.catalog.rawValue, forKey: "NSColorSpace")
            coder.encode((catalogName ?? "System") as NSString, forKey: "NSCatalogName")
            coder.encode(catalogColorName as NSString, forKey: "NSColorName")
            coder.encode(usingColorSpace(.sRGB) ?? NSColor(), forKey: "NSColor")
            return
        }
        let v = colorComponents
        switch componentSpace {
        case .calibratedRGB, .deviceRGB:
            coder.encode((componentSpace == .calibratedRGB ? ColorArchive.Layout.calibratedRGB : .deviceRGB).rawValue, forKey: "NSColorSpace")
            put(v[3] == 1 ? Array(v[0..<3]) : v, "NSRGB")
        case .calibratedGray, .deviceGray:
            coder.encode((componentSpace == .calibratedGray ? ColorArchive.Layout.calibratedWhite : .deviceWhite).rawValue, forKey: "NSColorSpace")
            put(v[1] == 1 ? [v[0]] : v, "NSWhite")
        case .deviceCMYK where explicitColorSpace == nil:
            coder.encode(ColorArchive.Layout.cmyk.rawValue, forKey: "NSColorSpace")
            put(v[4] == 1 ? Array(v[0..<4]) : v, "NSCMYK")
        default:
            let isGray = colorSpace.colorSpaceModel == .gray
            if isGray, let gray = usingColorSpace(.genericGray) {
                coder.encode(ColorArchive.Layout.calibratedWhite.rawValue, forKey: "NSColorSpace")
                put([gray.colorComponents[0]], "NSWhite")
            } else if let rgb = usingColorSpace(.genericRGB) {
                coder.encode(ColorArchive.Layout.calibratedRGB.rawValue, forKey: "NSColorSpace")
                put(Array(rgb.colorComponents[0..<3]), "NSRGB")
            }
            put(v, "NSComponents")
            coder.encode(colorSpace, forKey: "NSCustomColorSpace")
            put([isGray ? 1 : 0], "NSLinearExposure")
        }
    }

    // MARK: Identity

    /// Colors are values; a copy is the same object, as the shared ones are.
    @objc(copyWithZone:) func copy(with zone: NSZone?) -> Any { self }

    /// A copy of the tiled image, or an empty image for a color that is not a pattern.
    @objc var patternImage: NSImage { (pattern?.copy() as? NSImage) ?? NSImage(size: .zero) }

    /// Equal when of the same kind in the same space with equal components, or the same catalog name.
    /// QUIRK: calibrated and device RGB colors with the same numbers are not equal, and a catalog color is never equal to a component color; observed with isEqual: on macOS 27.0.1, pinned by ColorTests.
    @objc public override func isEqual(_ object: Any?) -> Bool {
        guard let other = object as? NSColor else { return false }
        if other === self { return true }
        if catalogColorName != nil || other.catalogColorName != nil {
            return catalogName == other.catalogName && catalogColorName == other.catalogColorName
        }
        return colorSpace.cgColorSpace == other.colorSpace.cgColorSpace && componentSpace == other.componentSpace && colorComponents == other.colorComponents && headroom == other.headroom
    }

    /// A hash equal for equal colors.
    @objc public override var hash: Int {
        var hasher = Hasher()
        hasher.combine(catalogColorName)
        if catalogColorName == nil {
            hasher.combine(componentSpace.name)
            hasher.combine(headroom)
            for value in colorComponents { hasher.combine(value) }
        }
        return hasher.finalize()
    }

    /// The space or catalog, then the components.
    @objc public override var description: String {
        if let pattern { return "Pattern color: \(pattern)" }
        if let name = catalogColorName { return "Catalog color: \(catalogName ?? "System") \(name)" }
        return ([componentSpace.label] + colorComponents.map(format)).joined(separator: " ")
    }
}

/// Entries for the color factories written in Objective-C, which Swift sees as initializers.
extension NSColor {
    /// A pattern color tiling the image.
    @objc(_appKitColorWithPatternImage:) class func _appKitColor(patternImage image: NSImage) -> NSColor {
        let color = NSColor()
        color.pattern = image
        return color
    }

    /// The Core Image color's components in its color space.
    @objc(_appKitColorWithCIColor:) class func _appKitColor(ciColor: CIColor) -> NSColor {
        let space = NSColorSpace(cgColorSpace: ciColor.colorSpace) ?? .sRGB
        let components = (0..<ciColor.numberOfComponents).map { ciColor.components[$0] }
        return components.withUnsafeBufferPointer { NSColor(colorSpace: space, components: $0.baseAddress!, count: components.count) }
    }

    /// The color of the name in the bundle's asset catalog, in the current appearance.
    @objc(_appKitColorNamed:bundle:) class func _appKitColor(named name: String, bundle: Bundle?) -> NSColor? {
        guard let resources = (bundle ?? .main).resourcePath else { return nil }
        let dark = NSAppearance.currentDrawing.bestMatchFromAppearances(withNames: [.aqua, .darkAqua]) == .darkAqua
        guard let found = AssetCatalogs.reader.color(named: name, resources: resources, dark: dark) else { return nil }
        return NSColor(srgbRed: found.red, green: found.green, blue: found.blue, alpha: found.alpha)
    }
}

/// Core Graphics patterns that tile an image.
private enum PatternTile {
    /// A pattern color drawing the image once per tile, at its size.
    static func color(tiling image: NSImage) -> CGColor? {
        guard image.size.width > 0, image.size.height > 0, let tile = picture(of: image) else { return nil }
        var callbacks = CGPatternCallbacks(version: 0, drawPattern: { info, context in
            guard let info else { return }
            let tile = Unmanaged<CGImage>.fromOpaque(info).takeUnretainedValue()
            context.draw(tile, in: CGRect(x: 0, y: 0, width: tile.width, height: tile.height))
        }, releaseInfo: { info in
            if let info { Unmanaged<CGImage>.fromOpaque(info).release() }
        })
        let size = image.size
        let scale = CGAffineTransform(scaleX: size.width / CGFloat(tile.width), y: size.height / CGFloat(tile.height))
        guard let pattern = CGPattern(info: Unmanaged.passRetained(tile).toOpaque(), bounds: CGRect(x: 0, y: 0, width: tile.width, height: tile.height),
                                      matrix: scale, xStep: CGFloat(tile.width), yStep: CGFloat(tile.height), tiling: .constantSpacing,
                                      isColored: true, callbacks: &callbacks),
              let space = CGColorSpace(patternBaseSpace: nil) else { return nil }
        var alpha: CGFloat = 1
        return CGColor(patternSpace: space, pattern: pattern, components: &alpha)
    }

    /// The image's pixels: its bitmap's, else what it draws at its size.
    private static func picture(of image: NSImage) -> CGImage? {
        var rect = NSRect(origin: .zero, size: image.size)
        if let bitmap = image.cgImage(forProposedRect: &rect, context: nil, hints: nil) { return bitmap }
        let width = Int(image.size.width.rounded(.up)), height = Int(image.size.height.rounded(.up))
        guard let space = CGColorSpace(name: CGColorSpace.sRGB),
              let context = CGContext(data: nil, width: width, height: height, bitsPerComponent: 8, bytesPerRow: 0, space: space,
                                      bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue) else { return nil }
        NSGraphicsContext.saveGraphicsState()
        NSGraphicsContext.current = NSGraphicsContext(cgContext: context, flipped: false)
        image.draw(in: NSRect(x: 0, y: 0, width: width, height: height), from: .zero, operation: .sourceOver, fraction: 1)
        NSGraphicsContext.restoreGraphicsState()
        return context.makeImage()
    }
}
#endif
