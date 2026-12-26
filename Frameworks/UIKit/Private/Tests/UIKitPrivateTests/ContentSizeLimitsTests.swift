import Testing
@testable import UIKitPrivate

// Bounds on the text size, with the results recorded from the system's UIKit on Mac Catalyst 27.0.

private func category(_ short: String) -> String { "UICTContentSizeCategory" + short }

@Test func contentSizeLimitsHoldACategoryBetweenThem() {
    var limits = ContentSizeLimits()
    #expect(limits.isEmpty)
    #expect(limits.limited(category("L")) == category("L"))
    limits.setMinimum(category("M"))
    limits.setMaximum(category("AccessibilityL"))
    #expect(!limits.isEmpty)
    #expect(limits.limited(category("XS")) == category("M"))
    #expect(limits.limited(category("XL")) == category("XL"))
    #expect(limits.limited(category("AccessibilityXXXL")) == category("AccessibilityL"))
    #expect(limits.limited(ContentSizeCategories.unspecified) == ContentSizeCategories.unspecified)
}

@Test func contentSizeLimitsThatCrossKeepTheUpperOne() {
    var limits = ContentSizeLimits()
    limits.setMinimum(category("L"))
    limits.setMaximum(category("S"))
    #expect(limits.minimum == category("S"))
    #expect(limits.maximum == category("S"))
    limits.setMaximum(nil)
    #expect(limits.minimum == category("S"))
    #expect(limits.maximum == nil)
    limits.setMinimum(ContentSizeCategories.unspecified)
    #expect(limits.minimum == nil)
    limits.setMinimum("")
    #expect(limits.isEmpty)
}

@Test func contentSizeLimitsDescribeTheWayDown() {
    let steps = [ContentSizeLimits.Step(name: "<UIWindow:0x1>", category: category("L")),
                 .init(name: "<V:0x2>", category: category("AccessibilityXL"))]
    #expect(ContentSizeLimits().description(of: steps) == " 2. <UIWindow:0x1>: L\n 1. <V:0x2>: AX-XL\n--> AX-XL")
    var limits = ContentSizeLimits()
    limits.setMaximum(category("XL"))
    #expect(limits.description(of: steps) == " 2. <UIWindow:0x1>: - <= (none->)L <= XL\n 1. <V:0x2>: - <= (L->)AX-XL <= XL\n--> AX-XL")
    let deep = Array(repeating: steps[0], count: 10)
    #expect(ContentSizeLimits().description(of: deep).hasPrefix("10. <UIWindow:0x1>: L\n 9. "))
}

@Test func imagesGrowAtTheAccessibilitySizes() {
    let factors = ContentSizeCategories.ordered.map(AccessibilityImageScale.factor(for:))
    #expect(factors == [1, 1, 1, 1, 1, 1, 1, 1.5, 2, 2, 2.5, 3])
    #expect(AccessibilityImageScale.factor(for: ContentSizeCategories.unspecified) == 1)
}
