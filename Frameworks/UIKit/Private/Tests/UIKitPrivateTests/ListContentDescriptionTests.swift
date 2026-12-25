import Testing
import Foundation
@testable import UIKitPrivate

/// Lines read with `String(describing:)` from the system's list content values on Mac Catalyst
/// 27.0, with the address replaced.
struct ListContentDescriptionTests {
    typealias Description = ListContentDescription

    func configuration(
        image: String? = nil, text: String? = nil, secondaryText: String? = nil, alpha: Double = 1, baseStyle: String = "Cell",
        margins: (top: Double, leading: Double, bottom: Double, trailing: Double) = (15, 16, 15, 8),
        horizontal: Bool = true, vertical: Bool = false, sideBySide: Bool = false,
        imagePadding: Double = 16, horizontalPadding: Double = 8, verticalPadding: Double = 4
    ) -> String {
        Description.line(name: "UIListContentConfiguration", address: 0xAB, fields: Description.configuration(
            image: image, text: text, secondaryText: secondaryText, alpha: alpha, baseStyle: baseStyle, margins: margins,
            preservesHorizontalMargins: horizontal, preservesVerticalMargins: vertical, prefersSideBySide: sideBySide,
            imageToTextPadding: imagePadding, horizontalTextPadding: horizontalPadding, verticalTextPadding: verticalPadding))
    }

    func image(
        symbol: String? = nil, tint: String? = nil, transformer: String? = nil, cornerRadius: Double = 0,
        reserved: (width: Double, height: Double) = (0, 0), maximum: (width: Double, height: Double) = (0, 0),
        ignoresInvert: Bool = false, stroke: Description.Stroke? = nil
    ) -> String {
        Description.line(name: "UIListContentImageProperties", address: 0xAB, fields: Description.imageProperties(
            symbolConfiguration: symbol, tintColor: tint, tintTransformer: transformer, cornerRadius: cornerRadius,
            reservedLayoutSize: reserved, maximumSize: maximum, ignoresInvertColors: ignoresInvert, stroke: stroke))
    }

    func text(
        transformer: Bool = false, alignment: String? = nil, lines: Int = 0, adjusts: Bool = false, scale: Double = 0,
        tightening: Bool = false, category: Bool = true, expansion: Bool = true, transform: String? = nil
    ) -> String {
        Description.line(name: "UIListContentTextProperties", address: 0xAB, fields: Description.textProperties(
            font: "F", color: "C", hasColorTransformer: transformer, alignment: alignment, numberOfLines: lines,
            adjustsFontSizeToFitWidth: adjusts, minimumScaleFactor: scale, allowsDefaultTightening: tightening,
            adjustsFontForContentSizeCategory: category, showsExpansionText: expansion, transform: transform))
    }

    @Test func singleNumbersAreWrittenToSixDigits() {
        #expect(Description.scalar(16) == "16")
        #expect(Description.scalar(0) == "0")
        #expect(Description.scalar(-0.0) == "-0")
        #expect(Description.scalar(1.5) == "1.5")
        #expect(Description.scalar(0.9) == "0.9")
        #expect(Description.scalar(0.1) == "0.1")
        #expect(Description.scalar(-0.5) == "-0.5")
        #expect(Description.scalar(0.123456789012) == "0.123457")
        #expect(Description.scalar(1.123456789012345) == "1.12346")
        #expect(Description.scalar(1.0000001) == "1")
        #expect(Description.scalar(1.0 / 3) == "0.333333")
        #expect(Description.scalar(1e-7) == "1e-07")
        #expect(Description.scalar(0.0001) == "0.0001")
        #expect(Description.scalar(0.00001) == "1e-05")
        #expect(Description.scalar(100000) == "100000")
        #expect(Description.scalar(1e6) == "1e+06")
        #expect(Description.scalar(999999.5) == "1e+06")
        #expect(Description.scalar(1234567) == "1.23457e+06")
        #expect(Description.scalar(123456789) == "1.23457e+08")
        #expect(Description.scalar(1e20) == "1e+20")
        #expect(Description.scalar(.infinity) == "inf")
        #expect(Description.scalar(-.infinity) == "-inf")
    }

    @Test func numbersInBracesAreWrittenToSeventeenDigits() {
        #expect(Description.coordinate(16) == "16")
        #expect(Description.coordinate(0) == "0")
        #expect(Description.coordinate(-0.0) == "-0")
        #expect(Description.coordinate(1.5) == "1.5")
        #expect(Description.coordinate(2.25) == "2.25")
        #expect(Description.coordinate(0.0001) == "0.0001")
        #expect(Description.coordinate(0.1) == "0.10000000000000001")
        #expect(Description.coordinate(1.0 / 3) == "0.33333333333333331")
        #expect(Description.coordinate(0.123456789012) == "0.123456789012")
        #expect(Description.coordinate(1.123456789012345) == "1.123456789012345")
        #expect(Description.coordinate(1.0000001) == "1.0000001000000001")
        #expect(Description.coordinate(1e-7) == "9.9999999999999995e-08")
        #expect(Description.coordinate(0.00001) == "1.0000000000000001e-05")
        #expect(Description.coordinate(999999.5) == "999999.5")
        #expect(Description.coordinate(123456789) == "123456789")
        #expect(Description.coordinate(1e20) == "1e+20")
        #expect(Description.coordinate(.infinity) == "inf")
        #expect(Description.coordinate(-.greatestFiniteMagnitude) == "-1.7976931348623157e+308")
        #expect(Description.size(width: 1e-7, height: 0.1) == "{9.9999999999999995e-08, 0.10000000000000001}")
    }

    @Test func shortTextsAreWrittenWholeAndLongOnesByTheirEnds() {
        #expect(Description.quoted("") == "''")
        #expect(Description.quoted("a") == "'a'")
        #expect(Description.quoted("ab") == "'ab'")
        #expect(Description.quoted("x'") == "'x''")
        #expect(Description.quoted("abc") == "'a...c' (length = 3)")
        #expect(Description.quoted("a\nb") == "'a...b' (length = 3)")
        #expect(Description.quoted("héllo wörld") == "'h...d' (length = 11)")
    }

    @Test func aTextIsShortByItsUTF16Length() {
        #expect(Description.quoted("😀") == "'😀'")
        #expect(Description.quoted("e\u{301}") == "'e\u{301}'")
        #expect(Description.quoted("😀😀") == "'😀...😀' (length = 4)")
        #expect(Description.quoted("e\u{301}e\u{301}") == "'e\u{301}...e\u{301}' (length = 4)")
        #expect(Description.quoted("😀a") == "'😀...a' (length = 3)")
        #expect(Description.quoted("a😀") == "'a...😀' (length = 3)")
        #expect(Description.quoted("e\u{301}x") == "'e\u{301}...x' (length = 3)")
        #expect(Description.quoted("ab\u{301}") == "'a...b\u{301}' (length = 3)")
        // One character of three units stands at both ends.
        #expect(Description.quoted("a\u{301}\u{302}") == "'a\u{301}\u{302}...a\u{301}\u{302}' (length = 3)")
        #expect(Description.quoted("👨‍👩‍👧") == "'👨‍👩‍👧...👨‍👩‍👧' (length = 8)")
        #expect(Description.quoted("a👨‍👩‍👧b") == "'a...b' (length = 10)")
        #expect(Description.quoted("🇺🇸🇫🇷") == "'🇺🇸...🇫🇷' (length = 8)")
    }

    @Test func aConfigurationsNumbersTakeTheFormatOfTheirField() {
        #expect(configuration(alpha: 0.123456789012, margins: (0.123456789012, 1, 1e-7, 0.1), sideBySide: true,
                              imagePadding: 1.123456789012345, horizontalPadding: 1e-7, verticalPadding: 1.0000001)
            == "<UIListContentConfiguration: 0xab; alpha = 0.123457; Base Style = Cell; directionalLayoutMargins = {0.123456789012, 1, 9.9999999999999995e-08, 0.10000000000000001}; axesPreservingSuperviewLayoutMargins = [Horizontal]; prefersSideBySideTextAndSecondaryText = YES; imageToTextPadding = 1.12346; textToSecondaryTextHorizontalPadding = 1e-07; textToSecondaryTextVerticalPadding = 1>")
        #expect(configuration(alpha: 1.0000001).contains("0xab; alpha = 1; Base Style"))
        #expect(image(cornerRadius: 0.123456789012, reserved: (1e-7, 1), maximum: (1, 1.0000001), stroke: .init(color: "C", transformer: nil, width: 1.123456789012345))
            == "<UIListContentImageProperties: 0xab; tintColor = Inherited; cornerRadius = 0.123457; reservedLayoutSize = {9.9999999999999995e-08, 1}; maximumSize = {1, 1.0000001000000001}; strokeColor = C; strokeWidth = 1.12346>")
        #expect(text(scale: 0.123456789012).contains("numberOfLines = 0; minimumScaleFactor = 0.123457; adjusts"))
    }

    @Test func aCellWritesItsStyleMarginsAxesAndPaddings() {
        #expect(configuration() == "<UIListContentConfiguration: 0xab; Base Style = Cell; directionalLayoutMargins = {15, 16, 15, 8}; axesPreservingSuperviewLayoutMargins = [Horizontal]; imageToTextPadding = 16; textToSecondaryTextVerticalPadding = 4>")
        #expect(configuration(baseStyle: "Sidebar Subtitle Cell", margins: (4, 8, 4, 8), imagePadding: 10, verticalPadding: 0)
            == "<UIListContentConfiguration: 0xab; Base Style = Sidebar Subtitle Cell; directionalLayoutMargins = {4, 8, 4, 8}; axesPreservingSuperviewLayoutMargins = [Horizontal]; imageToTextPadding = 10; textToSecondaryTextVerticalPadding = 0>")
    }

    @Test func contentComesBeforeTheStyleAndTheOpacityLast() {
        #expect(configuration(image: "<UIImage: 0x1; anonymous>", text: "abc", alpha: 0.25)
            == "<UIListContentConfiguration: 0xab; image = <UIImage: 0x1; anonymous>; text = 'a...c' (length = 3); alpha = 0.25; Base Style = Cell; directionalLayoutMargins = {15, 16, 15, 8}; axesPreservingSuperviewLayoutMargins = [Horizontal]; imageToTextPadding = 16; textToSecondaryTextVerticalPadding = 4>")
        #expect(configuration(secondaryText: "").contains("0xab; secondaryText = ''; Base Style"))
        #expect(configuration(alpha: 0).contains("0xab; alpha = 0; Base Style"))
    }

    @Test func zeroMarginsAndNoAxesAreLeftOut() {
        #expect(configuration(margins: (0, 0, 0, 0)) == "<UIListContentConfiguration: 0xab; Base Style = Cell; axesPreservingSuperviewLayoutMargins = [Horizontal]; imageToTextPadding = 16; textToSecondaryTextVerticalPadding = 4>")
        #expect(configuration(margins: (1.5, 0, 0, 0)).contains("directionalLayoutMargins = {1.5, 0, 0, 0}"))
        #expect(configuration(horizontal: false) == "<UIListContentConfiguration: 0xab; Base Style = Cell; directionalLayoutMargins = {15, 16, 15, 8}; imageToTextPadding = 16; textToSecondaryTextVerticalPadding = 4>")
        #expect(configuration(vertical: true).contains("axesPreservingSuperviewLayoutMargins = Both;"))
        #expect(configuration(horizontal: false, vertical: true).contains("axesPreservingSuperviewLayoutMargins = [Vertical];"))
    }

    @Test func theHorizontalPaddingIsWrittenOnlySideBySide() {
        #expect(!configuration(horizontalPadding: 3).contains("HorizontalPadding"))
        #expect(configuration(baseStyle: "Value Cell", sideBySide: true, horizontalPadding: 0)
            == "<UIListContentConfiguration: 0xab; Base Style = Value Cell; directionalLayoutMargins = {15, 16, 15, 8}; axesPreservingSuperviewLayoutMargins = [Horizontal]; prefersSideBySideTextAndSecondaryText = YES; imageToTextPadding = 16; textToSecondaryTextHorizontalPadding = 0; textToSecondaryTextVerticalPadding = 4>")
    }

    @Test func anImagesTintIsAlwaysWritten() {
        #expect(image() == "<UIListContentImageProperties: 0xab; tintColor = Inherited>")
        #expect(image(symbol: "pointSize=12") == "<UIListContentImageProperties: 0xab; preferredSymbolConfiguration = pointSize=12; tintColor = Inherited>")
        #expect(image(tint: "UIExtendedSRGBColorSpace 1 0 0 1", transformer: "Grayscale", cornerRadius: 3, reserved: (5, 0), maximum: (10, 20), ignoresInvert: true)
            == "<UIListContentImageProperties: 0xab; tintColor = UIExtendedSRGBColorSpace 1 0 0 1; tintColorTransformer = Grayscale; cornerRadius = 3; reservedLayoutSize = {5, 0}; maximumSize = {10, 20}; accessibilityIgnoresInvertColors = YES>")
        #expect(image(cornerRadius: 1.5, maximum: (0, 2.5)) == "<UIListContentImageProperties: 0xab; tintColor = Inherited; cornerRadius = 1.5; maximumSize = {0, 2.5}>")
        #expect(image(reserved: (-.greatestFiniteMagnitude, 0)).hasSuffix("reservedLayoutSize = {-1.7976931348623157e+308, 0}>"))
    }

    @Test func aStrokeWritesItsColorTransformerAndWidth() {
        #expect(image(stroke: .init(color: "UIExtendedSRGBColorSpace 0 0 1 1", transformer: nil, width: 2))
            == "<UIListContentImageProperties: 0xab; tintColor = Inherited; strokeColor = UIExtendedSRGBColorSpace 0 0 1 1; strokeWidth = 2>")
        #expect(image(stroke: .init(color: nil, transformer: "Grayscale", width: 1))
            == "<UIListContentImageProperties: 0xab; tintColor = Inherited; strokeColor = Inherited Tint Color; strokeColorTransformer = Grayscale; strokeWidth = 1>")
    }

    @Test func aTextWritesItsFontColorAndLineLimit() {
        #expect(text() == "<UIListContentTextProperties: 0xab; font = \"F\"; color = C; numberOfLines = 0; adjustsFontForContentSizeCategory = YES; showsExpansionTextWhenTruncated = YES>")
        #expect(text(lines: -1, category: false, expansion: false) == "<UIListContentTextProperties: 0xab; font = \"F\"; color = C; numberOfLines = -1>")
        #expect(text(lines: 1, adjusts: true, scale: 0.9, tightening: true)
            == "<UIListContentTextProperties: 0xab; font = \"F\"; color = C; numberOfLines = 1; adjustsFontSizeToFitWidth = YES; minimumScaleFactor = 0.9; allowsDefaultTighteningForTruncation = YES; adjustsFontForContentSizeCategory = YES; showsExpansionTextWhenTruncated = YES>")
    }

    @Test func aTextsSetFieldsKeepTheirOrder() {
        #expect(text(transformer: true, alignment: "center", adjusts: true, scale: 0.5, tightening: true, category: false, expansion: false, transform: "uppercase")
            == "<UIListContentTextProperties: 0xab; font = \"F\"; color = C; colorTransformer = Custom; alignment = center; numberOfLines = 0; adjustsFontSizeToFitWidth = YES; minimumScaleFactor = 0.5; allowsDefaultTighteningForTruncation = YES; transform = uppercase>")
        #expect(text(scale: 0.5).contains("numberOfLines = 0; minimumScaleFactor = 0.5; adjustsFontForContentSizeCategory"))
        #expect(text(alignment: "justified", transform: "lowercase").hasSuffix("showsExpansionTextWhenTruncated = YES; transform = lowercase>"))
    }
}
