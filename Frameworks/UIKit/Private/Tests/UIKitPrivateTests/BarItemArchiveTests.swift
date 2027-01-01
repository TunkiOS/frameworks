import Testing
@testable import UIKitPrivate

// Keys and values observed by archiving bar items, groups, badges,
// navigation items and bar appearances on Mac Catalyst 27.0.

@Test func barItemArchiveKeys() {
    #expect(BarItemArchive.enabled == "UIEnabled")
    #expect(BarItemArchive.hidden == "UIItemHidden")
    #expect(BarItemArchive.selectionAsPrimary == "UIBarButtonSelectionAsPrimary")
    #expect(BarItemArchive.hidesSharedBackground == "UIHidesSharedBG")
    #expect(BarItemArchive.menu == "UIBarButtonMenu")
    #expect(BarItemArchive.groupHidden == "UIGroupHidden")
    #expect(BarItemArchive.badgeCount == "integer")
    #expect(BarItemArchive.largeTitleDisplayMode == "UILargeTitleDisplayMode")
    #expect(BarItemArchive.backgroundStyle == "Background.Style")
    #expect(BarItemArchive.inlineSubtitle == "Title.InlineSubtitleAttrs")
}

@Test func barBackgroundStyles() {
    // Default 1, opaque 2, transparent 3, which a navigation bar's default background is too.
    #expect([BarBackground.default, .opaque, .transparent].map(BarItemArchive.style(of:)) == [1, 2, 3])
    #expect([0, 1, 2, 3, 9].map(BarItemArchive.background(ofStyle:)) == [nil, .default, .opaque, .transparent, nil])
    #expect([BarBackground.default, .opaque, .transparent].map(BarItemArchive.visibility(of:)) == [0, 2, 1])
    #expect(BarItemArchive.backgroundVisibility == "Background.Visibility")
}
