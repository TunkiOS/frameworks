// HIToolbox is a macOS framework; the C interface also builds where there is no SDK.
#if os(macOS) || !canImport(Darwin)
import CoreFoundation
import HIToolboxPrivate
#if canImport(HIToolboxHeaders)
import HIToolboxHeaders
#endif

// The Appearance Manager's measurements: thin bindings over ThemeMetrics.

private enum ThemeIdentifier {
    /// kCFStringEncodingUTF8.
    static let utf8: CFStringEncoding = 0x0800_0100

    /// Made once and never released, as the system's is.
    nonisolated(unsafe) static let string: CFString =
        CFStringCreateWithCString(nil, ThemeMetrics.identifier, utf8)
}

/// Writes the size of a theme metric; an unknown metric stores 0 and fails.
@c(GetThemeMetric)
public func themeMetric(_ metric: UInt32, _ output: UnsafeMutablePointer<Int32>?) -> Int32 {
    guard let output else { return ThemeStatus.parameter.rawValue }
    // QUIRK: a metric past the last stores 0 before failing; observed with
    // GetThemeMetric on macOS 27.0.1, pinned by unknownMetricStoresZero.
    guard let value = ThemeMetrics.metric(Int(metric)) else {
        output.pointee = 0
        return ThemeStatus.parameter.rawValue
    }
    output.pointee = value
    return ThemeStatus.noError.rawValue
}

/// Writes the height of a menu separator.
@c(GetThemeMenuSeparatorHeight)
public func themeMenuSeparatorHeight(_ height: UnsafeMutablePointer<Int16>?) -> Int32 {
    guard let height else { return ThemeStatus.parameter.rawValue }
    height.pointee = ThemeMetrics.menuSeparatorHeight
    return ThemeStatus.noError.rawValue
}

/// Writes what a kind of menu item adds to its content's height and width.
@c(GetThemeMenuItemExtra)
public func themeMenuItemExtra(_ type: UInt16, _ height: UnsafeMutablePointer<Int16>?, _ width: UnsafeMutablePointer<Int16>?) -> Int32 {
    guard let height, let width, let extra = ThemeMetrics.menuItemExtra(type) else { return ThemeStatus.parameter.rawValue }
    height.pointee = extra.height
    width.pointee = extra.width
    return ThemeStatus.noError.rawValue
}

/// Writes what a menu title adds to its text's width, less when squeezed.
@c(GetThemeMenuTitleExtra)
public func themeMenuTitleExtra(_ width: UnsafeMutablePointer<Int16>?, _ isSquished: UInt8) -> Int32 {
    guard let width else { return ThemeStatus.parameter.rawValue }
    width.pointee = ThemeMetrics.menuTitleExtra(isSquished: isSquished != 0)
    return ThemeStatus.noError.rawValue
}

/// Gives the caller a reference to the current theme's identifier.
@c(CopyThemeIdentifier)
public func copyThemeIdentifier(_ identifier: UnsafeMutablePointer<UnsafeRawPointer?>?) -> Int32 {
    guard let identifier else { return ThemeStatus.parameter.rawValue }
    identifier.pointee = UnsafeRawPointer(Unmanaged.passRetained(ThemeIdentifier.string).toOpaque())
    return ThemeStatus.noError.rawValue
}

/// Writes the text color that suits a background brush.
@c(HIThemeGetTextColorForThemeBrush)
public func themeTextColorForBrush(_ brush: Int16, _ isActive: UInt8, _ color: UnsafeMutablePointer<Int16>?) -> Int32 {
    guard let color else { return ThemeStatus.parameter.rawValue }
    let answer = ThemeMetrics.textColor(forBrush: brush, isActive: isActive != 0)
    if let stored = answer.stored { color.pointee = stored }
    return answer.status.rawValue
}

/// The Core Text UI font type for a theme font, or kCTFontUIFontNone.
@c(HIThemeGetUIFontType)
public func themeUIFontType(_ font: UInt16) -> UInt32 {
    UInt32(bitPattern: ThemeMetrics.uiFontType(font))
}
#endif
