import CoreText
import Foundation

// Functions and constants that no header declares, found by name in the Core Text the program is linked to. What the
// system's answered on macOS 27.0 is what is expected here, so these checks are only for systems from then on.

private func symbol<Function>(_ name: String, _ type: Function.Type = Function.self) -> Function {
    guard let address = dlsym(UnsafeMutableRawPointer(bitPattern: -2), name) else { fatalError("\(name) is missing") }
    return unsafeBitCast(address, to: type)
}

private typealias Text = @convention(c) (CFString?) -> Unmanaged<CFString>?
private typealias FontNumber = @convention(c) (CTFont) -> CGFloat
private typealias FontText = @convention(c) (CTFont) -> Unmanaged<CFString>?
private typealias FontTest = @convention(c) (CTFont) -> Bool
private typealias DescriptorBits = @convention(c) (CTFontDescriptor) -> UInt32
private typealias DescriptorTest = @convention(c) (CTFontDescriptor) -> Bool
private typealias Outputs = UnsafeMutablePointer<CGFloat>?

/// A descriptor of a style of text.
private func styled(_ style: String, _ attributes: [CFString: Any] = [:]) -> CTFontDescriptor {
    let make: @convention(c) (CFString, CFString?, CFDictionary?) -> Unmanaged<CTFontDescriptor> = symbol("CTFontDescriptorCreateWithTextStyleAndAttributes")
    return make("UICTFontTextStyle\(style)" as CFString, "UICTContentSizeCategoryL" as CFString, attributes as CFDictionary).takeRetainedValue()
}
/// A descriptor of attributes and options.
private func made(_ attributes: [CFString: Any], _ options: UInt32) -> CTFontDescriptor {
    let make: @convention(c) (CFDictionary, UInt32) -> Unmanaged<CTFontDescriptor> = symbol("CTFontDescriptorCreateWithAttributesAndOptions")
    return make(attributes as CFDictionary, options).takeRetainedValue()
}
private func font(_ descriptor: CTFontDescriptor, _ size: CGFloat = 0) -> CTFont { CTFontCreateWithFontDescriptor(descriptor, size, nil) }
private func isNear(_ a: CGFloat, _ b: CGFloat) -> Bool { abs(a - b) < 0.001 }
private func options(_ descriptor: CTFontDescriptor) -> UInt32 { symbol("CTFontDescriptorGetOptions", DescriptorBits.self)(descriptor) }
private func style(_ font: CTFont) -> String? { symbol("CTFontGetTextStyle", FontText.self)(font)?.takeUnretainedValue() as String? }
private func weight(_ font: CTFont) -> CGFloat { symbol("CTFontGetWeight", FontNumber.self)(font) }

private let privateConstants: KeyValuePairs = [
    "kCTFontCodableVariationAttribute": "NSCTFontCodableVariationAttribute", "kCTFontContentSizeCategoryAccessibilityL":
    "UICTContentSizeCategoryAccessibilityL", "kCTFontContentSizeCategoryAccessibilityM": "UICTContentSizeCategoryAccessibilityM",
    "kCTFontContentSizeCategoryAccessibilityXL": "UICTContentSizeCategoryAccessibilityXL", "kCTFontContentSizeCategoryAccessibilityXXL":
    "UICTContentSizeCategoryAccessibilityXXL", "kCTFontContentSizeCategoryAccessibilityXXXL": "UICTContentSizeCategoryAccessibilityXXXL",
    "kCTFontContentSizeCategoryL": "UICTContentSizeCategoryL", "kCTFontContentSizeCategoryM": "UICTContentSizeCategoryM", "kCTFontContentSizeCategoryS":
    "UICTContentSizeCategoryS", "kCTFontContentSizeCategoryXL": "UICTContentSizeCategoryXL", "kCTFontContentSizeCategoryXS": "UICTContentSizeCategoryXS",
    "kCTFontContentSizeCategoryXXL": "UICTContentSizeCategoryXXL", "kCTFontContentSizeCategoryXXXL": "UICTContentSizeCategoryXXXL",
    "kCTFontFallbackOptionAttribute": "NSCTFontFallbackOptionAttribute", "kCTFontGradeTrait": "NSCTFontGradeTrait",
    "kCTFontLanguageAwareLineHeightRatioAttribute": "CTFontLanguageAwareLineHeightRatioAttribute", "kCTFontLegibilityWeightAttribute":
    "CTFontLegibilityWeightAttribute", "kCTFontLineSpacingOverrideAttribute": "CTFontLineSpacingOverrideAttribute", "kCTFontReferenceURLAttribute":
    "NSCTFontReferenceURLAttribute", "kCTFontSizeCategoryAttribute": "NSCTFontSizeCategoryAttribute", "kCTFontTextStylePlatformAttribute":
    "NSCTFontTextStylePlatformAttribute", "kCTFontTextStyleTraitsAttribute": "NSCTFontTextStyleTraitsAttribute", "kCTFontUIFontDesignCompact":
    "NSCTFontUIFontDesignCompact", "kCTFontUIFontDesignCompactRounded": "NSCTFontUIFontDesignCompactRounded", "kCTFontUIFontDesignCompactSoft":
    "NSCTFontUIFontDesignCompactSoft", "kCTFontUIFontDesignDefault": "NSCTFontUIFontDesignDefault", "kCTFontUIFontDesignMonospaced":
    "NSCTFontUIFontDesignMonospaced", "kCTFontUIFontDesignRounded": "NSCTFontUIFontDesignRounded", "kCTFontUIFontDesignSerif":
    "NSCTFontUIFontDesignSerif", "kCTFontUIFontDesignSoft": "NSCTFontUIFontDesignSoft", "kCTFontUIFontDesignTrait": "NSCTFontUIFontDesignTrait",
    "kCTFontUnscaledTrackingAttribute": "NSCTFontUnscaledTrackingAttribute", "kCTTextScaleRatioAttributeName": "NSTextScaleRatio",
    "kCTUIFontTextStyleBody": "UICTFontTextStyleBody", "kCTUIFontTextStyleCallout": "UICTFontTextStyleCallout", "kCTUIFontTextStyleCaption1":
    "UICTFontTextStyleCaption1", "kCTUIFontTextStyleCaption2": "UICTFontTextStyleCaption2", "kCTUIFontTextStyleCaption3": "UICTFontTextStyleCaption3",
    "kCTUIFontTextStyleExtraLargeTitle": "UICTFontTextStyleExtraLargeTitle", "kCTUIFontTextStyleExtraLargeTitle2": "UICTFontTextStyleExtraLargeTitle2",
    "kCTUIFontTextStyleFootnote": "UICTFontTextStyleFootnote", "kCTUIFontTextStyleFootnote2": "UICTFontTextStyleFootnote2", "kCTUIFontTextStyleHeadline":
    "UICTFontTextStyleHeadline", "kCTUIFontTextStyleSubhead": "UICTFontTextStyleSubhead", "kCTUIFontTextStyleTitle0": "UICTFontTextStyleTitle0",
    "kCTUIFontTextStyleTitle1": "UICTFontTextStyleTitle1", "kCTUIFontTextStyleTitle2": "UICTFontTextStyleTitle2", "kCTUIFontTextStyleTitle3":
    "UICTFontTextStyleTitle3",
]

func checkPrivateConstants() {
    let library = UnsafeMutableRawPointer(bitPattern: -2)
    for (name, value) in privateConstants {
        let held = dlsym(library, name)?.load(as: NSString.self)
        check(held as String? == value, "\(name) is \(held ?? "missing")")
    }
    let numbers = ["kCTFontWeightHeavy": Double(Float(0.56)), "kCTFontWeightRegular": 0, "kCTFontWidthCompressed": -0.3, "kCTFontWidthCondensed": -0.2,
                   "kCTFontWidthExpanded": 0.2, "kCTFontWidthStandard": 0]
    for (name, value) in numbers {
        let held = dlsym(library, name)?.load(as: CGFloat.self)
        check(held == value, "\(name) is \(held.map { "\($0)" } ?? "missing")")
    }
}

/// The sizes of styles of text on each platform.
func checkTextStyles() {
    let measure: @convention(c) (CFString?, CFString?, Int32, Outputs, Outputs) -> CGFloat = symbol("CTFontDescriptorGetTextStyleSize")
    let category: @convention(c) (CFIndex) -> Unmanaged<CFString> = symbol("CTFontDescriptorGetContentSizeCategoryFromIndex")
    func name(_ index: Int) -> String { category(index).takeUnretainedValue() as String }
    let prefix = "UICTContentSizeCategory"
    check(["XS", "S", "M", "L", "XL", "XXL", "XXXL", "AccessibilityM", "AccessibilityL", "AccessibilityXL", "AccessibilityXXL", "AccessibilityXXXL"].map { prefix + $0 } == (0 ..< 12).map(name))
    check([-1, 12, 100].allSatisfy { name($0) == prefix + "L" })
    check(symbol("CTFontDescriptorGetDefaultTextStylePlatform", (@convention(c) () -> UInt32).self)() == 3)

    func sizes(_ style: String, _ platform: Int32) -> [[CGFloat]] {
        (0 ..< 12).map { index in
            var weight: CGFloat = 9, height: CGFloat = 9
            return [measure("UICTFontTextStyle\(style)" as CFString, name(index) as CFString, platform, &weight, &height), height, weight]
        }
    }
    let expected: KeyValuePairs<Int32, [String: ([CGFloat], [CGFloat], CGFloat)]> = [
        0: [
            "Title0": ([31, 32, 33, 34, 36, 38, 40, 44, 48, 52, 56, 60], [38, 39, 40, 41, 43, 46, 48, 52, 57, 61, 66, 70], 0),
            "Title1": ([25, 26, 27, 28, 30, 32, 34, 38, 43, 48, 53, 58], [31, 32, 33, 34, 36, 38, 41, 46, 51, 57, 61, 68], 0),
            "Title2": ([19, 20, 21, 22, 24, 26, 28, 34, 39, 44, 50, 56], [24, 25, 26, 28, 30, 32, 34, 41, 47, 52, 59, 66], 0),
            "Title3": ([17, 18, 19, 20, 22, 24, 26, 31, 37, 43, 49, 55], [22, 23, 24, 25, 28, 30, 32, 38, 44, 51, 58, 65], 0),
            "Headline": ([14, 15, 16, 17, 19, 21, 23, 28, 33, 40, 47, 53], [19, 20, 21, 22, 24, 26, 29, 34, 40, 48, 51, 62], 0.3),
            "Subhead": ([12, 13, 14, 15, 17, 19, 21, 25, 30, 36, 42, 49], [16, 18, 19, 20, 22, 24, 26, 31, 36, 43, 50, 58], 0),
            "Body": ([14, 15, 16, 17, 19, 21, 23, 28, 33, 40, 47, 53], [19, 20, 21, 22, 24, 26, 29, 34, 40, 48, 56, 62], 0),
            "Callout": ([13, 14, 15, 16, 18, 20, 22, 26, 32, 38, 44, 51], [18, 19, 20, 21, 23, 25, 28, 32, 39, 46, 52, 60], 0),
            "Footnote": ([12, 12, 12, 13, 15, 17, 19, 23, 27, 33, 38, 44], [16, 16, 16, 18, 20, 22, 24, 29, 33, 40, 46, 52], 0),
            "Caption1": ([11, 11, 11, 12, 14, 16, 18, 22, 26, 32, 37, 43], [13, 13, 13, 16, 19, 21, 23, 27, 32, 39, 44, 51], 0),
            "Caption2": ([11, 11, 11, 11, 13, 15, 17, 20, 24, 29, 34, 40], [13, 13, 13, 13, 18, 20, 22, 25, 29, 35, 41, 48], 0),
            "ExtraLargeTitle": ([33, 34, 35, 36, 38, 40, 42, 44, 46, 48, 50, 52], [39, 40, 41, 42, 44, 46, 48, 50, 52, 54, 56, 58], 0.4),
            "ExtraLargeTitle2": ([25, 26, 27, 28, 30, 32, 34, 36, 38, 40, 42, 44], [31, 32, 33, 34, 36, 38, 40, 42, 44, 46, 48, 50], 0.4),
            "Caption3": ([10.5], [14], 0.23),
            "Footnote2": ([12, 12, 12, 13, 15, 17, 19, 19, 19, 19, 19, 19], [16, 16, 16, 18, 20, 22, 24, 24, 24, 24, 24, 24], 0),
            "ShortCaption1": ([11, 11, 11, 12, 14, 16, 18, 22, 26, 32, 37, 43], [11, 11, 11, 14, 17, 19, 21, 25, 30, 37, 42, 49], 0),
            "ShortCaption2": ([11, 11, 11, 11, 13, 15, 17, 20, 24, 29, 34, 40], [11, 11, 11, 11, 16, 18, 20, 23, 27, 33, 39, 46], 0),
            "ShortBody": ([14, 15, 16, 17, 19, 21, 23, 28, 33, 40, 47, 53], [17, 18, 19, 20, 22, 24, 27, 32, 38, 46, 54, 60], 0),
        ],
        2: [
            "Title0": ([38, 42, 46, 46, 46, 46, 46, 46, 46, 46, 46, 46], [45, 50, 55, 55, 55, 55, 55, 55, 55, 55, 55, 55], 0.3),
            "Title1": ([32, 35, 38, 38, 42, 46, 50, 58, 68, 80, 80, 80], [38, 41, 45, 45, 50, 55, 60, 69, 81, 95, 95, 95], 0),
            "Title2": ([26, 29, 32, 32, 35, 38, 42, 50, 60, 72, 72, 72], [31, 35, 38, 38, 41, 45, 50, 60, 71, 86, 86, 86], 0),
            "Title3": ([23, 25, 28, 28, 31, 34, 38, 46, 56, 68, 68, 68], [28, 30, 34, 34, 37, 40, 45, 55, 67, 81, 81, 81], 0),
            "Headline": ([15, 16, 18, 18, 20, 23, 26, 32, 40, 50, 50, 50], [18, 19, 21, 21, 24, 28, 31, 38, 48, 60, 60, 60], 0),
            "Subhead": ([15, 16, 18, 18, 20, 23, 26, 32, 40, 50, 50, 50], [18, 19, 21, 21, 24, 28, 31, 38, 48, 60, 60, 60], 0),
            "Body": ([18, 20, 22, 22, 25, 28, 32, 40, 50, 62, 62, 62], [21, 24, 26, 26, 30, 34, 38, 48, 60, 74, 74, 74], 0),
            "Callout": ([18, 20, 22, 22, 25, 28, 32, 40, 50, 62, 62, 62], [21, 24, 26, 26, 30, 34, 38, 48, 60, 74, 74, 74], 0.23),
            "Footnote": ([14, 15, 16, 16, 18, 21, 24, 30, 38, 48, 48, 48], [16, 18, 19, 19, 21, 25, 29, 36, 45, 58, 58, 58], 0),
            "Caption1": ([14, 15, 16, 16, 18, 21, 24, 30, 38, 48, 48, 48], [16, 18, 19, 19, 21, 25, 29, 36, 45, 58, 58, 58], 0.23),
            "Caption2": ([14, 15, 16, 16, 18, 21, 24, 30, 38, 48, 48, 48], [16, 18, 19, 19, 21, 25, 29, 36, 45, 58, 58, 58], 0.23),
            "ExtraLargeTitle": ([38, 42, 46, 46, 46, 46, 46, 46, 46, 46, 46, 46], [45, 50, 55, 55, 55, 55, 55, 55, 55, 55, 55, 55], 0.3),
            "ExtraLargeTitle2": ([38, 42, 46, 46, 46, 46, 46, 46, 46, 46, 46, 46], [45, 50, 55, 55, 55, 55, 55, 55, 55, 55, 55, 55], 0.3),
            "Caption3": ([14, 15, 16, 16, 18, 21, 24, 30, 38, 48, 48, 48], [16, 18, 19, 19, 21, 25, 29, 36, 45, 58, 58, 58], 0.23),
            "Footnote2": ([14, 15, 16, 16, 18, 21, 24, 30, 38, 48, 48, 48], [16, 18, 19, 19, 21, 25, 29, 36, 45, 58, 58, 58], 0),
            "ShortCaption1": ([14, 15, 16, 16, 18, 21, 24, 30, 38, 48, 48, 48], [14, 16, 17, 17, 19, 23, 27, 34, 43, 56, 56, 56], 0.23),
            "ShortCaption2": ([14, 15, 16, 16, 18, 21, 24, 30, 38, 48, 48, 48], [14, 16, 17, 17, 19, 23, 27, 34, 43, 56, 56, 56], 0.23),
            "ShortBody": ([18, 20, 22, 22, 25, 28, 32, 40, 50, 62, 62, 62], [19, 22, 24, 24, 28, 32, 36, 46, 58, 72, 72, 72], 0),
        ],
        3: [
            "Title0": ([26], [32], 0),
            "Title1": ([22], [26], 0),
            "Title2": ([17], [22], 0),
            "Title3": ([15], [20], 0),
            "Headline": ([13], [16], 0.4),
            "Subhead": ([11], [14], 0),
            "Body": ([13], [16], 0),
            "Callout": ([12], [15], 0),
            "Footnote": ([10], [13], 0),
            "Caption1": ([10], [13], 0),
            "Caption2": ([10], [13], 0.23),
            "ExtraLargeTitle": ([36], [42], 0.4),
            "ExtraLargeTitle2": ([28], [34], 0.4),
            "Caption3": ([10.5], [14], 0.23),
            "Footnote2": ([10], [13], -0.4),
            "ShortCaption1": ([10], [11], 0),
            "ShortCaption2": ([10], [11], 0.23),
            "ShortBody": ([13], [14], 0),
        ],
        4: [
            "Title0": ([15], [18], 0),
            "Title1": ([15], [18], 0),
            "Title2": ([15], [18], 0),
            "Title3": ([15], [18], 0),
            "Headline": ([15], [18], 0),
            "Subhead": ([12], [14], 0),
            "Body": ([15], [18], 0),
            "Callout": ([12], [14], 0),
            "Footnote": ([12], [14], 0),
            "Caption1": ([12], [14], 0),
            "Caption2": ([12], [14], 0),
            "ExtraLargeTitle": ([33, 34, 35, 36, 38, 40, 42, 44, 46, 48, 50, 52], [39, 40, 41, 42, 44, 46, 48, 50, 52, 54, 56, 58], 0.4),
            "ExtraLargeTitle2": ([25, 26, 27, 28, 30, 32, 34, 36, 38, 40, 42, 44], [31, 32, 33, 34, 36, 38, 40, 42, 44, 46, 48, 50], 0.4),
            "Caption3": ([10.5], [14], 0.23),
            "Footnote2": ([12, 12, 12, 13, 15, 17, 19, 19, 19, 19, 19, 19], [16, 16, 16, 18, 20, 22, 24, 24, 24, 24, 24, 24], 0),
            "ShortCaption1": ([12], [12], 0),
            "ShortCaption2": ([12], [12], 0),
            "ShortBody": ([15], [16], 0),
        ],
    ]
    for (platform, styles) in expected {
        for (style, (size, height, weight)) in styles {
            let found = sizes(style, platform)
            check(found == (0 ..< 12).map { [size.count == 1 ? size[0] : size[$0], height.count == 1 ? height[0] : height[$0], CGFloat(Float(weight))] }, "\(style) on \(platform): \(found)")
        }
    }
    // Other platforms are as a phone, and a Mac's own have one size.
    check([1, 5, 6, 7].allSatisfy { sizes("Body", $0) == sizes("Body", 0) } && sizes("Body", -1) == Array(repeating: [13, 16, 0], count: 12))
    // No size is the usual one. A style there isn't has none, and leaves what it was given.
    var weight: CGFloat = 9, height: CGFloat = 9
    let body = "UICTFontTextStyleBody" as CFString
    check(measure(body, nil, 0, nil, nil) == 17 && measure(body, "none" as CFString, 0, nil, nil) == 17)
    check(measure("UICTFontTextStyleBogus" as CFString, nil, 0, &weight, &height) == 0 && measure(nil, nil, 0, &weight, &height) == 0 && weight == 9 && height == 9)
}

/// The weights of bold text.
func checkBoldText() {
    let bolder: @convention(c) (CGFloat) -> CGFloat = symbol("CTFontGetAccessibilityBoldWeightOfWeight")
    let expected: [(CGFloat, CGFloat)] = [(-0.8, -0.6), (-0.61, -0.6), (-0.6, -0.4), (-0.41, -0.4), (-0.4, 0), (-0.01, 0), (0, 0.3), (0.22, 0.3), (0.23, 0.4), (0.29, 0.4),
                                          (0.3, 0.56), (0.39, 0.56), (0.4, 0.62), (0.62, 0.62)]
    for (weight, bold) in expected { check(isNear(bolder(weight), bold), "\(weight) is \(bolder(weight)) in bold") }
}

/// Fonts of styles of text, and how far apart their lines are.
func checkTextStyleFonts() {
    let types: [String: UInt32] = ["Title0": 229, "Title1": 182, "Title2": 194, "Title3": 206, "Headline": 55, "Subhead": 70, "Body": 62, "Callout": 110, "Footnote": 82,
                                   "Caption1": 88, "Caption2": 94, "ExtraLargeTitle": 267, "ExtraLargeTitle2": 269, "Caption3": 265, "Footnote2": 123, "ShortCaption1": 91,
                                   "ShortCaption2": 129, "ShortBody": 66]
    let measure: @convention(c) (CFString, CFString?, Int32, Outputs, Outputs) -> CGFloat = symbol("CTFontDescriptorGetTextStyleSize")
    for (name, type) in types {
        let descriptor = styled(name), font = font(descriptor)
        var expected: CGFloat = 0, height: CGFloat = 0
        let size = measure("UICTFontTextStyle\(name)" as CFString, nil, -1, &expected, &height)
        check(style(font) == "UICTFontTextStyle\(name)" && CTFontGetSize(font) == size, "\(name): \(style(font) ?? "none") \(CTFontGetSize(font))")
        check(CTFontGetUIFontType(font).rawValue == type, "\(name) is \(CTFontGetUIFontType(font).rawValue)")
        let drawn = ["Headline": "Bold", "ExtraLargeTitle": "Bold", "ExtraLargeTitle2": "Bold", "Caption2": "Medium", "ShortCaption2": "Medium", "Caption3": "Medium",
                     "Footnote2": "Light"][name] ?? "Regular"
        check(CTFontCopyPostScriptName(font) as String == ".SFNS-\(drawn)", "\(name) is \(CTFontCopyPostScriptName(font))")
        // The system's says that the fonts of two of the styles are regular, which they aren't drawn as.
        check(name.hasSuffix("Caption2") || isNear(weight(font), expected), "\(name) weighs \(weight(font))")
        check(isNear(CTFontGetAscent(font) + CTFontGetDescent(font) + CTFontGetLeading(font), height), "\(name)'s lines are \(CTFontGetAscent(font) + CTFontGetDescent(font) + CTFontGetLeading(font))")
        check(CTFontDescriptorCopyAttribute(descriptor, kCTFontNameAttribute) as? String == ".AppleSystemUIFace\(name)")
    }
    let body = font(styled("Body")), large = CTFontCreateCopyWithAttributes(body, 26, nil, nil)
    let attributes = CTFontDescriptorCopyAttributes(CTFontCopyFontDescriptor(body)) as! [CFString: Any]
    check(attributes["NSCTFontUIUsageAttribute" as CFString] as? String == "UICTFontTextStyleBody" && attributes["NSCTFontSizeCategoryAttribute" as CFString] as? Int == 3
        && attributes[kCTFontSizeAttribute] as? Int == 13, "\(attributes)")
    // Another size has lines as far apart for it.
    check(style(large) == "UICTFontTextStyleBody" && isNear(CTFontGetAscent(large) + CTFontGetDescent(large) + CTFontGetLeading(large), 32))
    // What a program gives counts over the style's own.
    let given = font(styled("Body", [kCTFontSizeAttribute: 20, kCTFontTraitsAttribute: [kCTFontWeightTrait: 0.4]]))
    check(CTFontGetSize(given) == 20 && isNear(weight(given), 0.4), "\(CTFontGetSize(given)) \(weight(given))")
    let slanted = font(styled("Body", [kCTFontTraitsAttribute: [kCTFontSymbolicTrait: 1]]))
    check(CTFontGetSymbolicTraits(slanted).contains(.traitItalic))
    let monospaced = font(styled("Body", [kCTFontTraitsAttribute: ["NSCTFontUIFontDesignTrait": "NSCTFontUIFontDesignMonospaced"]]))
    check((CTFontCopyPostScriptName(monospaced) as String).contains("Mono"), CTFontCopyPostScriptName(monospaced) as String)
    let compact = font(styled("Body", [kCTFontTraitsAttribute: ["NSCTFontUIFontDesignTrait": "NSCTFontUIFontDesignCompact"]]))
    check((CTFontCopyPostScriptName(compact) as String).hasPrefix(".SFCompact"), CTFontCopyPostScriptName(compact) as String)
    let bold = font(styled("Body", ["CTFontLegibilityWeightAttribute" as CFString: 1]))
    check(CTFontCopyPostScriptName(bold) as String == ".SFNS-Semibold", "bold text is \(CTFontCopyPostScriptName(bold))")
    // A style there isn't is of the font that stands in.
    check(CTFontCopyPostScriptName(font(styled("Bogus"))) as String == "Helvetica" && options(styled("Bogus")) == 0x14)
}

/// The styles made of a style of text: heavier, slanted, and with lines closer together or further apart. Observed on macOS 27.0.1.
func checkTextStyleVariants() {
    let measure: @convention(c) (CFString, CFString?, Int32, Outputs, Outputs) -> CGFloat = symbol("CTFontDescriptorGetTextStyleSize")
    func measures(_ name: String, _ platform: Int32) -> [CGFloat] {
        var weight: CGFloat = 9, height: CGFloat = 9
        let size = measure("UICTFontTextStyle\(name)" as CFString, "UICTContentSizeCategoryL" as CFString, platform, &weight, &height)
        return [size, (weight * 100).rounded() / 100, height]
    }
    // Their sizes are the style's, their lines two points closer or further, and how heavy the heavier one is goes by the platform.
    let expected: [(String, Int32, [CGFloat])] = [
        ("EmphasizedBody", 3, [13, 0.3, 16]), ("ShortBody", 3, [13, 0, 14]), ("TallEmphasizedItalicCallout", 3, [12, 0.3, 17]), ("EmphasizedHeadline", 3, [13, 0.56, 16]),
        ("EmphasizedHeadline", 0, [17, 0.3, 22]), ("EmphasizedCaption1", 3, [10, 0.23, 13]), ("EmphasizedFootnote2", 3, [10, 0, 13]), ("EmphasizedCaption3", 3, [10.5, 0.4, 14]),
        ("EmphasizedExtraLargeTitle", 3, [36, 0.62, 42]), ("EmphasizedCallout", 2, [22, 0.4, 26]), ("ShortEmphasizedSubhead", 4, [12, 0.4, 12]), ("TallTitle1", 0, [28, 0, 36]),
        ("ShortItalicFootnote2", 0, [13, 0, 16])
    ]
    for (name, platform, numbers) in expected { check(measures(name, platform) == numbers, "\(name) on \(platform): \(measures(name, platform))") }
    // Not every style has each.
    for name in ["ItalicTitle0", "EmphasizedItalicSubhead", "EmphasizedItalicFootnote", "ItalicCaption3", "EmphasizedItalicFootnote2", "ShortExtraLargeTitle", "ShortCaption3",
                 "TallSubhead", "TallFootnote", "TallItalicHeadline", "EmphasizedShortBody", "ItalicEmphasizedBody"] {
        check(measure("UICTFontTextStyle\(name)" as CFString, nil, 0, nil, nil) == 0, name)
    }
    func usage(_ font: CTFont) -> String? { (CTFontDescriptorCopyAttributes(CTFontCopyFontDescriptor(font)) as NSDictionary)["NSCTFontUIUsageAttribute"] as? String }
    func lines(_ font: CTFont) -> CGFloat { CTFontGetAscent(font) + CTFontGetDescent(font) + CTFontGetLeading(font) }
    // Their fonts are of types of their own, and say by their traits which they are, whatever their faces.
    let fonts: [(String, UInt32, UInt32)] = [("EmphasizedBody", 61, 2), ("ItalicBody", 64, 1), ("ShortEmphasizedItalicBody", 67, 0x8003), ("TallBody", 97, 0x1_0000),
                                             ("EmphasizedItalicCaption2", 313, 3), ("TallEmphasizedHeadline", 240, 0x1_0002), ("ShortCallout", 114, 0x8000)]
    for (name, type, traits) in fonts {
        let made = font(styled(name))
        check(usage(made) == "UICTFontTextStyle\(name)" && CTFontGetUIFontType(made).rawValue == type, "\(name): \(usage(made) ?? "none") \(CTFontGetUIFontType(made).rawValue)")
        check(CTFontGetSymbolicTraits(made).rawValue == traits, "\(name) has \(CTFontGetSymbolicTraits(made).rawValue)")
        check(isNear(lines(made), measures(name, -1)[2]), "\(name)'s lines are \(lines(made))")
    }
    // A style with bold or italic traits is its heavier or slanted one; one that has no slanted one keeps its name and is slanted.
    func traits(_ bits: UInt32, _ design: String? = nil) -> [CFString: Any] {
        var traits: [CFString: Any] = bits == 0 ? [:] : [kCTFontSymbolicTrait: bits]
        if let design { traits["NSCTFontUIFontDesignTrait" as CFString] = "NSCTFontUIFontDesign" + design }
        return [kCTFontTraitsAttribute: traits]
    }
    let heavy = font(styled("Body", traits(2))), slanted = font(styled("Title0", traits(1))), both = font(styled("Subhead", traits(3)))
    check(usage(heavy) == "UICTFontTextStyleEmphasizedBody" && CTFontCopyPostScriptName(heavy) as String == ".SFNS-Semibold", "\(usage(heavy) ?? "none") \(CTFontCopyPostScriptName(heavy))")
    check(usage(slanted) == "UICTFontTextStyleTitle0" && CTFontGetSymbolicTraits(slanted).rawValue == 1 && CTFontCopyPostScriptName(slanted) as String == ".SFNS-RegularItalic")
    check(usage(both) == "UICTFontTextStyleEmphasizedSubhead" && CTFontGetSymbolicTraits(both).rawValue == 3, "\(usage(both) ?? "none")")
    check(usage(font(styled("Callout", traits(3)))) == "UICTFontTextStyleEmphasizedItalicCallout")
    // A copy with such traits is so too, and one without them is the plain one again.
    func copy(_ font: CTFont, _ value: UInt32, _ mask: UInt32) -> CTFont? { CTFontCreateCopyWithSymbolicTraits(font, 0, nil, CTFontSymbolicTraits(rawValue: value), CTFontSymbolicTraits(rawValue: mask)) }
    let body = font(styled("Body")), short = font(styled("ShortBody"))
    check(copy(body, 2, 2).flatMap(usage) == "UICTFontTextStyleEmphasizedBody" && copy(body, 1, 1).flatMap(usage) == "UICTFontTextStyleItalicBody")
    check(copy(body, 3, 3).flatMap(usage) == "UICTFontTextStyleEmphasizedItalicBody" && copy(heavy, 0, 2).flatMap(usage) == "UICTFontTextStyleBody")
    check(copy(heavy, 1, 1).flatMap(usage) == "UICTFontTextStyleEmphasizedItalicBody" && copy(heavy, 0, 3).map { CTFontCopyPostScriptName($0) as String } == ".SFNS-Regular")
    check(copy(short, 2, 2).flatMap(usage) == "UICTFontTextStyleShortEmphasizedBody" && copy(short, 2, 2).map { CTFontGetSymbolicTraits($0).rawValue } == 0x8002
        && copy(short, 2, 2).map { isNear(lines($0), 14) } == true)
    check(copy(slanted, 2, 2).flatMap(usage) == "UICTFontTextStyleEmphasizedTitle0" && copy(slanted, 2, 2).map { CTFontGetSymbolicTraits($0).rawValue } == 3)
    // The designs with serifs and with rounded ends have the styles too. One that isn't known is the plain one, which its font still tells.
    func design(_ font: CTFont) -> String? {
        ((CTFontDescriptorCopyAttributes(CTFontCopyFontDescriptor(font)) as NSDictionary)[kCTFontTraitsAttribute] as? NSDictionary)?["NSCTFontUIFontDesignTrait"] as? String
    }
    let serif = font(styled("Body", traits(0, "Serif"))), round = font(styled("Headline", traits(0, "Rounded"))), small = font(styled("Body", traits(2, "CompactRounded")))
    check(CTFontCopyPostScriptName(serif) as String == ".NewYork-Regular" && design(serif) == "NSCTFontUIFontDesignSerif" && usage(serif) == "UICTFontTextStyleBody")
    check(copy(serif, 3, 3).map { CTFontCopyPostScriptName($0) as String } == ".NewYork-SemiboldItalic" && copy(serif, 3, 3).flatMap(design) == "NSCTFontUIFontDesignSerif")
    check((CTFontCopyPostScriptName(round) as String).hasSuffix("Rounded-Bold") && design(round) == "NSCTFontUIFontDesignRounded", CTFontCopyPostScriptName(round) as String)
    check((CTFontCopyPostScriptName(small) as String).hasSuffix("CompactRounded-Semibold") && design(small) == "NSCTFontUIFontDesignCompactRounded", CTFontCopyPostScriptName(small) as String)
    check(usage(small) == "UICTFontTextStyleEmphasizedBody" && copy(round, 2, 2).map { (CTFontCopyPostScriptName($0) as String).hasSuffix("Rounded-Heavy") } == true)
    let unknown = font(styled("Body", traits(0, "Bogus")))
    check(CTFontCopyPostScriptName(unknown) as String == ".SFNS-Regular" && design(unknown) == "NSCTFontUIFontDesignBogus")
    check(design(font(styled("Body", traits(0, "Default")))) == nil)
    // The font of user interfaces takes a design and bold by its traits as well.
    let system = CTFontCopyFontDescriptor(CTFontCreateUIFontForLanguage(.system, 13, nil)!)
    let bold = CTFontCreateWithFontDescriptor(CTFontDescriptorCreateCopyWithAttributes(system, traits(2, "Serif") as CFDictionary), 13, nil)
    check(CTFontCopyPostScriptName(bold) as String == ".NewYork-Bold" && usage(bold) == "CTFontSystemUISerifBold", "\(CTFontCopyPostScriptName(bold)) \(usage(bold) ?? "none")")
    // A style is of the platform that the attributes name.
    check(CTFontGetSize(font(styled("Body", ["NSCTFontTextStylePlatformAttribute" as CFString: 0]))) == 17 && CTFontGetSize(font(styled("Body", ["NSCTFontTextStylePlatformAttribute" as CFString: 3]))) == 13)
}

/// What descriptors say of themselves.
func checkDescriptorOptions() {
    let make: @convention(c) (UInt32, CGFloat, CFString?) -> Unmanaged<CTFontDescriptor>? = symbol("CTFontDescriptorCreateForUIType")
    let isInterface = symbol("CTFontDescriptorIsSystemUIFont", DescriptorTest.self), isInterfaceFont = symbol("CTFontIsSystemUIFont", FontTest.self)
    for type in UInt32(0) ..< 9 {
        guard let descriptor = make(type, 0, nil)?.takeRetainedValue(), let same = CTFontCreateUIFontForLanguage(CTFontUIFontType(rawValue: type)!, 0, nil) else { check(false, "type \(type)"); continue }
        check(options(descriptor) == (type < 2 ? 0x14 : 0x404), "type \(type) has \(String(options(descriptor), radix: 16))")
        check(CTFontCopyPostScriptName(font(descriptor)) == CTFontCopyPostScriptName(same) && CTFontGetSize(font(descriptor)) == CTFontGetSize(same))
        check(isInterface(descriptor) == (type >= 2) && isInterfaceFont(same) == (type >= 2))
    }
    check(options(styled("Body")) == 0x404 && isInterface(styled("Body")))
    let system = CTFontCreateUIFontForLanguage(.system, 20, nil)!, helvetica = CTFontCreateWithName("Helvetica" as CFString, 20, nil)
    check(options(CTFontCopyFontDescriptor(system)) == 0x8000_8404 && options(CTFontCopyFontDescriptor(helvetica)) == 0x8000_0000)
    check(style(system) == "CTFontRegularUsage" && style(helvetica) == nil && !isInterfaceFont(helvetica))
    check(options(made([kCTFontSizeAttribute: 12], 2)) == 2 && options(made([:], 3)) == 3)
    // One of them makes a font of user interfaces of a descriptor that names none.
    check(CTFontCopyPostScriptName(font(made([:], 0x400))) as String == ".SFNS-Regular" && CTFontCopyPostScriptName(font(made([:], 0))) as String == "Helvetica")
    check(isInterface(made([kCTFontNameAttribute: "Helvetica"], 0x400)) && !isInterface(made([kCTFontNameAttribute: "Helvetica"], 0)))

    let traits = symbol("CTFontDescriptorGetSymbolicTraits", DescriptorBits.self)
    let weigh: @convention(c) (CTFontDescriptor) -> CGFloat = symbol("CTFontDescriptorGetWeight")
    let bold = made([kCTFontNameAttribute: "Helvetica-Bold"], 0)
    check(traits(bold) == CTFontGetSymbolicTraits(font(bold)).rawValue && isNear(weigh(bold), 0.4) && isNear(weight(font(bold)), 0.4))
    check(traits(made([kCTFontTraitsAttribute: [kCTFontSymbolicTrait: 1]], 0)) == 1 && traits(made([kCTFontTraitsAttribute: [kCTFontWeightTrait: 0.3]], 0)) == 0)
    // The weight is of the font there is, not the one asked for.
    check(isNear(weigh(made([kCTFontFamilyNameAttribute: "Helvetica", kCTFontTraitsAttribute: [kCTFontWeightTrait: 0.3]], 0)), 0.4))
    check(isNear(weigh(made([kCTFontNameAttribute: "Helvetica", kCTFontTraitsAttribute: [kCTFontWeightTrait: 0.3]], 0)), 0))
}

/// Which fonts come with the system.
func checkSystemFiles() throws {
    let isApples = symbol("CTFontDescriptorIsAppleFont", DescriptorTest.self), original = "/System/Library/Fonts/Symbol.ttf"
    check(isApples(made([kCTFontNameAttribute: "Helvetica"], 0)) && !isApples(made([kCTFontNameAttribute: "NoFontHasThisName"], 0)))
    let copy = FileManager.default.temporaryDirectory.appendingPathComponent("CoreTextTests-\(UUID().uuidString).ttf")
    guard FileManager.default.fileExists(atPath: original) else { return }
    try FileManager.default.copyItem(atPath: original, toPath: copy.path)
    defer { try? FileManager.default.removeItem(at: copy) }
    func fileIsApples(_ url: URL) -> Bool? { (CTFontManagerCreateFontDescriptorsFromURL(url as CFURL) as? [CTFontDescriptor])?.first.map { isApples($0) } }
    check(fileIsApples(URL(fileURLWithPath: original)) == true && fileIsApples(copy) == false)
}

/// The heights a font says its glyphs may be drawn to.
func checkClippingMetrics() {
    let measure: @convention(c) (CTFont, Outputs, Outputs) -> Bool = symbol("CTFontGetClippingMetrics")
    for name in ["Helvetica", "Times New Roman", "Menlo-Regular"] {
        let font = CTFontCreateWithName(name as CFString, 24, nil)
        guard let table = CTFontCopyTable(font, CTFontTableTag(kCTFontTableOS2), []) as Data?, table.count > 77 else { check(false, name); continue }
        func unit(_ place: Int) -> CGFloat { CGFloat(Int(table[place]) << 8 | Int(table[place + 1])) * 24 / CGFloat(CTFontGetUnitsPerEm(font)) }
        var ascent: CGFloat = 0, descent: CGFloat = 0
        check(measure(font, &ascent, &descent) && isNear(ascent, unit(74)) && isNear(descent, unit(76)), "\(name): \(ascent) \(descent)")
    }
}

/// The languages of letters that need taller lines.
func checkTallLanguages() {
    let tallest = symbol("CTFontCopyTallestTextStyleLanguageForString", Text.self)
    func language(_ text: String) -> String? { tallest(text as CFString)?.takeRetainedValue() as String? }
    let letters: KeyValuePairs = ["က": "my", "ក": "km", "ಕ": "kn", "క": "te", "ཀ": "bo", "ক": "bn", "ક": "gu", "ਕ": "pa", "ก": "th", "ກ": "lo", "क": "hi", "ب": "ar", "ക": "ml",
                                  "କ": "or", "க": "ta", "Ế": "vi", "Å": "vi", "Ա": "hy", "ක": "si"]
    for (letter, name) in letters { check(language(letter) == name, "\(letter) is \(language(letter) ?? "none")") }
    for text in ["", "abc", "é", "日本語", "한국어", "Ж", "ω", "א", "0123", "๓", "١", "।", "😀"] { check(language(text) == nil, "\(text) is \(language(text) ?? "none")") }
    // The tallest, and the last of those as tall.
    let tiers = [["က", "ក", "ಕ", "క", "ཀ"], ["ক", "ક", "ਕ", "ก", "ກ", "क"], ["ب", "ക", "କ", "க", "Ế"], ["Ա", "ක"]]
    for (height, tier) in tiers.enumerated() {
        for letter in tier {
            for other in tier { check(language(letter + "a" + other) == language(other)) }
            for lower in tiers[(height + 1)...].joined() { check(language(letter + lower) == language(letter) && language(lower + letter) == language(letter)) }
        }
    }
    let copy: @convention(c) () -> Unmanaged<CFCharacterSet>? = symbol("CTFontCopySystemUIFontExcessiveLineHeightCharacterSet")
    let characters = copy()?.takeRetainedValue() as CharacterSet?
    check(letters.allSatisfy { characters?.contains($0.key.unicodeScalars.first!) == true } && ["\u{301}", "😀"].allSatisfy { characters?.contains($0) == true })
    check("aZ09 éЖω日".unicodeScalars.allSatisfy { characters?.contains($0) == false })
}

/// The rules that text of a language is composed by.
func checkCompositionLanguages() {
    let rules: @convention(c) (CFString?) -> UInt8 = symbol("CTParagraphStyleGetCompositionLanguageForLanguage")
    check(rules(nil) == 1)
    let expected: [String: UInt8] = ["": 1, "en": 1, "ko": 1, "JA": 1, "ja": 2, "ja-JP": 2, "zh": 3, "zh-Hans": 3, "zh-CN": 3, "zh-SG": 3, "zh-Hant": 4, "zh-TW": 4, "zh-HK": 4, "zh-MO": 4,
                                     "zh_TW": 4, "zh-Hans-HK": 3, "zh-Hant-CN": 4, "yue": 4, "yue-Hans": 3, "wuu": 3]
    for (language, number) in expected { check(rules(language as CFString) == number, "\(language) is \(rules(language as CFString))") }
}
