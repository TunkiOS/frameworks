import CoreImagePrivate
import Foundation
import Testing

/// The built-in blend kernels, and colors as L*a*b*. The values were recorded with macOS 27.
@Suite struct KernelTests {
    private func pixel(_ image: ImageNode?, _ x: Int = 0) -> PixelColor? {
        image?.render(PixelRect(x: x, y: 0, width: 1, height: 1), in: .unmanaged).data[0]
    }

    private func near(_ a: PixelColor?, _ b: PixelColor, _ tolerance: Float = 0.001) -> Bool {
        guard let a else { return false }
        return (0..<4).allSatisfy { abs(a[$0] - b[$0]) <= tolerance }
    }

    private func image(_ color: PixelColor, x: Int = 0, width: Int = 1) -> ImageNode {
        var pixels = PixelBuffer(PixelRect(x: x, y: 0, width: width, height: 1))
        for i in pixels.data.indices { pixels.data[i] = color }
        return .pixels(pixels)
    }

    @Test func kernelsBlend() {
        let source = image(PixelColor(0.2, 0.1, 0.4, 0.5)), backdrop = image(PixelColor(0.5, 0.5, 0.5, 1))
        for (name, expected) in [("destinationOut", PixelColor(0.25, 0.25, 0.25, 0.5)), ("exclusiveOr", PixelColor(0.25, 0.25, 0.25, 0.5)),
                                 ("componentAdd", PixelColor(0.7, 0.6, 0.9, 1.5)), ("clear", .zero), ("multiply", PixelColor(0.35, 0.3, 0.45, 1)),
                                 ("hardMix", PixelColor(0.25, 0.25, 0.75, 1)), ("darkerColor", PixelColor(0.45, 0.35, 0.65, 1)),
                                 ("lighterColor", PixelColor(0.5, 0.5, 0.5, 1))] {
            #expect(near(pixel(ImageCompositing.kernel(named: name, source: source, backdrop: backdrop)), expected), "\(name)")
        }
        #expect(ImageCompositing.kernel(named: "zork", source: source, backdrop: backdrop) == nil)
    }

    @Test func kernelsCoverWhatTheyCanLeave() {
        let source = image(PixelColor(1, 0, 0, 1), width: 3), backdrop = image(PixelColor(1, 0, 0, 1), x: 2, width: 3)
        for (name, left, width) in [("sourceOver", 0, 5), ("sourceIn", 2, 1), ("componentMin", 2, 1), ("sourceOut", 0, 3), ("destinationAtop", 0, 3),
                                    ("destination", 2, 3), ("sourceAtop", 2, 3), ("clear", 0, 5)] {
            #expect(ImageCompositing.kernel(named: name, source: source, backdrop: backdrop)?.extent == CGRect(x: left, y: 0, width: width, height: 1), "\(name)")
        }
    }

    @Test func kernelsHaveNames() {
        #expect(["sourceIn", "destination", "componentMax", "exclusiveOr", "hue"].map(ImageCompositing.kernelName) == ["_srcIn", "_dst", "_max", "_exclusiveOr", "_hueBlendMode"])
        // Those that only a kernel has aren't filters.
        #expect(!ImageCompositing.names.contains("CIHardMixBlendMode") && ImageCompositing.names.contains("CIHueBlendMode"))
    }

    @Test func labColors() {
        #expect(near(LabColor.lab(PixelColor(1, 0, 0, 1)), PixelColor(54.29, 80.85, 69.90, 1), 0.06))
        #expect(near(LabColor.lab(PixelColor(0, 0, 0, 0.5)), PixelColor(0, 0, 0, 0.5)))
        let color = PixelColor(0.2, 0.001, 0.8, 0.5)
        #expect(near(LabColor.linear(LabColor.lab(color)), color))
    }

    @Test func pixelsAreLoadedOnceAndLate() {
        nonisolated(unsafe) var loads = 0
        let rect = PixelRect(x: 0, y: 0, width: 1, height: 1)
        let node = ImageNode.pixels(in: rect, managed: true) {
            loads += 1
            var pixels = PixelBuffer(rect)
            pixels.data[0] = PixelColor(0.5, 0.5, 0.5, 1)
            return pixels
        }
        #expect(loads == 0)
        #expect(near(pixel(node), PixelColor(0.5, 0.5, 0.5, 1)))
        #expect(near(node.render(rect, in: .linear).data[0], PixelColor(0.2140, 0.2140, 0.2140, 1)))
        #expect(loads == 1)
    }
}
