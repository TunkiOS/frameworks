import CoreGraphics
import Testing
@testable import CoreImagePrivate

@Suite struct CompositingTests {
    private func single(_ c: PixelColor) -> ImageNode { makeImage(width: 1, height: 1, [c]) }

    private func result(_ name: String, _ source: PixelColor, _ backdrop: PixelColor) -> PixelColor {
        render(ImageCompositing.node(named: name, source: single(source), backdrop: single(backdrop)), 0, 0, 1, 1)[0]
    }

    @Test func namesCoverBlendModesAndOperators() {
        #expect(ImageCompositing.names.count == 23)
        #expect(ImageCompositing.isCompositing("CIMultiplyBlendMode"))
        #expect(ImageCompositing.isCompositing("CISourceOverCompositing"))
        #expect(!ImageCompositing.isCompositing("CIGaussianBlur"))
    }

    @Test func sourceOverPutsTheSourceOnTop() {
        // Half-transparent red (premultiplied) over opaque blue.
        let r = result("CISourceOverCompositing", PixelColor(0.5, 0, 0, 0.5), PixelColor(0, 0, 1, 1))
        #expect(r == PixelColor(0.5, 0, 0.5, 1))
        #expect(result("CISourceOverCompositing", PixelColor(1, 0, 0, 1), PixelColor(0, 0, 1, 1)) == PixelColor(1, 0, 0, 1))
        #expect(result("CISourceOverCompositing", .zero, PixelColor(0, 0, 1, 1)) == PixelColor(0, 0, 1, 1))
    }

    @Test func unknownNamesActAsSourceOver() {
        #expect(result("CINoSuchOperator", PixelColor(0.5, 0, 0, 0.5), PixelColor(0, 0, 1, 1)) == PixelColor(0.5, 0, 0.5, 1))
    }

    @Test func porterDuffOperators() {
        let s = PixelColor(0.5, 0, 0, 0.5), b = PixelColor(0, 0.5, 0, 0.5)
        #expect(result("CISourceInCompositing", s, b) == PixelColor(0.25, 0, 0, 0.25))
        #expect(result("CISourceOutCompositing", s, b) == PixelColor(0.25, 0, 0, 0.25))
        #expect(result("CISourceAtopCompositing", s, b) == PixelColor(0.25, 0.25, 0, 0.5))
        #expect(result("CIAdditionCompositing", s, b) == PixelColor(0.5, 0.5, 0, 1))
        #expect(result("CIMultiplyCompositing", s, b) == PixelColor(0, 0, 0, 0.25))
        #expect(result("CIMinimumCompositing", s, b) == PixelColor(0, 0, 0, 0.5))
        #expect(result("CIMaximumCompositing", s, b) == PixelColor(0.5, 0.5, 0, 0.5))
    }

    @Test func extentsFollowTheOperator() {
        let a = makeImage(width: 4, height: 4, Array(repeating: PixelColor(1, 0, 0, 1), count: 16))
        let b = makeImage(width: 2, height: 2, Array(repeating: PixelColor(0, 0, 1, 1), count: 4)).transformed(CGAffineTransform(translationX: 3, y: 3))
        func extent(_ name: String) -> CGRect { ImageCompositing.node(named: name, source: a, backdrop: b).extent }
        #expect(extent("CISourceOverCompositing") == CGRect(x: 0, y: 0, width: 5, height: 5))
        #expect(extent("CISourceInCompositing") == CGRect(x: 3, y: 3, width: 1, height: 1))
        #expect(extent("CISourceOutCompositing") == a.extent)
        #expect(extent("CISourceAtopCompositing") == b.extent)
        #expect(extent("CIMultiplyBlendMode") == CGRect(x: 0, y: 0, width: 5, height: 5))
    }

    @Test func separableBlendModesOnOpaqueColors() {
        let s = PixelColor(1, 0.5, 0, 1), b = PixelColor(0.5, 0.5, 0.5, 1)
        #expect(result("CIMultiplyBlendMode", s, b) == PixelColor(0.5, 0.25, 0, 1))
        #expect(result("CIScreenBlendMode", s, b) == PixelColor(1, 0.75, 0.5, 1))
        #expect(result("CIDarkenBlendMode", s, b) == PixelColor(0.5, 0.5, 0, 1))
        #expect(result("CILightenBlendMode", s, b) == PixelColor(1, 0.5, 0.5, 1))
        #expect(result("CIDifferenceBlendMode", s, b) == PixelColor(0.5, 0, 0.5, 1))
        #expect(result("CIExclusionBlendMode", s, b) == PixelColor(0.5, 0.5, 0.5, 1))
        #expect(close(result("CIHardLightBlendMode", s, b), PixelColor(1, 0.5, 0, 1), 1e-6))
        #expect(close(result("CIOverlayBlendMode", s, b), PixelColor(1, 0.5, 0, 1), 1e-6))
        #expect(close(result("CIColorDodgeBlendMode", PixelColor(0.5, 0.5, 0.5, 1), b), PixelColor(1, 1, 1, 1), 1e-6))
        #expect(close(result("CIColorBurnBlendMode", PixelColor(0.5, 0.5, 0.5, 1), b), PixelColor(0, 0, 0, 1), 1e-6))
        #expect(close(result("CISoftLightBlendMode", PixelColor(0.5, 0.5, 0.5, 1), b), b, 1e-6))
    }

    @Test func blendingOverNothingKeepsTheSource() {
        let s = PixelColor(0.5, 0.25, 0, 0.5)
        #expect(result("CIMultiplyBlendMode", s, .zero) == s)
        #expect(result("CIMultiplyBlendMode", .zero, PixelColor(0, 0, 1, 1)) == PixelColor(0, 0, 1, 1))
    }

    @Test func nonSeparableBlendModesKeepLuminanceOrHue() {
        let s = PixelColor(1, 0, 0, 1), b = PixelColor(0.2, 0.4, 0.6, 1)
        let color = result("CIColorBlendMode", s, b)
        let luminance = { (c: PixelColor) in 0.3 * c.x + 0.59 * c.y + 0.11 * c.z }
        #expect(abs(luminance(color) - luminance(b)) < 1e-5)
        let luminosity = result("CILuminosityBlendMode", s, b)
        #expect(abs(luminance(luminosity) - luminance(s)) < 1e-5)
        // Blending a gray source's saturation leaves the backdrop gray.
        let gray = result("CISaturationBlendMode", PixelColor(0.5, 0.5, 0.5, 1), b)
        #expect(abs(gray.x - gray.y) < 1e-5 && abs(gray.y - gray.z) < 1e-5)
        #expect(result("CIHueBlendMode", PixelColor(0.5, 0.5, 0.5, 1), b).w == 1)
    }
}
