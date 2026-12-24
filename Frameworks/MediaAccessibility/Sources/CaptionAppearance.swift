import CoreGraphics
import CoreText
import Foundation
import MediaAccessibilityPrivate

// The style captions are drawn in, as Core Graphics colors and Core Text font descriptors. The styles and the choices
// of the process are the private module's; what is here turns them into the other frameworks' objects.

private let settings = CaptionSettings.shared

/// Says through `behavior`, when there is somewhere to say it, whether the content's own style goes first.
private func report(_ prefersContent: Bool, _ behavior: UnsafeMutablePointer<MACaptionAppearanceBehavior>?) {
    behavior?.pointee = prefersContent ? .useContentIfAvailable : .useValue
}

private func color(_ setting: CaptionSetting<CaptionColor>, _ behavior: UnsafeMutablePointer<MACaptionAppearanceBehavior>?) -> Unmanaged<CGColor> {
    report(setting.prefersContent, behavior)
    let parts = [CGFloat(setting.value.red), CGFloat(setting.value.green), CGFloat(setting.value.blue), 1]
    return Unmanaged.passRetained(CGColor(colorSpace: CGColorSpaceCreateDeviceRGB(), components: parts)!)
}

private func number(_ setting: CaptionSetting<Double>, _ behavior: UnsafeMutablePointer<MACaptionAppearanceBehavior>?) -> CGFloat {
    report(setting.prefersContent, behavior)
    return CGFloat(setting.value)
}

/// The color of caption text in a domain, and whether content with a color of its own keeps it.
@_cdecl("MACaptionAppearanceCopyForegroundColor")
public func foregroundColor(_ domain: MACaptionAppearanceDomain,
                                                   _ behavior: UnsafeMutablePointer<MACaptionAppearanceBehavior>?) -> Unmanaged<CGColor> {
    color(settings.style(domain: domain.rawValue).foreground, behavior)
}

/// The color right behind caption text. It is opaque: how much shows is MACaptionAppearanceGetBackgroundOpacity's answer.
@_cdecl("MACaptionAppearanceCopyBackgroundColor")
public func backgroundColor(_ domain: MACaptionAppearanceDomain,
                                                   _ behavior: UnsafeMutablePointer<MACaptionAppearanceBehavior>?) -> Unmanaged<CGColor> {
    color(settings.style(domain: domain.rawValue).background, behavior)
}

/// The color of the area around all the lines of a caption.
@_cdecl("MACaptionAppearanceCopyWindowColor")
public func windowColor(_ domain: MACaptionAppearanceDomain,
                                               _ behavior: UnsafeMutablePointer<MACaptionAppearanceBehavior>?) -> Unmanaged<CGColor> {
    color(settings.style(domain: domain.rawValue).window, behavior)
}

/// How opaque caption text is, from 0 to 1.
@c @implementation
public func MACaptionAppearanceGetForegroundOpacity(_ domain: MACaptionAppearanceDomain,
                                                    _ behavior: UnsafeMutablePointer<MACaptionAppearanceBehavior>?) -> CGFloat {
    number(settings.style(domain: domain.rawValue).foregroundOpacity, behavior)
}

/// How opaque the color behind caption text is.
@c @implementation
public func MACaptionAppearanceGetBackgroundOpacity(_ domain: MACaptionAppearanceDomain,
                                                    _ behavior: UnsafeMutablePointer<MACaptionAppearanceBehavior>?) -> CGFloat {
    number(settings.style(domain: domain.rawValue).backgroundOpacity, behavior)
}

/// How opaque the area around the lines of a caption is.
@c @implementation
public func MACaptionAppearanceGetWindowOpacity(_ domain: MACaptionAppearanceDomain,
                                                _ behavior: UnsafeMutablePointer<MACaptionAppearanceBehavior>?) -> CGFloat {
    number(settings.style(domain: domain.rawValue).windowOpacity, behavior)
}

/// The radius of the corners of the area around a caption, in points.
@c @implementation
public func MACaptionAppearanceGetWindowRoundedCornerRadius(_ domain: MACaptionAppearanceDomain,
                                                            _ behavior: UnsafeMutablePointer<MACaptionAppearanceBehavior>?) -> CGFloat {
    number(settings.style(domain: domain.rawValue).cornerRadius, behavior)
}

/// The size of caption text as a multiple of the size the content asks for.
@c @implementation
public func MACaptionAppearanceGetRelativeCharacterSize(_ domain: MACaptionAppearanceDomain,
                                                        _ behavior: UnsafeMutablePointer<MACaptionAppearanceBehavior>?) -> CGFloat {
    number(settings.style(domain: domain.rawValue).relativeSize, behavior)
}

/// How the edges of caption text are drawn.
@c @implementation
public func MACaptionAppearanceGetTextEdgeStyle(_ domain: MACaptionAppearanceDomain,
                                                _ behavior: UnsafeMutablePointer<MACaptionAppearanceBehavior>?) -> MACaptionAppearanceTextEdgeStyle {
    let edge = settings.style(domain: domain.rawValue).edge
    report(edge.prefersContent, behavior)
    return MACaptionAppearanceTextEdgeStyle(rawValue: edge.value.rawValue) ?? .undefined
}

/// A descriptor of the face one kind of caption font is drawn in. It names the face and the width of the text's
/// outline, and no size.
@_cdecl("MACaptionAppearanceCopyFontDescriptorForStyle")
public func fontDescriptor(_ domain: MACaptionAppearanceDomain,
                                                          _ behavior: UnsafeMutablePointer<MACaptionAppearanceBehavior>?,
                                                          _ fontStyle: MACaptionAppearanceFontStyle) -> Unmanaged<CTFontDescriptor> {
    let font = settings.style(domain: domain.rawValue).font(style: fontStyle.rawValue)
    report(font.prefersContent, behavior)
    var attributes: [String: Any] = [kCTFontNameAttribute as String: font.face.name, "MACaptionFontAttributeStrokeWidth": font.strokeWidth]
    if let usage = font.face.usage { attributes["NSCTFontUIUsageAttribute"] = usage }
    return Unmanaged.passRetained(CTFontDescriptorCreateWithAttributes(attributes as CFDictionary))
}

/// Whether the style of a domain is one somebody changed.
@c @implementation
public func MACaptionAppearanceIsCustomized(_ domain: MACaptionAppearanceDomain) -> Bool {
    settings.style(domain: domain.rawValue).isCustomized
}

/// When a domain shows captions.
@c @implementation
public func MACaptionAppearanceGetDisplayType(_ domain: MACaptionAppearanceDomain) -> MACaptionAppearanceDisplayType {
    MACaptionAppearanceDisplayType(rawValue: settings.display(domain: domain.rawValue).rawValue) ?? .forcedOnly
}

/// Sets when a domain shows captions, for this process. A number that is no display type changes nothing.
@c @implementation
public func MACaptionAppearanceSetDisplayType(_ domain: MACaptionAppearanceDomain, _ displayType: MACaptionAppearanceDisplayType) {
    guard let display = CaptionDisplay(rawValue: displayType.rawValue) else { return }
    settings.setDisplay(display, domain: domain.rawValue)
}

/// Puts a language in front of the ones picked for captions. Answers false for text that isn't a language tag.
@_cdecl("MACaptionAppearanceAddSelectedLanguage")
public func addSelectedLanguage(_ domain: MACaptionAppearanceDomain, _ language: NSString) -> Bool {
    settings.addLanguage(language as String, domain: domain.rawValue)
}

/// The languages picked for captions, the latest first.
@_cdecl("MACaptionAppearanceCopySelectedLanguages")
public func selectedLanguages(_ domain: MACaptionAppearanceDomain) -> Unmanaged<CFArray> {
    Unmanaged.passRetained(settings.languages(domain: domain.rawValue) as CFArray)
}

/// The characteristics a caption track should have to be preferred. There are none: nothing here asks for captions
/// made for people who can't hear.
@_cdecl("MACaptionAppearanceCopyPreferredCaptioningMediaCharacteristics")
public func preferredCaptioningCharacteristics(_ domain: MACaptionAppearanceDomain) -> Unmanaged<CFArray> {
    Unmanaged.passRetained([String]() as CFArray)
}

/// Tells assistive software which captions are on screen. Nothing listens here.
@_cdecl("MACaptionAppearanceDidDisplayCaptions")
public func didDisplayCaptions(_ strings: NSArray) {}

/// The identifiers of the caption profiles, in the order they are listed.
@_cdecl("MACaptionAppearanceCopyProfileIDs")
public func profileIDs() -> Unmanaged<CFArray> {
    Unmanaged.passRetained(CaptionProfile.builtIn.map(\.id) as CFArray)
}

/// The name of a profile, or nil for an identifier no profile has.
@_cdecl("MACaptionAppearanceCopyProfileName")
public func profileName(_ profileID: NSString) -> Unmanaged<CFString>? {
    let id = profileID as String
    return CaptionProfile.builtIn.first { $0.id == id }?.name.map { Unmanaged.passRetained($0 as CFString) }
}

/// The identifier of the profile the user's domain is answered with.
@_cdecl("MACaptionAppearanceCopyActiveProfileID")
public func activeProfileID() -> Unmanaged<CFString> {
    Unmanaged.passRetained(settings.activeProfileID as CFString)
}

/// Makes a profile the one in use, for this process.
@_cdecl("MACaptionAppearanceSetActiveProfileID")
public func setActiveProfile(_ profileID: NSString) {
    settings.setActiveProfile(id: profileID as String)
}

/// Runs a block with a profile in use: the user's domain is answered with that profile until the block ends.
@_cdecl("MACaptionAppearanceExecuteBlockForProfileID")
public func executeBlock(_ profileID: NSString, _ aBlock: @convention(block) () -> Void) {
    settings.withProfile(id: profileID as String) { aBlock() }
}
