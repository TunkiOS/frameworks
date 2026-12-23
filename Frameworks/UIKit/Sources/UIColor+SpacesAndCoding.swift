import Foundation
import CoreGraphics
import CoreImage
import UIKitPrivate

// Colors from Display P3, Core Image and exposures, fainter forms of a color,
// spoken names, and archives.

/// The palette names of the system colors that archives give by selector.
private func systemColor(selectorName: String) -> UIColor? {
    let selector = NSSelectorFromString(selectorName)
    guard UIColor.responds(to: selector) else { return nil }
    return UIColor.perform(selector)?.takeUnretainedValue() as? UIColor
}

/// The type identifier item providers pass colors under.
private let colorTypeIdentifier = "com.apple.uikit.color"

@objc(UIColorSpacesAndCoding) @implementation
extension UIColor {
    @objc(initWithDisplayP3Red:green:blue:alpha:)
    convenience init(displayP3Red red: CGFloat, green: CGFloat, blue: CGFloat, alpha: CGFloat) {
        let (r, g, b) = ColorConversion.extendedSRGB(displayP3: Double(red), Double(green), Double(blue))
        self.init(red: CGFloat(r), green: CGFloat(g), blue: CGFloat(b), alpha: alpha)
        parts.displayP3 = [red, green, blue, alpha]
    }

    @objc(colorWithCIColor:) class func color(ciColor: CIColor) -> UIColor { UIColor(ciColor: ciColor) }

    @objc(initWithCIColor:) convenience init(ciColor: CIColor) {
        self.init(red: ciColor.red, green: ciColor.green, blue: ciColor.blue, alpha: ciColor.alpha)
        parts.ciColor = ciColor
    }

    /// The Core Image color the color was made from.
    /// QUIRK: any other color raises an invalid argument exception; observed
    /// on Mac Catalyst 27.0, pinned by runColorExtrasTests.
    @objc(CIColor) var ciColor: CIColor {
        if let made = effective.ciColor { return made }
        NSException(name: .invalidArgumentException,
                    reason: "*** -CIColor not defined for the UIColor \(self); need to first convert colorspace.").raise()
        return CIColor(red: 0, green: 0, blue: 0)
    }

    @available(iOS 26.0, macCatalyst 26.0, *)
    @objc(initWithRed:green:blue:alpha:exposure:)
    convenience init(red: CGFloat, green: CGFloat, blue: CGFloat, alpha: CGFloat, exposure: CGFloat) {
        self.init(red: red, green: green, blue: blue, alpha: alpha,
                  linearExposure: CGFloat(ColorConversion.linearExposure(stops: Double(exposure))))
    }

    @available(iOS 26.0, macCatalyst 26.0, *)
    @objc(colorWithRed:green:blue:alpha:exposure:)
    class func color(red: CGFloat, green: CGFloat, blue: CGFloat, alpha: CGFloat, exposure: CGFloat) -> UIColor {
        UIColor(red: red, green: green, blue: blue, alpha: alpha, exposure: exposure)
    }

    @available(iOS 26.0, macCatalyst 26.0, *)
    @objc(initWithRed:green:blue:alpha:linearExposure:)
    convenience init(red: CGFloat, green: CGFloat, blue: CGFloat, alpha: CGFloat, linearExposure: CGFloat) {
        let factor = max(1, linearExposure)
        let (r, g, b) = ColorConversion.exposed(Double(red), Double(green), Double(blue), by: Double(factor))
        self.init(red: CGFloat(r), green: CGFloat(g), blue: CGFloat(b), alpha: alpha)
        parts.headroom = factor
    }

    @available(iOS 26.0, macCatalyst 26.0, *)
    @objc(colorWithRed:green:blue:alpha:linearExposure:)
    class func color(red: CGFloat, green: CGFloat, blue: CGFloat, alpha: CGFloat, linearExposure: CGFloat) -> UIColor {
        UIColor(red: red, green: green, blue: blue, alpha: alpha, linearExposure: linearExposure)
    }

    /// The same components against another peak white; a headroom of 1 or
    /// less makes an ordinary color.
    @objc(colorByApplyingContentHeadroom:) func applyingContentHeadroom(_ contentHeadroom: CGFloat) -> UIColor {
        let values = effective
        let color = UIColor(red: values.red, green: values.green, blue: values.blue, alpha: values.alpha)
        color.parts.headroom = max(1, contentHeadroom)
        return color
    }

    @objc var linearExposure: CGFloat { effective.headroom }

    /// The ordinary color an exposed one was made from: its linear values
    /// divided by the exposure.
    @objc(standardDynamicRangeColor) var standardDynamicRange: UIColor {
        let values = effective
        guard values.headroom > 1 else { return self }
        let (r, g, b) = ColorConversion.exposed(Double(values.red), Double(values.green), Double(values.blue),
                                                by: 1 / Double(values.headroom))
        return UIColor(red: CGFloat(r), green: CGFloat(g), blue: CGFloat(b), alpha: values.alpha)
    }

    /// The color in a fainter form, resolved with the traits like the color.
    @objc(colorWithProminence:) func withProminence(_ prominence: UIColor.Prominence) -> UIColor {
        let base = parts.prominenceBase ?? self
        let level = prominence.rawValue
        guard level != 0 || parts.prominenceBase != nil else { return self }
        let label = base.parts.systemName == "label" ? ColorConversion.labelColor(atProminence: level) : nil
        let factor = CGFloat(ColorConversion.prominenceFactor(level))
        let modified = UIColor { traits in
            if let label, let faint = systemColor(selectorName: label + "Color") { return faint.resolvedColor(with: traits) }
            let resolved = base.resolvedColor(with: traits)
            return resolved.withAlphaComponent(resolved.effective.alpha * factor)
        }
        modified.parts.prominence = level
        modified.parts.prominenceBase = base
        return modified
    }

    @objc var prominence: UIColor.Prominence { UIColor.Prominence(rawValue: parts.prominence) ?? .primary }

    @objc var accessibilityName: String {
        let values = effective
        return ColorConversion.accessibilityName(red: Double(values.red), green: Double(values.green),
                                                 blue: Double(values.blue), alpha: Double(values.alpha))
    }

    @objc(scrollViewTexturedBackgroundColor) class var scrollViewTexturedBackground: UIColor {
        UIColor(red: 111.0 / 255, green: 113.0 / 255, blue: 121.0 / 255, alpha: 1)
    }
    @objc(underPageBackgroundColor) class var underPageBackground: UIColor {
        UIColor(red: 181.0 / 255, green: 183.0 / 255, blue: 189.0 / 255, alpha: 1)
    }
    @objc(viewFlipsideBackgroundColor) class var viewFlipsideBackground: UIColor {
        UIColor(red: 31.0 / 255, green: 33.0 / 255, blue: 36.0 / 255, alpha: 1)
    }
}

extension UIColor {
    /// Writes the components under UIKit's keys and AppKit's, and a system
    /// color's selector name so that reading gives the system color back.
    /// QUIRK: single-precision keys, with a "-Double" key beside any that a
    /// float does not hold exactly; observed with NSKeyedArchiver on Mac
    /// Catalyst 27.0, pinned by runColorExtrasTests.
    @nonobjc final func encodeColor(with coder: NSCoder) {
        let values = parts.provider != nil ? resolvedColor(with: UITraitCollection.current).parts : parts
        if let name = parts.systemName { coder.encode(name + "Color", forKey: "UISystemColorName") }
        func put(_ value: CGFloat, _ key: String) {
            coder.encode(Float(value), forKey: key)
            if ColorConversion.needsDouble(Double(value)) { coder.encode(Double(value), forKey: key + "-Double") }
        }
        if let white = values.white {
            coder.encode(4, forKey: "NSColorSpace")
            coder.encode(Data(ColorConversion.archiveString([Double(white), Double(values.alpha)]).utf8), forKey: "NSWhite")
            coder.encode(2, forKey: "UIColorComponentCount")
            put(white, "UIWhite")
        } else {
            coder.encode(2, forKey: "NSColorSpace")
            let rgba = [values.red, values.green, values.blue, values.alpha].map(Double.init)
            coder.encode(Data(ColorConversion.archiveString(rgba).utf8), forKey: "NSRGB")
            coder.encode(4, forKey: "UIColorComponentCount")
            put(values.red, "UIRed")
            put(values.green, "UIGreen")
            put(values.blue, "UIBlue")
        }
        put(values.alpha, "UIAlpha")
    }

    /// The values an archive holds, made into a color's parts.
    @nonobjc static func decodedParts(from coder: NSCoder) -> ColorComponents {
        func get(_ key: String) -> CGFloat {
            coder.containsValue(forKey: key + "-Double") ? CGFloat(coder.decodeDouble(forKey: key + "-Double"))
                                                         : CGFloat(coder.decodeFloat(forKey: key))
        }
        if let name = coder.decodeObject(of: NSString.self, forKey: "UISystemColorName") as String?,
           let system = systemColor(selectorName: name) {
            return system.parts
        }
        let alpha = coder.containsValue(forKey: "UIAlpha") ? get("UIAlpha") : 1
        if coder.decodeInteger(forKey: "UIColorComponentCount") == 2 || coder.containsValue(forKey: "UIWhite") {
            return UIColor(white: get("UIWhite"), alpha: alpha).parts
        }
        return UIColor(red: get("UIRed"), green: get("UIGreen"), blue: get("UIBlue"), alpha: alpha).parts
    }
}

@objc(UINSItemProvider) @implementation
extension UIColor {
    @objc class var readableTypeIdentifiersForItemProvider: [String] { [colorTypeIdentifier] }

    @objc class var writableTypeIdentifiersForItemProvider: [String] { [colorTypeIdentifier] }

    /// Reads a color from the archive an item provider carries.
    @objc(objectWithItemProviderData:typeIdentifier:error:)
    class func object(withItemProviderData data: Data, typeIdentifier: String) throws -> Self {
        guard typeIdentifier == colorTypeIdentifier,
              let color = try NSKeyedUnarchiver.unarchivedObject(ofClass: UIColor.self, from: data) else {
            throw CocoaError(.coderReadCorrupt)
        }
        return unsafeDowncast(color, to: self)
    }

    /// Gives the color's archive at once; there is no progress to report.
    @objc(loadDataWithTypeIdentifier:forItemProviderCompletionHandler:)
    func loadData(withTypeIdentifier typeIdentifier: String,
                  forItemProviderCompletionHandler completionHandler: @escaping @Sendable (Data?, (any Error)?) -> Void) -> Progress? {
        do {
            completionHandler(try NSKeyedArchiver.archivedData(withRootObject: self, requiringSecureCoding: true), nil)
        } catch {
            completionHandler(nil, error)
        }
        return nil
    }
}
