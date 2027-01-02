import Testing
@testable import UIKitPrivate

/// The use of each text style's font with a choice of traits, without the prefix, as the descriptors of Mac Catalyst 27.0
/// had it from `withSymbolicTraits(_:)`.
private let forms: [(DynamicTextStyle, [UInt32: String])] = [
    (.largeTitle, [0x40: "Title0", 0x42: "EmphasizedTitle0", 0x41: "Title0", 0x43: "EmphasizedTitle0", 0x8001: "ShortTitle0", 0x8002: "ShortEmphasizedTitle0", 0x8003: "ShortEmphasizedTitle0", 0x10000: "TallTitle0", 0x10001: "TallTitle0", 0x10002: "TallEmphasizedTitle0", 0x10003: "TallEmphasizedTitle0", 0x8040: "ShortTitle0", 0x18000: "Title0"]),
    (.title1, [0x40: "CondensedTitle1", 0x42: "CondensedTitle1", 0x41: "CondensedTitle1", 0x43: "CondensedTitle1", 0x8001: "ShortItalicTitle1", 0x8002: "ShortEmphasizedTitle1", 0x8003: "ShortEmphasizedItalicTitle1", 0x10000: "TallTitle1", 0x10001: "TallItalicTitle1", 0x10002: "TallEmphasizedTitle1", 0x10003: "TallEmphasizedItalicTitle1", 0x8040: "CondensedTitle1", 0x18000: "Title1"]),
    (.title2, [0x40: "CondensedTitle2", 0x42: "CondensedTitle2", 0x41: "CondensedTitle2", 0x43: "CondensedTitle2", 0x8001: "ShortItalicTitle2", 0x8002: "ShortEmphasizedTitle2", 0x8003: "ShortEmphasizedItalicTitle2", 0x10000: "TallTitle2", 0x10001: "TallItalicTitle2", 0x10002: "TallEmphasizedTitle2", 0x10003: "TallEmphasizedItalicTitle2", 0x8040: "CondensedTitle2", 0x18000: "Title2"]),
    (.title3, [0x40: "CondensedTitle3", 0x42: "CondensedTitle3", 0x41: "CondensedTitle3", 0x43: "CondensedTitle3", 0x8001: "ShortItalicTitle3", 0x8002: "ShortEmphasizedTitle3", 0x8003: "ShortEmphasizedItalicTitle3", 0x10000: "TallTitle3", 0x10001: "TallItalicTitle3", 0x10002: "TallEmphasizedTitle3", 0x10003: "TallEmphasizedItalicTitle3", 0x8040: "CondensedTitle3", 0x18000: "Title3"]),
    (.headline, [0x40: "CondensedHeadline", 0x42: "CondensedHeadline", 0x41: "CondensedHeadline", 0x43: "CondensedHeadline", 0x8001: "ShortItalicHeadline", 0x8002: "ShortEmphasizedHeadline", 0x8003: "ShortEmphasizedItalicHeadline", 0x10000: "TallHeadline", 0x10001: "TallHeadline", 0x10002: "TallEmphasizedHeadline", 0x10003: "TallEmphasizedHeadline", 0x8040: "CondensedHeadline", 0x18000: "Headline"]),
    (.subheadline, [0x40: "Subhead", 0x42: "EmphasizedSubhead", 0x41: "ItalicSubhead", 0x43: "EmphasizedSubhead", 0x8001: "ShortItalicSubhead", 0x8002: "ShortEmphasizedSubhead", 0x8003: "ShortEmphasizedSubhead", 0x10000: "Subhead", 0x10001: "ItalicSubhead", 0x10002: "EmphasizedSubhead", 0x10003: "EmphasizedSubhead", 0x8040: "ShortSubhead", 0x18000: "ShortSubhead"]),
    (.body, [0x40: "CondensedBody", 0x42: "CondensedBody", 0x41: "CondensedBody", 0x43: "CondensedBody", 0x8001: "ShortItalicBody", 0x8002: "ShortEmphasizedBody", 0x8003: "ShortEmphasizedItalicBody", 0x10000: "TallBody", 0x10001: "TallItalicBody", 0x10002: "TallEmphasizedBody", 0x10003: "TallEmphasizedItalicBody", 0x8040: "CondensedBody", 0x18000: "Body"]),
    (.callout, [0x40: "Callout", 0x42: "EmphasizedCallout", 0x41: "ItalicCallout", 0x43: "EmphasizedItalicCallout", 0x8001: "ShortItalicCallout", 0x8002: "ShortEmphasizedCallout", 0x8003: "ShortEmphasizedItalicCallout", 0x10000: "TallCallout", 0x10001: "TallItalicCallout", 0x10002: "TallEmphasizedCallout", 0x10003: "TallEmphasizedItalicCallout", 0x8040: "ShortCallout", 0x18000: "Callout"]),
    (.footnote, [0x40: "Footnote", 0x42: "EmphasizedFootnote", 0x41: "ItalicFootnote", 0x43: "EmphasizedFootnote", 0x8001: "ShortItalicFootnote", 0x8002: "ShortEmphasizedFootnote", 0x8003: "ShortEmphasizedFootnote", 0x10000: "Footnote", 0x10001: "ItalicFootnote", 0x10002: "EmphasizedFootnote", 0x10003: "EmphasizedFootnote", 0x8040: "ShortFootnote", 0x18000: "ShortFootnote"]),
    (.caption1, [0x40: "Caption1", 0x42: "EmphasizedCaption1", 0x41: "ItalicCaption1", 0x43: "EmphasizedItalicCaption1", 0x8001: "ShortItalicCaption1", 0x8002: "ShortEmphasizedCaption1", 0x8003: "ShortEmphasizedItalicCaption1", 0x10000: "TallCaption1", 0x10001: "TallItalicCaption1", 0x10002: "TallEmphasizedCaption1", 0x10003: "TallEmphasizedItalicCaption1", 0x8040: "ShortCaption1", 0x18000: "Caption1"]),
    (.caption2, [0x40: "Caption2", 0x42: "EmphasizedCaption2", 0x41: "ItalicCaption2", 0x43: "EmphasizedItalicCaption2", 0x8001: "ShortItalicCaption2", 0x8002: "ShortEmphasizedCaption2", 0x8003: "ShortEmphasizedItalicCaption2", 0x10000: "TallCaption2", 0x10001: "TallItalicCaption2", 0x10002: "TallEmphasizedCaption2", 0x10003: "TallEmphasizedItalicCaption2", 0x8040: "ShortCaption2", 0x18000: "Caption2"]),]

@Test func textStyleFormsOfTraits() {
    for (style, uses) in forms {
        for (traits, use) in uses {
            let form = TextStyleForm(style, traits: traits)
            #expect(form.usage == "UICTFontTextStyle" + use, "\(style) \(String(traits, radix: 16))")
            #expect(form.faceName == ".AppleSystemUIFace" + use)
            #expect(TextStyleForm(named: form.usage, italicTrait: form.isItalicByTrait) == form)
            #expect(TextStyleForm(named: form.faceName, italicTrait: form.isItalicByTrait) == form)
        }
    }
    #expect(TextStyleForm(.extraLargeTitle, traits: 0x8003).faceName == ".AppleSystemUIFaceEmphasizedItalicExtraLargeTitle")
    #expect(TextStyleForm(named: "CTFontRegularUsage") == nil && TextStyleForm(named: "UICTFontTextStyleNope") == nil)
}

@Test func textStyleFormWeightsAndLeading() {
    #expect(TextStyleForm(.body, traits: 0x40).weight == 0 && TextStyleForm(.title1, traits: 0x40).weight == 0.4)
    #expect(TextStyleForm(.headline, traits: 0).weight == 0.3 && TextStyleForm(.title3, traits: 2).weight == 0.3)
    // The body's font of 17 points has 22 points from line to line; the close form's 20 and the loose one's 24.
    for (traits, leading, twice) in [(UInt32(0), 1.979, 3.957), (0x8000, -0.021, -0.043), (0x1_0000, 3.979, 7.957)] {
        let form = TextStyleForm(.body, traits: traits)
        #expect(abs(form.leading(ascent: 16.185, descent: 3.8365, size: 17) - leading) < 0.001)
        #expect(abs(form.leading(ascent: 32.37, descent: 7.673, size: 34) - twice) < 0.001)
    }
}
