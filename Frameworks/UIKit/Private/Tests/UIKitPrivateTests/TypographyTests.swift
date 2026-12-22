import Testing
@testable import UIKitPrivate

// Dynamic Type sizes from the Human Interface Guidelines' table for iOS.
@Test func textStyleSizesAtLarge() {
    let sizes = DynamicTextStyle.allCases.map { $0.pointSize() }
    #expect(sizes == [34, 28, 22, 20, 17, 15, 17, 16, 13, 12, 11])
    #expect(DynamicTextStyle.headline.weight == 0.3)
    #expect(DynamicTextStyle.body.weight == 0)
}

@Test func textStyleSizesAcrossCategories() {
    #expect(DynamicTextStyle.body.pointSize(in: .extraSmall) == 14)
    #expect(DynamicTextStyle.body.pointSize(in: .extraExtraExtraLarge) == 23)
    #expect(DynamicTextStyle.body.pointSize(in: .accessibilityExtraExtraExtraLarge) == 53)
    #expect(DynamicTextStyle.caption2.pointSize(in: .small) == 11)
    #expect(DynamicTextStyle.largeTitle.pointSize(in: .unspecified) == 34)
}

@Test func categoriesOrder() {
    #expect(ContentSizeCategory.compare(.small, .large) == -1)
    #expect(ContentSizeCategory.compare(.accessibilityMedium, .extraExtraExtraLarge) == 1)
    #expect(ContentSizeCategory.compare(.unspecified, .large) == 0)
    #expect(ContentSizeCategory.accessibilityMedium.isAccessibilityCategory)
    #expect(!ContentSizeCategory.extraExtraExtraLarge.isAccessibilityCategory)
    #expect(!ContentSizeCategory.unspecified.isAccessibilityCategory)
}

@Test func scalingFollowsTheStyle() {
    let body = FontScaling(style: .body)
    #expect(body.scaled(10, in: .large) == 10)
    #expect(abs(body.scaled(17, in: .extraLarge) - 19) < 0.0001)
    #expect(body.scaledSize(17, maximum: 18, in: .extraLarge) == 18)
    #expect(abs(body.scaledSize(17, maximum: 0, in: .accessibilityExtraLarge) - 40) < 0.0001)
}

@Test func spellingFindsAndGuesses() {
    let dictionary = SpellingDictionary(words: ["this", "is", "a", "test", "of", "the", "checker", "set"])
    let text = "Thsi is a tset of teh checker"
    #expect(dictionary.firstMisspelled(in: text, from: 0, wrap: false).word?.location == 0)
    #expect(dictionary.firstMisspelled(in: text, from: 10, wrap: false).word?.location == 18)
    #expect(dictionary.firstMisspelled(in: text, from: 20, wrap: false).word == nil)
    #expect(dictionary.firstMisspelled(in: text, from: 20, wrap: true).word?.location == 0)
    #expect(dictionary.guesses(for: "tset").contains("test"))
}

// Label sizes, read from the system's UILabel with Helvetica 12 text on Mac Catalyst 27.0 at scale 2.
@Test func labelSizesRoundUpToPixels() {
    #expect(LabelLayout.roundedUp(57.1, scale: 2) == 57.5)
    #expect(LabelLayout.roundedUp(57.5, scale: 2) == 57.5)
    #expect(LabelLayout.roundedUp(13.8, scale: 1) == 14)
    #expect(LabelLayout.roundedUp(0, scale: 2) == 0)
}

@Test func labelWrappingWidth() {
    #expect(LabelLayout.wrappingWidth(lines: 1, offered: 60, preferred: 80) == nil)
    #expect(LabelLayout.wrappingWidth(lines: 0, offered: 60, preferred: 80) == 60)
    #expect(LabelLayout.wrappingWidth(lines: 0, offered: 0, preferred: 80) == 80)
    #expect(LabelLayout.wrappingWidth(lines: 2, offered: 0, preferred: 0) == nil)
}

/// Text of 40 units, each 4 points wide at full size, on lines 10 points tall.
private func measure(_ width: Double?, _ lines: Int, _ scale: Double) -> TextSize {
    let advance = 4 * scale, total = 40 * advance
    guard let width, width > 0 else { return TextSize(width: total, height: 10 * scale) }
    let perLine = max(1, (width / advance).rounded(.down))
    var count = (40 / perLine).rounded(.up)
    if lines > 0 { count = min(count, Double(lines)) }
    return TextSize(width: min(total, perLine * advance), height: count * 10 * scale)
}

@Test func labelFittingSize() {
    let one = LabelLayout.fittingSize(lines: 1, offered: TextSize(width: 60, height: 100), preferredWidth: 0, scale: 2, measure: measure)
    #expect(one == TextSize(width: 160, height: 10))
    let many = LabelLayout.fittingSize(lines: 0, offered: TextSize(width: 80, height: 0), preferredWidth: 0, scale: 2, measure: measure)
    #expect(many == TextSize(width: 80, height: 20))
    let two = LabelLayout.fittingSize(lines: 2, offered: TextSize(width: 40, height: 0), preferredWidth: 0, scale: 2, measure: measure)
    #expect(two == TextSize(width: 40, height: 20))
}

@Test func labelShrinksToFit() {
    let scale = LabelLayout.shrinkScale(fitting: TextSize(width: 80, height: 10), lines: 1, minimumScale: 0.25, pointSize: 12, measure: measure)
    #expect(abs(scale - 0.5) < 0.01)
    let floor = LabelLayout.shrinkScale(fitting: TextSize(width: 20, height: 10), lines: 1, minimumScale: 0.5, pointSize: 12, measure: measure)
    #expect(floor == 0.5)
    let fits = LabelLayout.shrinkScale(fitting: TextSize(width: 200, height: 10), lines: 1, minimumScale: 0.5, pointSize: 12, measure: measure)
    #expect(fits == 1)
}

@Test func labelCentersItsText() {
    #expect(LabelLayout.verticalOffset(text: 14, in: 40, scale: 2) == 13)
    #expect(LabelLayout.verticalOffset(text: 15, in: 40, scale: 2) == 12.5)
    #expect(LabelLayout.verticalOffset(text: 50, in: 40, scale: 2) == 0)
}

@Suite struct LineMetricsTests {
    @Test func helveticaAndSystemFont() {
        // Helvetica 12: ascent 9.24, descent 2.76. The system font at 12: ascent 11.6, descent 2.8.
        #expect(LineMetrics.lineHeight(ascent: 9.240234375, descent: 2.759765625, size: 12) == 14)
        #expect(LineMetrics.lineHeight(ascent: 11.6, descent: 2.8, size: 12) == 15)
        #expect(LineMetrics.baselineOffset(lineHeight: 14, descent: 2.759765625) == 11)
    }
}
