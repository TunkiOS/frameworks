import Testing
import AppKitPrivate

/// How a toolbar's items share its width.
struct ToolbarLayoutTests {
    private func button(_ width: Double) -> ToolbarLayout.Item { .fixed(width: width, minimum: 0, maximum: 0) }

    @Test func itemsFollowEachOther() {
        let spans = ToolbarLayout(items: [button(20), .space, button(30)]).spans(width: 200)
        #expect(spans == [.init(x: 8, width: 20), .init(x: 36, width: 8), .init(x: 52, width: 30)])
    }

    @Test func flexibleSpacesShareTheRest() {
        let spans = ToolbarLayout(items: [button(20), .flexibleSpace, button(20), .flexibleSpace, button(20)]).spans(width: 208)
        // 208 less the ends (16), four gaps (32) and the buttons (60) leaves 100.
        #expect(spans[1]?.width == 50 && spans[3]?.width == 50)
        #expect(spans[4] == .init(x: 180, width: 20))
    }

    @Test func viewsGrowAndShrinkWithinLimits() {
        let field = ToolbarLayout.Item.fixed(width: 100, minimum: 50, maximum: 150)
        #expect(ToolbarLayout(items: [field]).spans(width: 400)[0]?.width == 150)
        #expect(ToolbarLayout(items: [field]).spans(width: 96)[0]?.width == 80)
        #expect(ToolbarLayout(items: [field]).spans(width: 40)[0]?.width == 50)
    }

    @Test func centeredItemsAreInTheMiddle() {
        let spans = ToolbarLayout(items: [button(20), button(40), button(20)], centered: [1]).spans(width: 300)
        #expect(spans[1] == .init(x: 130, width: 40))
        // Not where that would push what follows out.
        let narrow = ToolbarLayout(items: [button(20), button(40), button(100)], centered: [1]).spans(width: 200)
        #expect(narrow[2].map { $0.x + $0.width } == 192)
    }

    @Test func separatorsCutSections() {
        let spans = ToolbarLayout(items: [button(20), .separator(at: 100), button(20)]).spans(width: 300)
        #expect(spans[1] == nil && spans[2]?.x == 108)
        // One with no divider to follow cuts nothing.
        #expect(ToolbarLayout(items: [button(20), .separator(at: nil), button(20)]).spans(width: 300)[2]?.x == 36)
    }

    @Test func nothingIsNowhere() { #expect(ToolbarLayout(items: []).spans(width: 100).isEmpty) }
}
