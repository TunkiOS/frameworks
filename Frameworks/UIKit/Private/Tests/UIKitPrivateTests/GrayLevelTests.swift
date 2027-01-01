import Testing
@testable import UIKitPrivate

/// How light colors are. The expected values are those `getWhite` gives on Mac Catalyst 27.0.
@Suite struct GrayLevelTests {
    @Test(arguments: [([1, 0, 0], 0.509), ([0.2, 0.4, 0.6], 0.384), ([1.2, 0.4, -0.6], 0.6752), ([1, 0.5, 0], 0.6468), ([0.3, 0.276, 0.24], 0.2796)])
    func luminance(_ color: [Double], _ level: Double) {
        #expect(abs(ColorConversion.grayLevel(red: color[0], green: color[1], blue: color[2]) - level) < 0.0003)
    }

    @Test func graysKeepTheirLevel() {
        for level in [-0.5, 0, 0.3, 1, 1.5] { #expect(ColorConversion.grayLevel(red: level, green: level, blue: level) == level) }
    }
}
