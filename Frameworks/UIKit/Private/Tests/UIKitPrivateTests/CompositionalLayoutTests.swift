import Foundation
import Testing
@testable import UIKitPrivate

// The frames here were read from the system's compositional layout on Mac Catalyst 27.0, in 320 by
// 480 point collection views.
@Suite struct CompositionalLayoutTests {
    let container = CGSize(width: 320, height: 480)

    func item(_ w: CompositionalDimension, _ h: CompositionalDimension, insets: CompositionalInsets = .zero,
              edges: CompositionalEdgeSpacing? = nil, supplementaries: [CompositionalSupplementary] = []) -> CompositionalNode {
        CompositionalNode(arrangement: .item, size: CompositionalSize(width: w, height: h), contentInsets: insets, edgeSpacing: edges,
                          supplementaries: supplementaries)
    }

    func row(_ w: CompositionalDimension, _ h: CompositionalDimension, _ subitems: [CompositionalNode],
             spacing: CompositionalSpacing? = nil, insets: CompositionalInsets = .zero) -> CompositionalNode {
        CompositionalNode(arrangement: .horizontal, size: CompositionalSize(width: w, height: h), contentInsets: insets, subitems: subitems,
                          interItemSpacing: spacing)
    }

    func column(_ w: CompositionalDimension, _ h: CompositionalDimension, _ subitems: [CompositionalNode],
                spacing: CompositionalSpacing? = nil) -> CompositionalNode {
        CompositionalNode(arrangement: .vertical, size: CompositionalSize(width: w, height: h), subitems: subitems, interItemSpacing: spacing)
    }

    func solve(_ sections: [CompositionalSection?], _ counts: [Int], configuration: CompositionalConfiguration = .init(),
               container: CGSize? = nil) -> CompositionalLayoutSolution {
        CompositionalLayoutSolution(sections: sections, counts: counts, container: container ?? self.container, configuration: configuration)
    }

    func listSection(_ height: CGFloat = 44) -> CompositionalSection {
        CompositionalSection(group: row(.fractionalWidth(1), .absolute(height), [item(.fractionalWidth(1), .absolute(height))]))
    }

    @Test func listWithInsetsAndSpacing() {
        var section = listSection()
        section.contentInsets = CompositionalInsets(top: 10, leading: 20, bottom: 10, trailing: 20)
        section.interGroupSpacing = 5
        let solution = solve([section, section], [3, 2])
        #expect(solution.sections[0].items == [CGRect(x: 20, y: 10, width: 280, height: 44), CGRect(x: 20, y: 59, width: 280, height: 44),
                                               CGRect(x: 20, y: 108, width: 280, height: 44)])
        #expect(solution.sections[1].items.map(\.minY) == [172, 221])
        #expect(solution.contentSize == CGSize(width: 320, height: 275))
    }

    @Test func fractionsShareTheLengthLessSpacing() {
        let grid = solve([CompositionalSection(group: row(.fractionalWidth(1), .absolute(100), [item(.fractionalWidth(1.0 / 3), .fractionalHeight(1))],
                                                         spacing: .fixed(10)))], [7])
        #expect(grid.sections[0].items.map(\.minX) == [0, 110, 220, 0, 110, 220, 0])
        #expect(grid.sections[0].items.allSatisfy { $0.size == CGSize(width: 100, height: 100) })
        #expect(grid.contentSize.height == 300)
    }

    @Test func flexibleSpacingSharesTheRest() {
        let flex = solve([CompositionalSection(group: row(.fractionalWidth(1), .absolute(40), [item(.absolute(50), .absolute(30))],
                                                         spacing: .flexible(10)))], [7])
        #expect(flex.sections[0].items.map(\.minX) == [0, 67.5, 135, 202.5, 270, 0, 67.5])
        #expect(flex.contentSize.height == 80)
        let column = solve([CompositionalSection(group: self.column(.fractionalWidth(1), .absolute(100), [item(.fractionalWidth(1), .absolute(30))],
                                                                    spacing: .flexible(0)))], [4])
        #expect(column.sections[0].items.map(\.minY) == [0, 35, 70, 100])
        #expect(column.contentSize.height == 130)
    }

    @Test func nestedGroupsAndInsets() {
        let small = item(.fractionalWidth(1), .fractionalHeight(0.5), insets: CompositionalInsets(top: 1, leading: 2, bottom: 3, trailing: 4))
        let pair = column(.fractionalWidth(0.5), .fractionalHeight(1), [small])
        let big = item(.fractionalWidth(0.5), .fractionalHeight(1))
        let group = row(.fractionalWidth(1), .absolute(200), [big, pair], insets: CompositionalInsets(top: 5, leading: 5, bottom: 5, trailing: 5))
        let solution = solve([CompositionalSection(group: group)], [7])
        #expect(solution.sections[0].items[0] == CGRect(x: 5, y: 5, width: 155, height: 190))
        #expect(solution.sections[0].items[1] == CGRect(x: 162, y: 6, width: 149, height: 91))
        #expect(solution.sections[0].items[2] == CGRect(x: 162, y: 101, width: 149, height: 91))
        #expect(solution.sections[0].items[6] == CGRect(x: 5, y: 405, width: 155, height: 190))
        // The last group ran out of items: it is as long as its placed item, without its insets.
        #expect(solution.contentSize.height == 590)
    }

    @Test func counts() {
        let quarter = item(.fractionalWidth(0.25), .fractionalHeight(1))
        let equal = CompositionalNode(arrangement: .horizontal, size: CompositionalSize(width: .fractionalWidth(1), height: .absolute(50)),
                                      subitems: [quarter], equalCount: 3, interItemSpacing: .fixed(8))
        let divided = solve([CompositionalSection(group: equal)], [4])
        #expect(divided.sections[0].items.map(\.minX) == [0, 109, 218, 0])
        #expect(divided.sections[0].items[0].width == 101)
        let repeating = CompositionalNode(arrangement: .horizontal, size: CompositionalSize(width: .fractionalWidth(1), height: .absolute(50)),
                                          subitems: [quarter], repeatCount: 3, interItemSpacing: .fixed(8))
        let repeated = solve([CompositionalSection(group: repeating)], [4])
        #expect(repeated.sections[0].items.map(\.minX) == [0, 84, 168, 0])
        #expect(repeated.sections[0].items[0].width == 76)
        #expect(repeated.contentSize.height == 100)
    }

    @Test func edgeSpacing() {
        let flexibleSides = item(.absolute(50), .absolute(50), edges: CompositionalEdgeSpacing(leading: .flexible(0), top: .fixed(5), trailing: .flexible(0)))
        let flexible = solve([CompositionalSection(group: row(.fractionalWidth(1), .absolute(70), [flexibleSides]))], [5])
        #expect(flexible.sections[0].items.map(\.minX) == [1.5, 55, 108.5, 161.5, 215])
        #expect(flexible.sections[0].items.allSatisfy { $0.minY == 5 })
        let fixedSides = item(.absolute(50), .absolute(50), edges: CompositionalEdgeSpacing(leading: .fixed(10), trailing: .fixed(10)))
        let fixed = solve([CompositionalSection(group: row(.fractionalWidth(1), .absolute(70), [fixedSides], spacing: .fixed(4)))], [5])
        #expect(fixed.sections[0].items.map(\.minX) == [10, 84, 158, 232, 10])
        #expect(fixed.contentSize.height == 140)
    }

    @Test func headersAndFooters() {
        var section = listSection()
        section.contentInsets = CompositionalInsets(top: 10, leading: 20, bottom: 10, trailing: 20)
        section.boundaries = [
            CompositionalBoundary(size: CompositionalSize(width: .fractionalWidth(1), height: .absolute(30)), kind: "h", alignment: CompositionalAlignment.top),
            CompositionalBoundary(size: CompositionalSize(width: .fractionalWidth(0.5), height: .absolute(20)), kind: "f", alignment: CompositionalAlignment.bottom),
        ]
        let solution = solve([section, section], [2, 1])
        #expect(solution.sections[0].items.map(\.minY) == [40, 84])
        #expect(solution.sections[0].boundaries.map(\.frame) == [CGRect(x: 20, y: 0, width: 280, height: 30), CGRect(x: 90, y: 138, width: 140, height: 20)])
        #expect(solution.sections[1].boundaries.map(\.frame.minY) == [158, 252])
        #expect(solution.sections[0].boundaries.map(\.zIndex) == [1, 1])
        #expect(solution.contentSize.height == 272)
        section.supplementariesFollowContentInsets = false
        let wide = solve([section], [2])
        #expect(wide.sections[0].boundaries.map(\.frame) == [CGRect(x: 0, y: 0, width: 320, height: 30), CGRect(x: 80, y: 138, width: 160, height: 20)])
    }

    @Test func boundariesThatDoNotExtend() {
        var section = listSection()
        section.boundaries = [CompositionalBoundary(size: CompositionalSize(width: .absolute(100), height: .absolute(30)), kind: "h",
                                                    alignment: CompositionalAlignment.topTrailing, offset: CGPoint(x: 3, y: 4), extendsBoundary: false)]
        let solution = solve([section], [2])
        #expect(solution.sections[0].items.map(\.minY) == [0, 44])
        #expect(solution.sections[0].boundaries[0].frame == CGRect(x: 223, y: 4, width: 100, height: 30))
        #expect(solution.contentSize.height == 88)
        var side = listSection()
        side.boundaries = [CompositionalBoundary(size: CompositionalSize(width: .absolute(40), height: .fractionalHeight(1)), kind: "h",
                                                 alignment: CompositionalAlignment.leading)]
        let leading = solve([side], [2])
        #expect(leading.sections[0].items[0] == CGRect(x: 0, y: 0, width: 320, height: 44))
        #expect(leading.sections[0].boundaries[0].frame == CGRect(x: 0, y: 0, width: 40, height: 480))
        #expect(leading.contentSize.height == 480)
    }

    /// Measured on Mac Catalyst 27.0, as the values of the tests after it up to `pinnedHeaders`.
    @Test func boundariesAtTheSides() {
        func item(_ kind: String, _ alignment: Int, _ size: (CGFloat, CGFloat), extends: Bool = true) -> CompositionalBoundary {
            CompositionalBoundary(size: CompositionalSize(width: .absolute(size.0), height: .absolute(size.1)), kind: kind, alignment: alignment,
                                  extendsBoundary: extends)
        }
        func placed(_ items: [CompositionalBoundary], global: Bool = false, vertical: Bool = true, mirrored: Bool = false) -> ([CGRect], CGSize, CGRect) {
            let cell = CompositionalNode(arrangement: .item, size: CompositionalSize(width: .absolute(200), height: .absolute(100)))
            let group = CompositionalNode(arrangement: .horizontal, size: CompositionalSize(width: .absolute(200), height: .absolute(100)), subitems: [cell])
            let section = CompositionalSection(group: group, contentInsets: CompositionalInsets(top: 1, leading: 2, bottom: 3, trailing: 4),
                                               boundaries: global ? [] : items)
            var settings = CompositionalConfiguration(vertical: vertical, boundaries: global ? items : [])
            settings.mirrorsBoundaries = mirrored
            let made = CompositionalLayoutSolution(sections: [section], counts: [2], container: CGSize(width: 600, height: 600), configuration: settings)
            return ((global ? made.globals : made.sections[0].boundaries).sorted { $0.kind < $1.kind }.map(\.frame), made.contentSize, made.sections[0].items[0])
        }
        func rect(_ x: CGFloat, _ y: CGFloat, _ width: CGFloat = 50, _ height: CGFloat = 20) -> CGRect { CGRect(x: x, y: y, width: width, height: height) }
        let alignments = [0, 1, 2, 3, 4, 5, 6, 7, 8]
        #expect(alignments.map { placed([item("h", $0, (50, 20))]).0[0] }
            == [.zero, rect(274, 0), rect(2, 0), rect(2, 92), rect(2, 204), rect(274, 204), rect(546, 204), rect(546, 92), rect(546, 0)])
        #expect(alignments.map { placed([item("h", $0, (50, 20), extends: false)]).0[0] }
            == [.zero, rect(274, 0), rect(2, 0), rect(2, 92), rect(2, 184), rect(274, 184), rect(546, 184), rect(546, 92), rect(546, 0)])
        #expect(alignments.map { placed([item("h", $0, (50, 20))], vertical: false).0[0] }
            == [.zero, rect(178, 1), rect(0, 1), rect(0, 289), rect(0, 577), rect(178, 577), rect(406, 577), rect(406, 289), rect(406, 1)])
        #expect(alignments.map { placed([item("h", $0, (50, 20))], vertical: false).1.width } == [406, 406, 456, 456, 456, 406, 456, 456, 456])
        let several = placed([item("a", 1, (50, 21)), item("b", 5, (51, 25)), item("c", 7, (52, 29))])
        #expect(several.0 == [rect(274, 0, 50, 21), rect(273.5, 225, 51, 25), rect(544, 108.5, 52, 29)] && several.1.height == 250)
        let tall = placed([item("a", 3, (50, 290)), item("b", 1, (51, 21))])
        #expect(tall.0 == [rect(2, 21, 50, 290), rect(273.5, 0, 51, 21)] && tall.1.height == 311 && tall.2.minY == 22)
        #expect(placed([item("a", 3, (50, 290), extends: false)]).0 == [rect(2, -43, 50, 290)])
    }

    /// The layout's own items go by the whole width, and change sides where the text runs from right to left.
    @Test func layoutsOwnBoundaries() {
        func placed(_ alignment: Int, vertical: Bool = true, mirrored: Bool = false) -> [CGFloat] {
            var settings = CompositionalConfiguration(vertical: vertical, boundaries: [
                CompositionalBoundary(size: CompositionalSize(width: .absolute(50), height: .absolute(20)), kind: "h", alignment: alignment)])
            settings.mirrorsBoundaries = mirrored
            var section = listSection()
            section.margins = CompositionalMargins(start: 30, end: 50)
            let made = CompositionalLayoutSolution(sections: [section], counts: [1], container: CGSize(width: 600, height: 600), configuration: settings)
            return [made.globals[0].frame.minX, made.globals[0].frame.minY, made.sections[0].items[0].minX]
        }
        #expect((1...8).map { placed($0) } == [[275, 0, 30], [0, 0, 30], [0, 12, 30], [0, 44, 30], [275, 44, 30], [550, 44, 30], [550, 12, 30], [550, 0, 30]])
        #expect((1...8).map { placed($0, mirrored: true)[0] } == [275, 550, 550, 550, 275, 0, 0, 0])
    }

    /// An item's own insets take away from its size, and the one towards the section's side from what it moves the content by.
    @Test func boundariesWithInsets() {
        func placed(_ alignment: Int, extends: Bool = true) -> [CGFloat] {
            var section = CompositionalSection(group: listSection().group, contentInsets: CompositionalInsets(top: 1, leading: 2, bottom: 3, trailing: 4))
            section.boundaries = [CompositionalBoundary(size: CompositionalSize(width: .absolute(100), height: .absolute(20)), kind: "h", alignment: alignment,
                                                        insets: CompositionalInsets(top: 1, leading: 5, bottom: 2, trailing: 6), extendsBoundary: extends)]
            let made = solve([section], [1]), frame = made.sections[0].boundaries[0].frame
            return [frame.minX, frame.minY, frame.width, frame.height, made.sections[0].items[0].minY, made.contentSize.height]
        }
        #expect(placed(CompositionalAlignment.topLeading) == [7, 0, 89, 17, 20, 67])
        #expect(placed(CompositionalAlignment.bottomLeading) == [7, 49, 89, 17, 1, 66])
        #expect(placed(CompositionalAlignment.topLeading, extends: false) == [7, 1, 89, 17, 1, 48])
        #expect(placed(CompositionalAlignment.leading) == [7, 15, 89, 17, 1, 48])
    }

    /// The margins come off both sides before the section's insets, also for groups that scroll across, and the boundary items and
    /// what is behind the section have margins of their own.
    @Test func sectionsInMargins() {
        func placed(_ change: (inout CompositionalSection) -> Void = { _ in }) -> [CGFloat] {
            let half = CompositionalNode(arrangement: .item, size: CompositionalSize(width: .fractionalWidth(0.5), height: .fractionalHeight(1)))
            let group = CompositionalNode(arrangement: .horizontal, size: CompositionalSize(width: .fractionalWidth(1), height: .absolute(40)), subitems: [half])
            var section = CompositionalSection(group: group, contentInsets: CompositionalInsets(top: 1, leading: 2, bottom: 3, trailing: 4))
            section.boundaries = [CompositionalBoundary(size: CompositionalSize(width: .fractionalWidth(1), height: .absolute(20)), kind: "h", alignment: 1)]
            section.decorations = [CompositionalDecoration(kind: "d")]
            section.margins = CompositionalMargins(start: 30, end: 50)
            section.boundaryMargins = section.margins
            change(&section)
            let made = CompositionalLayoutSolution(sections: [section], counts: [2], container: CGSize(width: 600, height: 600)).sections[0]
            return [made.items[0], made.items[1], made.boundaries[0].frame, made.decorations[0].frame].flatMap { [$0.minX, $0.width] }
        }
        #expect(placed() == [32, 257, 289, 257, 32, 514, 30, 520])
        #expect(placed { $0.supplementariesFollowContentInsets = false } == [32, 257, 289, 257, 30, 520, 30, 520])
        #expect(placed { $0.supplementariesFollowContentInsets = false; $0.boundaryMargins = CompositionalMargins() } == [32, 257, 289, 257, 0, 600, 0, 600])
        #expect(placed { $0.orthogonalScrolling = .continuous } == [32, 260, 292, 260, 32, 514, 30, 520])
    }

    /// Measured on Mac Catalyst 27.0 in a view 300 points wide and 400 high.
    @Test func pinnedItemsStayInside() {
        func placed(_ breadth: CGFloat, extends: Bool, offset: CGPoint, alignment: Int = CompositionalAlignment.topTrailing, at scroll: CGFloat = 0) -> CGPoint {
            let cell = CompositionalNode(arrangement: .item, size: CompositionalSize(width: .fractionalWidth(1), height: .fractionalHeight(1)))
            let group = CompositionalNode(arrangement: .horizontal, size: CompositionalSize(width: .absolute(breadth), height: .absolute(100)), subitems: [cell])
            var section = CompositionalSection(group: group, contentInsets: CompositionalInsets(top: 1, leading: 2, bottom: 3, trailing: 4))
            section.boundaries = [CompositionalBoundary(size: CompositionalSize(width: .absolute(50), height: .absolute(20)), kind: "h", alignment: alignment,
                                                        offset: offset, extendsBoundary: extends, pinToVisibleBounds: true)]
            let made = solve([section, section], [8, 8], container: CGSize(width: 300, height: 400))
            return made.pinnedFrame(of: made.sections[0].boundaries[0], in: 0, visible: CGRect(x: 0, y: scroll, width: 300, height: 400), vertical: true).origin
        }
        func point(_ x: CGFloat, _ y: CGFloat) -> CGPoint { CGPoint(x: x, y: y) }
        #expect([0, -10, 10].map { placed(100, extends: true, offset: point($0, 0)) } == [point(246, 0), point(236, 0), point(250, 0)])
        #expect([0, -60, 60].map { placed(280, extends: false, offset: point($0, 0)) } == [point(230, 0), point(186, 0), point(230, 0)])
        #expect(placed(100, extends: false, offset: .zero, at: 50) == point(50, 50))
        #expect(placed(100, extends: false, offset: point(-10, -7), alignment: CompositionalAlignment.topLeading) == .zero)
        #expect(placed(100, extends: false, offset: point(0, 7), alignment: CompositionalAlignment.bottom, at: 420) == point(50, 784))
        #expect(placed(100, extends: true, offset: .zero, alignment: CompositionalAlignment.leading) == point(2, 392))
        // Out of view it is where it would be without being pinned.
        #expect(placed(100, extends: true, offset: point(10, 0), at: 1000).x == 256)
    }

    @Test func pinnedHeaders() {
        var section = listSection()
        section.boundaries = [CompositionalBoundary(size: CompositionalSize(width: .fractionalWidth(1), height: .absolute(30)), kind: "h",
                                                    alignment: CompositionalAlignment.top, pinToVisibleBounds: true)]
        let solution = solve([section, section], [2, 2])
        let header = solution.sections[0].boundaries[0]
        #expect(header.zIndex == 1_000_000_001)
        #expect(header.frame == CGRect(x: 0, y: 0, width: 320, height: 30))
        #expect(solution.sections[1].boundaries[0].frame.minY == 118)
        #expect(solution.pinnedFrame(of: header, in: 0, visible: CGRect(x: 0, y: 50, width: 320, height: 100), vertical: true).minY == 50)
        #expect(solution.pinnedFrame(of: header, in: 0, visible: CGRect(x: 0, y: 100, width: 320, height: 100), vertical: true).minY == 88)
    }

    @Test func itemSupplementariesAndDecorations() {
        let badge = CompositionalSupplementary(size: CompositionalSize(width: .absolute(20), height: .absolute(20)), kind: "badge",
                                               containerAnchor: CompositionalAnchor(edges: CompositionalEdges.top | CompositionalEdges.trailing,
                                                                                    offset: CGPoint(x: 5, y: -5)))
        let below = CompositionalSupplementary(size: CompositionalSize(width: .absolute(20), height: .absolute(10)), kind: "gh",
                                               containerAnchor: CompositionalAnchor(edges: CompositionalEdges.bottom, offset: CGPoint(x: 0.5, y: 0.5), fractional: true),
                                               itemAnchor: CompositionalAnchor(edges: CompositionalEdges.top))
        var section = CompositionalSection(group: row(.fractionalWidth(1), .absolute(50), [item(.absolute(100), .absolute(50), supplementaries: [badge, below])],
                                                      spacing: .fixed(10)))
        section.contentInsets = CompositionalInsets(top: 10, leading: 10, bottom: 10, trailing: 10)
        section.decorations = [CompositionalDecoration(kind: "deco", insets: CompositionalInsets(top: 1, leading: 2, bottom: 3, trailing: 4))]
        let solution = solve([section], [4])
        let placed = solution.sections[0]
        #expect(placed.items[0] == CGRect(x: 10, y: 10, width: 100, height: 50))
        #expect(placed.itemZIndex == [1, 1, 1, 1])
        #expect(placed.supplementaries.filter { $0.item == 0 }.map(\.frame) == [CGRect(x: 95, y: 5, width: 20, height: 20), CGRect(x: 60, y: 65, width: 20, height: 10)])
        #expect(placed.supplementaries.filter { $0.item == 3 }.map(\.frame) == [CGRect(x: 205, y: 55, width: 20, height: 20), CGRect(x: 170, y: 115, width: 20, height: 10)])
        #expect(placed.decorations.map(\.frame) == [CGRect(x: 2, y: 1, width: 314, height: 116)])
        #expect(placed.decorations.map(\.zIndex) == [0])
        #expect(solution.contentSize.height == 120)
    }

    @Test func emptySections() {
        var inset = listSection()
        inset.contentInsets = CompositionalInsets(top: 10, leading: 10, bottom: 10, trailing: 10)
        let empty = solve([inset, inset, inset], [1, 0, 1])
        #expect(empty.sections[2].items[0].minY == 74)
        #expect(empty.contentSize.height == 128)
        var headed = listSection()
        headed.boundaries = [CompositionalBoundary(size: CompositionalSize(width: .fractionalWidth(1), height: .absolute(30)), kind: "h", alignment: CompositionalAlignment.top)]
        let withHeaders = solve([headed, headed, headed], [1, 0, 1])
        #expect(withHeaders.sections[1].boundaries[0].frame.minY == 74)
        #expect(withHeaders.sections[2].boundaries[0].frame.minY == 104)
        #expect(withHeaders.sections[2].items[0].minY == 134)
    }

    @Test func configuration() {
        let boundaries = [
            CompositionalBoundary(size: CompositionalSize(width: .fractionalWidth(1), height: .absolute(25)), kind: "gh", alignment: CompositionalAlignment.top),
            CompositionalBoundary(size: CompositionalSize(width: .fractionalWidth(1), height: .absolute(15)), kind: "gf", alignment: CompositionalAlignment.bottom),
        ]
        let solution = solve([listSection(), listSection()], [1, 1], configuration: CompositionalConfiguration(interSectionSpacing: 7, boundaries: boundaries))
        #expect(solution.sections.map { $0.items[0].minY } == [25, 76])
        #expect(solution.globals.map(\.frame) == [CGRect(x: 0, y: 0, width: 320, height: 25), CGRect(x: 0, y: 120, width: 320, height: 15)])
        #expect(solution.globals.map(\.index) == [0, 0])
        #expect(solution.contentSize.height == 135)
    }

    @Test func horizontalScrolling() {
        var section = CompositionalSection(group: column(.absolute(100), .fractionalHeight(1), [item(.fractionalWidth(1), .fractionalHeight(0.5))]))
        section.interGroupSpacing = 10
        section.contentInsets = CompositionalInsets(top: 5, leading: 6, bottom: 7, trailing: 8)
        let solution = solve([section, section], [5, 1], configuration: CompositionalConfiguration(vertical: false, interSectionSpacing: 20),
                             container: CGSize(width: 320, height: 200))
        #expect(solution.sections[0].items.map(\.origin) == [CGPoint(x: 6, y: 5), CGPoint(x: 6, y: 99), CGPoint(x: 116, y: 5), CGPoint(x: 116, y: 99),
                                                             CGPoint(x: 226, y: 5)])
        #expect(solution.sections[0].items[0].size == CGSize(width: 100, height: 94))
        #expect(solution.sections[1].items[0].origin == CGPoint(x: 360, y: 5))
        #expect(solution.contentSize == CGSize(width: 468, height: 200))
    }

    @Test func orthogonalScrolling() {
        var section = CompositionalSection(group: row(.absolute(150), .absolute(100), [item(.fractionalWidth(1), .fractionalHeight(1))]))
        section.orthogonalScrolling = .continuous
        section.interGroupSpacing = 10
        section.contentInsets = CompositionalInsets(top: 5, leading: 5, bottom: 5, trailing: 5)
        let solution = solve([section, section, section], [4, 0, 2])
        #expect(solution.sections[0].items.map(\.minX) == [5, 165, 325, 485])
        #expect(solution.sections[0].items.allSatisfy { $0.minY == 5 })
        #expect(solution.sections[2].items.map(\.minY) == [115, 115])
        #expect(solution.contentSize.height == 220)
    }

    @Test func customGroups() {
        let custom = CompositionalNode(arrangement: .custom({ _ in
            [CompositionalCustomFrame(frame: CGRect(x: 10, y: 10, width: 50, height: 50)),
             CompositionalCustomFrame(frame: CGRect(x: 100, y: 20, width: 30, height: 90), zIndex: 3)]
        }), size: CompositionalSize(width: .fractionalWidth(1), height: .absolute(120)))
        let solution = solve([CompositionalSection(group: custom)], [5])
        #expect(solution.sections[0].items.map(\.origin) == [CGPoint(x: 10, y: 10), CGPoint(x: 100, y: 20), CGPoint(x: 10, y: 130),
                                                             CGPoint(x: 100, y: 140), CGPoint(x: 10, y: 250)])
        #expect(solution.sections[0].itemZIndex == [0, 3, 0, 3, 0])
        #expect(solution.contentSize.height == 310)
    }

    @Test func estimatedSizesTakeMeasurements() {
        let section = CompositionalSection(group: row(.fractionalWidth(1), .estimated(60), [item(.fractionalWidth(1), .estimated(60))]))
        let estimated = solve([section], [3])
        #expect(estimated.sections[0].items.map(\.minY) == [0, 60, 120])
        #expect(estimated.sections[0].estimatedItems == [0, 1, 2])
        var measured = CompositionalMeasurements()
        measured.items[RowPath(section: 0, row: 1)] = CGSize(width: 320, height: 90)
        let solution = CompositionalLayoutSolution(sections: [section], counts: [3], container: container, measured: measured)
        #expect(solution.sections[0].items.map(\.minY) == [0, 60, 150])
        #expect(solution.sections[0].items[1].height == 90)
        #expect(solution.contentSize.height == 210)
    }

    @Test func groupsThatRunOut() {
        // The length of a section whose last group is not full, in the container the other values here were read in.
        func lengths(_ group: CompositionalNode, _ counts: [Int]) -> [CGFloat] {
            counts.map { solve([CompositionalSection(group: group)], [$0]).contentSize.height }
        }
        func inset(_ node: CompositionalNode, _ top: CGFloat, _ bottom: CGFloat) -> CompositionalNode {
            var node = node
            node.contentInsets = CompositionalInsets(top: top, leading: 0, bottom: bottom, trailing: 0)
            return node
        }
        let full = CompositionalDimension.fractionalWidth(1), line = item(full, .absolute(25))
        #expect(lengths(column(full, .absolute(90), [line]), [1, 2, 3, 4]) == [40, 65, 90, 130])
        #expect(lengths(column(full, .absolute(90), [line], spacing: .fixed(3)), [1, 2, 3, 4]) == [34, 62, 90, 124])
        #expect(lengths(inset(column(full, .absolute(100), [line], spacing: .fixed(3)), 5, 7), [1, 2, 3, 4]) == [32, 60, 100, 132])
        #expect(lengths(inset(column(full, .absolute(100), [inset(line, 2, 4)], spacing: .fixed(3)), 5, 7), [1, 2, 3, 4]) == [32, 60, 100, 132])
        #expect(lengths(column(full, .absolute(90), [line], spacing: .flexible(3)), [1, 2, 3, 4]) == [25, 57.5, 90, 115])
        let mixed = [30, 40, 20].map { item(.fractionalWidth(0.3), .absolute($0)) }
        #expect(lengths(row(full, .absolute(50), mixed), [1, 2, 3, 4, 5]) == [40, 50, 50, 90, 100])
        #expect(lengths(row(full, .absolute(50), [item(.fractionalWidth(0.3), .fractionalHeight(1))], insets: CompositionalInsets(top: 5, leading: 0, bottom: 7, trailing: 0)),
                        [1, 2, 3, 4]) == [38, 38, 50, 88])
        let nested = row(full, .absolute(100), [inset(item(.fractionalWidth(0.7), .fractionalHeight(1)), 1, 3),
                                                CompositionalNode(arrangement: .vertical, size: CompositionalSize(width: .fractionalWidth(0.3), height: .fractionalHeight(1)),
                                                                  subitems: [item(full, .fractionalHeight(0.5))], repeatCount: 2, interItemSpacing: .fixed(6))])
        #expect(lengths(nested, [1, 2, 3, 4, 7]) == [97, 97, 100, 197, 297])
        func custom(_ tops: [CGFloat]) -> CompositionalNode {
            CompositionalNode(arrangement: .custom({ _ in tops.map { CompositionalCustomFrame(frame: CGRect(x: 0, y: $0, width: 40, height: 20)) } }),
                              size: CompositionalSize(width: full, height: .absolute(60)))
        }
        #expect(lengths(custom([0, 10, 20]), [1, 2, 3, 4]) == [40, 50, 60, 100])
        #expect(lengths(custom([30, 20, 10]), [1, 2, 3, 4]) == [60, 60, 60, 120])
    }

    @Test func orthogonalGroupsTakeTheContainersWidth() {
        var section = CompositionalSection(group: row(.fractionalWidth(0.4), .absolute(50), [item(.fractionalWidth(0.4), .fractionalHeight(1))], spacing: .fixed(5)))
        section.orthogonalScrolling = .continuous
        section.interGroupSpacing = 6
        section.contentInsets = CompositionalInsets(top: 3, leading: 20, bottom: 3, trailing: 4)
        let solution = solve([section], [3], container: CGSize(width: 300, height: 400))
        #expect(solution.sections[0].items == [CGRect(x: 20, y: 3, width: 46, height: 50), CGRect(x: 71, y: 3, width: 46, height: 50),
                                               CGRect(x: 146, y: 3, width: 46, height: 50)])
    }

    @Test func boundariesWithOffsets() {
        func section(_ boundaries: [(Int, CGFloat, CGFloat)]) -> CompositionalLayoutSolution {
            var section = CompositionalSection(group: row(.fractionalWidth(1), .absolute(60), [item(.fractionalWidth(1), .fractionalHeight(1))]))
            section.contentInsets = CompositionalInsets(top: 8, leading: 10, bottom: 12, trailing: 14)
            section.boundaries = boundaries.map { CompositionalBoundary(size: CompositionalSize(width: .absolute(50), height: .absolute($0.1)), kind: "h",
                                                                        alignment: $0.0, offset: CGPoint(x: 0, y: $0.2)) }
            return solve([section], [2], container: CGSize(width: 300, height: 400))
        }
        func places(_ solution: CompositionalLayoutSolution) -> [CGFloat] {
            solution.sections[0].boundaries.sorted { $0.frame.minX < $1.frame.minX }.map(\.frame.minY) + [solution.sections[0].items[0].minY, solution.contentSize.height]
        }
        let (start, startAfter) = (CompositionalAlignment.topLeading, CompositionalAlignment.topTrailing)
        let (end, endAfter) = (CompositionalAlignment.bottomLeading, CompositionalAlignment.bottomTrailing)
        #expect(places(section([(start, 16, 4)])) == [0, 20, 152])
        #expect(places(section([(start, 16, -4)])) == [0, 28, 160])
        #expect(places(section([(end, 16, 4)])) == [144, 8, 160])
        #expect(places(section([(end, 16, -4)])) == [136, 8, 152])
        #expect(places(section([(start, 16, 4), (startAfter, 24, -2)])) == [14, 0, 34, 166])
        #expect(places(section([(end, 16, 10), (endAfter, 20, 0)])) == [150, 140, 8, 166])
    }

    @Test func compositionalRowsOfMeasuredWidths() {
        let section = CompositionalSection(group: row(.fractionalWidth(1), .estimated(50), [item(.estimated(80), .estimated(50))], spacing: .fixed(4)))
        var measured = CompositionalMeasurements()
        for (index, width) in [40, 51, 62, 73, 84, 95, 106].enumerated() { measured.items[RowPath(section: 0, row: index)] = CGSize(width: width, height: 30 + 7 * index) }
        let solution = CompositionalLayoutSolution(sections: [section], counts: [7], container: CGSize(width: 300, height: 400), measured: measured)
        #expect(solution.sections[0].items.map(\.minX) == [0, 44, 99, 165, 0, 88, 187])
        #expect(solution.sections[0].items.map(\.minY) == [0, 0, 0, 0, 51, 51, 51])
        #expect(solution.contentSize.height == 123)
    }

    @Test func fractionsAreWholePixels() {
        func items(_ fraction: CGFloat, count: Int, width: CGFloat) -> CompositionalLayoutSolution {
            let cell = item(.fractionalWidth(fraction), .fractionalHeight(1))
            return solve([CompositionalSection(group: row(.fractionalWidth(1), .fractionalWidth(fraction), [cell]))], [count],
                         container: CGSize(width: width, height: 700))
        }
        let thirds = items(1.0 / 3, count: 7, width: 500)
        #expect(thirds.sections[0].items.map(\.minX) == [0, 166.5, 333, 0, 166.5, 333, 0])
        #expect(thirds.sections[0].items.map(\.minY) == [0, 0, 0, 166.5, 166.5, 166.5, 333])
        #expect(thirds.sections[0].items.allSatisfy { $0.size == CGSize(width: 166.5, height: 166.5) })
        #expect(thirds.contentSize.height == 499.5)
        #expect(items(1.0 / 3, count: 7, width: 390).sections[0].items[2] == CGRect(x: 260, y: 0, width: 130, height: 130))
        #expect(items(1.0 / 7, count: 7, width: 390).contentSize.height == 55.5)
        #expect(items(1.0 / 7, count: 7, width: 1000).sections[0].items[6] == CGRect(x: 855, y: 0, width: 142.5, height: 142.5))
        // What is cut off leaves room for more of them.
        #expect(items(1.0 / 50, count: 60, width: 390).sections[0].items.filter { $0.minY == 0 }.count == 52)
        // Lengths in points go to the nearest pixel, the place and the size each by itself.
        var section = CompositionalSection(group: row(.absolute(100.3), .absolute(33.3), [item(.absolute(33.4), .absolute(33.3))]))
        section.interGroupSpacing = 2.2
        section.contentInsets = CompositionalInsets(top: 1.1, leading: 2.3, bottom: 0, trailing: 0)
        let given = solve([section], [4], container: CGSize(width: 390, height: 700)).sections[0].items
        #expect(given == [CGRect(x: 2.5, y: 1, width: 33.5, height: 33.5), CGRect(x: 35.5, y: 1, width: 33.5, height: 33.5),
                          CGRect(x: 69, y: 1, width: 33.5, height: 33.5), CGRect(x: 2.5, y: 36.5, width: 33.5, height: 33.5)])
    }

    @Test func dimensionsAndAnchors() {
        #expect(CompositionalDimension.fractionalWidth(0.25).resolved(in: CGSize(width: 320, height: 100)) == 80)
        #expect(CompositionalDimension.fractionalHeight(0.5).resolved(in: CGSize(width: 320, height: 100)) == 50)
        #expect(CompositionalDimension.estimated(44).isEstimated)
        #expect(!CompositionalDimension.absolute(44).isEstimated)
        let top = CompositionalAnchor(edges: CompositionalEdges.top)
        #expect(top.frame(of: CGSize(width: 20, height: 20), in: CGRect(x: 0, y: 0, width: 100, height: 50), itemAnchor: nil)
            == CGRect(x: 40, y: 0, width: 20, height: 20))
    }
}
