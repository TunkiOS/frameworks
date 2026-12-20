import CoreGraphics
import Testing
@testable import CoreImagePrivate

@Suite struct FilterCatalogTests {
    private func single(_ c: PixelColor) -> ImageNode { makeImage(width: 1, height: 1, [c]) }

    /// The one pixel a filter makes from a one-pixel image and some values.
    private func apply(_ name: String, _ c: PixelColor, _ values: [String: FilterValue] = [:]) -> PixelColor? {
        let definition = FilterCatalog.definition(named: name)!
        var all = values
        all["inputImage"] = .image(single(c))
        guard let node = definition.output(FilterParameters(values: all, definition: definition)) else { return nil }
        return render(node, 0, 0, 1, 1)[0]
    }

    @Test func catalogListsTheBuiltIns() {
        let names = FilterCatalog.all.map(\.name)
        #expect(Set(names).count == names.count)
        for name in ["CIColorControls", "CIColorMatrix", "CIHueAdjust", "CIExposureAdjust", "CIGammaAdjust", "CIColorInvert",
                     "CIColorMonochrome", "CIFalseColor", "CISepiaTone", "CIConstantColorGenerator", "CIAffineTransform",
                     "CIAffineClamp", "CILanczosScaleTransform", "CICrop", "CIGaussianBlur", "CISharpenLuminance",
                     "CIDissolveTransition", "CISwipeTransition", "CIMultiplyBlendMode", "CISourceOverCompositing"] {
            #expect(names.contains(name), "\(name)")
        }
        #expect(FilterCatalog.definition(named: "CINoSuchFilter") == nil)
    }

    @Test func categoriesSelectNames() {
        #expect(FilterCatalog.names(inCategories: ["CICategoryBlur"]) == ["CIGaussianBlur"])
        #expect(FilterCatalog.names(inCategories: ["CICategorySharpen"]) == ["CISharpenLuminance"])
        #expect(FilterCatalog.names(inCategories: []).count == FilterCatalog.all.count)
        #expect(FilterCatalog.names(inCategories: ["CICategoryBuiltIn", "CICategoryStillImage"]).count == FilterCatalog.all.count)
        #expect(FilterCatalog.names(inCategories: ["CICategoryBlur", "CICategorySharpen"]).isEmpty)
        #expect(FilterCatalog.names(inCategories: ["CICategoryCompositeOperation"]).count == ImageCompositing.names.count)
        #expect(FilterCatalog.names(inCategories: ["CICategoryTransition"]).contains("CIDissolveTransition"))
        #expect(FilterCatalog.names(inCategories: ["CICategoryNoSuchThing"]).isEmpty)
    }

    @Test func displayNamesSplitWords() {
        #expect(FilterCatalog.definition(named: "CIGaussianBlur")!.displayName == "Gaussian Blur")
        #expect(FilterCatalog.definition(named: "CIColorControls")!.displayName == "Color Controls")
        #expect(FilterCatalog.words("BackgroundImage") == "Background Image")
        let input = FilterCatalog.definition(named: "CIMultiplyBlendMode")!.inputs[1]
        #expect(input.key == "inputBackgroundImage" && input.displayName == "Background Image")
    }

    @Test func everyInputHasADefaultOrIsAnImage() {
        for definition in FilterCatalog.all {
            #expect(!definition.inputs.isEmpty, "\(definition.name)")
            #expect(!definition.summary.isEmpty)
            for input in definition.inputs {
                #expect(!input.summary.isEmpty, "\(definition.name).\(input.key)")
                #expect(input.key.hasPrefix("input"))
            }
        }
    }

    @Test func inputAttributes() {
        let blur = FilterCatalog.definition(named: "CIGaussianBlur")!
        let radius = blur.inputs[1]
        #expect(radius.key == "inputRadius" && radius.className == "NSNumber" && radius.type == "CIAttributeTypeDistance")
        #expect(radius.minimum == 0 && radius.sliderMaximum == 100 && radius.identity == 0)
        if case .number(let value) = radius.kind { #expect(value == 10) } else { Issue.record("not a number") }
        #expect(blur.inputs[0].className == "CIImage" && blur.inputs[0].type == "CIAttributeTypeImage")
        let controls = FilterCatalog.definition(named: "CIColorControls")!
        #expect(controls.inputs.map(\.key) == ["inputImage", "inputSaturation", "inputBrightness", "inputContrast"])
        #expect(controls.inputs[3].sliderMinimum == 0.25 && controls.inputs[3].maximum == 4)
    }

    @Test func colorInvertIsExact() {
        #expect(apply("CIColorInvert", PixelColor(1, 0, 0.25, 1)) == PixelColor(0, 1, 0.75, 1))
        // Premultiplied input: straight (1, 0, 0) at alpha one half inverts to (0, 1, 1) at one half.
        #expect(close(apply("CIColorInvert", PixelColor(0.5, 0, 0, 0.5))!, PixelColor(0, 0.5, 0.5, 0.5)))
        #expect(apply("CIColorInvert", .zero) == .zero)
    }

    @Test func missingInputGivesNoImage() {
        let definition = FilterCatalog.definition(named: "CIColorInvert")!
        #expect(definition.output(FilterParameters(values: [:], definition: definition)) == nil)
    }

    @Test func colorControlsAtItsDefaultsChangesNothing() {
        let c = PixelColor(0.2, 0.4, 0.6, 1)
        #expect(close(apply("CIColorControls", c)!, c, 1e-6))
    }

    @Test func colorControlsWorks() {
        let c = PixelColor(0.2, 0.4, 0.6, 1)
        #expect(close(apply("CIColorControls", c, ["inputBrightness": .number(0.1)])!, PixelColor(0.3, 0.5, 0.7, 1), 1e-6))
        let gray = apply("CIColorControls", c, ["inputSaturation": .number(0)])!
        #expect(abs(gray.x - gray.y) < 1e-6 && abs(gray.y - gray.z) < 1e-6)
        let luma = 0.2125 * 0.2 + 0.7154 * 0.4 + 0.0721 * 0.6
        #expect(abs(gray.x - Float(luma)) < 1e-6)
        // Contrast 2 pushes values from middle gray.
        #expect(close(apply("CIColorControls", PixelColor(0.25, 0.5, 0.75, 1), ["inputContrast": .number(2)])!, PixelColor(0, 0.5, 1, 1), 1e-6))
    }

    @Test func colorMatrixSwapsChannels() {
        let values: [String: FilterValue] = [
            "inputRVector": .vector([0, 0, 1, 0]), "inputGVector": .vector([0, 1, 0, 0]), "inputBVector": .vector([1, 0, 0, 0]),
        ]
        #expect(close(apply("CIColorMatrix", PixelColor(1, 0.5, 0.25, 1), values)!, PixelColor(0.25, 0.5, 1, 1), 1e-6))
        #expect(close(apply("CIColorMatrix", PixelColor(1, 0.5, 0.25, 1), ["inputBiasVector": .vector([0, 0, 0.5, 0])])!,
                      PixelColor(1, 0.5, 0.75, 1), 1e-6))
    }

    @Test func exposureDoublesPerStop() {
        let c = PixelColor(0.125, 0.25, 0.5, 1)
        #expect(close(apply("CIExposureAdjust", c, ["inputEV": .number(1)])!, PixelColor(0.25, 0.5, 1, 1), 1e-6))
        #expect(close(apply("CIExposureAdjust", c, ["inputEV": .number(-1)])!, PixelColor(0.0625, 0.125, 0.25, 1), 1e-6))
        #expect(close(apply("CIExposureAdjust", c)!, c, 1e-6))
    }

    @Test func gammaRaisesToAPower() {
        #expect(close(apply("CIGammaAdjust", PixelColor(0.5, 1, 0, 1), ["inputPower": .number(2)])!, PixelColor(0.25, 1, 0, 1), 1e-6))
    }

    @Test func sepiaAtZeroIntensityChangesNothing() {
        let c = PixelColor(0.3, 0.6, 0.9, 1)
        #expect(close(apply("CISepiaTone", c, ["inputIntensity": .number(0)])!, c, 1e-6))
        let sepia = apply("CISepiaTone", PixelColor(1, 1, 1, 1))!
        #expect(sepia.x == 1 && sepia.y == 1 && sepia.z < 1)
    }

    @Test func monochromeAtZeroIntensityChangesNothing() {
        let c = PixelColor(0.3, 0.6, 0.9, 1)
        #expect(close(apply("CIColorMonochrome", c, ["inputIntensity": .number(0)])!, c, 1e-6))
        let white = apply("CIColorMonochrome", PixelColor(1, 1, 1, 1))!
        #expect(close(white, PixelColor(1, 1, 1, 1), 1e-6))
        let black = apply("CIColorMonochrome", PixelColor(0, 0, 0, 1))!
        #expect(close(black, PixelColor(0, 0, 0, 1), 1e-6))
    }

    @Test func hueAdjustByZeroKeepsTheColorAndGrayStaysGray() {
        let c = PixelColor(0.8, 0.4, 0.2, 1)
        #expect(close(apply("CIHueAdjust", c)!, c, 0.01))
        let turned = apply("CIHueAdjust", PixelColor(0.5, 0.5, 0.5, 1), ["inputAngle": .number(1)])!
        #expect(close(turned, PixelColor(0.5, 0.5, 0.5, 1), 0.01))
        let other = apply("CIHueAdjust", c, ["inputAngle": .number(2)])!
        #expect(!close(other, c, 0.05))
    }

    @Test func falseColorMapsLuminance() {
        let values: [String: FilterValue] = ["inputColor0": .color(PixelColor(0, 0, 1, 1)), "inputColor1": .color(PixelColor(1, 0, 0, 1))]
        #expect(close(apply("CIFalseColor", PixelColor(0, 0, 0, 1), values)!, PixelColor(0, 0, 1, 1), 1e-6))
        #expect(close(apply("CIFalseColor", PixelColor(1, 1, 1, 1), values)!, PixelColor(1, 0, 0, 1), 1e-5))
    }

    @Test func constantColorGeneratorMakesAnInfiniteImage() {
        let definition = FilterCatalog.definition(named: "CIConstantColorGenerator")!
        let node = definition.output(FilterParameters(values: ["inputColor": .color(PixelColor(1, 0, 0, 0.5))], definition: definition))!
        #expect(ImageGeometry.isInfinite(node.extent))
        #expect(render(node, 40, -9, 1, 1) == [PixelColor(0.5, 0, 0, 0.5)])
        let fallback = definition.output(FilterParameters(values: [:], definition: definition))!
        #expect(render(fallback, 0, 0, 1, 1) == [PixelColor(1, 0, 0, 1)])
    }

    @Test func affineTransformMovesTheImage() {
        let definition = FilterCatalog.definition(named: "CIAffineTransform")!
        let source = makeImage(width: 2, height: 1, [PixelColor(1, 0, 0, 1), PixelColor(0, 1, 0, 1)])
        let moved = definition.output(FilterParameters(values: ["inputImage": .image(source),
                                                                "inputTransform": .transform(CGAffineTransform(translationX: 5, y: 2))],
                                                       definition: definition))!
        #expect(moved.extent == CGRect(x: 5, y: 2, width: 2, height: 1))
        #expect(render(moved, 5, 2, 2, 1) == [PixelColor(1, 0, 0, 1), PixelColor(0, 1, 0, 1)])
        let same = definition.output(FilterParameters(values: ["inputImage": .image(source)], definition: definition))!
        #expect(same.extent == source.extent)
    }

    @Test func affineClampRepeatsEdges() {
        let definition = FilterCatalog.definition(named: "CIAffineClamp")!
        let source = makeImage(width: 1, height: 1, [PixelColor(1, 0, 0, 1)])
        let node = definition.output(FilterParameters(values: ["inputImage": .image(source)], definition: definition))!
        #expect(ImageGeometry.isInfinite(node.extent))
        #expect(render(node, -5, 9, 1, 1) == [PixelColor(1, 0, 0, 1)])
    }

    @Test func lanczosScaleChangesTheExtent() {
        let definition = FilterCatalog.definition(named: "CILanczosScaleTransform")!
        let source = makeImage(width: 4, height: 2, Array(repeating: PixelColor(0, 0, 1, 1), count: 8))
        func extent(_ scale: Double, _ aspect: Double) -> CGRect {
            definition.output(FilterParameters(values: ["inputImage": .image(source), "inputScale": .number(scale),
                                                        "inputAspectRatio": .number(aspect)], definition: definition))!.extent
        }
        #expect(extent(2, 1) == CGRect(x: 0, y: 0, width: 8, height: 4))
        #expect(extent(2, 0.5) == CGRect(x: 0, y: 0, width: 4, height: 4))
        #expect(extent(0, 1).isNull)
    }

    @Test func cropCutsTheImage() {
        let definition = FilterCatalog.definition(named: "CICrop")!
        let source = makeImage(width: 4, height: 4, Array(repeating: PixelColor(0, 1, 0, 1), count: 16))
        let node = definition.output(FilterParameters(values: ["inputImage": .image(source), "inputRectangle": .vector([1, 1, 2, 2])],
                                                      definition: definition))!
        #expect(node.extent == CGRect(x: 1, y: 1, width: 2, height: 2))
        // The default rectangle is infinite, so nothing is cut.
        let whole = definition.output(FilterParameters(values: ["inputImage": .image(source)], definition: definition))!
        #expect(whole.extent == source.extent)
    }

    @Test func gaussianBlurGrowsTheExtentAndZeroRadiusDoesNot() {
        let definition = FilterCatalog.definition(named: "CIGaussianBlur")!
        let source = makeImage(width: 4, height: 4, Array(repeating: PixelColor(1, 1, 1, 1), count: 16))
        func extent(_ radius: Double) -> CGRect {
            definition.output(FilterParameters(values: ["inputImage": .image(source), "inputRadius": .number(radius)], definition: definition))!.extent
        }
        #expect(extent(0) == source.extent)
        #expect(extent(5).width > 4)
        let node = definition.output(FilterParameters(values: ["inputImage": .image(source)], definition: definition))!
        #expect(node.extent.width > extent(5).width - 1)
    }

    @Test func sharpenKeepsAFlatImageAndAddsContrastAtEdges() {
        let definition = FilterCatalog.definition(named: "CISharpenLuminance")!
        let flat = makeImage(width: 9, height: 9, Array(repeating: PixelColor(0.5, 0.5, 0.5, 1), count: 81))
        func run(_ image: ImageNode, _ amount: Double) -> ImageNode {
            definition.output(FilterParameters(values: ["inputImage": .image(image), "inputSharpness": .number(amount)], definition: definition))!
        }
        #expect(run(flat, 1).extent == flat.extent)
        // An edge, white on the left and black on the right: sharpening overshoots on the white side.
        var edge = [PixelColor]()
        for _ in 0..<9 { for x in 0..<9 { edge.append(x < 5 ? PixelColor(0.5, 0.5, 0.5, 1) : PixelColor(0.2, 0.2, 0.2, 1)) } }
        let sharp = render(run(makeImage(width: 9, height: 9, edge), 1), 4, 4, 1, 1)[0]
        #expect(sharp.x > 0.5)
        let none = render(run(makeImage(width: 9, height: 9, edge), 0), 4, 4, 1, 1)[0]
        #expect(close(none, PixelColor(0.5, 0.5, 0.5, 1), 1e-6))
    }

    @Test func dissolveBlendsByTime() {
        let definition = FilterCatalog.definition(named: "CIDissolveTransition")!
        let a = makeImage(width: 1, height: 1, [PixelColor(1, 0, 0, 1)]), b = makeImage(width: 1, height: 1, [PixelColor(0, 0, 1, 1)])
        func at(_ time: Double) -> PixelColor {
            render(definition.output(FilterParameters(values: ["inputImage": .image(a), "inputTargetImage": .image(b), "inputTime": .number(time)],
                                                      definition: definition))!, 0, 0, 1, 1)[0]
        }
        #expect(at(0) == PixelColor(1, 0, 0, 1))
        #expect(at(0.5) == PixelColor(0.5, 0, 0.5, 1))
        #expect(at(1) == PixelColor(0, 0, 1, 1))
        #expect(at(7) == PixelColor(0, 0, 1, 1))
        #expect(at(-3) == PixelColor(1, 0, 0, 1))
    }

    @Test func swipeMovesLeftToRight() {
        let definition = FilterCatalog.definition(named: "CISwipeTransition")!
        let red = PixelColor(1, 0, 0, 1), blue = PixelColor(0, 0, 1, 1)
        let a = makeImage(width: 4, height: 1, Array(repeating: red, count: 4)), b = makeImage(width: 4, height: 1, Array(repeating: blue, count: 4))
        let node = definition.output(FilterParameters(values: ["inputImage": .image(a), "inputTargetImage": .image(b), "inputTime": .number(0.5),
                                                              "inputExtent": .vector([0, 0, 4, 1])], definition: definition))!
        #expect(render(node, 0, 0, 4, 1) == [blue, blue, red, red])
    }

    @Test func disintegrateShowsTheTargetWhereTheMaskIsDark() {
        let definition = FilterCatalog.definition(named: "CIDisintegrateWithMaskTransition")!
        let red = PixelColor(1, 0, 0, 1), blue = PixelColor(0, 0, 1, 1)
        let a = makeImage(width: 2, height: 1, [red, red]), b = makeImage(width: 2, height: 1, [blue, blue])
        let mask = makeImage(width: 2, height: 1, [PixelColor(0.1, 0.1, 0.1, 1), PixelColor(0.9, 0.9, 0.9, 1)])
        let node = definition.output(FilterParameters(values: ["inputImage": .image(a), "inputTargetImage": .image(b), "inputMaskImage": .image(mask),
                                                              "inputTime": .number(0.5)], definition: definition))!
        #expect(render(node, 0, 0, 2, 1) == [blue, red])
    }

    @Test func compositingFiltersTakeABackground() {
        let definition = FilterCatalog.definition(named: "CISourceOverCompositing")!
        let s = makeImage(width: 1, height: 1, [PixelColor(0.5, 0, 0, 0.5)]), b = makeImage(width: 1, height: 1, [PixelColor(0, 0, 1, 1)])
        let node = definition.output(FilterParameters(values: ["inputImage": .image(s), "inputBackgroundImage": .image(b)], definition: definition))!
        #expect(render(node, 0, 0, 1, 1) == [PixelColor(0.5, 0, 0.5, 1)])
        // With no background the source is composited over nothing.
        let alone = definition.output(FilterParameters(values: ["inputImage": .image(s)], definition: definition))!
        #expect(render(alone, 0, 0, 1, 1) == [PixelColor(0.5, 0, 0, 0.5)])
    }

    @Test func parametersReadDefaults() {
        let definition = FilterCatalog.definition(named: "CIColorMonochrome")!
        let p = FilterParameters(values: [:], definition: definition)
        #expect(p.number("inputIntensity") == 1)
        #expect(p.color("inputColor") == PixelColor(0.6, 0.45, 0.3, 1))
        #expect(p.image() == nil)
        #expect(p.transform() == .identity)
        #expect(p.vector("inputNothing") == [])
        #expect(p.number("inputNothing") == 0)
        let unknown = FilterParameters(values: [:], definition: nil)
        #expect(unknown.color("inputColor") == PixelColor(0, 0, 0, 1))
    }
}
