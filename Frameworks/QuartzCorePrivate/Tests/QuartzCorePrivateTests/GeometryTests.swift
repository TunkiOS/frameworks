import CoreGraphics
import Testing
@testable import QuartzCorePrivate

@Suite struct ConstraintMathTests {
    private let rect = CGRect(x: 10, y: 20, width: 100, height: 60)

    @Test func attributesReadTheRectangle() {
        #expect(ConstraintAttribute.minX.value(in: rect) == 10)
        #expect(ConstraintAttribute.midX.value(in: rect) == 60)
        #expect(ConstraintAttribute.maxX.value(in: rect) == 110)
        #expect(ConstraintAttribute.width.value(in: rect) == 100)
        #expect(ConstraintAttribute.minY.value(in: rect) == 20)
        #expect(ConstraintAttribute.midY.value(in: rect) == 50)
        #expect(ConstraintAttribute.maxY.value(in: rect) == 80)
        #expect(ConstraintAttribute.height.value(in: rect) == 60)
    }

    @Test func rawValuesMatchTheConstants() {
        #expect(ConstraintAttribute.minX.rawValue == 0)
        #expect(ConstraintAttribute.height.rawValue == 7)
    }

    @Test func settingMovesOrResizes() {
        #expect(ConstraintAttribute.midX.setting(100, in: rect) == CGRect(x: 50, y: 20, width: 100, height: 60))
        #expect(ConstraintAttribute.maxY.setting(100, in: rect) == CGRect(x: 10, y: 40, width: 100, height: 60))
        #expect(ConstraintAttribute.width.setting(7, in: rect) == CGRect(x: 10, y: 20, width: 7, height: 60))
    }

    @Test func constraintScalesAndOffsets() {
        let c = ConstraintState(attribute: .minX, sourceName: "superlayer", sourceAttribute: .width, scale: 0.5, offset: 4)
        let result = c.apply(to: rect, source: CGRect(x: 0, y: 0, width: 200, height: 200))
        #expect(result.origin.x == 104)
        #expect(result.size == rect.size)
    }
}

@Suite struct PathTrimmingTests {
    @Test func lengthOfPolyline() {
        #expect(PathTrimming.length(of: [CGPoint(x: 0, y: 0), CGPoint(x: 3, y: 4), CGPoint(x: 3, y: 10)]) == 11)
        #expect(PathTrimming.length(of: []) == 0)
    }

    @Test func polylinesOfALine() {
        let path = CGMutablePath()
        path.move(to: .zero)
        path.addLine(to: CGPoint(x: 10, y: 0))
        let lines = PathTrimming.polylines(of: path)
        #expect(lines.count == 1)
        #expect(PathTrimming.length(of: lines[0]) == 10)
    }

    @Test func curvesAreFlattenedToTheirLength() {
        let path = CGMutablePath()
        path.addEllipse(in: CGRect(x: 0, y: 0, width: 100, height: 100))
        let length = PathTrimming.polylines(of: path).reduce(0) { $0 + PathTrimming.length(of: $1) }
        #expect(abs(length - .pi * 100) < 1.5)
    }

    @Test func trimKeepsTheRequestedFraction() {
        let line = [[CGPoint(x: 0, y: 0), CGPoint(x: 10, y: 0), CGPoint(x: 10, y: 10)]]
        let trimmed = PathTrimming.trim(line, from: 0.25, to: 0.75)
        #expect(trimmed.count == 1)
        #expect(trimmed[0].first == CGPoint(x: 5, y: 0))
        #expect(trimmed[0].last == CGPoint(x: 10, y: 5))
        #expect(PathTrimming.length(of: trimmed[0]) == 10)
    }

    @Test func emptyStretchGivesNothing() {
        let line = [[CGPoint(x: 0, y: 0), CGPoint(x: 10, y: 0)]]
        #expect(PathTrimming.trim(line, from: 0.5, to: 0.5).isEmpty)
        #expect(PathTrimming.trim(line, from: 0.8, to: 0.2).isEmpty)
        #expect(PathTrimming.trim([], from: 0, to: 1).isEmpty)
    }

    @Test func fullTrimKeepsEverything() {
        let line = [[CGPoint(x: 0, y: 0), CGPoint(x: 10, y: 0)]]
        #expect(PathTrimming.trim(line, from: 0, to: 1) == line)
    }
}

@Suite struct GradientSamplingTests {
    private let colors: [[Double]] = [[0, 0, 0, 1], [1, 1, 1, 1], [1, 0, 0, 1]]

    @Test func evenlySpacedStops() {
        #expect(GradientSampling.components(at: 0.25, colors: colors, locations: nil) == [0.5, 0.5, 0.5, 1])
        #expect(GradientSampling.components(at: 0.5, colors: colors, locations: nil) == [1, 1, 1, 1])
    }

    @Test func clampsOutsideTheStops() {
        let places = [0.2, 0.5, 0.8]
        #expect(GradientSampling.components(at: 0, colors: colors, locations: places) == colors[0])
        #expect(GradientSampling.components(at: 1, colors: colors, locations: places) == colors[2])
    }

    @Test func customLocations() {
        let result = GradientSampling.components(at: 0.25, colors: colors, locations: [0, 0.5, 1])
        #expect(result == [0.5, 0.5, 0.5, 1])
        let skewed = GradientSampling.components(at: 0.1, colors: colors, locations: [0, 0.2, 1])
        #expect(skewed == [0.5, 0.5, 0.5, 1])
    }

    @Test func wrongLocationCountFallsBackToEven() {
        #expect(GradientSampling.components(at: 0.25, colors: colors, locations: [0, 1]) == [0.5, 0.5, 0.5, 1])
    }

    @Test func degenerateInputs() {
        #expect(GradientSampling.components(at: 0.5, colors: [], locations: nil).isEmpty)
        #expect(GradientSampling.components(at: 0.5, colors: [[1, 0]], locations: nil) == [1, 0])
    }
}
