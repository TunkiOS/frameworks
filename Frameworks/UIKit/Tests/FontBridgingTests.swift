import CoreText
import Foundation
import UIKit

// A UIFont and a CTFont are one object to a program. This repository's Core Text makes a UIFont for each font it hands
// out, and asks it for its own back, by methods it finds at run time. They are called here as it calls them, over the
// system's Core Text. That a CTFont is a UIFont of its name, size and measures, that the two are equal, and that
// descriptors are the same way, was observed on Mac Catalyst 27.0.

private func make(_ selector: String, of object: AnyObject) -> AnyObject? {
    NSClassFromString("UIKitFontBridge").map { $0 as AnyObject }?.perform(Selector(selector), with: object)?.takeUnretainedValue()
}

private func held(_ object: AnyObject, _ selector: String) -> AnyObject? { object.perform(Selector(selector))?.takeUnretainedValue() }

/// What Core Text hands the bridge: its own object, which this repository's keeps inside the UIKit one that programs are given.
private func own(_ object: AnyObject, _ selector: String) -> AnyObject { object.responds(to: Selector(selector)) ? held(object, selector) ?? object : object }

private func crossing(_ font: CTFont) -> UIFont? { make("fontWithCoreTextFont:", of: own(font, "_coreTextFont")) as? UIFont }

func runFontBridgingTests() {
    let source = CTFontCreateWithName("Palatino-Italic" as CFString, 20, nil)
    guard let font = crossing(source) else { return check(false, "Core Text can make a UIFont") }
    check(font.fontName == "Palatino-Italic" && font.familyName == "Palatino" && font.pointSize == 20, "it has the font's name and size")
    check(abs(font.ascender - CTFontGetAscent(source)) < 0.01 && abs(font.descender + CTFontGetDescent(source)) < 0.01, "and its measures")
    check(held(font, "_coreTextFont") === own(source, "_coreTextFont"), "it gives the same font back")
    check(font == UIFont(name: "Palatino-Italic", size: 20) && font.hash == UIFont(name: "Palatino-Italic", size: 20)?.hash, "it equals the font of its name")
    check(font != UIFont(name: "Palatino-Italic", size: 21), "but not at another size")
    check(UIFont(name: "No Such Font", size: 20) == nil, "a name no font has gives nil")
    check(font.withSize(30).pointSize == 30 && font.withSize(30).fontName == "Palatino-Italic", "it can be made larger")

    var slant = CGAffineTransform(a: 1, b: 0, c: 0.3, d: 2, tx: 0, ty: 0)
    let slanted = crossing(CTFontCreateWithName("Helvetica" as CFString, 10, &slant))
    check(slanted?.pointSize == 20 && slanted != UIFont(name: "Helvetica", size: 20), "a matrix is part of the font")
    check(slanted?.withSize(40).pointSize == 40, "and stays when it is made larger")

    let system = CTFontCreateUIFontForLanguage(.system, 17, nil)!
    check(crossing(system) == UIFont.systemFont(ofSize: 17), "the system's fonts are equal")

    if let data = try? NSKeyedArchiver.archivedData(withRootObject: font, requiringSecureCoding: true) {
        check((try? NSKeyedUnarchiver.unarchivedObject(ofClass: UIFont.self, from: data)) == font, "it can be archived")
    } else {
        check(false, "it can be archived")
    }

    let attributes: [CFString: Any] = [kCTFontNameAttribute: "Palatino-Italic", kCTFontSizeAttribute: 14]
    let described = CTFontDescriptorCreateWithAttributes(attributes as CFDictionary)
    guard let descriptor = make("fontDescriptorWithCoreTextFontDescriptor:", of: own(described, "_coreTextFontDescriptor")) as? UIFontDescriptor else {
        return check(false, "Core Text can make a UIFontDescriptor")
    }
    check(descriptor.postscriptName == "Palatino-Italic" && descriptor.pointSize == 14 && descriptor.fontAttributes.count == 2, "it has the descriptor's attributes")
    check(descriptor == UIFontDescriptor(name: "Palatino-Italic", size: 14), "it equals one of the same attributes")
    check(held(descriptor, "_coreTextFontDescriptor") === own(described, "_coreTextFontDescriptor"), "it gives the same descriptor back")
    check(UIFont(descriptor: descriptor, size: 0) == font.withSize(14), "it makes the font")
    check(descriptor.withSize(18).pointSize == 18 && descriptor.withSize(18).postscriptName == "Palatino-Italic", "and can be changed")

    let tripled = UIFontDescriptor(name: "Helvetica", matrix: CGAffineTransform(scaleX: 3, y: 3))
    let numbers = held(tripled, "_coreTextFontDescriptor").flatMap { CTFontDescriptorCopyAttribute(unsafeBitCast($0, to: CTFontDescriptor.self), kCTFontMatrixAttribute) } as? Data
    check(numbers?.count == 48 && numbers?.withUnsafeBytes { $0.loadUnaligned(as: CGFloat.self) } == 3, "a descriptor's matrix is Core Text's numbers")
}
