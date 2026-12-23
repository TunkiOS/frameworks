import Foundation
#if canImport(CoreGraphics)
import CoreGraphics
#endif
import Testing
@testable import CoreImagePrivate

@Suite struct FilterTests {
    /// The output of a filter; nil when it has none.
    private func output(_ name: String, _ values: [String: FilterValue]) -> ImageNode? {
        let definition = FilterCatalog.definition(named: name)
        return definition?.output(FilterParameters(values: values, definition: definition))
    }

    private func row(_ bytes: [UInt8]) throws -> ImageNode {
        .pixels(try #require(bytes.withUnsafeBytes { Bitmaps.pixels($0, rowBytes: 32, width: 8, height: 1, format: 264) }), managed: true)
    }

    /// The inputs that were set, besides the images, when the rows were recorded.
    private static let settings: [String: [String: FilterValue]] = [
        "CIColorControls": ["inputSaturation": .number(0.5), "inputBrightness": .number(0.1), "inputContrast": .number(1.3)],
        "CIHueAdjust": ["inputAngle": .number(1)], "CIExposureAdjust": ["inputEV": .number(0.5)], "CIGammaAdjust": ["inputPower": .number(2)],
        "CIColorMatrix": ["inputRVector": .vector([0.5, 0.5, 0, 0]), "inputBiasVector": .vector([0, 0.1, 0, 0])],
        "CIGaussianBlur": ["inputRadius": .number(1)], "CIDissolveTransition": ["inputTime": .number(0.3)],
        "CIWhitePointAdjust": ["inputColor": .color(PixelColor(0.5, 0.7, 0.9, 1))],
    ]

    /// Every filter against Core Image's own pixels.
    @Test(arguments: Row.seen) func matchesTheRecordedPixels(_ seen: Row) throws {
        var values = Self.settings[seen.filter] ?? [:]
        values["inputImage"] = .image(try row(Row.source))
        let behind = seen.filter == "CIDissolveTransition" ? "inputTargetImage" : "inputBackgroundImage"
        values[behind] = .image(try row(Row.backdrop))
        let node = try #require(output(seen.filter, values))
        #expect(FilterCatalog.rectangle(node.extent).map { Int($0) } == seen.extent)
        var bytes = [UInt8](repeating: 0, count: 32)
        bytes.withUnsafeMutableBytes {
            _ = Bitmaps.write(node, PixelRect(x: 0, y: 0, width: 8, height: 1), in: seen.space, to: $0.baseAddress!, rowBytes: 32, format: 264)
        }
        // Core Image works in half floats, and with an approximation of the sRGB curve.
        for (i, (ours, theirs)) in zip(bytes, seen.pixels).enumerated() {
            #expect(abs(Int(ours) - Int(theirs)) <= 2, "component \(i): \(ours) is not \(theirs)")
        }
    }

    private func gray(_ values: [Float]) -> ImageNode { makeImage(width: values.count, height: 1, values.map { PixelColor($0, $0, $0, 1) }) }
    private func pixels(_ node: ImageNode?, _ width: Int) -> [PixelColor] {
        node?.render(PixelRect(x: 0, y: 0, width: width, height: 1), in: .unmanaged).data ?? []
    }

    @Test func sepia() {
        let out = pixels(output("CISepiaTone", ["inputImage": .image(gray([0, 0.25, 0.5, 1]))]), 4)
        #expect(close(out[1], PixelColor(0.3386, 0.2184, 0.0651, 1)) && close(out[2], PixelColor(0.5823, 0.4664, 0.2439, 1)))
        let red = pixels(output("CISepiaTone", ["inputImage": .image(makeImage(width: 1, height: 1, [PixelColor(1, 0, 0, 1)]))]), 1)
        #expect(close(red[0], PixelColor(0.2978, 0.1830, 0.0479, 1)))
    }

    @Test func maskToAlpha() {
        let colors = makeImage(width: 2, height: 1, [PixelColor(1, 0.25, 0, 1), PixelColor(0, 0.5, 1, 1)])
        #expect(pixels(output("CIMaskToAlpha", ["inputImage": .image(colors)]), 2) == [PixelColor(repeating: 0.25), PixelColor(repeating: 0.5)])
    }

    @Test func hues() {
        let primaries = makeImage(width: 3, height: 1, [PixelColor(1, 0, 0, 1), PixelColor(0, 1, 0, 1), PixelColor(0, 0, 1, 1)])
        let out = pixels(output("CIHueAdjust", ["inputImage": .image(primaries), "inputAngle": .number(1.2)]), 3)
        #expect(close(out[0], PixelColor(0.2998, 0.2664, -0.5985, 1), 3e-3) && close(out[1], PixelColor(-0.2106, 0.9494, 1.1230, 1), 3e-3)
            && close(out[2], PixelColor(0.9108, -0.2193, 0.4755, 1), 3e-3))
    }

    @Test func sharpening() {
        var line = [Float](repeating: 0, count: 41)
        line[20] = 1
        // The line is one pixel high, and its edges are taken to go on, so only the direction along it counts.
        let out = pixels(output("CISharpenLuminance", ["inputImage": .image(gray(line)), "inputSharpness": .number(1)]), 41)
        for (value, seen) in zip(out[20...], [1.7672, -0.1965, -0.1179, -0.0504, -0.0154, -0.0034] as [Float]) { #expect(abs(value.x - seen) < 4e-3) }
        let colors = makeImage(width: 3, height: 1, [PixelColor(0.9, 0.1, 0.1, 1), PixelColor(0.5, 0.5, 0.5, 1), PixelColor(0.1, 0.1, 0.9, 1)])
        let sharp = pixels(output("CISharpenLuminance", ["inputImage": .image(colors), "inputSharpness": .number(1)]), 3)
        #expect(close(sharp[0], PixelColor(1.1283, 0.0214, -0.1283, 1), 5e-3) && close(sharp[1], PixelColor(0.5, 0.8069, 0.5, 1), 5e-3),
                "\(sharp)")
    }

    private var red: ImageNode { makeImage(width: 12, height: 1, Array(repeating: PixelColor(1, 0, 0, 1), count: 12)) }
    private var green: ImageNode { makeImage(width: 12, height: 1, Array(repeating: PixelColor(0, 1, 0, 1), count: 12)) }

    @Test func swipe() {
        func shares(_ time: Double, _ width: Double, angle: Double = 0, opacity: Double = 0) -> [PixelColor] {
            pixels(output("CISwipeTransition", ["inputImage": .image(red), "inputTargetImage": .image(green), "inputExtent": .vector([0, 0, 12, 1]),
                                                "inputTime": .number(time), "inputWidth": .number(width), "inputAngle": .number(angle),
                                                "inputOpacity": .number(opacity)]), 12)
        }
        func expect(_ out: [PixelColor], _ seen: [Float]) { for (value, x) in zip(out, seen) { #expect(abs(value.x - x) < 2e-3) } }
        expect(shares(0, 4), Array(repeating: 1, count: 12))
        expect(shares(0.25, 1), [0, 0, 0.25, 1, 1, 1, 1, 1, 1, 1, 1, 1])
        expect(shares(0.5, 4), [0, 0, 0, 0, 0.125, 0.375, 0.625, 0.875, 1, 1, 1, 1])
        expect(shares(0.5, 4, angle: .pi), [1, 1, 1, 1, 0.875, 0.625, 0.375, 0.125, 0, 0, 0, 0])
        expect(shares(1, 4), Array(repeating: 0, count: 12))
        let glowing = shares(0.5, 4, opacity: 1)
        #expect(close(glowing[4], PixelColor(0.344, 0.906, 0.25, 1)) && close(glowing[5], PixelColor(0.844, 0.906, 0.75, 1)))
    }

    @Test func disintegrate() {
        func out(_ time: Double, density: Double) -> [PixelColor] {
            pixels(output("CIDisintegrateWithMaskTransition", [
                "inputImage": .image(red), "inputTargetImage": .image(green), "inputMaskImage": .image(gray((0..<12).map { Float($0) / 11 })),
                "inputTime": .number(time), "inputShadowDensity": .number(density),
            ]), 12)
        }
        let plain = out(0.5, density: 0)
        for (value, (r, g)) in zip(plain[2...], [(0, 0.875), (0, 0.875), (0.142, 0.765), (0.450, 0.525), (0.656, 0.365), (0.803, 0.250)] as [(Float, Float)]) {
            #expect(abs(value.x - r) < 3e-3 && abs(value.y - g) < 3e-3)
        }
        let shaded = out(0.5, density: 0.65)
        for (value, g) in zip(shaded, [0.875, 0.875, 0.785, 0.720, 0.601, 0.401, 0.273, 0.185] as [Float]) { #expect(abs(value.y - g) < 3e-3) }
        #expect(out(0, density: 0.65) == red.render(PixelRect(x: 0, y: 0, width: 12, height: 1)).data)
        #expect(output("CIDisintegrateWithMaskTransition", ["inputImage": .image(red), "inputTargetImage": .image(green)]) == nil)
    }

    @Test func disintegrateFollowsTheSlopeOfTheMask() {
        // Rows go from 0.1 at the bottom to 0.9.
        let mask = makeImage(width: 5, height: 9, (0..<45).map { PixelColor(Float(9 - $0 / 5) / 10, 0, 0, 1) })
        func flat(_ c: PixelColor) -> FilterValue { .image(makeImage(width: 5, height: 9, Array(repeating: c, count: 45))) }
        func column(_ x: Int, offset: [CGFloat], radius: Double) -> [Float] {
            let node = output("CIDisintegrateWithMaskTransition", [
                "inputImage": flat(PixelColor(1, 0, 0, 1)), "inputTargetImage": flat(PixelColor(0, 1, 0, 1)), "inputMaskImage": .image(mask),
                "inputTime": .number(0.5), "inputShadowRadius": .number(radius), "inputShadowOffset": .vector(offset),
            ])
            return (0..<6).map { node?.render(PixelRect(x: x, y: $0, width: 1, height: 1), in: .unmanaged).data[0].y ?? -1 }
        }
        func expect(_ out: [Float], _ seen: [Float]) { for (a, b) in zip(out, seen) { #expect(abs(a - b) < 5e-3, "\(out) is not \(seen)") } }
        expect(column(2, offset: [0, 0], radius: 8), [0.872, 0.802, 0.731, 0.661, 0.295, 0])
        expect(column(2, offset: [0, -2], radius: 8), [0.731, 0.661, 0.591, 0.520, 0.225, 0])
        expect(column(2, offset: [0, 0], radius: 2), [0.875, 0.875, 0.875, 0.872, 0.295, 0])
        expect(column(0, offset: [2, 0], radius: 8), [0.875, 0.767, 0.709, 0.509, 0.331, 0.217])
    }

    @Test func lanczos() throws {
        let flat = makeImage(width: 8, height: 8, Array(repeating: PixelColor(0.5, 0.25, 0.75, 1), count: 64))
        let half = try #require(output("CILanczosScaleTransform", ["inputImage": .image(flat), "inputScale": .number(0.5), "inputAspectRatio": .number(2)]))
        #expect(half.extent == CGRect(x: 0, y: 0, width: 8, height: 4))
        #expect(output("CILanczosScaleTransform", ["inputImage": .image(flat), "inputScale": .number(0)])?.extent.isNull == true)
        let wide = makeImage(width: 40, height: 40, Array(repeating: PixelColor(0.5, 0.25, 0.75, 1), count: 1600))
        let small = try #require(output("CILanczosScaleTransform", ["inputImage": .image(wide), "inputScale": .number(0.5)]))
        #expect(close(render(small, 10, 10, 1, 1)[0], PixelColor(0.5, 0.25, 0.75, 1), 1e-4))
    }

    @Test func extentsOfCompositing() {
        let image = makeImage(width: 4, height: 4, Array(repeating: PixelColor(0, 0, 0, 1), count: 16))
        let behind = image.transformed(CGAffineTransform(translationX: 2, y: 1))
        func extent(_ name: String) -> [Int]? {
            output(name, ["inputImage": .image(image), "inputBackgroundImage": .image(behind)]).map { FilterCatalog.rectangle($0.extent).map { Int($0) } }
        }
        for name in ["CIMultiplyBlendMode", "CIAdditionCompositing", "CIMaximumCompositing", "CISourceOverCompositing"] { #expect(extent(name) == [0, 0, 6, 5]) }
        for name in ["CIMinimumCompositing", "CIMultiplyCompositing", "CISourceInCompositing"] { #expect(extent(name) == [2, 1, 2, 3]) }
        #expect(extent("CISourceAtopCompositing") == [2, 1, 4, 4] && extent("CISourceOutCompositing") == [0, 0, 4, 4])
        // A blend mode does with one image; an operator needs both.
        #expect(output("CIMultiplyBlendMode", ["inputImage": .image(image)]) != nil && output("CIMultiplyBlendMode", ["inputBackgroundImage": .image(image)]) != nil)
        #expect(output("CISourceOverCompositing", ["inputImage": .image(image)]) == nil)
    }

    @Test func withoutAnImageThereIsNoOutput() {
        for definition in FilterCatalog.all where definition.inputs.contains(where: { $0.key == "inputImage" }) {
            #expect(output(definition.name, [:]) == nil, "\(definition.name)")
        }
        #expect(output("CIConstantColorGenerator", [:]).map { ImageGeometry.isInfinite($0.extent) } == true)
    }

    @Test func names() {
        #expect(FilterCatalog.definition(named: "CINoSuchFilter") == nil)
        #expect(FilterCatalog.names(inCategories: ["CICategoryBlur"]) == ["CIGaussianBlur"])
        #expect(FilterCatalog.names(inCategories: ["CICategoryTransition", "CICategoryInterlaced"]) == ["CIDissolveTransition"])
        #expect(FilterCatalog.names(inCategories: []).count == FilterCatalog.all.count)
        for (name, title) in ["CISourceOverCompositing": "Source Over", "CIColorBlendMode": "Color Blend Mode", "CIAdditionCompositing": "Addition",
                              "CIFalseColor": "False Color", "CIMaskToAlpha": "Mask to Alpha", "CISwipeTransition": "Swipe"] {
            #expect(FilterCatalog.definition(named: name)?.displayName == title)
        }
        let inputs = FilterCatalog.definition(named: "CIColorMatrix")!.inputs
        #expect(inputs.map(\.displayName) == ["Image", "Red Vector", "Green Vector", "Blue Vector", "Alpha Vector", "Bias Vector"])
        #expect(FilterCatalog.definition(named: "CIFalseColor")!.inputs[1].displayName == "Color 0")
    }
}
