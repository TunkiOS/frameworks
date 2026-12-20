import Testing
@testable import QuartzCorePrivate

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
