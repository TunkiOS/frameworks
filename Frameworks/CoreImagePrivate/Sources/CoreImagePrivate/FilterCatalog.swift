import CoreGraphics
import Foundation

/// A built-in filter: its name, categories, inputs, and how it makes its output.
public struct FilterDefinition {
    /// The filter's name, such as `CIGaussianBlur`.
    public let name: String
    /// The categories the filter is listed in, the specific ones first (`CICategoryBlur`).
    public let categories: [String]
    /// The inputs in the order the filter lists them.
    public let inputs: [FilterInput]
    /// What the filter does, in a sentence.
    public let summary: String
    private let body: (FilterParameters) -> ImageNode?

    init(name: String, categories: [String], inputs: [FilterInput], summary: String, body: @escaping (FilterParameters) -> ImageNode?) {
        self.name = name
        self.categories = categories
        self.inputs = inputs
        self.summary = summary
        self.body = body
    }

    /// The filter's name for people: `CIGaussianBlur` as "Gaussian Blur".
    public var displayName: String { FilterCatalog.words(name.hasPrefix("CI") ? String(name.dropFirst(2)) : name) }

    /// The image the filter makes from the parameters; nil when an input it needs is missing.
    public func output(_ parameters: FilterParameters) -> ImageNode? { body(parameters) }
}

/// The filters that are built in.
public enum FilterCatalog {
    /// Every filter, in the order they are listed.
    public static let all: [FilterDefinition] = compositing + adjustments + geometry + effects + transitions

    private static let byName: [String: FilterDefinition] = Dictionary(all.map { ($0.name, $0) }, uniquingKeysWith: { first, _ in first })

    /// The filter with a name; nil when there is none.
    public static func definition(named name: String) -> FilterDefinition? { byName[name] }

    /// The categories every built-in filter is in besides its own.
    public static let commonCategories = ["CICategoryVideo", "CICategoryStillImage", "CICategoryBuiltIn"]

    /// The names of the filters that are in every one of the categories; all of them for none.
    public static func names(inCategories categories: [String]) -> [String] {
        all.filter { definition in
            categories.allSatisfy { definition.categories.contains($0) || commonCategories.contains($0) }
        }.map(\.name)
    }

    /// The words of a camel-case name: "GaussianBlur" as "Gaussian Blur".
    public static func words(_ name: String) -> String {
        var out = ""
        var previous: Character?
        for character in name {
            if let previous, character.isUppercase, !previous.isUppercase { out.append(" ") }
            out.append(character)
            previous = character
        }
        return out
    }

    // MARK: Compositing

    private static let compositing: [FilterDefinition] = ImageCompositing.names.map { name in
        FilterDefinition(name: name, categories: ["CICategoryCompositeOperation"],
                         inputs: [.image("inputImage", "The image that is placed over the background."),
                                  .image("inputBackgroundImage", "The image the first one is placed over.")],
                         summary: "Combines an image with a background by the \(words(String(name.dropFirst(2)))) rule.") { parameters in
            guard let image = parameters.image() else { return nil }
            return ImageCompositing.node(named: name, source: image, backdrop: parameters.image("inputBackgroundImage") ?? .empty)
        }
    }

    // MARK: Color

    private static let luma = SIMD3<Float>(0.2125, 0.7154, 0.0721)
    private static func rgb(_ c: PixelColor) -> SIMD3<Float> { SIMD3(c.x, c.y, c.z) }
    private static func color(_ rgb: SIMD3<Float>, _ alpha: Float) -> PixelColor { PixelColor(rgb.x, rgb.y, rgb.z, alpha) }

    private static let adjustments: [FilterDefinition] = [
        FilterDefinition(name: "CIColorControls", categories: ["CICategoryColorAdjustment"], inputs: [
            .image(),
            .number("inputSaturation", 1, "How saturated the colors are; 1 leaves them as they are.", min: 0, max: 2, identity: 1),
            .number("inputBrightness", 0, "An amount added to every color component.", min: -1, max: 1, identity: 0),
            .number("inputContrast", 1, "How far colors are pushed from middle gray; 1 leaves them as they are.", min: 0, max: 4,
                    sliderMin: 0.25, identity: 1),
        ], summary: "Adjusts saturation, brightness and contrast.") { p in
            let saturation = Float(p.number("inputSaturation")), brightness = Float(p.number("inputBrightness"))
            let contrast = Float(p.number("inputContrast"))
            return p.image()?.mapped { c in
                var value = rgb(c)
                let l = (value * luma).sum()
                value = l + (value - l) * saturation + brightness
                value = (value - 0.5) * contrast + 0.5
                return color(value, c.w)
            }
        },
        FilterDefinition(name: "CIColorMatrix", categories: ["CICategoryColorAdjustment"], inputs: [
            .image(),
            .vector("inputRVector", [1, 0, 0, 0], "The weights of red, green, blue and alpha in the output's red."),
            .vector("inputGVector", [0, 1, 0, 0], "The weights of red, green, blue and alpha in the output's green."),
            .vector("inputBVector", [0, 0, 1, 0], "The weights of red, green, blue and alpha in the output's blue."),
            .vector("inputAVector", [0, 0, 0, 1], "The weights of red, green, blue and alpha in the output's alpha."),
            .vector("inputBiasVector", [0, 0, 0, 0], "What is added to each component after the weights."),
        ], summary: "Multiplies each color by a matrix and adds a bias.") { p in
            func four(_ key: String) -> PixelColor {
                let v = p.vector(key)
                return PixelColor((0..<4).map { $0 < v.count ? Float(v[$0]) : 0 })
            }
            let r = four("inputRVector"), g = four("inputGVector"), b = four("inputBVector"), a = four("inputAVector")
            let bias = four("inputBiasVector")
            return p.image()?.mapped { c in PixelColor((r * c).sum(), (g * c).sum(), (b * c).sum(), (a * c).sum()) + bias }
        },
        FilterDefinition(name: "CIHueAdjust", categories: ["CICategoryColorAdjustment"], inputs: [
            .image(),
            .number("inputAngle", 0, "The angle, in radians, to turn the hues by.", type: "CIAttributeTypeAngle",
                    sliderMin: -.pi, sliderMax: .pi, identity: 0),
        ], summary: "Turns the hues around the color wheel.") { p in
            let angle = p.number("inputAngle")
            let (cosine, sine) = (Float(cos(angle)), Float(sin(angle)))
            return p.image()?.mapped { c in
                // A turn about the gray axis in YIQ.
                let y = 0.299 * c.x + 0.587 * c.y + 0.114 * c.z
                let i0 = 0.596 * c.x - 0.274 * c.y - 0.322 * c.z, q0 = 0.211 * c.x - 0.523 * c.y + 0.312 * c.z
                let i = i0 * cosine - q0 * sine, q = i0 * sine + q0 * cosine
                return PixelColor(y + 0.956 * i + 0.621 * q, y - 0.272 * i - 0.647 * q, y - 1.106 * i + 1.703 * q, c.w)
            }
        },
        FilterDefinition(name: "CIExposureAdjust", categories: ["CICategoryColorAdjustment"], inputs: [
            .image(), .number("inputEV", 0, "The exposure change in stops; each stop doubles the light.", sliderMin: -10, sliderMax: 10, identity: 0),
        ], summary: "Makes the image lighter or darker by stops of exposure.") { p in
            let gain = Float(pow(2, p.number("inputEV")))
            return p.image()?.mapped { c in color(rgb(c) * gain, c.w) }
        },
        FilterDefinition(name: "CIGammaAdjust", categories: ["CICategoryColorAdjustment"], inputs: [
            .image(), .number("inputPower", 1, "The exponent each color component is raised to.", sliderMin: 0.25, sliderMax: 4, identity: 1),
        ], summary: "Raises the color components to a power.") { p in
            let power = Float(p.number("inputPower"))
            return p.image()?.mapped { c in PixelColor(powf(c.x, power), powf(c.y, power), powf(c.z, power), c.w) }
        },
        FilterDefinition(name: "CIColorInvert", categories: ["CICategoryColorEffect"], inputs: [.image()],
                         summary: "Turns each color into its opposite.") { p in
            p.image()?.mapped { c in PixelColor(1 - c.x, 1 - c.y, 1 - c.z, c.w) }
        },
        FilterDefinition(name: "CIColorMonochrome", categories: ["CICategoryColorEffect"], inputs: [
            .image(), .color("inputColor", 0.6, 0.45, 0.3, 1, "The color the image is tinted with."),
            .number("inputIntensity", 1, "How much of the tint replaces the colors; 0 changes nothing.", min: 0, max: 1, identity: 0),
        ], summary: "Makes the image a monochrome of one color.") { p in
            let tint = rgb(p.color("inputColor")), intensity = Float(p.number("inputIntensity"))
            return p.image()?.mapped { c in
                // Black through the tint at middle gray to white.
                let l = (rgb(c) * luma).sum()
                let mono = l < 0.5 ? 2 * l * tint : 1 - 2 * (1 - l) * (1 - tint)
                return color(rgb(c) + (mono - rgb(c)) * intensity, c.w)
            }
        },
        FilterDefinition(name: "CIFalseColor", categories: ["CICategoryColorEffect"], inputs: [
            .image(), .color("inputColor0", 0.3, 0, 0, 1, "The color that dark areas become."),
            .color("inputColor1", 1, 0.9, 0.8, 1, "The color that light areas become."),
        ], summary: "Maps luminance onto a gradient between two colors.") { p in
            let low = p.color("inputColor0"), high = p.color("inputColor1")
            return p.image()?.mapped { c in
                let l = (rgb(c) * luma).sum()
                let mixed = low + (high - low) * l
                return color(rgb(mixed), c.w * mixed.w)
            }
        },
        FilterDefinition(name: "CISepiaTone", categories: ["CICategoryColorEffect"], inputs: [
            .image(), .number("inputIntensity", 1, "How much of the sepia look is applied; 0 changes nothing.", min: 0, max: 1, identity: 0),
        ], summary: "Gives the image a warm brown tone.") { p in
            let intensity = Float(p.number("inputIntensity"))
            return p.image()?.mapped { c in
                let sepia = SIMD3<Float>(0.393 * c.x + 0.769 * c.y + 0.189 * c.z, 0.349 * c.x + 0.686 * c.y + 0.168 * c.z,
                                         0.272 * c.x + 0.534 * c.y + 0.131 * c.z)
                return color(rgb(c) + (sepia - rgb(c)) * intensity, c.w)
            }
        },
        FilterDefinition(name: "CIConstantColorGenerator", categories: ["CICategoryGenerator"], inputs: [
            .color("inputColor", 1, 0, 0, 1, "The color to make an image of."),
        ], summary: "Makes an image of one color, without edges.") { p in
            let c = p.color("inputColor")
            return .color(PixelColor(c.x * c.w, c.y * c.w, c.z * c.w, c.w))
        },
    ]

    // MARK: Geometry

    private static let geometry: [FilterDefinition] = [
        FilterDefinition(name: "CIAffineTransform", categories: ["CICategoryGeometryAdjustment"], inputs: [.image(), .transform()],
                         summary: "Applies an affine transform to the image.") { p in
            p.image()?.transformed(p.transform())
        },
        FilterDefinition(name: "CIAffineClamp", categories: ["CICategoryTileEffect"], inputs: [.image(), .transform()],
                         summary: "Applies a transform, then repeats the edge pixels out to infinity.") { p in
            p.image()?.transformed(p.transform()).clamped()
        },
        FilterDefinition(name: "CILanczosScaleTransform", categories: ["CICategoryGeometryAdjustment"], inputs: [
            .image(),
            .number("inputScale", 1, "How much to scale the image by.", min: 0, sliderMin: 0.05, sliderMax: 1.5, identity: 1),
            .number("inputAspectRatio", 1, "The width of the result over its height, relative to the original.", min: 0,
                    sliderMin: 0.05, sliderMax: 2, identity: 1),
        ], summary: "Resizes the image.") { p in
            let scale = CGFloat(p.number("inputScale")), aspect = CGFloat(p.number("inputAspectRatio"))
            guard scale > 0, aspect > 0 else { return .empty }
            return p.image()?.transformed(CGAffineTransform(a: scale * aspect, b: 0, c: 0, d: scale, tx: 0, ty: 0))
        },
        FilterDefinition(name: "CICrop", categories: ["CICategoryGeometryAdjustment"], inputs: [
            .image(), .vector("inputRectangle", TextValues.values(of: ImageGeometry.infinite), "The rectangle to keep.",
                              type: "CIAttributeTypeRectangle"),
        ], summary: "Cuts the image to a rectangle.") { p in
            let v = p.vector("inputRectangle")
            guard v.count >= 4 else { return p.image() }
            return p.image()?.cropped(to: CGRect(x: v[0], y: v[1], width: v[2], height: v[3]))
        },
    ]

    // MARK: Blur and sharpening

    private static let effects: [FilterDefinition] = [
        FilterDefinition(name: "CIGaussianBlur", categories: ["CICategoryBlur"], inputs: [
            .image(), .number("inputRadius", 10, "How far the blur reaches, in pixels.", type: "CIAttributeTypeDistance",
                              min: 0, sliderMax: 100, identity: 0),
        ], summary: "Blurs the image with a Gaussian.") { p in
            p.image()?.blurred(sigma: p.number("inputRadius"))
        },
        FilterDefinition(name: "CISharpenLuminance", categories: ["CICategorySharpen"], inputs: [
            .image(), .number("inputSharpness", 0.4, "How much the edges are sharpened.", min: 0, sliderMax: 2, identity: 0),
        ], summary: "Sharpens the image by an unsharp mask.") { p in
            guard let image = p.image() else { return nil }
            let amount = Float(p.number("inputSharpness"))
            // The image's own blur taken away, the edges as they are.
            return ImageNode.combined(image, image.blurred(sigma: 1.6), extent: image.extent) { c, blurred, _, _ in
                color(rgb(c + (c - blurred) * amount), c.w)
            }
        },
    ]

    // MARK: Transitions

    private static func transition(_ name: String, summary: String, extra: [FilterInput] = [],
                                   _ body: ((FilterParameters, ImageNode, ImageNode, Float) -> ImageNode)? = nil) -> FilterDefinition {
        FilterDefinition(name: name, categories: ["CICategoryTransition"], inputs: [
            .image("inputImage", "The image the transition starts from."), .image("inputTargetImage", "The image the transition ends on."),
            .number("inputTime", 0, "How far the transition has gone, 0 to 1.", type: "CIAttributeTypeTime", min: 0, max: 1, identity: 0),
        ] + extra, summary: summary) { p in
            guard let image = p.image() else { return nil }
            let target = p.image("inputTargetImage") ?? .empty
            let time = Float(min(max(p.number("inputTime"), 0), 1))
            if let body { return body(p, image, target, time) }
            // The transitions that are not drawn here dissolve.
            return .combined(image, target, extent: ImageGeometry.union(image.extent, target.extent)) { a, b, _, _ in a + (b - a) * time }
        }
    }

    private static let transitions: [FilterDefinition] = [
        transition("CIDissolveTransition", summary: "Fades from one image to the other."),
        transition("CIDisintegrateWithMaskTransition", summary: "Shows the target where a mask is darker than the time.", extra: [
            .image("inputMaskImage", "The image whose brightness decides when each pixel changes."),
            .number("inputShadowRadius", 8, "The blur of the shadow.", type: "CIAttributeTypeDistance", min: 0, sliderMax: 50),
            .number("inputShadowDensity", 0.65, "How dark the shadow is.", min: 0, max: 1),
            .vector("inputShadowOffset", [0, -10], "How far the shadow is moved.", type: "CIAttributeTypeOffset"),
        ]) { p, image, target, time in
            let mask = p.image("inputMaskImage") ?? .empty
            let extent = ImageGeometry.union(image.extent, target.extent)
            return ImageNode(extent: extent) { rect in
                let from = image.render(rect), to = target.render(rect), masked = mask.render(rect)
                var out = PixelBuffer(rect)
                for i in out.data.indices {
                    out.data[i] = (rgb(masked.data[i]) * luma).sum() < time ? to.data[i] : from.data[i]
                }
                return out
            }
        },
        transition("CISwipeTransition", summary: "Moves a swipe across the image, left to right.", extra: [
            .vector("inputExtent", [0, 0, 300, 300], "The area the swipe crosses.", type: "CIAttributeTypeRectangle"),
            .color("inputColor", 1, 1, 1, 1, "The color of the swipe's edge."),
            .number("inputAngle", 0, "The direction of the swipe, in radians.", type: "CIAttributeTypeAngle", sliderMin: -.pi, sliderMax: .pi),
            .number("inputWidth", 300, "The width of the swipe's edge.", type: "CIAttributeTypeDistance", min: 0.1, sliderMax: 1000),
            .number("inputOpacity", 0, "The opacity of the swipe's edge.", min: 0, max: 1),
        ]) { p, image, target, time in
            // Left to right across the area, whatever the angle.
            let extent = ImageGeometry.union(image.extent, target.extent)
            let v = p.vector("inputExtent")
            let across = v.count >= 4 && v[2] > 0 ? (Float(v[0]), Float(v[2])) : (Float(extent.minX), Float(extent.width))
            let edge = across.0 + across.1 * time
            return .combined(image, target, extent: extent) { a, b, x, _ in Float(x) < edge ? b : a }
        },
        transition("CICopyMachineTransition", summary: "A copier's light bar moving across (dissolves here)."),
        transition("CIFlashTransition", summary: "A flash of light between images (dissolves here)."),
        transition("CIModTransition", summary: "A mod-style transition (dissolves here)."),
        transition("CIPageCurlTransition", summary: "A page curling away (dissolves here)."),
        transition("CIRippleTransition", summary: "A ripple spreading out (dissolves here)."),
        transition("CIBarsSwipeTransition", summary: "Bars swiping across (dissolves here)."),
    ]
}
