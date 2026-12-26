import Testing
@testable import UIKitPrivate

// Dynamic Type sizes from the Human Interface Guidelines' table for iOS.
@Test func textStyleSizesAtLarge() {
    let sizes = DynamicTextStyle.allCases.map { $0.pointSize() }
    #expect(sizes == [34, 28, 22, 20, 17, 15, 17, 16, 13, 12, 11, 36, 28])
    #expect(DynamicTextStyle.headline.weight == 0.3)
    #expect(DynamicTextStyle.body.weight == 0)
}

// The extra large titles, as Mac Catalyst 27.0 has them: bold, 42 and 34 points from line to line, black where their
// fonts are made bold. The other styles' bold fonts are bold for the three largest and semibold for the rest.
@Test func extraLargeTitlesAndBoldStyles() {
    #expect(DynamicTextStyle(rawValue: "UICTFontTextStyleExtraLargeTitle") == .extraLargeTitle)
    #expect(DynamicTextStyle(rawValue: "UICTFontTextStyleExtraLargeTitle2") == .extraLargeTitle2)
    #expect(DynamicTextStyle.extraLargeTitle.weight == 0.4 && DynamicTextStyle.extraLargeTitle2.weight == 0.4)
    #expect(DynamicTextStyle.extraLargeTitle.largeLineHeight == 42 && DynamicTextStyle.extraLargeTitle2.largeLineHeight == 34)
    #expect(DynamicTextStyle.allCases.map(\.emphasizedWeight) == [0.4, 0.4, 0.4, 0.3, 0.3, 0.3, 0.3, 0.3, 0.3, 0.3, 0.3, 0.62, 0.62])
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
    #expect(LabelLayout.verticalOffset(text: 20, in: 190.5, scale: 2) == 85.5)
    #expect(LabelLayout.verticalOffset(text: 20.021484375, in: 190, scale: 2) == 85)
    #expect(LabelLayout.verticalOffset(text: 84.3984375, in: 190.5, scale: 2) == 53)
    // Text taller than its label is centered too, and starts above it.
    #expect(LabelLayout.verticalOffset(text: 50, in: 40, scale: 2) == -5)
    #expect(LabelLayout.verticalOffset(text: 20, in: 3.5, scale: 2) == -8.5)
}

@Suite struct LineMetricsTests {
    // The heights that lines of the text styles have in drawn text by where they stand, as `size()`, `boundingRect` and
    // labels showed them on Mac Catalyst 27.0.
    @Test func aStylesLinesGoByItsDistance() {
        let body = (line: FontLine(ascent: 16, descent: 4.021484375), height: 20.021484375, leading: 1.978515625)
        let footnote = (line: FontLine(ascent: 13, descent: 3), height: 15.310546875, leading: 2.689453125)
        let caption = (line: FontLine(ascent: 11, descent: 3), height: 12.955078125, leading: 0.044921875)
        let title = (line: FontLine(ascent: 35, descent: 7.3984375), height: 42.3984375, leading: -0.3984375)
        func height(_ font: (line: FontLine, height: Double, leading: Double), _ place: LineMetrics.LinePlace, leading: Bool = false, style: Bool = true) -> Double {
            let line = LineMetrics.placedLine(font.line, height: font.height, leading: font.leading, isTextStyle: style, place: place, usesLeading: leading)
            #expect(line.ascent == font.line.ascent)
            return line.height
        }
        #expect([body, footnote, caption, title].map { height($0, .last) } == [20.021484375, 16, 14, 42.3984375])
        #expect([body, footnote, caption, title].map { height($0, .cut) } == [20.021484375, 15.310546875, 12.955078125, 42.3984375])
        #expect([body, footnote, caption, title].map { height($0, .followed(lineSpacing: 0)) } == [22, 18, 13, 42])
        // The spacing of a paragraph is part of the distance as far as that goes.
        #expect([body, footnote, title].map { height($0, .followed(lineSpacing: 1)) } == [21, 17, 42])
        #expect([body, footnote, caption].map { height($0, .followed(lineSpacing: 7)) } == [20.021484375, 15.310546875, 12.955078125])
        #expect([body, footnote, caption, title].map { height($0, .last, leading: true) } == [22, 18, 13, 42.3984375])
        #expect([body, footnote, caption, title].map { height($0, .followed(lineSpacing: 7), leading: true) } == [22, 18, 13, 42])
        // Any other font has one line, and its leading only where that is asked for.
        #expect(height(body, .followed(lineSpacing: 0), style: false) == 20.021484375 && height(body, .cut, style: false) == 20.021484375)
        #expect(height(body, .last, leading: true, style: false) == 22 && height(title, .last, leading: true, style: false) == 42.3984375)
    }

    /// The line of a font in drawn text, from its metrics as Core Text gives them on Mac Catalyst 27.0.
    private func line(_ ascent: Double, _ descent: Double, leading: Double = 0, size: Double, name: String) -> FontLine {
        LineMetrics.line(ascent: ascent, descent: descent, leading: leading, size: size, isSystemFont: LineMetrics.isSystemFont(fontName: name),
                         hasLegacyLeading: LineMetrics.hasLegacyLeading(fontName: name))
    }

    @Test func aFontsLineHeightIsItsRoundedAscentAndDescent() {
        // Times New Roman 14: ascent 12.48, descent 3.03, leading 0.59; the system gives 15.
        #expect(LineMetrics.fontLineHeight(ascent: 12.4755859375, descent: 3.0283203125) == 15)
        // The system font at 6, 12, 16 and 17 points.
        #expect(LineMetrics.fontLineHeight(ascent: 5.80078125, descent: 1.265625) == 7)
        #expect(LineMetrics.fontLineHeight(ascent: 11.6015625, descent: 2.53125) == 15)
        #expect(LineMetrics.fontLineHeight(ascent: 15.46875, descent: 3.375) == 18)
        #expect(LineMetrics.fontLineHeight(ascent: 16.435546875, descent: 3.5859375) == 20)
        // Monaco 6: a descent of exactly a point and a half goes up.
        #expect(LineMetrics.fontLineHeight(ascent: 6, descent: 1.5) == 8)
        // Helvetica 12 and Menlo 14.
        #expect(LineMetrics.fontLineHeight(ascent: 9.240234375, descent: 2.759765625) == 12)
        #expect(LineMetrics.fontLineHeight(ascent: 12.9951171875, descent: 3.3017578125) == 16)
    }

    @Test func anOrdinaryFontsDrawnLineIsItsRoundedAscentAndDescent() {
        #expect(line(11.138671875, 2.830078125, size: 12, name: "Menlo-Regular") == FontLine(ascent: 11, descent: 3))
        // Menlo 30 is 35 tall, less than six fifths of its size.
        #expect(line(27.8466796875, 7.0751953125, size: 30, name: "Menlo-Regular").height == 35)
        // A leading takes no part: Times New Roman 12 and Hiragino Sans 12.
        #expect(line(10.693359375, 2.595703125, leading: 0.509765625, size: 12, name: "TimesNewRomanPSMT") == FontLine(ascent: 11, descent: 3))
        #expect(line(10.5600214, 1.440002918, leading: 6.000012159, size: 12, name: "HiraginoSans-W3") == FontLine(ascent: 11, descent: 1))
    }

    @Test func aSystemFontsDescentGoesUpToAWholePointUntil21Points() {
        #expect(line(5.80078125, 1.265625, size: 6, name: ".SFNS-Regular") == FontLine(ascent: 6, descent: 2))
        #expect(line(11.6015625, 2.53125, size: 12, name: ".SFNS-Regular") == FontLine(ascent: 12, descent: 3))
        #expect(line(15.46875, 3.375, size: 16, name: ".SFNS-Regular") == FontLine(ascent: 15, descent: 4))
        #expect(line(16.435546875, 3.5859375, size: 17, name: ".SFNS-Regular") == FontLine(ascent: 16, descent: 4))
        #expect(line(20.302734375, 4.4296875, size: 21, name: ".SFNS-Regular") == FontLine(ascent: 20, descent: 5))
        #expect(line(20.30370117, 4.429898438, size: 21.001, name: ".SFNS-Regular") == FontLine(ascent: 20, descent: 4))
        #expect(line(24.169921875, 5.2734375, size: 25, name: ".SFNS-Regular") == FontLine(ascent: 24, descent: 5))
        // The serif design at 21 and 22 points, and the monospaced one at 10.
        #expect(line(19.9951171875, 5.0654296875, size: 21, name: ".NewYork-Regular").height == 26)
        #expect(line(20.947265625, 5.306640625, size: 22, name: ".NewYork-Regular").height == 26)
        #expect(line(9.66796875, 2.109375, size: 10, name: ".AppleSystemUIFontMonospaced-Regular").height == 13)
        // Another font with the same metrics is not treated so.
        #expect(line(5.80078125, 1.265625, size: 6, name: "Menlo-Regular").height == 7)
    }

    @Test func someFontsGetAFifthMoreAbove() {
        #expect(line(9.240234375, 2.759765625, size: 12, name: "Helvetica") == FontLine(ascent: 11, descent: 3))
        #expect(line(4.6201171875, 1.3798828125, size: 6, name: "Helvetica").height == 7)
        #expect(line(6.16015625, 1.83984375, size: 8, name: "Helvetica").height == 10)
        #expect(line(19.2504882812, 5.7495117188, size: 25, name: "Helvetica-Bold") == FontLine(ascent: 24, descent: 6))
        #expect(line(13.5703125, 4.4296875, size: 18, name: "Courier") == FontLine(ascent: 18, descent: 4))
        #expect(line(5.7592773438, 1.94140625, size: 7, name: "Palatino-Roman").height == 10)
        #expect(line(9.322265625, 2.677734375, size: 12, name: "Skia-Regular_Bold").height == 14)
        // Only while the leading rounds to nothing: Didot at 20 and 21 points, and a negative leading counts as none.
        #expect(line(18.8198852539, 5.9799194336, leading: 0.48, size: 20, name: "Didot").height == 30)
        #expect(line(19.7608795166, 6.2789154053, leading: 0.504, size: 21, name: "Didot").height == 26)
        #expect(line(9.08203125, 4.201171875, leading: -1.23046875, size: 12, name: "TamilSangamMN").height == 16)
        // Chalkboard's bold face is one of them and its regular face, with the same metrics, is not.
        #expect(line(11.7614135742, 3.3944091797, leading: 0.1591186523, size: 12, name: "Chalkboard-Bold").height == 18)
        #expect(line(11.7614135742, 3.3944091797, leading: 0.1591186523, size: 12, name: "Chalkboard").height == 15)
        #expect(!LineMetrics.hasLegacyLeading(fontName: "HelveticaNeue") && !LineMetrics.hasLegacyLeading(fontName: "CourierNewPSMT"))
    }

    @Test func aLineOfSeveralFontsTakesTheTallestRiseAndTheDeepestFall() {
        // Helvetica 30 beside Zapfino 10 is 44 tall with its baseline 29 down.
        let helvetica = line(23.1005859375, 6.8994140625, size: 30, name: "Helvetica")
        let zapfino = line(18.75, 15.0250244141, size: 10, name: "Zapfino")
        #expect(helvetica.joined(with: zapfino) == FontLine(ascent: 29, descent: 15))
        #expect(zapfino.joined(with: helvetica) == FontLine(ascent: 29, descent: 15))
        // The system font at 17 points beside Papyrus at 13 is 24 tall.
        #expect(line(16.435546875, 3.5859375, size: 17, name: ".SFNS-Regular").joined(with: line(12.2192382812, 7.8393554688, size: 13, name: "Papyrus")).height == 24)
    }

    // The fonts of text styles, with the system font's ascent and descent at each size, as `UIFont.lineHeight`,
    // `size()` and `boundingRect(with:options:context:)` gave them on Mac Catalyst 27.0.
    @Test func aTextStylesFontReportsItsAscentAndDescentUnrounded() {
        #expect(LineMetrics.fontLineHeight(ascent: 16.435546875, descent: 3.5859375, isTextStyle: true) == 20.021484375)
        #expect(LineMetrics.fontLineHeight(ascent: 12.568359375, descent: 2.7421875, isTextStyle: true) == 15.310546875)
        #expect(LineMetrics.fontLineHeight(ascent: 10.634765625, descent: 2.3203125, isTextStyle: true) == 12.955078125)
        #expect(LineMetrics.fontLineHeight(ascent: 32.87109375, descent: 7.171875, isTextStyle: true) == 40.04296875)
        #expect(LineMetrics.fontLineHeight(ascent: 27.0703125, descent: 5.90625, isTextStyle: true) == 32.9765625)
        #expect(LineMetrics.fontLineHeight(ascent: 16.435546875, descent: 3.5859375, isTextStyle: false) == 20)
    }

    @Test func aTextStylesDrawnLineKeepsItsHeightUnlessItsAscentRoundsUpwardUntil21Points() {
        func line(_ ascent: Double, _ descent: Double, _ size: Double) -> [Double] {
            let made = LineMetrics.textStyleLine(ascent: ascent, descent: descent, size: size)
            return [made.height, made.ascent]
        }
        // Body and headline, callout, the titles: the height unrounded under a whole ascent.
        #expect(line(16.435546875, 3.5859375, 17) == [20.021484375, 16])
        #expect(line(15.46875, 3.375, 16) == [18.84375, 15])
        #expect(line(19.3359375, 4.21875, 20) == [23.5546875, 19])
        #expect(line(21.26953125, 4.640625, 22) == [25.91015625, 21])
        #expect(line(27.0703125, 5.90625, 28) == [32.9765625, 27])
        #expect(line(32.87109375, 7.171875, 34) == [40.04296875, 33])
        // Subheadline, footnote and the captions: as the system font, the descent taken up.
        #expect(line(14.501953125, 3.1640625, 15) == [19, 15])
        #expect(line(12.568359375, 2.7421875, 13) == [16, 13])
        #expect(line(11.6015625, 2.53125, 12) == [15, 12])
        #expect(line(10.634765625, 2.3203125, 11) == [14, 11])
        // The body style's font at other sizes: 15.5 and 20.5 round their ascent upward, 21 does not, and above 21
        // points the height stays unrounded either way.
        #expect(line(14.9853515625, 3.26953125, 15.5) == [19, 15])
        #expect(line(19.8193359375, 4.32421875, 20.5) == [25, 20])
        #expect(line(20.302734375, 4.4296875, 21) == [24.732421875, 20])
        #expect(line(20.7861328125, 4.53515625, 21.5) == [25.3212890625, 21])
        #expect(line(29.4873046875, 6.43359375, 30.5) == [35.9208984375, 29])
        #expect(line(6.2841796875, 1.37109375, 6.5) == [7.6552734375, 6])
        // A text view's own layout keeps the height at every size.
        let exact = LineMetrics.textStyleLine(ascent: 12.568359375, descent: 2.7421875, size: 13, exact: true)
        #expect(exact.height == 15.310546875 && exact.ascent == 13)
    }

    @Test func aTextStylesLeadingIsWhatItsLineDistanceLeaves() {
        func leading(_ style: DynamicTextStyle, _ ascent: Double, _ descent: Double, _ size: Double) -> Double {
            style.leading(ascent: ascent, descent: descent, size: size)
        }
        #expect(leading(.body, 16.435546875, 3.5859375, 17) == 1.978515625)
        #expect(leading(.headline, 16.435546875, 3.5859375, 17) == 1.978515625)
        #expect(leading(.largeTitle, 32.87109375, 7.171875, 34) == 0.95703125)
        #expect(leading(.title1, 27.0703125, 5.90625, 28) == 1.0234375)
        #expect(leading(.title2, 21.26953125, 4.640625, 22) == 2.08984375)
        #expect(leading(.title3, 19.3359375, 4.21875, 20) == 1.4453125)
        #expect(leading(.subheadline, 14.501953125, 3.1640625, 15) == 2.333984375)
        #expect(leading(.callout, 15.46875, 3.375, 16) == 2.15625)
        #expect(leading(.footnote, 12.568359375, 2.7421875, 13) == 2.689453125)
        #expect(leading(.caption1, 11.6015625, 2.53125, 12) == 1.8671875)
        #expect(leading(.caption2, 10.634765625, 2.3203125, 11) == 0.044921875)
        // At another size the distance between baselines is in proportion: 22 at 17 points is 24.588 at 19.
        #expect(abs(leading(.body, 18.369140625, 4.0078125, 19) - 2.2112821691176485) < 1e-12)
        #expect(abs(leading(.caption2, 22.236328125, 4.8515625, 23) - 0.09392755681818321) < 1e-12)
        #expect(abs(leading(.largeTitle, 18.369140625, 4.0078125, 19) - 0.5348115808823517) < 1e-12)
    }
}
