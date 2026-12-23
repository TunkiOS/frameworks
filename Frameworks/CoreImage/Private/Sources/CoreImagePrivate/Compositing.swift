import Foundation
#if canImport(CoreGraphics)
import CoreGraphics
#endif

/// The blend modes and Porter-Duff operators of Core Image's compositing filters, on premultiplied pixels.
public enum ImageCompositing {
    typealias Blend = @Sendable (SIMD3<Float>, SIMD3<Float>) -> SIMD3<Float>

    /// The names of every blend mode and operator that is a filter, as the filters are named.
    public static var names: [String] { blendModes.map(\.0).filter { !kernelsOnly.contains($0) } + operators.map(\.0) }

    /// The blend modes that only a kernel has.
    private static let kernelsOnly = ["CIHardMixBlendMode", "CIDarkerColorBlendMode", "CILighterColorBlendMode"]

    /// Whether the name is one of those that `node(named:source:backdrop:)` knows.
    public static func isCompositing(_ name: String) -> Bool { isBlendMode(name) || operators.contains { $0.0 == name } }

    /// Whether the name is a blend mode, which also works with one of its images missing; the operators need both.
    public static func isBlendMode(_ name: String) -> Bool { blendModes.contains { $0.0 == name } }

    private static func separable(_ body: @escaping @Sendable (Float, Float) -> Float) -> Blend {
        { b, s in SIMD3(body(b.x, s.x), body(b.y, s.y), body(b.z, s.z)) }
    }

    private static func hardLight(_ b: Float, _ s: Float) -> Float { s <= 0.5 ? b * 2 * s : b + (2 * s - 1) - b * (2 * s - 1) }
    @Sendable private static func dodge(_ b: Float, _ s: Float) -> Float { b <= 0 ? 0 : s >= 1 ? 1 : min(1, b / (1 - s)) }
    @Sendable private static func burn(_ b: Float, _ s: Float) -> Float { b >= 1 ? 1 : s <= 0 ? 0 : 1 - min(1, (1 - b) / s) }
    private static func lum(_ c: SIMD3<Float>) -> Float { 0.3 * c.x + 0.59 * c.y + 0.11 * c.z }

    private static func clipColor(_ c: SIMD3<Float>) -> SIMD3<Float> {
        let l = lum(c), n = c.min(), x = c.max()
        var c = c
        if n < 0 { c = l + (c - l) * l / (l - n) }
        if x > 1 { c = l + (c - l) * (1 - l) / (x - l) }
        return c
    }

    private static func setLum(_ c: SIMD3<Float>, _ l: Float) -> SIMD3<Float> { clipColor(c + (l - lum(c))) }
    private static func sat(_ c: SIMD3<Float>) -> Float { c.max() - c.min() }

    private static func setSat(_ c: SIMD3<Float>, _ s: Float) -> SIMD3<Float> {
        let low = c.min(), high = c.max()
        return high > low ? (c - low) * s / (high - low) : .zero
    }

    /// Backdrop and source colors, unpremultiplied, to the blended color.
    private static let blendModes: [(String, Blend)] = [
        ("CIMultiplyBlendMode", separable { b, s in b * s }),
        ("CIScreenBlendMode", separable { b, s in b + s - b * s }),
        ("CIOverlayBlendMode", separable { b, s in hardLight(s, b) }),
        ("CIDarkenBlendMode", separable { b, s in min(b, s) }),
        ("CILightenBlendMode", separable { b, s in max(b, s) }),
        ("CIColorDodgeBlendMode", separable(dodge)),
        ("CIColorBurnBlendMode", separable(burn)),
        ("CISoftLightBlendMode", separable { b, s in
            if s <= 0.5 { return b - (1 - 2 * s) * b * (1 - b) }
            let d = b <= 0.25 ? ((16 * b - 12) * b + 4) * b : b.squareRoot()
            return b + (2 * s - 1) * (d - b)
        }),
        ("CIHardLightBlendMode", separable { b, s in hardLight(b, s) }),
        ("CIDifferenceBlendMode", separable { b, s in abs(b - s) }),
        ("CIExclusionBlendMode", separable { b, s in b + s - 2 * b * s }),
        ("CISubtractBlendMode", separable { b, s in b - s }),
        ("CIDivideBlendMode", separable { b, s in s <= 0 ? 1 : b / s }),
        ("CILinearBurnBlendMode", separable { b, s in b + s - 1 }),
        ("CILinearDodgeBlendMode", separable { b, s in b + s }),
        ("CILinearLightBlendMode", separable { b, s in b + 2 * s - 1 }),
        ("CIPinLightBlendMode", separable { b, s in s <= 0.5 ? min(b, 2 * s) : max(b, 2 * s - 1) }),
        ("CIVividLightBlendMode", separable { b, s in s <= 0.5 ? burn(b, 2 * s) : dodge(b, 2 * s - 1) }),
        ("CIHueBlendMode", { b, s in setLum(setSat(s, sat(b)), lum(b)) }),
        ("CISaturationBlendMode", { b, s in setLum(setSat(b, sat(s)), lum(b)) }),
        ("CIColorBlendMode", { b, s in setLum(s, lum(b)) }),
        ("CIHardMixBlendMode", separable { b, s in b + s >= 1 ? 1 : 0 }),
        ("CIDarkerColorBlendMode", { b, s in lum(s) < lum(b) ? s : b }),
        ("CILighterColorBlendMode", { b, s in lum(s) > lum(b) ? s : b }),
        ("CILuminosityBlendMode", { b, s in setLum(b, lum(s)) }),
    ]

    /// Source and backdrop, premultiplied, to the result.
    private static let operators: [(String, @Sendable (PixelColor, PixelColor) -> PixelColor)] = [
        ("CISourceOverCompositing", { s, b in s + b * (1 - s.w) }),
        ("CISourceInCompositing", { s, b in s * b.w }),
        ("CISourceOutCompositing", { s, b in s * (1 - b.w) }),
        ("CISourceAtopCompositing", { s, b in s * b.w + b * (1 - s.w) }),
        ("CIMultiplyCompositing", { s, b in s * b }),
        ("CIAdditionCompositing", { s, b in s + b }),
        ("CIMinimumCompositing", { s, b in s.replacing(with: b, where: b .< s) }),
        ("CIMaximumCompositing", { s, b in s.replacing(with: b, where: b .> s) }),
    ]

    /// The source composited onto the backdrop by the named filter's rule; source over for a name that is not known.
    public static func node(named name: String, source: ImageNode, backdrop: ImageNode) -> ImageNode {
        if let blend = blendModes.first(where: { $0.0 == name })?.1 {
            let extent = ImageGeometry.union(source.extent, backdrop.extent)
            return .combined(source, backdrop, extent: extent) { _ in { s, b, _, _ in
                let cs = s.w > 0 ? SIMD3(s.x, s.y, s.z) / s.w : .zero, cb = b.w > 0 ? SIMD3(b.x, b.y, b.z) / b.w : .zero
                let mixed = PixelBuffer.clamped(PixelColor(blend(cb, cs), 1))
                let color = SIMD3(s.x, s.y, s.z) * (1 - b.w) + SIMD3(b.x, b.y, b.z) * (1 - s.w)
                    + s.w * b.w * SIMD3(mixed.x, mixed.y, mixed.z)
                return PixelColor(color, s.w + b.w - s.w * b.w)
            } }
        }
        let operation = operators.first(where: { $0.0 == name })?.1 ?? operators[0].1
        let extent: CGRect
        switch name {
        case "CISourceInCompositing", "CIMultiplyCompositing", "CIMinimumCompositing": extent = ImageGeometry.intersection(source.extent, backdrop.extent)
        case "CISourceOutCompositing": extent = source.extent
        case "CISourceAtopCompositing": extent = backdrop.extent
        default: extent = ImageGeometry.union(source.extent, backdrop.extent)
        }
        return .combined(source, backdrop, extent: extent) { _ in { s, b, _, _ in operation(s, b) } }
    }

    /// The blend kernels that are neither a filter nor one with its images exchanged, on premultiplied pixels.
    private static let kernels: [String: @Sendable (PixelColor, PixelColor) -> PixelColor] = [
        "clear": { _, _ in .zero }, "source": { s, _ in s }, "destination": { _, b in b },
        "exclusiveOr": { s, b in s * (1 - b.w) + b * (1 - s.w) },
    ]

    /// The source blended onto the backdrop by a built-in kernel, by the name of its `CIBlendKernel` property.
    public static func kernel(named name: String, source: ImageNode, backdrop: ImageNode) -> ImageNode? {
        guard let blended = blended(name, source, backdrop) else { return nil }
        // The result is cut to where the kernel can leave something.
        switch name {
        case "componentMultiply", "componentMin", "sourceIn", "destinationIn":
            return blended.cropped(to: source.extent).cropped(to: backdrop.extent)
        case "destination", "destinationOut", "sourceAtop": return blended.cropped(to: backdrop.extent)
        case "sourceOut", "destinationAtop": return blended.cropped(to: source.extent)
        default: return blended
        }
    }

    /// The name a built-in kernel gives itself.
    public static func kernelName(_ name: String) -> String {
        let short = ["componentAdd": "_add", "componentMultiply": "_multiply", "componentMin": "_min", "componentMax": "_max",
                     "clear": "_clear", "exclusiveOr": "_exclusiveOr"]
        if let short = short[name] { return short }
        for (long, short) in [("source", "_src"), ("destination", "_dst")] where name.hasPrefix(long) { return short + name.dropFirst(long.count) }
        return "_\(name)BlendMode"
    }

    private static func blended(_ name: String, _ source: ImageNode, _ backdrop: ImageNode) -> ImageNode? {
        let extent = ImageGeometry.union(source.extent, backdrop.extent)
        if let kernel = kernels[name] { return .combined(source, backdrop, extent: extent) { _ in { s, b, _, _ in kernel(s, b) } } }
        let title = name.prefix(1).uppercased() + name.dropFirst()
        if title.hasPrefix("Component") {
            let filter = ["componentAdd": "CIAdditionCompositing", "componentMultiply": "CIMultiplyCompositing",
                          "componentMin": "CIMinimumCompositing", "componentMax": "CIMaximumCompositing"][name]
            return filter.flatMap { found in operators.first { $0.0 == found } }.map { found in
                .combined(source, backdrop, extent: extent) { _ in { s, b, _, _ in found.1(s, b) } }
            }
        }
        if isCompositing("CI\(title)BlendMode") { return node(named: "CI\(title)BlendMode", source: source, backdrop: backdrop) }
        // What "destination" does is what "source" does with the images exchanged.
        let exchanged = title.hasPrefix("Destination")
        let filter = "CI" + (exchanged ? "Source" + title.dropFirst("Destination".count) : title) + "Compositing"
        guard let operation = operators.first(where: { $0.0 == filter })?.1 else { return nil }
        return .combined(source, backdrop, extent: extent) { _ in { s, b, _, _ in exchanged ? operation(b, s) : operation(s, b) } }
    }
}
