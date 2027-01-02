import Foundation
import Testing
@testable import UIKitPrivate

// The frames here were read from the system's flow layout on Mac Catalyst 27.0, with the default
// spacing of 10 points.
@Suite struct FlowLayoutTests {
    func origins(_ layout: FlowLayout, _ section: Int = 0) -> [CGPoint] { layout.itemFrames[section].map(\.origin) }

    func uniform(_ count: Int, _ size: CGSize) -> [CGSize] { Array(repeating: size, count: count) }

    @Test func fullLinesAreJustified() {
        let layout = FlowLayout(sections: [FlowSection(itemSizes: uniform(5, CGSize(width: 100, height: 50)))], breadth: 330, vertical: true)
        #expect(origins(layout) == [CGPoint(x: 0, y: 0), CGPoint(x: 115, y: 0), CGPoint(x: 230, y: 0),
                                    CGPoint(x: 0, y: 60), CGPoint(x: 115, y: 60)])
        #expect(layout.contentSize == CGSize(width: 330, height: 110))
        let exact = FlowLayout(sections: [FlowSection(itemSizes: uniform(5, CGSize(width: 100, height: 50)))], breadth: 320, vertical: true)
        #expect(origins(exact).map(\.x) == [0, 110, 220, 0, 110])
    }

    /// Items, headers and footers stand as far from the right edge of the content as they did from its left one.
    @Test func mirrored() {
        let section = FlowSection(itemSizes: uniform(3, CGSize(width: 100, height: 50)), inset: ContentInsets(top: 1, left: 12, bottom: 2, right: 4),
                                  headerSize: CGSize(width: 330, height: 20))
        let layout = FlowLayout(sections: [section], breadth: 330, vertical: true), turned = layout.mirrored
        #expect(zip(layout.itemFrames[0], turned.itemFrames[0]).allSatisfy { $0.minX == 330 - $1.maxX && $0.minY == $1.minY && $0.size == $1.size })
        #expect(layout.itemFrames[0][0].minX == 12 && turned.itemFrames[0][0].maxX == 318)
        #expect(turned.headerFrames == layout.headerFrames && turned.contentSize == layout.contentSize)
    }

    @Test func shortLastLines() {
        let two = FlowLayout(sections: [FlowSection(itemSizes: uniform(2, CGSize(width: 100, height: 50)))], breadth: 330, vertical: true)
        #expect(origins(two).map(\.x) == [0, 115])
        let one = FlowLayout(sections: [FlowSection(itemSizes: uniform(1, CGSize(width: 100, height: 50)))], breadth: 330, vertical: true)
        #expect(origins(one).map(\.x) == [0])
        let sizes = [CGSize(width: 140, height: 50), CGSize(width: 140, height: 50)] + uniform(5, CGSize(width: 60, height: 50))
        let mixed = FlowLayout(sections: [FlowSection(itemSizes: sizes)], breadth: 330, vertical: true)
        #expect(origins(mixed).map(\.x) == [0, 190, 0, 90, 180, 270, 0])
        #expect(mixed.contentSize.height == 170)
    }

    @Test func singleItemLinesAreCentered() {
        let wide = FlowLayout(sections: [FlowSection(itemSizes: uniform(3, CGSize(width: 200, height: 50)))], breadth: 330, vertical: true)
        #expect(origins(wide) == [CGPoint(x: 65, y: 0), CGPoint(x: 65, y: 60), CGPoint(x: 65, y: 120)])
        let tooWide = FlowLayout(sections: [FlowSection(itemSizes: uniform(2, CGSize(width: 400, height: 50)))], breadth: 330, vertical: true)
        #expect(origins(tooWide).map(\.x) == [-35, -35])
    }

    @Test func itemsCenteredInTheirLine() {
        let sizes = [CGSize(width: 100, height: 30), CGSize(width: 120, height: 60), CGSize(width: 50, height: 20), CGSize(width: 150, height: 40)]
        let layout = FlowLayout(sections: [FlowSection(itemSizes: sizes)], breadth: 330, vertical: true)
        #expect(layout.itemFrames[0] == [CGRect(x: 0, y: 15, width: 100, height: 30), CGRect(x: 130, y: 0, width: 120, height: 60),
                                         CGRect(x: 280, y: 20, width: 50, height: 20), CGRect(x: 0, y: 70, width: 150, height: 40)])
    }

    @Test func insetsHeadersAndFooters() {
        let section = FlowSection(itemSizes: [], inset: ContentInsets(top: 5, left: 15, bottom: 7, right: 15),
                                  headerSize: CGSize(width: 0, height: 30), footerSize: CGSize(width: 0, height: 20))
        var first = section
        first.itemSizes = uniform(3, CGSize(width: 100, height: 50))
        var second = section
        second.itemSizes = uniform(2, CGSize(width: 100, height: 50))
        let layout = FlowLayout(sections: [first, second], breadth: 330, vertical: true)
        #expect(origins(layout, 0) == [CGPoint(x: 15, y: 35), CGPoint(x: 215, y: 35), CGPoint(x: 15, y: 95)])
        #expect(origins(layout, 1) == [CGPoint(x: 15, y: 207), CGPoint(x: 215, y: 207)])
        #expect(layout.headerFrames == [CGRect(x: 0, y: 0, width: 330, height: 30), CGRect(x: 0, y: 172, width: 330, height: 30)])
        #expect(layout.footerFrames == [CGRect(x: 0, y: 152, width: 330, height: 20), CGRect(x: 0, y: 264, width: 330, height: 20)])
        #expect(layout.contentSize.height == 284)
    }

    @Test func horizontal() {
        let layout = FlowLayout(sections: [FlowSection(itemSizes: uniform(5, CGSize(width: 100, height: 150)), headerSize: CGSize(width: 40, height: 0))],
                                breadth: 400, vertical: false)
        #expect(origins(layout) == [CGPoint(x: 40, y: 0), CGPoint(x: 40, y: 250), CGPoint(x: 150, y: 0), CGPoint(x: 150, y: 250), CGPoint(x: 260, y: 0)])
        #expect(layout.headerFrames[0] == CGRect(x: 0, y: 0, width: 40, height: 400))
        #expect(layout.contentSize == CGSize(width: 360, height: 400))
    }

    /// Measured on Mac Catalyst 27.0 with a safe area of 11, 30, 17 and 50 points and a content inset of 1 at the top.
    @Test func flowMargins() {
        func section(_ count: Int) -> FlowSection {
            FlowSection(itemSizes: Array(repeating: CGSize(width: 150, height: 90), count: count), inset: ContentInsets(top: 1, left: 2, bottom: 3, right: 4),
                        headerSize: CGSize(width: 10, height: 20), footerSize: CGSize(width: 11, height: 21))
        }
        let down = FlowLayout(sections: [section(3), section(1)], breadth: 600, vertical: true, margins: ContentInsets(top: 10, left: 30, bottom: 17, right: 50))
        #expect(down.itemFrames[0].map(\.minX) == [32, 214, 396] && down.itemFrames.map { $0[0].minY } == [31, 166])
        #expect(down.headerFrames == [CGRect(x: 0, y: 10, width: 600, height: 20), CGRect(x: 0, y: 145, width: 600, height: 20)])
        #expect(down.footerFrames[1].minY == 259 && down.contentSize == CGSize(width: 600, height: 297))
        let along = FlowLayout(sections: [section(3), section(1)], breadth: 599, vertical: false, margins: ContentInsets(top: 10, left: 30, bottom: 17, right: 50))
        #expect(along.itemFrames[0].map(\.minY) == [11, 130.5, 250] && along.itemFrames.map { $0[0].minX } == [42, 219])
        #expect(along.headerFrames[0] == CGRect(x: 30, y: 0, width: 10, height: 599) && along.contentSize == CGSize(width: 434, height: 599))
    }

    @Test func queries() {
        let layout = FlowLayout(sections: [FlowSection(itemSizes: uniform(5, CGSize(width: 100, height: 50)))], breadth: 330, vertical: true)
        #expect(layout.item(at: CGPoint(x: 120, y: 70)) == RowPath(section: 0, row: 4))
        #expect(layout.item(at: CGPoint(x: 105, y: 10)) == nil)
        #expect(layout.items(in: CGRect(x: 0, y: 55, width: 330, height: 10)) == [RowPath(section: 0, row: 3), RowPath(section: 0, row: 4)])
        #expect(FlowLayout(sections: [], breadth: 100, vertical: true).contentSize == CGSize(width: 100, height: 0))
    }
}

@Suite struct PinnedBoundaryTests {
    // A header 30 deep and a footer 20 deep around rows of 230, two sections, seen 200 at a time.
    private func places(_ offset: CGFloat) -> [CGFloat] {
        [0, 280].flatMap { start in
            [FlowLayout.pinnedHeader(start, depth: 30, visibleStart: offset, footerStart: start + 260),
             FlowLayout.pinnedFooter(start + 260, depth: 20, visibleEnd: offset + 200, headerEnd: start + 30)]
        }
    }

    @Test func headersAndFootersStayInView() {
        #expect(places(0) == [0, 180, 280, 310])
        #expect(places(50) == [50, 230, 280, 310])
        #expect(places(200) == [200, 260, 280, 380])
        // The next section pushes them out.
        #expect(places(240) == [230, 260, 280, 420])
        #expect(places(300) == [230, 260, 300, 480])
    }
}
