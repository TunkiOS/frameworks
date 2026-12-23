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

    @Test func pinnedHeaders() {
        var section = listSection()
        section.boundaries = [CompositionalBoundary(size: CompositionalSize(width: .fractionalWidth(1), height: .absolute(30)), kind: "h",
                                                    alignment: CompositionalAlignment.top, pinToVisibleBounds: true)]
        let solution = solve([section, section], [2, 2])
        let header = solution.sections[0].boundaries[0]
        #expect(header.zIndex == 1_000_000_001)
        #expect(header.frame == CGRect(x: 0, y: 0, width: 320, height: 30))
        #expect(solution.sections[1].boundaries[0].frame.minY == 118)
        let sectionFrame = solution.sections[0].frame
        #expect(solution.pinnedFrame(of: header, in: sectionFrame, visible: CGRect(x: 0, y: 50, width: 320, height: 100), vertical: true).minY == 50)
        #expect(solution.pinnedFrame(of: header, in: sectionFrame, visible: CGRect(x: 0, y: 100, width: 320, height: 100), vertical: true).minY == 88)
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
