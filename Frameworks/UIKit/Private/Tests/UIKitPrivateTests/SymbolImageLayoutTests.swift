import Testing
@testable import UIKitPrivate

@Suite struct SymbolImageLayoutTests {

    @Test func aConfigurationWithoutAPointSizeIsSizedForBodyText() {
        let layout = SymbolImageLayout(pointSize: 0, scale: 0, weight: 0)
        #expect(layout.pointSize == 17)
        // The system's star and gear shape are 21 points tall at body size.
        #expect(layout.imageSide == 21)
        #expect(SymbolImageLayout(pointSize: -4, scale: 0, weight: 0).pointSize == 17)
    }

    @Test func imagesGrowWithThePointSizeInHalfPoints() {
        let forty = SymbolImageLayout(pointSize: 40, scale: 2, weight: 4)
        #expect(abs(forty.imageSide - 49.5) < 0.001)
        for size in stride(from: 5.0, through: 120, by: 7.5) {
            let side = SymbolImageLayout(pointSize: size, scale: 0, weight: 0).imageSide
            #expect((side * 2).rounded() == side * 2, "\(size)")
            #expect(abs(side / size - 1.24) < 0.08, "\(size)")
        }
    }

    @Test func theScaleEnlargesFromSmallToLarge() {
        func side(_ scale: Int) -> Double { SymbolImageLayout(pointSize: 17, scale: scale, weight: 0).imageSide }
        #expect(side(1) == 16.5)
        #expect(side(2) == 21)
        #expect(side(3) == 27)
        // Unset and the default scale are medium.
        #expect(side(0) == side(2) && side(-1) == side(2))
    }

    @Test func heavierWeightsAreALittleLargerAndThicker() {
        func layout(_ weight: Int) -> SymbolImageLayout { SymbolImageLayout(pointSize: 40, scale: 0, weight: weight) }
        #expect(layout(1).imageSide < layout(4).imageSide && layout(4).imageSide < layout(7).imageSide)
        #expect(layout(0) .imageSide == layout(4).imageSide && layout(12).resolvedWeight == 4)
        #expect(layout(1).lineWidth < layout(4).lineWidth && layout(4).lineWidth < layout(9).lineWidth)
        // Phosphor's regular stroke, enlarged like the drawing.
        #expect(abs(layout(4).lineWidth - 16.0 / 256 * 1.15) < 0.0001)
    }

    @Test func thePaddingSurroundsTheDrawing() {
        let layout = SymbolImageLayout(pointSize: 17, scale: 2, weight: 4)
        #expect(abs(layout.drawingSide + 2 * layout.padding - layout.imageSide) < 0.25)
        #expect(layout.padding > 1 && layout.padding < 2)
    }

    @Test func theBaselineCentersTheSymbolOnTheCapitals() {
        let layout = SymbolImageLayout(pointSize: 17, scale: 0, weight: 0)
        // Body text's capitals are about 12 points tall.
        #expect(layout.baselineOffset(capHeight: 12) == 4.5)
        #expect(layout.baselineOffset(capHeight: 40) == 0)
    }

    @Test func shapesComeFromTheSymbolsDrawings() {
        let star = SymbolImageLayout.shapes(named: "star")
        #expect(star?.isEmpty == false)
        #expect(star?.first?.steps.first.map { if case .move = $0 { true } else { false } } == true)
        #expect(SymbolImageLayout.shapes(named: "star.fill")?.allSatisfy(\.isFilled) == true)
        #expect(SymbolImageLayout.shapes(named: "trash.circle.fill")?.contains(where: \.isKnockout) == true)
        #expect(SymbolImageLayout.shapes(named: "no.such.symbol") == nil)
    }

    @Test func theWritingToolsSymbolIsAPencilWithASpark() throws {
        let pencil = try #require(SymbolImageLayout.shapes(named: "pencil"))
        let tools = try #require(SymbolImageLayout.shapes(named: "apple.writing.tools"))
        #expect(tools.count == pencil.count + 1)
        #expect(tools.last?.isFilled == true)
        #expect(tools != pencil)
        // Every point stays inside the drawing's square.
        for step in tools.flatMap(\.steps) {
            switch step {
            case let .move(x, y), let .line(x, y), let .quadCurve(x, y, _, _), let .curve(x, y, _, _, _, _):
                #expect((0...1).contains(x) && (0...1).contains(y))
            case .close:
                break
            }
        }
    }
}
