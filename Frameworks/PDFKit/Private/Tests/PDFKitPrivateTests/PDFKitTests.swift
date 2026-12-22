import PDFKitPrivate
import Testing

private func options(_ mode: DisplayMode, margins: Bool = true, _ change: (inout PageLayoutOptions) -> Void = { _ in }) -> PageLayoutOptions {
    var options = PageLayoutOptions()
    options.mode = mode
    if margins { (options.top, options.left, options.bottom, options.right) = (4.75, 4, 4.75, 4) }
    change(&options)
    return options
}
private let sizes = Array(repeating: (width: 200.0, height: 300.0), count: 4)

@Test func rotations() {
    #expect([-90, 450, 45, 0, 360, 180].map(PageRotation.normalized) == [270, 90, 90, 0, 0, 180])
    let box = PageRect(x: 10, y: 20, width: 100, height: 50)
    // Each transform takes the lower left corner of the turned box to 0.
    for (rotation, corner) in [(0, (10.0, 20.0)), (90, (110, 20)), (180, (110, 70)), (270, (10, 70))] {
        let t = PageRotation.transform(box: box, rotation: rotation)
        #expect(t[0] * corner.0 + t[2] * corner.1 + t[4] == 0 && t[1] * corner.0 + t[3] * corner.1 + t[5] == 0)
    }
}

@Test func continuousPages() {
    let layout = PageLayout(sizes: sizes, current: 0, options: options(.singleContinuous))
    #expect(layout.width == 208 && layout.height == 1238)
    #expect(layout.frame(of: 0) == PageRect(x: 4, y: 933.25, width: 200, height: 300))
    #expect(layout.rowSize(of: 0)! == (208, 309.5))
    #expect(abs(layout.fittingScale(width: 400, height: 400) - 1.923076923) < 1e-6)
    let view = PageRect(x: 0, y: 700, width: 208, height: 400)
    #expect(layout.pages(in: view) == [0, 1] && layout.mainPage(in: view) == 1)
    #expect(layout.page(at: (100, 1000), nearest: false) == 0 && layout.page(at: (-9, 1000), nearest: false) == nil)
    #expect(layout.page(at: (-9, -50), nearest: true) == 3)
}

@Test func onePage() {
    let layout = PageLayout(sizes: sizes, current: 2, options: options(.single))
    #expect(layout.frames.map(\.page) == [2] && layout.frame(of: 2) == PageRect(x: 4, y: 9.5, width: 200, height: 300))
    #expect(abs(layout.fittingScale(width: 400, height: 400) - 1.253918495) < 1e-6)
    let plain = PageLayout(sizes: sizes, current: 2, options: options(.single, margins: false))
    #expect(plain.frame(of: 2) == PageRect(x: 0, y: 0, width: 200, height: 300))
}

@Test func pagesSideBySide() {
    let plain = options(.twoUpContinuous, margins: false)
    let layout = PageLayout(sizes: sizes, current: 0, options: plain)
    #expect(layout.frame(of: 0)!.x == 0 && layout.frame(of: 1)!.x == 200 && layout.frame(of: 2)!.y == 0 && layout.height == 600)
    let book = PageLayout(sizes: sizes, current: 0, options: options(.twoUpContinuous, margins: false) { $0.isBook = true })
    #expect(book.frame(of: 0)!.x == 200 && book.frame(of: 1)!.x == 0 && book.frame(of: 3)!.x == 0 && book.height == 900)
    let reversed = PageLayout(sizes: sizes, current: 0, options: options(.twoUpContinuous, margins: false) { $0.isRightToLeft = true })
    #expect(reversed.frame(of: 0)!.x == 200 && reversed.frame(of: 1)!.x == 0)
    #expect(PageLayout(sizes: sizes, current: 3, options: options(.twoUp)).frames.map(\.page) == [2, 3])
}

@Test func pagesInALine() {
    let layout = PageLayout(sizes: [(100, 50), (100, 100)], current: 0, options: options(.singleContinuous, margins: false) { $0.isHorizontal = true })
    #expect(layout.frame(of: 0) == PageRect(x: 0, y: 25, width: 100, height: 50) && layout.frame(of: 1)!.x == 100 && layout.width == 200)
    #expect(PageLayout(sizes: [], current: 0, options: options(.single)).fittingScale(width: 10, height: 10) == 1)
}

@Test func navigation() {
    var history = PageHistory()
    history.leave(0)
    history.leave(2)
    let back = history.goBack(from: 5), forward = history.goForward(from: 2)
    #expect(back == 2 && forward == 5 && history.back == [0, 2])
    let first = (history.goBack(from: 5), history.goBack(from: 2), history.goBack(from: 0))
    #expect(first == (2, 0, nil) && history.forward == [5, 2])
    #expect(PageStep.page(from: 3, by: 1, count: 4, options: options(.single)) == nil && PageStep.page(from: 3, by: -1, count: 4, options: options(.single)) == 2)
    #expect(PageStep.page(from: 1, by: 1, count: 4, options: options(.twoUp)) == 2 && PageStep.page(from: 2, by: 1, count: 4, options: options(.twoUp)) == nil)
    #expect(ZoomScale.limited(1000, from: 0.1, to: 100) == 100 && ZoomScale.limited(-1, from: 0.1, to: 100) == nil)
}

@Test func appearances() {
    let green = DefaultAppearance("/Helvetica 20 Tf 0.135 1.000 0.025 rg")
    #expect(green == DefaultAppearance(fontName: "Helvetica", fontSize: 20, color: [0.135, 1, 0.025]))
    #expect(green.text == "/Helvetica 20 Tf 0.135 1.000 0.025 rg")
    #expect(DefaultAppearance("0 g /F1 9.5 Tf").text == "/F1 9.5 Tf 0 g")
    #expect(DefaultAppearance("nonsense 1 rg") == DefaultAppearance(fontName: "Helvetica", fontSize: 12))
    #expect(DefaultAppearance(fontName: "A", fontSize: 1e-9, color: [0, 0, 0, 1]).text == "/A 0 Tf 0.000 0.000 0.000 1.000 k")
}
