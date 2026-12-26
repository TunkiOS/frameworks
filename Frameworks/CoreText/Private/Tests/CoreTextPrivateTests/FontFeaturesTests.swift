#if canImport(CoreText)
import CoreText
import CoreTextPrivate
import Foundation
import Testing

/// The settings of a font, beside those Core Text gives for the same.
struct FontFeaturesTests {

    @Test(arguments: ["HiraginoSans-W3", "ArialMT", "AppleSDGothicNeo-Regular", "Avenir-Book"])
    func sameAsCoreText(_ name: String) throws {
        let wanted: [[FontFeatures.Setting?]] = [
            [.init(tag: "kern", value: 0)], [.init(tag: "kern")], [.init(type: 22, selector: 8)], [.init(type: 22, selector: 8, tag: "kern", value: 0)],
            [.init(tag: "vpal")], [.init(tag: "vhal")], [.init(tag: "vkrn")], [.init(tag: "vpal", value: 0)], [.init(tag: "vert", value: 0)],
            [.init(tag: "vrt2", value: 0)], [.init(tag: "palt"), .init(type: 22, selector: 8)], [.init(type: 22, selector: 8), .init(tag: "palt")],
            [.init(tag: "hkna"), .init(tag: "vkna")], [.init(tag: "vkna"), .init(tag: "hkna")],
        ]
        let plain = CTFontCreateWithName(name as CFString, 20, nil)
        let ours = try #require(SizedFont(named: name, size: 20))
        for case let settings in wanted.map({ $0.compactMap { $0 } }) {
            let native = settings.map { setting in
                var dictionary: [CFString: Any] = [:]
                dictionary[kCTFontFeatureTypeIdentifierKey] = setting.type
                dictionary[kCTFontFeatureSelectorIdentifierKey] = setting.selector
                if let tag = setting.tag { (dictionary[kCTFontOpenTypeFeatureTag], dictionary[kCTFontOpenTypeFeatureValue]) = (tag, setting.value) }
                return dictionary
            }
            let set = CTFontCreateCopyWithAttributes(plain, 20, nil, CTFontDescriptorCreateWithAttributes([kCTFontFeatureSettingsAttribute: native] as CFDictionary))
            let theirs = (CTFontCopyFeatureSettings(set) as? [[CFString: Any]] ?? []).compactMap {
                FontFeatures.Setting(type: $0[kCTFontFeatureTypeIdentifierKey] as? Int, selector: $0[kCTFontFeatureSelectorIdentifierKey] as? Int,
                                     tag: $0[kCTFontOpenTypeFeatureTag] as? String, value: $0[kCTFontOpenTypeFeatureValue] as? Int ?? 1)
            }
            #expect(FontFeatures.settings(settings, in: ours.typeface.tables) == theirs, "\(settings)")
        }
    }
}
#endif
