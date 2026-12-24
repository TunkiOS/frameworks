@testable import CoreTextPrivate
import Testing

@Suite struct FallbackTests {
    @Test(arguments: [("zh", "zh-Hans"), ("zh_TW", "zh-Hant"), ("zh-Hant-HK", "zh-HK"), ("zh-Hans-HK", "zh-Hans"), ("zh-MO", "zh-MO"), ("JA-jp", "ja"), ("ko", "ko")])
    func languagesOfFallbacks(tag: String, language: String) { #expect(FontCatalog.fallbackLanguage(tag) == language) }

    @Test(arguments: [(-1, "UltraCompressed"), (-0.4, "ExtraCompressed"), (-0.32, "Compressed"), (-0.2, "Condensed"), (-0.05, ""), (0, ""), (0.12, "SemiExpanded"), (0.2, "Expanded"), (9, "ExtraExpanded")])
    func widthsOfTraits(trait: Double, part: String) { #expect(SystemWidth(trait: trait).part == part) }
}
