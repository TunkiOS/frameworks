import Foundation
#if canImport(CoreGraphics)
import CoreGraphics
#endif
import Testing
@testable import UIKitPrivate

// Bars and navigation: layout arithmetic, appearance choice, stack changes
// and split view columns.

private func measure(_ text: String) -> CGFloat { CGFloat(text.count) * 10 }

@Test func barHeightsAreThoseObserved() {
    #expect(BarSizes.navigationBar == 54)
    #expect(BarSizes.toolbar == 44)
    #expect(BarSizes.tabBar == 64)
    #expect(BarSizes.searchBar + BarSizes.scopeBar == 101)
    #expect(BarSizes.searchBar + BarSizes.scopeBar + BarSizes.prompt == 135)
    #expect(BarSizes.isCompactWidth(390) && !BarSizes.isCompactWidth(960))
}

@Test func backTitleCandidates() {
    #expect(BackButtonTitle.candidates(customItemTitle: nil, backButtonTitle: nil, title: "Inbox", mode: .default) == ["Inbox", "Back", ""])
    #expect(BackButtonTitle.candidates(customItemTitle: nil, backButtonTitle: "Mail", title: "Inbox", mode: .default) == ["Mail", "Back", ""])
    #expect(BackButtonTitle.candidates(customItemTitle: nil, backButtonTitle: nil, title: nil, mode: .default) == ["Back", ""])
    #expect(BackButtonTitle.candidates(customItemTitle: nil, backButtonTitle: nil, title: "Inbox", mode: .generic) == ["Back", ""])
    #expect(BackButtonTitle.candidates(customItemTitle: nil, backButtonTitle: nil, title: "Inbox", mode: .minimal) == [""])
    #expect(BackButtonTitle.candidates(customItemTitle: "Custom", backButtonTitle: "Mail", title: "Inbox", mode: .minimal) == ["Custom"])
}

@Test func backButtonShows() {
    #expect(NavigationBarLayout.showsBackButton(hasBackItem: true, hidesBackButton: false, hasLeadingItems: false, leadingItemsSupplementBackButton: false))
    #expect(!NavigationBarLayout.showsBackButton(hasBackItem: false, hidesBackButton: false, hasLeadingItems: false, leadingItemsSupplementBackButton: false))
    #expect(!NavigationBarLayout.showsBackButton(hasBackItem: true, hidesBackButton: true, hasLeadingItems: false, leadingItemsSupplementBackButton: false))
    #expect(!NavigationBarLayout.showsBackButton(hasBackItem: true, hidesBackButton: false, hasLeadingItems: true, leadingItemsSupplementBackButton: false))
    #expect(NavigationBarLayout.showsBackButton(hasBackItem: true, hidesBackButton: false, hasLeadingItems: true, leadingItemsSupplementBackButton: true))
}

@Test func titleCenteredOnTheBar() {
    let layout = NavigationBarLayout.layout(width: 320, height: 54, backTitles: nil, leadingWidths: [], trailingWidths: [40],
                                            titleSize: CGSize(width: 100, height: 20), measure: measure)
    #expect(layout.title == CGRect(x: 110, y: 17, width: 100, height: 20))
    #expect(layout.trailing == [CGRect(x: 264, y: 0, width: 40, height: 54)])
}

@Test func titleMovesAwayFromItems() {
    // Centered it would start at 60, inside the leading item that ends at 136.
    let layout = NavigationBarLayout.layout(width: 320, height: 54, backTitles: nil, leadingWidths: [120], trailingWidths: [],
                                            titleSize: CGSize(width: 200, height: 20), measure: measure)
    #expect(layout.leading == [CGRect(x: 16, y: 0, width: 120, height: 54)])
    #expect(layout.title.minX == 144 && layout.title.width == 160)
}

@Test func backTitleFallsBackWhenTheTitleNeedsRoom() {
    let roomy = NavigationBarLayout.layout(width: 400, height: 54, backTitles: ["Inbox", "Back", ""], leadingWidths: [],
                                           trailingWidths: [], titleSize: CGSize(width: 100, height: 20), measure: measure)
    #expect(roomy.back?.title == "Inbox")
    #expect(roomy.back?.frame == CGRect(x: 16, y: 0, width: 70, height: 54))
    let tight = NavigationBarLayout.layout(width: 300, height: 54, backTitles: ["Mailboxes and more", "Back", ""], leadingWidths: [],
                                           trailingWidths: [60], titleSize: CGSize(width: 100, height: 20), measure: measure)
    #expect(tight.back?.title == "Back")
    let tighter = NavigationBarLayout.layout(width: 200, height: 54, backTitles: ["Mailboxes", "Back", ""], leadingWidths: [],
                                             trailingWidths: [60], titleSize: CGSize(width: 90, height: 20), measure: measure)
    #expect(tighter.back?.title == "")
}

@Test func toolbarSpaces() {
    let frames = ToolbarLayout.frames(for: [.content(40), .flexibleSpace, .content(40), .fixedSpace(10), .content(30)],
                                      width: 320, height: 44)
    #expect(frames.map(\.minX) == [16, 56, 224, 264, 274])
    #expect(frames[1].width == 168)
    let packed = ToolbarLayout.frames(for: [.content(40), .content(40)], width: 320, height: 44)
    #expect(packed.map(\.minX) == [16, 64])
    let crowded = ToolbarLayout.frames(for: [.content(200), .flexibleSpace, .content(200)], width: 320, height: 44)
    #expect(crowded[1].width == 0)
}

@Test func tabFrames() {
    let fill = TabBarLayout.frames(count: 4, width: 400, height: 64, positioning: .automatic, itemWidth: 0, itemSpacing: 0, compact: true)
    #expect(fill.map(\.minX) == [0, 100, 200, 300] && fill.allSatisfy { $0.width == 100 })
    let centered = TabBarLayout.frames(count: 2, width: 960, height: 64, positioning: .automatic, itemWidth: 0, itemSpacing: 0, compact: false)
    #expect(centered == [CGRect(x: 366, y: 0, width: 110, height: 64), CGRect(x: 484, y: 0, width: 110, height: 64)])
    let narrow = TabBarLayout.frames(count: 4, width: 300, height: 64, positioning: .centered, itemWidth: 100, itemSpacing: 10, compact: false)
    #expect(narrow.map(\.width) == [75, 75, 75, 75] && narrow.first?.minX == 0)
    #expect(TabBarLayout.index(at: 150, in: fill) == 1)
    #expect(TabBarLayout.index(at: 500, in: fill) == nil)
}

@Test func moreTab() {
    #expect(TabBarLayout.overflow(count: 5, limit: 5) == (5, false))
    #expect(TabBarLayout.overflow(count: 7, limit: 5) == (4, true))
    #expect(TabBarLayout.overflow(count: 7, limit: nil) == (7, false))
}

@Test func appearanceChoice() {
    let bar = BarAppearanceSet<String>(standard: "std", compact: nil, scrollEdge: nil, compactScrollEdge: nil)
    #expect(BarAppearanceResolution.choose(bar: bar, compact: false, atScrollEdge: false).appearance == "std")
    let edge = BarAppearanceResolution.choose(bar: bar, compact: false, atScrollEdge: true)
    #expect(edge.appearance == "std" && edge.transparentBackground)
    #expect(BarAppearanceResolution.choose(bar: bar, compact: true, atScrollEdge: false).appearance == "std")

    let full = BarAppearanceSet<String>(standard: "std", compact: "cmp", scrollEdge: "edge", compactScrollEdge: nil)
    #expect(BarAppearanceResolution.choose(bar: full, compact: true, atScrollEdge: false).appearance == "cmp")
    // The compact scroll edge falls back on the scroll edge, not the compact one.
    #expect(BarAppearanceResolution.choose(bar: full, compact: true, atScrollEdge: true).appearance == "edge")
    // An unmanaged bar ignores its scroll edge appearances.
    #expect(BarAppearanceResolution.choose(bar: full, compact: false, atScrollEdge: true, managed: false).appearance == "std")

    let item = BarAppearanceSet<String>(standard: "item", compact: nil, scrollEdge: nil, compactScrollEdge: nil)
    #expect(BarAppearanceResolution.choose(bar: full, item: item, compact: false, atScrollEdge: false).appearance == "item")
    #expect(BarAppearanceResolution.choose(bar: full, item: item, compact: false, atScrollEdge: true).appearance == "edge")
}

@Test func backgroundConfigurations() {
    #expect(BarBackground.default.plan.blurEffect && BarBackground.default.plan.chromeShadowColor)
    #expect(!BarBackground.default.plan.systemBackgroundColor)
    #expect(BarBackground.opaque.plan.systemBackgroundColor && BarBackground.opaque.plan.clearsBackgroundImage)
    let transparent = BarBackground.transparent.plan
    #expect(!transparent.blurEffect && !transparent.chromeShadowColor && transparent.clearsShadowImage)
    for background in [BarBackground.default, .opaque, .transparent] {
        #expect(background.plan.clearsBackgroundImage && background.plan.clearsShadowImage)
    }
}

private final class Node {}

@Test func stackChanges() {
    let a = Node(), b = Node(), c = Node(), d = Node()
    let push = NavigationStackChange(from: [a, b], to: [a, b, c])
    #expect(push.operation == .push && push.joining.count == 1 && push.joining[0] === c && push.leaving.isEmpty)
    let pop = NavigationStackChange(from: [a, b, c], to: [a])
    #expect(pop.operation == .pop && pop.leaving.count == 2)
    let replace = NavigationStackChange(from: [a, b], to: [a, d])
    #expect(replace.operation == .push && replace.leaving[0] === b)
    let same = NavigationStackChange(from: [a, b], to: [c, b])
    #expect(same.operation == .none)
    let repeats = NavigationStackChange(from: [], to: [a, a, b])
    #expect(repeats.stack.count == 2)
    let empty = NavigationStackChange(from: [a], to: [])
    #expect(empty.operation == .pop)
    #expect(NavigationStackChange.above(a, in: [a, b, c])?.count == 2)
    #expect(NavigationStackChange.above(d, in: [a, b, c]) == nil)
    #expect(NavigationItems.backItem(of: [1, 2, 3]) == 2 && NavigationItems.backItem(of: [1]) == nil)
}

@Test func splitColumns() {
    let auto = SplitViewColumns.automaticDimension
    func width(_ available: CGFloat, preferred: CGFloat = auto, fraction: CGFloat = auto, minimum: CGFloat = auto, maximum: CGFloat = auto) -> CGFloat {
        SplitViewColumns.width(.primary, tripleColumn: false, available: available, preferred: preferred, fraction: fraction, minimum: minimum, maximum: maximum)
    }
    // The widths the system's primary column has on Mac Catalyst 27.0 in the pad idiom.
    #expect(width(1330) == 416 && width(1024) == 416 && width(834) == 386 && width(820) == 372)
    #expect(width(1330, fraction: 0.4) == 532 && width(1330, preferred: 300) == 300 && width(1330, preferred: 10) == 10 && width(1330, preferred: 1000) == 882)
    #expect(width(1330, preferred: 300, minimum: 350) == 350 && width(1330, preferred: 300, maximum: 200) == 200)
    #expect(width(500) == 416 && width(300) == 300, "with no room for the secondary column's least width it is not kept to what is left")
    #expect(SplitViewColumns.width(.primary, tripleColumn: true, available: 1330, preferred: auto, fraction: auto, minimum: auto, maximum: auto) == 286)
    #expect(SplitViewColumns.width(.supplementary, tripleColumn: true, available: 1330, preferred: auto, fraction: auto, minimum: auto, maximum: auto) == 340)
    let frames = SplitViewColumns.frames(visible: [.primary, .secondary], widths: [.primary: 250], bounds: CGRect(x: 0, y: 0, width: 1000, height: 700))
    #expect(frames[.primary] == CGRect(x: 0, y: 0, width: 250, height: 700))
    #expect(frames[.secondary] == CGRect(x: 250, y: 0, width: 750, height: 700))
    #expect(SplitViewColumns.displayMode(visibleSideColumns: 0) == 1)
    #expect(SplitViewColumns.displayMode(visibleSideColumns: 2) == 4)
    #expect(SplitViewColumns.hiddenColumns(preferredDisplayMode: 1, tripleColumn: false) == [.primary, .supplementary])
    #expect(SplitViewColumns.collapsedStack(toShow: .secondary, tripleColumn: true) == [.primary, .supplementary, .secondary])
    #expect(SplitViewColumns.collapsedStack(toShow: .supplementary, tripleColumn: false) == [])
}

/// The widths at which the system's split view has side columns beside the secondary one on Mac Catalyst 27.0.
@Test func splitColumnsBesideTheSecondaryOne() {
    #expect(SplitViewColumns.tiled([.primary], available: 759) == [] && SplitViewColumns.tiled([.primary], available: 760) == [.primary])
    let both: Set<SplitColumn> = [.primary, .supplementary]
    #expect(SplitViewColumns.tiled(both, available: 788) == [] && SplitViewColumns.tiled(both, available: 789) == [.supplementary])
    #expect(SplitViewColumns.tiled(both, available: 976) == [.supplementary] && SplitViewColumns.tiled(both, available: 977) == both)
    #expect(SplitViewColumns.tiled([.supplementary], available: 977) == [.supplementary] && SplitViewColumns.tiled([], available: 2000) == [])
    let widths = [977: 188, 980: 191, 1000: 211, 1075: 286, 1330: 286]
    for (available, width) in widths {
        #expect(SplitViewColumns.primaryWidth(286, besideSupplementary: 340, available: CGFloat(available)) == CGFloat(width))
    }
    #expect(SplitViewColumns.displayMode(visibleSideColumns: 1, over: true) == 3 && SplitViewColumns.displayMode(visibleSideColumns: 2, over: true) == 5)
    let bounds = CGRect(x: 0, y: 0, width: 720, height: 700), wanted: [SplitColumn: CGFloat] = [.primary: 286, .supplementary: 340]
    #expect(SplitViewColumns.overlaidFrames([.primary, .supplementary], widths: wanted, bounds: bounds)
        == [.primary: CGRect(x: 0, y: 0, width: 286, height: 700), .supplementary: CGRect(x: 286, y: 0, width: 340, height: 700)])
    #expect(SplitViewColumns.overlaidFrames([.supplementary], widths: wanted, bounds: bounds) == [.supplementary: CGRect(x: 0, y: 0, width: 340, height: 700)])
}

@Test func splitViewsWantTheirColumnsTogether() {
    let auto = SplitViewColumns.automaticDimension
    func size(_ sides: [SplitColumn: CGFloat], secondary: CGFloat = SplitViewColumns.automaticDimension, minimum: CGFloat = SplitViewColumns.automaticDimension) -> CGSize {
        SplitViewColumns.wantedSize(sides: sides, secondary: secondary, secondaryMinimum: minimum)
    }
    // The sizes the system's split view prefers on Mac Catalyst 27.0.
    #expect(size([:]) == CGSize(width: 620, height: 680) && size([.primary: 416]).width == 1036)
    #expect(size([.primary: 286, .supplementary: 340]).width == 1247 && size([.primary: 416, .inspector: 364]).width == 1400)
    #expect(size([.primary: 416], secondary: 300).width == 716 && size([.primary: 416], minimum: 800).width == 1216)
    #expect(SplitViewColumns.wantedWidth(.primary, tripleColumn: false, available: 800, preferred: 700, fraction: auto, minimum: auto, maximum: auto) == 700,
            "the room for the others does not count")
}

@Test func searchBarHeightsMatchTheObservedSizes() {
    #expect(SearchBarLayout.height(prompt: false, scopeBar: false) == 54)
    #expect(SearchBarLayout.height(prompt: false, scopeBar: true) == 101)
    #expect(SearchBarLayout.height(prompt: true, scopeBar: true) == 135)
}

@Test func searchBarLayoutPlacesFieldCancelAndScopeButtons() {
    let plain = SearchBarLayout.frames(width: 320, prompt: false, cancelWidth: nil, scopeCount: 0)
    #expect(plain.prompt == nil)
    #expect(plain.field == CGRect(x: 8, y: 9, width: 304, height: 36))
    #expect(plain.cancel == nil)
    #expect(plain.scopeButtons.isEmpty)

    let full = SearchBarLayout.frames(width: 320, prompt: true, cancelWidth: 60, scopeCount: 2)
    #expect(full.prompt == CGRect(x: 0, y: 0, width: 320, height: 34))
    #expect(full.field == CGRect(x: 8, y: 43, width: 236, height: 36))
    #expect(full.cancel == CGRect(x: 252, y: 43, width: 60, height: 36))
    #expect(full.scopeButtons == [CGRect(x: 8, y: 93.5, width: 152, height: 36),
                                  CGRect(x: 160, y: 93.5, width: 152, height: 36)])

    let narrow = SearchBarLayout.frames(width: 10, prompt: false, cancelWidth: 60, scopeCount: 0)
    #expect(narrow.field.width == 0)
}

/// The widths are those of the system's inspector column on Mac Catalyst 27.0.
@Test func inspectorColumnWidths() {
    func width(_ available: CGFloat, _ preferred: CGFloat = -1, _ fraction: CGFloat = -1, _ minimum: CGFloat = -1, _ maximum: CGFloat = -1) -> CGFloat {
        SplitViewColumns.inspectorWidth(available: available, preferred: preferred, fraction: fraction, minimum: minimum, maximum: maximum)
    }
    #expect(width(1400) == 364 && width(1400, 300) == 300 && width(1000, -1, 0.3) == 300)
    #expect(width(1400, 300, -1, 320) == 320 && width(1400, 300, -1, -1, 250) == 250 && width(300) == 300)
}

@Test func inspectorColumnMakesRoom() {
    func place(_ available: CGFloat, sides: CGFloat = 0, least: CGFloat = 0, wanted: CGFloat = 364, minimum: CGFloat = -1) -> SplitViewColumns.InspectorPlacement {
        SplitViewColumns.placeInspector(available: available, sides: sides, minimumSides: least, wanted: wanted, minimum: minimum, secondaryMinimum: -1)
    }
    #expect(place(1400, sides: 350, least: 180) == .init(width: 364, overlays: false, sides: 350))
    // The side columns narrow first, down to their least, and are then hidden.
    #expect(place(1100, sides: 300, least: 180) == .init(width: 364, overlays: false, sides: 288))
    #expect(place(900, sides: 300, least: 180) == .init(width: 364, overlays: false, sides: nil))
    #expect(place(1000, sides: 250, least: 180, wanted: 600) == .init(width: 552, overlays: false, sides: nil))
    // What does not fit in the secondary column's room covers it.
    #expect(place(1000, sides: 250, least: 180, wanted: 600, minimum: 580) == .init(width: 600, overlays: true, sides: nil))
}
