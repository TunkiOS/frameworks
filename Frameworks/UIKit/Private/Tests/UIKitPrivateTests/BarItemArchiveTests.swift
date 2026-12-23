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
    // Plain bars: default 1, opaque 2, transparent 3.
    #expect(BarItemArchive.backgroundStyleValue(0, navigationBar: false) == 1)
    #expect(BarItemArchive.backgroundStyleValue(1, navigationBar: false) == 2)
    #expect(BarItemArchive.backgroundStyleValue(2, navigationBar: false) == 3)
    // Navigation bars write 3 for their default background.
    #expect(BarItemArchive.backgroundStyleValue(0, navigationBar: true) == 3)
    #expect(BarItemArchive.background(fromStyle: 3, navigationBar: true) == 0)
    #expect(BarItemArchive.background(fromStyle: 3, navigationBar: false) == 2)
    #expect(BarItemArchive.background(fromStyle: 2, navigationBar: false) == 1)
    #expect(BarItemArchive.background(fromStyle: 1, navigationBar: false) == 0)
}
