import CoreGraphics
import CoreText
import Foundation

private func names(_ descriptors: CFArray?) -> [String]? {
    (descriptors as? [CTFontDescriptor])?.map { CTFontDescriptorCopyAttribute($0, kCTFontNameAttribute) as! String }
}
private func matches(_ collection: CTFontCollection) -> [String]? { names(CTFontCollectionCreateMatchingFontDescriptors(collection)) }
private let helvetica = ["Helvetica", "Helvetica-Oblique", "Helvetica-Light", "Helvetica-LightOblique", "Helvetica-Bold", "Helvetica-BoldOblique"]
private let courier = ["Courier", "Courier-Oblique", "Courier-Bold", "Courier-BoldOblique"]

func checkCollections() {
    let family = descriptor([kCTFontFamilyNameAttribute: "Helvetica"]), other = descriptor([kCTFontFamilyNameAttribute: "Courier"]), bold = descriptor([kCTFontNameAttribute: "Helvetica-Bold"])
    let all = CTFontCollectionCreateFromAvailableFonts(nil), both = CTFontCollectionCreateWithFontDescriptors([family, other] as CFArray, nil)
    check(CFGetTypeID(all) == CTFontCollectionGetTypeID() && CFEqual(both, CTFontCollectionCreateWithFontDescriptors([family, other] as CFArray, nil)))
    check(matches(all).map { Set(helvetica).isSubset(of: $0) && !$0.contains { $0.hasPrefix(".") } } ?? false)
    check((CTFontCollectionCopyQueryDescriptors(all) as? [CTFontDescriptor])?.count == 1 && CTFontCollectionCopyExclusionDescriptors(all) == nil)
    check(matches(both) == helvetica + courier, "\(matches(both) ?? [])")
    check(names(CTFontCollectionCreateMatchingFontDescriptorsForFamily(all, "Gill Sans" as CFString, nil))
        == ["GillSans", "GillSans-Italic", "GillSans-Light", "GillSans-LightItalic", "GillSans-SemiBold", "GillSans-SemiBoldItalic", "GillSans-Bold", "GillSans-BoldItalic", "GillSans-UltraBold"])
    check(CTFontCollectionCreateMatchingFontDescriptorsForFamily(both, "Times" as CFString, nil) == nil)
    // Nothing has no fonts, and no list of them.
    check(matches(CTFontCollectionCreateWithFontDescriptors(nil, nil)) == nil && matches(CTFontCollectionCreateWithFontDescriptors([descriptor([kCTFontFamilyNameAttribute: "No Such"])] as CFArray, nil)) == nil)

    let twice = [bold, bold, family] as CFArray, once = [kCTFontCollectionRemoveDuplicatesOption: true] as CFDictionary
    check(matches(CTFontCollectionCreateWithFontDescriptors(twice, nil))?.count == 8 && matches(CTFontCollectionCreateWithFontDescriptors(twice, once)) == helvetica)
    check(names(CTFontCollectionCreateMatchingFontDescriptorsWithOptions(CTFontCollectionCreateWithFontDescriptors(twice, nil), once)) == helvetica)
    check(matches(CTFontCollectionCreateCopyWithFontDescriptors(both, [bold] as CFArray, nil)) == helvetica + courier + ["Helvetica-Bold"])

    let changed = CTFontCollectionCreateMutableCopy(both)
    CTFontCollectionSetExclusionDescriptors(changed, [bold] as CFArray)
    CTFontCollectionSetQueryDescriptors(changed, [family] as CFArray)
    check(matches(changed) == helvetica.filter { $0 != "Helvetica-Bold" } && matches(both) == helvetica + courier)
    check(names(CTFontCollectionCreateMatchingFontDescriptorsSortedWithCallback(both, { first, second, _ in
        let names = [first, second].map { CTFontDescriptorCopyAttribute($0, kCTFontNameAttribute) as! String }
        return names[0] < names[1] ? .compareGreaterThan : names[0] > names[1] ? .compareLessThan : .compareEqualTo
    }, nil)) == (helvetica + courier).sorted(by: >))

    func values(_ key: CFString, _ options: CTFontCollectionCopyOptions) -> NSArray { CTFontCollectionCopyFontAttribute(both, key, options) }
    check(values(kCTFontFamilyNameAttribute, .unique) == ["Helvetica", "Courier"] && values(kCTFontFamilyNameAttribute, .standardSort).firstObject as? String == "Helvetica")
    check(values(kCTFontCascadeListAttribute, []).count == 10 && values(kCTFontCascadeListAttribute, [])[0] is NSNull)
    let each = CTFontCollectionCopyFontAttributes(both, [kCTFontNameAttribute, kCTFontStyleNameAttribute] as NSSet, []) as NSArray
    check(each.count == 10 && each[0] as? NSDictionary == [kCTFontNameAttribute: "Helvetica", kCTFontStyleNameAttribute: "Regular"])
}

func checkManager() {
    let families = CTFontManagerCopyAvailableFontFamilyNames() as! [String], fonts = CTFontManagerCopyAvailablePostScriptNames() as! [String]
    check(Set(["Helvetica", "Al Nile", "Times New Roman"]).isSubset(of: families) && Set(families).count == families.count && !families.contains { $0.hasPrefix(".") })
    check(Set(helvetica).isSubset(of: fonts))
    // A URL is of a font, by its name, and not only of its file.
    check((CTFontManagerCopyAvailableFontURLs() as! [URL]).contains { $0.path == "/System/Library/Fonts/Helvetica.ttc" && $0.fragment == "postscript-name=Helvetica-Bold" })
    func compare(_ first: NSString, _ second: NSString) -> Int {
        withExtendedLifetime((first, second)) { CTFontManagerCompareFontFamilyNames(Unmanaged.passUnretained(first).toOpaque(), Unmanaged.passUnretained(second).toOpaque(), nil).rawValue }
    }
    check(compare("a", "B") == -1 && compare("A", "a") == 0 && compare("Font 10", "Font 2") == 1 && compare("\u{E9}", "f") == -1)

    let file = URL(fileURLWithPath: "/System/Library/Fonts/Helvetica.ttc") as CFURL, missing = URL(fileURLWithPath: "/no/such.ttf") as CFURL
    check(names(CTFontManagerCreateFontDescriptorsFromURL(file)).map(Set.init) == Set(helvetica) && CTFontManagerCreateFontDescriptorsFromURL(missing) == nil)
    check(CTFontManagerIsSupportedFont(file) && !CTFontManagerIsSupportedFont(missing))
    check(CTFontManagerGetScopeForURL(file) == .persistent && CTFontManagerGetScopeForURL(missing) == .none)
    let data = NSData(contentsOfFile: "/System/Library/Fonts/Helvetica.ttc")!, nothing = Data("x".utf8) as CFData
    check(names(CTFontManagerCreateFontDescriptorsFromData(data))?.count == 6 && names([CTFontManagerCreateFontDescriptorFromData(data)!] as CFArray) == ["Helvetica"])
    check(CFArrayGetCount(CTFontManagerCreateFontDescriptorsFromData(nothing)) == 0 && CTFontManagerCreateFontDescriptorFromData(nothing) == nil)
    checkNamedStyles()
}

/// A variable font's file has a font for each style it names, in the font's order, and so has its data.
private func checkNamedStyles() {
    let path = "/System/Library/Fonts/Supplemental/Skia.ttf"
    guard let data = NSData(contentsOfFile: path) else { return }
    let styles = ["Skia-Regular_Black", "Skia-Regular_Extended", "Skia-Regular_Condensed", "Skia-Regular_Light", "Skia-Regular", "Skia-Regular_Black-Extended",
                  "Skia-Regular_Light-Extended", "Skia-Regular_Black-Condensed", "Skia-Regular_Light-Condensed", "Skia-Regular_Bold"]
    let descriptors = CTFontManagerCreateFontDescriptorsFromURL(URL(fileURLWithPath: path) as CFURL)
    check(names(descriptors) == styles, "\(names(descriptors) ?? [])")
    check(names(CTFontManagerCreateFontDescriptorsFromData(data)) == styles)
    // One font of data is the one without a change to its axes.
    check(names([CTFontManagerCreateFontDescriptorFromData(data)!] as CFArray) == ["Skia-Regular"])
    let widths = (descriptors as! [CTFontDescriptor]).prefix(3).map { descriptor -> Double in
        let font = CTFontCreateWithFontDescriptor(descriptor, 100, nil)
        var letter = CTFontGetGlyphWithName(font, "A" as CFString)
        return CTFontGetAdvancesForGlyphs(font, .horizontal, &letter, nil, 1)
    }
    check(widths[2] < widths[0] && widths[0] < widths[1], "\(widths)")
    // They say where they are on the axes, which is nowhere for the font as it is, and nothing for one without axes.
    let places = (descriptors as! [CTFontDescriptor]).map { CTFontDescriptorCopyAttribute($0, kCTFontVariationAttribute) as? [Int: Double] }
    check(places[1]?.keys.map { $0 } == [0x7764_7468] && places[4] == [:] && places[5]?.count == 2, "\(places)")
    check(CTFontDescriptorCopyAttribute(descriptor([kCTFontNameAttribute: "Helvetica"]), kCTFontVariationAttribute) == nil)
    let file = descriptor([kCTFontURLAttribute: URL(fileURLWithPath: path)])
    check(names(CTFontDescriptorCreateMatchingFontDescriptors(file, nil)).map(Set.init) == Set(styles))
}

func checkRegistering() {
    let folder = FileManager.default.temporaryDirectory.appendingPathComponent("CoreTextTests-\(UUID().uuidString)")
    try! FileManager.default.createDirectory(at: folder, withIntermediateDirectories: true)
    defer { try? FileManager.default.removeItem(at: folder) }
    let good = folder.appendingPathComponent("good.ttf"), bad = folder.appendingPathComponent("bad.ttf"), missing = folder.appendingPathComponent("missing.ttf"), missing2 = folder.appendingPathComponent("missing2.ttf")
    try! FileManager.default.copyItem(atPath: "/System/Library/Fonts/Geneva.ttf", toPath: good.path)
    try! Data("x".utf8).write(to: bad)

    func set(_ url: URL, _ isRegistered: Bool, _ scope: CTFontManagerScope = .process) -> (domain: String, code: Int)? {
        var error: Unmanaged<CFError>?
        let isDone = isRegistered ? CTFontManagerRegisterFontsForURL(url as CFURL, scope, &error) : CTFontManagerUnregisterFontsForURL(url as CFURL, scope, &error)
        let failure = error?.takeRetainedValue()
        check(isDone == (failure == nil))
        return failure.map { (CFErrorGetDomain($0) as String, CFErrorGetCode($0)) }
    }
    // What a family matches is the same asked again, and as before once a copy of its file was registered and taken away. With the
    // copy the system matches both files, and ours one of them (see the README).
    func matched() -> [String] {
        let found = CTFontDescriptorCreateMatchingFontDescriptors(descriptor([kCTFontFamilyNameAttribute: "Geneva"]), nil) as? [CTFontDescriptor] ?? []
        return found.compactMap { (CTFontDescriptorCopyAttribute($0, kCTFontURLAttribute) as? URL)?.lastPathComponent }
    }
    let before = matched()
    check(before == ["Geneva.ttf"] && matched() == before, "\(before)")
    check(set(good, true) == nil && !matched().isEmpty && Set(matched()).isSubset(of: ["good.ttf", "Geneva.ttf"]) && matched() == matched(), "\(matched())")
    check(set(good, false) == nil && matched() == before, "\(matched())")
    check(set(good, true) == nil && CTFontManagerGetScopeForURL(good as CFURL) == .process)
    check(set(good, true)?.code == CTFontManagerError.alreadyRegistered.rawValue && set(good, true)?.domain == kCTFontManagerErrorDomain as String)
    check(set(good, false) == nil && set(good, false)?.code == CTFontManagerError.notRegistered.rawValue)
    check(set(missing, true)?.code == CTFontManagerError.fileNotFound.rawValue && set(bad, true)?.code == CTFontManagerError.unrecognizedFormat.rawValue)
    check(set(good, true, .none).map { $0.domain == NSOSStatusErrorDomain && $0.code == -50 } ?? false)

    // Several at once: each failure is an error, but for files that weren't registered, which are in one.
    func summary(_ errors: CFArray?) -> [String] {
        (errors as? [NSError] ?? []).map { "\($0.code) \(($0.userInfo[kCTFontManagerErrorFontURLsKey as String] as? [URL] ?? []).map(\.lastPathComponent).joined(separator: " "))" }
    }
    var errors: Unmanaged<CFArray>?
    check(!CTFontManagerRegisterFontsForURLs([missing, good, missing2] as CFArray, .process, &errors))
    check(summary(errors?.takeRetainedValue()) == ["101 missing.ttf", "101 missing2.ttf"])
    errors = nil
    check(!CTFontManagerUnregisterFontsForURLs([missing, good, missing2] as CFArray, .process, &errors))
    check(summary(errors?.takeRetainedValue()) == ["201 missing.ttf missing2.ttf"])

    // The block is called before the function returns.
    var told: [String]?
    CTFontManagerRegisterFontURLs([good] as CFArray, .process, true) { told = summary($0); return $1 }
    check(told == [])
    CTFontManagerUnregisterFontURLs([good] as CFArray, .process) { told = summary($0); return $1 }
    CTFontManagerUnregisterFontURLs([good] as CFArray, .process) { told = summary($0); return $1 }
    check(told == ["201 good.ttf"])
    CTFontManagerRegisterFontURLs([] as CFArray, .process, true) { told = ($0 as! [NSError]).map { "\($0.domain) \($0.code)" }; return $1 }
    check(told == ["NSPOSIXErrorDomain 22"])
    let descriptors = CTFontManagerCreateFontDescriptorsFromURL(good as CFURL)!
    CTFontManagerRegisterFontDescriptors(descriptors, .process, true) { told = summary($0); return $1 }
    check(told == [] && CTFontManagerGetScopeForURL(good as CFURL) == .process)
    CTFontManagerUnregisterFontDescriptors(descriptors, .process) { told = summary($0); return $1 }
    check(told == [] && CTFontManagerGetScopeForURL(good as CFURL) == .none)
    CTFontManagerRegisterFontDescriptors([descriptor([kCTFontNameAttribute: "Nope"])] as CFArray, .process, true) { told = summary($0); return $1 }
    check(told == ["303 "])

    checkGraphicsFonts(good)
}

/// Graphics fonts can be registered where Core Graphics has them.
private func checkGraphicsFonts(_ url: URL) {
    guard dlsym(UnsafeMutableRawPointer(bitPattern: -2), "CGFontCreateWithDataProvider") != nil, let font = CGDataProvider(url: url as CFURL).flatMap({ CGFont($0) }) else { return }
    var error: Unmanaged<CFError>?
    check(CTFontManagerRegisterGraphicsFont(font, &error) && CTFontManagerRegisterGraphicsFont(font, &error) && CTFontManagerUnregisterGraphicsFont(font, &error) && error == nil)
    check(!CTFontManagerUnregisterGraphicsFont(font, &error) && error.map { CFErrorGetCode($0.takeRetainedValue()) } == -1)
}
