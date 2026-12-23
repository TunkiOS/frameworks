import Foundation
#if canImport(CoreGraphics)
import CoreGraphics
#endif

/// A built-in filter: its name, categories, inputs, and how it makes its output.
public struct FilterDefinition: @unchecked Sendable {
    /// The filter's name, such as `CIGaussianBlur`.
    public let name: String
    /// The filter's name for people, such as "Gaussian Blur".
    public let displayName: String
    /// The categories the filter is listed in, the specific one first (`CICategoryBlur`).
    public let categories: [String]
    /// The inputs in the order the filter lists them.
    public let inputs: [FilterInput]
    /// What the filter does, in a sentence.
    public let summary: String
    private let body: (FilterParameters) -> ImageNode?

    /// Makes a filter; without a name for people, the words of its own name are used.
    init(_ name: String, _ displayName: String? = nil, _ categories: [String], _ inputs: [FilterInput], _ summary: String,
         _ body: @escaping (FilterParameters) -> ImageNode?) {
        self.name = name
        self.displayName = displayName ?? FilterCatalog.words(String(name.dropFirst(2)))
        self.categories = categories.map { "CICategory" + $0 }
        self.inputs = inputs
        self.summary = summary
        self.body = body
    }

    /// The image the filter makes from the parameters; nil when an input it needs is missing.
    public func output(_ parameters: FilterParameters) -> ImageNode? { body(parameters) }
}

/// The filters that are built in.
public enum FilterCatalog {
    /// Every filter, by name.
    public static let all: [FilterDefinition] = (compositing + adjustments + effects + geometry + detail + transitions).sorted { $0.name < $1.name }

    private static let byName = Dictionary(uniqueKeysWithValues: all.map { ($0.name, $0) })

    /// The filter with a name; nil when there is none.
    public static func definition(named name: String) -> FilterDefinition? { byName[name] }

    /// The names of the filters that are in every one of the categories, in order; all of them for none.
    public static func names(inCategories categories: [String]) -> [String] {
        all.filter { definition in categories.allSatisfy(definition.categories.contains) }.map(\.name)
    }

    /// The words of a camel-case name: "GaussianBlur" as "Gaussian Blur", "Color0" as "Color 0".
    public static func words(_ name: String) -> String {
        var out = ""
        var previous: Character?
        for character in name {
            if let previous, character.isUppercase && !previous.isUppercase || character.isNumber && !previous.isNumber { out.append(" ") }
            out.append(character)
            previous = character
        }
        return out
    }

    // MARK: Compositing

    private static let compositing: [FilterDefinition] = ImageCompositing.names.map { name in
        let blend = ImageCompositing.isBlendMode(name)
        let title = words(String(name.dropFirst(2)).replacingOccurrences(of: "Compositing", with: ""))
        return FilterDefinition(name, title,
                                ["CompositeOperation", "Video", "StillImage", "Interlaced", "NonSquarePixels"] + (blend ? [] : ["HighDynamicRange"]) + ["BuiltIn"],
                                [.image("inputImage", "The image that is placed over the background."),
                                 .image("inputBackgroundImage", "The image the first one is placed over.")],
                                "Combines an image with the one behind it by the rule \(title).") { p in
            let image = p.image(), backdrop = p.image("inputBackgroundImage")
            guard blend ? image != nil || backdrop != nil : image != nil && backdrop != nil else { return nil }
            return ImageCompositing.node(named: name, source: image ?? .empty, backdrop: backdrop ?? .empty)
        }
    }

    // MARK: Color

    /// How much red, green and blue light add to the brightness.
    static let luma = SIMD3<Float>(0.2126, 0.7152, 0.0722)
    private static func rgb(_ c: PixelColor) -> SIMD3<Float> { SIMD3(c.x, c.y, c.z) }
    private static func color(_ rgb: SIMD3<Float>, _ alpha: Float) -> PixelColor { PixelColor(rgb.x, rgb.y, rgb.z, alpha) }
    private static func each(_ curve: @escaping (Float) -> Float) -> (PixelColor) -> PixelColor {
        { c in PixelColor(curve(c.x), curve(c.y), curve(c.z), c.w) }
    }

    /// Red, green and blue of the sepia tone for brightnesses of 0, 0.05 … 1.
    ///
    /// QUIRK: Core Image doesn't say what color its sepia is. These were read from a gray ramp through `CISepiaTone` on
    /// macOS 27, without color management; colors give what gray of the same brightness gives. Pinned by `sepia`.
    private static let sepia: [SIMD3<Float>] = [
        [0, 0, 0], [0.0955, 0.0392, 0.0033], [0.1655, 0.0816, 0.0118], [0.2263, 0.1257, 0.0250], [0.2838, 0.1714, 0.0427],
        [0.3386, 0.2184, 0.0651], [0.3910, 0.2664, 0.0920], [0.4412, 0.3154, 0.1233], [0.4897, 0.3651, 0.1591],
        [0.5366, 0.4155, 0.1993], [0.5823, 0.4664, 0.2439], [0.6269, 0.5176, 0.2927], [0.6706, 0.5691, 0.3459],
        [0.7136, 0.6209, 0.4033], [0.7560, 0.6729, 0.4649], [0.7978, 0.7251, 0.5307], [0.8393, 0.7774, 0.6006],
        [0.8803, 0.8299, 0.6746], [0.9208, 0.8827, 0.7526], [0.9610, 0.9357, 0.8346], [1.0007, 0.9890, 0.9206],
    ]

    private static func sepiaTone(_ brightness: Float) -> SIMD3<Float> {
        let at = max(0, brightness) * 20, low = min(19, Int(min(at, 19)))
        return sepia[low] + (sepia[low + 1] - sepia[low]) * (at - Float(low))
    }

    private static let adjusting = ["ColorAdjustment", "Video", "StillImage", "Interlaced", "NonSquarePixels", "HighDynamicRange", "BuiltIn"]

    private static let adjustments: [FilterDefinition] = [
        FilterDefinition("CIColorControls", nil, adjusting, [
            .image(),
            .number("inputSaturation", 1, "How saturated the colors are; 1 leaves them as they are.", min: 0, sliderMax: 2, identity: 1),
            .number("inputBrightness", 0, "An amount added to every color component.", min: -1, sliderMax: 1, identity: 0),
            .number("inputContrast", 1, "How far colors are pushed from middle gray; 1 leaves them as they are.", min: 0,
                    sliderMin: 0.25, sliderMax: 4, identity: 1),
        ], "Changes the saturation, brightness and contrast.") { p in
            let saturation = Float(p.number("inputSaturation")), brightness = Float(p.number("inputBrightness"))
            let contrast = Float(p.number("inputContrast"))
            return p.image()?.mapped { c in
                let value = rgb(c), l = (value * luma).sum()
                return color((l + (value - l) * saturation - 0.5) * contrast + 0.5 + brightness, c.w)
            }
        },
        FilterDefinition("CIColorMatrix", nil, adjusting, [
            .image(),
            .vector("inputRVector", [1, 0, 0, 0], "The weights of red, green, blue and alpha in the output's red.", identity: true),
            .vector("inputGVector", [0, 1, 0, 0], "The weights of red, green, blue and alpha in the output's green.", identity: true),
            .vector("inputBVector", [0, 0, 1, 0], "The weights of red, green, blue and alpha in the output's blue.", identity: true),
            .vector("inputAVector", [0, 0, 0, 1], "The weights of red, green, blue and alpha in the output's alpha.", identity: true),
            .vector("inputBiasVector", [0, 0, 0, 0], "What is added to each component after the weights.", identity: true),
        ], "Multiplies each color by a matrix and adds a bias.") { p in
            let r = p.four("inputRVector"), g = p.four("inputGVector"), b = p.four("inputBVector"), a = p.four("inputAVector")
            let bias = p.four("inputBiasVector")
            return p.image()?.mapped { c in PixelColor((r * c).sum(), (g * c).sum(), (b * c).sum(), (a * c).sum()) + bias }
        },
        FilterDefinition("CIColorClamp", nil, adjusting.filter { $0 != "HighDynamicRange" && $0 != "StillImage" && $0 != "BuiltIn" } + ["StillImage", "BuiltIn"], [
            .image(), .vector("inputMinComponents", [0, 0, 0, 0], "The least each component may be."),
            .vector("inputMaxComponents", [1, 1, 1, 1], "The most each component may be."),
        ], "Keeps each component between two limits.") { p in
            let low = p.four("inputMinComponents"), high = p.four("inputMaxComponents")
            return p.image()?.mapped { c in
                let raised = c.replacing(with: low, where: c .< low)
                return raised.replacing(with: high, where: raised .> high)
            }
        },
        FilterDefinition("CIHueAdjust", nil, adjusting, [
            .image(), .number("inputAngle", 0, "The angle, in radians, to turn the hues by.", type: "CIAttributeTypeAngle",
                              sliderMin: -.pi, sliderMax: .pi, identity: 0),
        ], "Turns the hues around the color wheel.") { p in
            // The hueRotate matrix of the W3C's Filter Effects: a turn about gray that keeps the brightness.
            let c = Float(cos(p.number("inputAngle"))), s = Float(sin(p.number("inputAngle")))
            let r = SIMD3<Float>(0.213 + 0.787 * c - 0.213 * s, 0.715 - 0.715 * c - 0.715 * s, 0.072 - 0.072 * c + 0.928 * s)
            let g = SIMD3<Float>(0.213 - 0.213 * c + 0.143 * s, 0.715 + 0.285 * c + 0.140 * s, 0.072 - 0.072 * c - 0.283 * s)
            let b = SIMD3<Float>(0.213 - 0.213 * c - 0.787 * s, 0.715 - 0.715 * c + 0.715 * s, 0.072 + 0.928 * c + 0.072 * s)
            return p.image()?.mapped { c in PixelColor((r * rgb(c)).sum(), (g * rgb(c)).sum(), (b * rgb(c)).sum(), c.w) }
        },
        FilterDefinition("CIExposureAdjust", nil, adjusting + ["XMPSerializable"], [
            .image(), .number("inputEV", 0, "The exposure change in stops; each stop doubles the light.", sliderMin: -10, sliderMax: 10, identity: 0),
        ], "Makes the image lighter or darker by stops of exposure.") { p in
            let gain = Float(pow(2, p.number("inputEV")))
            return p.image()?.mapped { c in color(rgb(c) * gain, c.w) }
        },
        FilterDefinition("CIGammaAdjust", nil, adjusting, [
            .image(), .number("inputPower", 1, "The exponent each color component is raised to.", sliderMin: 0.25, sliderMax: 4, identity: 1),
        ], "Raises the color components to a power.") { p in
            let power = Float(p.number("inputPower"))
            return p.image()?.mapped(each { powf(max(0, $0), power) })
        },
        FilterDefinition("CIWhitePointAdjust", nil, adjusting, [
            .image(), .color("inputColor", 1, 1, 1, 1, "The color that white becomes."),
        ], "Tints the image so that white becomes a color.") { p in
            let white = p.color("inputColor")
            return p.image()?.mapped(in: { space in
                let white = rgb(space.straightFromSRGB(white))
                return { c in color(rgb(c) * white, c.w) }
            })
        },
        FilterDefinition("CILinearToSRGBToneCurve", "Linear to sRGB Tone Curve", adjusting, [.image()],
                         "Applies the curve that turns light into sRGB components.") { p in
            p.image()?.mapped(each(WorkingSpace.encoded))
        },
        FilterDefinition("CISRGBToneCurveToLinear", "sRGB Tone Curve to Linear", adjusting, [.image()],
                         "Applies the curve that turns sRGB components into light.") { p in
            p.image()?.mapped(each(WorkingSpace.decoded))
        },
    ]

    private static let stylizing = ["ColorEffect", "Video", "Interlaced", "NonSquarePixels", "StillImage", "HighDynamicRange", "BuiltIn"]

    private static let effects: [FilterDefinition] = [
        FilterDefinition("CIColorInvert", nil, stylizing, [.image()], "Turns each color into its opposite.") { p in
            p.image()?.mapped(each { 1 - $0 })
        },
        FilterDefinition("CIColorMonochrome", nil, stylizing, [
            .image(), .color("inputColor", 0.6, 0.45, 0.3, 1, "The color the image is tinted with.", type: "CIAttributeTypeOpaqueColor"),
            .number("inputIntensity", 1, "How much of the tint replaces the colors; 0 changes nothing.", min: 0, sliderMax: 1, identity: 0),
        ], "Makes the image shades of one color.") { p in
            let tint = p.color("inputColor"), intensity = Float(p.number("inputIntensity"))
            return p.image()?.mapped(in: { space in
                let tint = rgb(space.straightFromSRGB(tint))
                return { c in
                    // Black through the tint at middle gray to white.
                    let l = (rgb(c) * luma).sum()
                    let mono = l < 0.5 ? 2 * l * tint : 1 - 2 * (1 - l) * (1 - tint)
                    return color(rgb(c) + (mono - rgb(c)) * intensity, c.w)
                }
            })
        },
        FilterDefinition("CIColorPosterize", nil, stylizing, [
            .image(), .number("inputLevels", 6, "How many steps each component has.", min: 1, sliderMin: 2, sliderMax: 30, identity: 300),
        ], "Reduces each component to a few steps.") { p in
            let steps = max(1, Float(p.number("inputLevels")) - 1)
            return p.image()?.mapped(each { ($0 * steps).rounded() / steps })
        },
        FilterDefinition("CIFalseColor", nil, stylizing, [
            .image(), .color("inputColor0", 0.3, 0, 0, 1, "The color that dark areas become."),
            .color("inputColor1", 1, 0.9, 0.8, 1, "The color that light areas become."),
        ], "Replaces brightness by a gradient between two colors.") { p in
            let dark = p.color("inputColor0"), light = p.color("inputColor1")
            return p.image()?.mapped(in: { space in
                let low = space.straightFromSRGB(dark), high = space.straightFromSRGB(light)
                return { c in
                    let mixed = low + (high - low) * (rgb(c) * luma).sum()
                    return color(rgb(mixed), c.w * mixed.w)
                }
            })
        },
        FilterDefinition("CIMaskToAlpha", "Mask to Alpha", stylizing.filter { $0 != "HighDynamicRange" }, [.image()],
                         "Turns a gray image into white with that much alpha.") { p in
            // QUIRK: only green counts, not the brightness. Seen on macOS 27 with colors as the mask; pinned by `maskToAlpha`.
            p.image()?.mappedRaw { c in PixelColor(repeating: c.y) }
        },
        FilterDefinition("CIMaximumComponent", nil, stylizing, [.image()], "Makes each color the gray of its greatest component.") { p in
            p.image()?.mapped { c in color(SIMD3(repeating: rgb(c).max()), c.w) }
        },
        FilterDefinition("CIMinimumComponent", nil, stylizing, [.image()], "Makes each color the gray of its least component.") { p in
            p.image()?.mapped { c in color(SIMD3(repeating: rgb(c).min()), c.w) }
        },
        FilterDefinition("CISepiaTone", nil, stylizing + ["XMPSerializable"], [
            .image(), .number("inputIntensity", 1, "How much of the sepia look is applied; 0 changes nothing.", min: 0, sliderMax: 1, identity: 0),
        ], "Gives the image a warm brown tone.") { p in
            let intensity = Float(p.number("inputIntensity"))
            return p.image()?.mapped { c in color(rgb(c) + (sepiaTone((rgb(c) * luma).sum()) - rgb(c)) * intensity, c.w) }
        },
        FilterDefinition("CIConstantColorGenerator", "Constant Color", ["Generator", "Video", "StillImage", "HighDynamicRange", "BuiltIn"], [
            .color("inputColor", 1, 0, 0, 1, "The color to make an image of."),
        ], "Makes an image of one color, without edges.") { p in .color(p.color("inputColor")) },
    ]

    // MARK: Geometry

    private static let placing = ["Video", "StillImage", "BuiltIn", "HighDynamicRange"]

    private static let geometry: [FilterDefinition] = [
        FilterDefinition("CIAffineTransform", nil, ["GeometryAdjustment"] + placing, [.image(), .transform()],
                         "Applies an affine transform to the image.") { p in p.image()?.transformed(p.transform()) },
        FilterDefinition("CIAffineClamp", nil, ["TileEffect"] + placing, [.image(), .transform()],
                         "Applies a transform, then repeats the edge pixels out to infinity.") { p in
            p.image()?.transformed(p.transform()).clamped()
        },
        FilterDefinition("CILanczosScaleTransform", nil, ["GeometryAdjustment"] + placing, [
            .image(),
            .number("inputScale", 1, "How much to scale the image by.", min: 0, sliderMin: 0.05, sliderMax: 1.5, identity: 1),
            .number("inputAspectRatio", 1, "How much more to scale the width by.", min: 0, sliderMin: 0.5, sliderMax: 2, identity: 1),
        ], "Resizes the image, keeping it sharp.") { p in
            let scale = p.number("inputScale")
            return p.image()?.lanczosScaled(x: scale * p.number("inputAspectRatio"), y: scale)
        },
        FilterDefinition("CICrop", nil, ["GeometryAdjustment"] + placing, [
            .image(), .vector("inputRectangle", rectangle(ImageGeometry.infinite), "The rectangle to keep.", type: "CIAttributeTypeRectangle", identity: true),
        ], "Cuts the image to a rectangle.") { p in
            let v = p.vector("inputRectangle")
            guard v.count >= 4 else { return p.image() }
            return p.image()?.cropped(to: CGRect(x: v[0], y: v[1], width: v[2], height: v[3]))
        },
    ]

    /// The four numbers of a rectangle: its corner and size.
    public static func rectangle(_ rect: CGRect) -> [CGFloat] { [rect.origin.x, rect.origin.y, rect.size.width, rect.size.height] }

    // MARK: Blur and sharpening

    private static let detail: [FilterDefinition] = [
        FilterDefinition("CIGaussianBlur", nil, ["Blur", "StillImage", "Video", "BuiltIn", "HighDynamicRange"], [
            .image(), .number("inputRadius", 10, "The blur's standard deviation, in pixels.", min: 0, sliderMax: 100, identity: 0),
        ], "Blurs the image with a Gaussian.") { p in p.image()?.blurred(sigma: p.number("inputRadius")) },
        FilterDefinition("CISharpenLuminance", nil, ["Sharpen"] + placing, [
            .image(), .number("inputSharpness", 0.4, "How much the edges are sharpened.", sliderMin: 0, sliderMax: 2, identity: 0),
            .number("inputRadius", 1.69, "How far from an edge the sharpening reaches, in pixels.", sliderMin: 0, sliderMax: 20, identity: 0),
        ], "Sharpens the edges in the image.") { p in
            p.image()?.sharpened(amount: Float(p.number("inputSharpness")), sigma: p.number("inputRadius"))
        },
    ]
}
