import GraphiteCore
import GraphiteControls
import GraphiteViews
import Testing
@testable import HIToolboxPrivate

// What HIScrollView.h says of a scroll view: where its bars and the view in
// it go, and where they take that view.

@Suite struct ScrollViewTests {

    private let registry = ControlRegistry()
    private let scroll: ControlModel, content: ControlModel, vertical: ControlModel, horizontal: ControlModel
    private let state: ScrollViewState

    init() throws {
        func view(_ address: UInt, _ kind: ControlKind) -> ControlModel {
            ControlModel(address: address, window: 0, control: Control(kind: kind, bounds: .zero))
        }
        try registry.makeWindowViews(window: 1, frameAddress: 10, contentAddress: 11, isCompositing: true)
        registry.placeWindowViews(of: 1, structure: Rect(top: -22, left: 0, bottom: 300, right: 400), content: Rect(top: 0, left: 0, bottom: 300, right: 400))
        scroll = view(100, .scrollView)
        (vertical, horizontal, content) = (view(101, .scrollBar), view(102, .scrollBar), view(103, .userPane))
        for each in [scroll, vertical, horizontal, content] { registry.addOutsideWindows(each) }
        for bar in [vertical, horizontal] { bar.control.hide() }
        registry.setFrame(ViewRect(x: 20, y: 30, width: 200, height: 100), of: scroll)
        state = try #require(ScrollViewState(options: 3))
        registry.setUpScrollView(scroll, state, verticalBar: vertical, horizontalBar: horizontal)
        try registry.addSubview(scroll, to: try #require(registry.root(of: 1)))
    }

    private func extent(_ width: Double, _ height: Double, x: Double = 0, y: Double = 0) -> ScrollExtent {
        ScrollExtent(image: ViewSize(width: width, height: height), view: ViewSize(width: 185, height: 85), line: ViewSize(width: 10, height: 20),
                     origin: ViewPoint(x: x, y: y))
    }

    @Test func optionsNeedABar() {
        #expect(ScrollViewState(options: 0) == nil && ScrollViewState(options: 4) == nil && ScrollViewState(options: 33) == nil)
        #expect(ScrollViewState(options: 1)?.options == .vertical && !state.hidesBars)
    }

    @Test func theViewInItIsPlaced() throws {
        #expect(scroll.kindCode == 0x7363_726C && registry.scrolledView(of: scroll) == nil)
        try registry.addSubview(content, to: scroll)
        #expect(registry.scrolledView(of: scroll) === content && registry.scrollView(withBar: vertical) === scroll)
        #expect(registry.scrollView(withBar: content) == nil)
        #expect(registry.layOutScrollView(scroll) && !registry.layOutScrollView(scroll))
        #expect(registry.frame(of: content) == ViewRect(x: 0, y: 0, width: 185, height: 85))
        #expect(content.control.bounds == Rect(top: 30, left: 20, bottom: 115, right: 205))
        #expect(registry.frame(of: vertical) == ViewRect(x: 185, y: 0, width: 15, height: 85) && vertical.control.isVisible)
        #expect(registry.frame(of: horizontal) == ViewRect(x: 0, y: 85, width: 185, height: 15) && horizontal.control.isVisible)
    }

    @Test func theBarsAreSetToWhereItIs() {
        state.extent = extent(300, 1085, x: 5, y: 250)
        registry.layOutScrollView(scroll)
        #expect(vertical.control.maximum == 1000 && vertical.control.value == 250 && vertical.viewSize == 85)
        #expect(horizontal.control.maximum == 115 && horizontal.control.value == 5 && horizontal.viewSize == 185)
    }

    @Test func barsHideIfAsked() {
        registry.layOutScrollView(scroll)
        state.hidesBars = true
        state.extent = extent(100, 1000)
        #expect(registry.layOutScrollView(scroll) && vertical.control.isVisible && !horizontal.control.isVisible)
        #expect(registry.frame(of: vertical).size.height == 100)
        state.extent = extent(100, 50)
        #expect(registry.layOutScrollView(scroll) && !vertical.control.isVisible)
    }

    @Test func aChangeOfSizeOrViewIsTold() throws {
        var told = 0
        registry.scrollViewChanged = { _ in told += 1 }
        try registry.addSubview(content, to: scroll)
        #expect(told == 1)
        registry.setFrame(ViewRect(x: 0, y: 0, width: 200, height: 100), of: scroll)
        #expect(told == 1)
        registry.setFrame(ViewRect(x: 0, y: 0, width: 250, height: 100), of: scroll)
        #expect(told == 2)
    }

    @Test func whereABarTakesIt() {
        let now = extent(385, 1085, x: 20, y: 250)
        func place(_ part: Int16, _ value: Int32 = 0, _ isVertical: Bool = true) -> ViewPoint {
            now.origin(afterBarPart: part, value: value, isVertical: isVertical)
        }
        #expect(place(20) == ViewPoint(x: 20, y: 230) && place(21) == ViewPoint(x: 20, y: 270))
        #expect(place(22) == ViewPoint(x: 20, y: 185) && place(23) == ViewPoint(x: 20, y: 315))
        #expect(place(20, 0, false) == ViewPoint(x: 10, y: 250) && place(23, 0, false) == ViewPoint(x: 195, y: 250))
        #expect(place(129, 700) == ViewPoint(x: 20, y: 700) && place(129, 90, false) == ViewPoint(x: 90, y: 250))
        #expect(place(0) == now.origin)
        // A thumb where it was doesn't lose a fraction.
        let between = extent(385, 1085, y: 10.4)
        #expect(between.origin(afterBarPart: 129, value: 10, isVertical: true).y == 10.4)
    }

    @Test func nothingIsSeenOutsideTheViewsItIsIn() throws {
        try registry.addSubview(content, to: scroll)
        content.control.supportsEmbedding = true
        registry.layOutScrollView(scroll)
        let inner = ControlModel(address: 104, window: 0, control: Control(kind: .button, bounds: .zero))
        registry.addOutsideWindows(inner)
        try registry.addSubview(inner, to: content)
        registry.setFrame(ViewRect(x: 10, y: 70, width: 50, height: 40), of: inner)
        #expect(registry.visibleBounds(of: inner) == Rect(top: 100, left: 30, bottom: 115, right: 80))
        #expect(registry.visibleBounds(of: content) == content.control.bounds)
        registry.setBoundsOrigin(ViewPoint(x: 0, y: 200), of: content)
        #expect(registry.visibleBounds(of: inner).isEmpty)
    }

    @Test func imageViewsKeepAnImage() {
        let image = ControlModel(address: 105, window: 0, control: Control(kind: .imageView, bounds: .zero))
        #expect(image.kindCode == 0x696D_6167 && image.image == 0)
        #expect(ControlDataTag.hasTags(.imageView) && ControlDataTag.shape(of: 0x696D_6167, for: .imageView) == .pointer)
        #expect(!ControlDataTag.hasTags(.scrollView))
    }
}
