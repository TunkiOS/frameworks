import Foundation
#if canImport(CoreGraphics)
import CoreGraphics
#endif

/// The filters that go from one image to another as their time goes from 0 to 1.
extension FilterCatalog {
    private static let angle = "CIAttributeTypeAngle", distance = "CIAttributeTypeDistance"
    private static let time = FilterInput.number("inputTime", 0, "How far the transition has gone, 0 to 1.", type: "CIAttributeTypeTime",
                                                 min: 0, max: 1, identity: 0)
    private static let area = FilterInput.vector("inputExtent", [0, 0, 300, 300], "The area the transition crosses.", type: "CIAttributeTypeRectangle")
    private static let center = FilterInput.vector("inputCenter", [150, 150], "The middle of the effect.", type: "CIAttributeTypePosition")
    private static let shading = FilterInput.image("inputShadingImage", "An image of a shiny ball that the lighting is taken from.")

    private static func transition(_ name: String, _ displayName: String, _ inputs: [FilterInput], _ summary: String,
                                   still: Bool = false,
                                   _ body: @escaping (FilterParameters, ImageNode, ImageNode, Float) -> ImageNode? = { dissolve($1, $2, $3) }) -> FilterDefinition {
        FilterDefinition(name, displayName, ["Transition", "Video", "StillImage"] + (still ? ["Interlaced", "NonSquarePixels"] : []) + ["BuiltIn", "HighDynamicRange"], [
            .image("inputImage", "The image the transition starts from."), .image("inputTargetImage", "The image the transition ends on."),
        ] + inputs, summary) { p in
            guard let image = p.image() else { return nil }
            return body(p, image, p.image("inputTargetImage") ?? .empty, Float(min(max(p.number("inputTime"), 0), 1)))
        }
    }

    private static func dissolve(_ image: ImageNode, _ target: ImageNode, _ time: Float) -> ImageNode {
        .combined(image, target, extent: ImageGeometry.union(image.extent, target.extent)) { _ in { a, b, _, _ in a + (b - a) * time } }
    }

    static let transitions: [FilterDefinition] = [
        transition("CIDissolveTransition", "Dissolve", [time], "Fades from one image to the other.", still: true),
        transition("CIDisintegrateWithMaskTransition", "Disintegrate With Mask", [
            .image("inputMaskImage", "The image whose brightness decides when each pixel changes."), time,
            .number("inputShadowRadius", 8, "How soft the shadow is.", type: distance, min: 0, sliderMax: 50),
            .number("inputShadowDensity", 0.65, "How dark the shadow is.", min: 0, max: 1, identity: 0),
            .vector("inputShadowOffset", [0, -10], "How far the shadow is moved.", type: "CIAttributeTypeOffset"),
        ], "Shows the other image first where a mask is dark.") { p, image, _, time in
            guard let target = p.image("inputTargetImage"), let mask = p.image("inputMaskImage") else { return nil }
            return disintegrate(p, image, target, mask, time)
        },
        transition("CISwipeTransition", "Swipe", [
            area, .color("inputColor", 1, 1, 1, 1, "The color of the swipe's edge.", type: "CIAttributeTypeOpaqueColor"), time,
            .number("inputAngle", 0, "The direction the swipe moves in, in radians.", type: angle, sliderMin: -.pi, sliderMax: .pi, identity: 0),
            .number("inputWidth", 300, "The width of the swipe's edge.", type: distance, min: 0.1, sliderMax: 800),
            .number("inputOpacity", 0, "How much of its color the edge has.", min: 0, sliderMax: 1, identity: 0),
        ], "Moves a soft edge across, with the other image behind it.", swipe),
        transition("CICopyMachineTransition", "Copy Machine", [
            area, .color("inputColor", 0.6, 1, 0.8, 1, "The color of the light.", type: "CIAttributeTypeOpaqueColor"), time,
            .number("inputAngle", 0, "The direction the light moves in, in radians.", type: angle, min: 0, sliderMax: 2 * .pi, identity: 0),
            .number("inputWidth", 200, "The width of the light.", type: distance, min: 0.1, sliderMax: 500, identity: 200),
            .number("inputOpacity", 1.3, "How bright the light is.", min: 0, sliderMax: 3, identity: 1.3),
        ], "Moves a copier's light across. It is drawn as a dissolve here."),
        transition("CIFlashTransition", "Flash", [
            center, area, .color("inputColor", 1, 0.8, 0.6, 1, "The color of the flash."), time,
            .number("inputMaxStriationRadius", 2.58, "How long the rays are.", min: 0, sliderMax: 10),
            .number("inputStriationStrength", 0.5, "How strong the rays are.", min: 0, sliderMax: 3),
            .number("inputStriationContrast", 1.375, "How much the rays stand out.", min: 0, sliderMax: 5),
            .number("inputFadeThreshold", 0.85, "When the flash starts to fade.", min: 0, max: 1),
        ], "Covers the change with a flash of light. It is drawn as a dissolve here."),
        transition("CIModTransition", "Mod", [
            center, time, .number("inputAngle", 2, "The angle of the holes, in radians.", type: angle, sliderMin: -2 * .pi, sliderMax: 2 * .pi, identity: 0),
            .number("inputRadius", 150, "The size of the holes.", type: distance, min: 1, sliderMax: 200),
            .number("inputCompression", 300, "How much the holes are squeezed away from the middle.", type: distance, min: 1, sliderMin: 100, sliderMax: 800),
        ], "Shows the other image through growing holes. It is drawn as a dissolve here."),
        transition("CIPageCurlTransition", "Page Curl", [
            .image("inputBacksideImage", "The image on the back of the page."), shading, area, time,
            .number("inputAngle", 0, "The direction the page curls in, in radians.", type: angle, sliderMin: -.pi, sliderMax: .pi, identity: 0),
            .number("inputRadius", 100, "The radius of the curl.", type: distance, min: 0.01, sliderMax: 400),
        ], "Turns the image over like a page. It is drawn as a dissolve here."),
        transition("CIRippleTransition", "Ripple", [
            shading, center, area, time, .number("inputWidth", 100, "The width of the ripple.", type: distance, min: 1, sliderMin: 10, sliderMax: 300),
            .number("inputScale", 50, "How high the ripple is.", min: -50, sliderMax: 50, identity: 0),
        ], "Sends a ripple out from the middle. It is drawn as a dissolve here."),
        transition("CIBarsSwipeTransition", "Bars Swipe Transition", [
            .number("inputAngle", .pi, "The direction the bars move in, in radians.", type: angle, sliderMin: 0, sliderMax: 2 * .pi, identity: 0),
            .number("inputWidth", 30, "The width of a bar.", type: distance, min: 2, sliderMax: 300),
            .number("inputBarOffset", 10, "How far a bar is behind the one before.", min: 1, sliderMax: 100), time,
        ], "Moves the image away in bars. It is drawn as a dissolve here."),
    ]

    /// A ramp, as wide as the swipe's edge, crosses the area from just before it to just past it.
    ///
    /// QUIRK: the edge's color is strongest in the middle of the ramp and falls off evenly to both sides. Seen on macOS 27 with
    /// a row of pixels between two colors; pinned by `swipe`.
    private static func swipe(_ p: FilterParameters, _ image: ImageNode, _ target: ImageNode, _ time: Float) -> ImageNode? {
        let v = p.vector("inputExtent"), area = v.count >= 4 ? CGRect(x: v[0], y: v[1], width: v[2], height: v[3]) : .zero
        let (dx, dy) = (cos(p.number("inputAngle")), sin(p.number("inputAngle")))
        let corners = [area.minX, area.maxX].flatMap { x in [area.minY, area.maxY].map { Double(x) * dx + Double($0) * dy } }
        let start = corners.min()!, length = corners.max()! - start
        let width = max(0.1, p.number("inputWidth")), opacity = Float(p.number("inputOpacity"))
        let edge = start + Double(time) * (length + width) - width
        let glow = p.color("inputColor")
        return .combined(image, target, extent: ImageGeometry.union(image.extent, target.extent)) { space in
            let c = space.straightFromSRGB(glow), light = PixelColor(c.x * c.w, c.y * c.w, c.z * c.w, c.w)
            return { a, b, x, y in
                let share = Float(min(max((x * dx + y * dy - edge) / width, 0), 1))
                let mixed = b + (a - b) * share
                return mixed + (light - mixed) * (opacity * 2 * min(share, 1 - share))
            }
        }
    }

    /// The target shows where the mask is darker than the time; the edge between the two is as soft as the mask is steep.
    ///
    /// QUIRK: the first image gets lighter by a quarter of the time as it goes, the target starts a quarter darker, the
    /// shadow falls on the target alone, and only the mask's red counts. The steepness is the greater of the mask's
    /// differences to the pixels on the left and below, those outside it being 0. Seen on macOS 27 with ramps for the mask;
    /// pinned by `disintegrate`.
    private static func disintegrate(_ p: FilterParameters, _ image: ImageNode, _ target: ImageNode, _ mask: ImageNode, _ time: Float) -> ImageNode {
        if time <= 0 || time >= 1 { return dissolve(image, target, time) }
        let density = Float(p.number("inputShadowDensity")), softness = Float(p.number("inputShadowRadius"))
        let offset = p.vector("inputShadowOffset")
        let shadow = offset.count >= 2 ? mask.transformed(CGAffineTransform(translationX: offset[0], y: offset[1])) : mask
        return ImageNode(extent: ImageGeometry.union(image.extent, target.extent)) { rect, space in
            let from = image.render(rect, in: space), to = target.render(rect, in: space)
            let masks = mask.render(rect.outset(1), in: space), shadows = shadow.render(rect, in: space)
            var out = PixelBuffer(rect)
            for y in rect.y..<rect.maxY {
                for x in rect.x..<rect.maxX {
                    let i = out.index(x, y), m = masks.at(x, y).x
                    let steepness = max(abs(m - masks.at(x - 1, y).x), abs(m - masks.at(x, y - 1).x), 1e-6)
                    let share = min(max(1 - time + (m - time) / steepness, 0), 1)
                    let shade = density * min(max(1 - time + (shadows.data[i].x - time) / max(softness * steepness, 1e-6), 0), 1)
                    let lit = from.data[i] * (1 + time / 4), dark = to.data[i] * ((1 - (1 - time) / 4) * (1 - shade))
                    var c = dark + (lit - dark) * share
                    c.w = to.data[i].w + (from.data[i].w - to.data[i].w) * share
                    out.data[i] = c
                }
            }
            return out
        }
    }
}
