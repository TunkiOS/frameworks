import CoreImage
import CoreImage.CIFilterBuiltins
import Foundation

private let square = CGRect(x: 0, y: 0, width: 4, height: 4)

/// A filter of this program, with two inputs.
@objc(CoreImageTestsCrop) final class CropFilter: CIFilter {
    @objc dynamic var inputImage: CIImage?
    @objc dynamic var inputAmount: NSNumber?
    @objc class func customAttributes() -> [String: Any]? { [kCIAttributeFilterDisplayName: "Crops", "inputAmount": [kCIAttributeDefault: 3, kCIAttributeMin: 0]] }
    override var outputImage: CIImage? { inputImage?.cropped(to: CGRect(x: 0, y: 0, width: inputAmount?.intValue ?? 0, height: 1)) }
}

private final class Maker: NSObject, CIFilterConstructor {
    func filter(withName name: String) -> CIFilter? { CIFilter(name: "CIColorInvert") }
}

func filterTests() {
    expect(CIFilter(name: "CINothing") == nil)
    let blur = CIFilter(name: "CIGaussianBlur")!
    equal(blur.name, "CIGaussianBlur")
    equal(NSStringFromClass(type(of: blur)).hasSuffix("CIGaussianBlur"), true)
    equal(blur.inputKeys, ["inputImage", "inputRadius"])
    equal(blur.outputKeys, ["outputImage"])
    equal(blur.value(forKey: "inputRadius") as? Int, 10)
    expect(blur.outputImage == nil && blur.isEnabled)
    expect(blur.description.hasPrefix("<CIGaussianBlur: 0x") && blur.description.hasSuffix(" inputImage=nil inputRadius=10>\n"), blur.description)
    let radius = blur.attributes["inputRadius"] as! [String: Any]
    equal(radius[kCIAttributeClass] as? String, "NSNumber")
    equal(radius[kCIAttributeSliderMax] as? Int, 100)
    equal(radius[kCIAttributeType] as? String, kCIAttributeTypeScalar)
    equal(blur.attributes[kCIAttributeFilterDisplayName] as? String, "Gaussian Blur")
    expect((blur.attributes[kCIAttributeFilterCategories] as! [String]).contains(kCICategoryBlur))
    blur.name = "mine"
    equal(blur.name, "mine")
    blur.setValue(4, forKey: "inputRadius")
    let copy = blur.copy() as! CIFilter
    equal(copy, blur)
    equal(copy.value(forKey: "inputRadius") as? Int, 4)
    blur.setValue(solid(.red, square), forKey: kCIInputImageKey)
    expect(copy.value(forKey: kCIInputImageKey) == nil)
    equal(blur.outputImage?.extent, CGRect(x: -12, y: -12, width: 28, height: 28))
    blur.setDefaults()
    equal(blur.value(forKey: "inputRadius") as? Int, 10)

    let controls = CIFilter(name: "CIColorControls", parameters: ["inputSaturation": 0, "inputBrightness": 0.25])!
    equal(controls.value(forKey: "inputBrightness") as? Double, 0.25)
    equal(controls.value(forKey: "inputContrast") as? Double, 1)
    equal(archived(controls)?.value(forKey: "inputBrightness") as? Double, 0.25)
}

func typedFilterTests() {
    // The accessors come with the filter's own constructor.
    let radius = NSSelectorFromString("radius"), named = CIFilter(name: "CISharpenLuminance")!
    expect(!named.responds(to: radius))
    let sharpen = CIFilter.sharpenLuminance()
    expect(sharpen.responds(to: radius) && named.responds(to: radius))
    equal(sharpen.radius, 1.69)
    let invert = CIFilter.colorInvert()
    invert.inputImage = image([0.2, 0.5, 0.8, 1], width: 1)
    close(pixels(invert.outputImage, CGRect(x: 0, y: 0, width: 1, height: 1)), [0.8, 0.5, 0.2, 1])
    let exposure = CIFilter.exposureAdjust()
    exposure.ev = 1.5
    equal(exposure.value(forKey: "inputEV") as? Double, 1.5)
    equal(exposure.ev, 1.5)
    let matrix = CIFilter.colorMatrix()
    equal(matrix.rVector, CIVector(x: 1, y: 0, z: 0, w: 0))
    let swipe = CIFilter.swipeTransition()
    equal(swipe.extent, CGRect(x: 0, y: 0, width: 300, height: 300))
    swipe.extent = CGRect(x: 1, y: 2, width: 3, height: 4)
    equal(swipe.value(forKey: "inputExtent") as? CIVector, CIVector(x: 1, y: 2, z: 3, w: 4))
    equal(swipe.color, .white)
    let multiply = CIFilter.multiplyCompositing()
    multiply.inputImage = image([0.5, 0.5, 0.5, 1], width: 1)
    multiply.backgroundImage = image([0.4, 1, 0, 1], width: 1)
    close(pixels(multiply.outputImage, CGRect(x: 0, y: 0, width: 1, height: 1)), [0.2, 0.5, 0, 1])
    let clamp = CIFilter.affineClamp()
    clamp.transform = CGAffineTransform(a: 2, b: 0, c: 0, d: 2, tx: 1, ty: 0)
    equal(clamp.transform.tx, 1)
}

func appliedFilterTests() {
    let picture = image([0.2, 0.5, 0.8, 1, 0.1, 0.1, 0.1, 0.5], width: 2), row = picture.extent
    close(pixels(picture.applyingFilter("CIColorInvert"), row), [0.8, 0.5, 0.2, 1, 0.4, 0.4, 0.4, 0.5])
    let turned = CIFilter(name: "CIAffineTransform", parameters: ["inputImage": picture, "inputTransform": AffineTransform(translationByX: 3, byY: 0)])
    equal(turned?.outputImage?.extent, CGRect(x: 3, y: 0, width: 2, height: 1))
    let cropped = picture.applyingFilter("CICrop", parameters: ["inputRectangle": CIVector(x: 1, y: 0, z: 1, w: 1)])
    equal(cropped.extent, CGRect(x: 1, y: 0, width: 1, height: 1))
    expect(picture.applyingGaussianBlur(sigma: 1).extent.contains(row))
}

func customFilterTests() {
    let filter = CIFilter(name: "CoreImageTestsCrop") as! CropFilter
    equal(filter.inputKeys, ["inputImage", "inputAmount"])
    equal(filter.inputAmount, 3)
    filter.inputImage = solid(.red, square)
    equal(filter.outputImage?.extent, CGRect(x: 0, y: 0, width: 3, height: 1))
    let amount = filter.attributes["inputAmount"] as! [String: Any]
    equal(amount[kCIAttributeClass] as? String, "NSNumber")
    equal(amount[kCIAttributeDisplayName] as? String, "Amount")
    equal(amount[kCIAttributeMin] as? Int, 0)
    equal(filter.attributes[kCIAttributeFilterDisplayName] as? String, "Crops")
    equal(filter.attributes[kCIAttributeFilterName] as? String, "CoreImageTestsCrop")
}

func registryTests() {
    let all = CIFilter.filterNames(inCategories: nil)
    expect(all.contains("CIGaussianBlur") && all == all.sorted { $0.caseInsensitiveCompare($1) == .orderedAscending })
    equal(CIFilter.filterNames(inCategories: []).count, all.count)
    let blurs = CIFilter.filterNames(inCategory: kCICategoryBlur)
    expect(blurs.contains("CIGaussianBlur") && !blurs.contains("CIColorInvert"))
    equal(CIFilter.localizedName(forCategory: kCICategoryColorEffect), "Color Effect")
    equal(CIFilter.localizedName(forCategory: "zork"), "zork")
    equal(CIFilter.localizedName(forFilterName: "CIGaussianBlur"), "Gaussian Blur")
    expect(CIFilter.localizedName(forFilterName: "zork") == nil && CIFilter.localizedReferenceDocumentation(forFilterName: "zork") == nil)
    CIFilter.registerName("CoreImageTestsRegistered", constructor: Maker(), classAttributes: [kCIAttributeFilterCategories: ["CoreImageTests"]])
    equal(CIFilter(name: "CoreImageTestsRegistered")?.name, "CIColorInvert")
    equal(CIFilter.filterNames(inCategory: "CoreImageTests"), ["CoreImageTestsRegistered"])

    let filters = [CIFilter(name: "CIExposureAdjust", parameters: ["inputEV": 0.5])!, CIFilter(name: "CIColorControls")!]
    let data = CIFilter.serializedXMP(from: filters, inputImageExtent: square)!
    expect(String(decoding: data, as: UTF8.self).contains("<rdf:li>CIExposureAdjust,EV=0.5</rdf:li>"))
    // Swift would look its element class up by name, and may find another library's.
    let read = CIFilter.filterArray(fromSerializedXMP: data, inputImageExtent: square, error: nil) as NSArray
    equal(read.value(forKey: "name") as? [String], ["CIExposureAdjust"])
    equal(read.value(forKey: "inputEV") as? [Double], [0.5])
    equal(CIFilter.filterArray(fromSerializedXMP: Data([1]), inputImageExtent: square, error: nil).count, 0)
}

func generatorTests() {
    let generator = CIFilterGenerator()
    let invert = CIFilter(name: "CIColorInvert")!, blur = CIFilter(name: "CIGaussianBlur")!
    generator.connect(invert, withKey: "outputImage", to: blur, withKey: "inputImage")
    generator.exportKey("inputImage", from: invert, withName: nil)
    generator.exportKey("inputRadius", from: blur, withName: "inputBlur")
    generator.exportKey("outputImage", from: blur, withName: nil)
    equal(Set(generator.exportedKeys.keys.map { "\($0)" }), ["inputImage", "inputBlur", "outputImage"])
    let filter = generator.filter()
    equal(filter.inputKeys.sorted(), ["inputBlur", "inputImage"])
    equal(filter.outputKeys, ["outputImage"])
    equal(filter.value(forKey: "inputBlur") as? Int, 10)
    filter.setValue(0, forKey: "inputBlur")
    filter.setValue(image([0.2, 0.5, 0.8, 1], width: 1), forKey: "inputImage")
    close(pixels(filter.outputImage, CGRect(x: 0, y: 0, width: 1, height: 1)), [0.8, 0.5, 0.2, 1])
    // The filter has its own copies.
    expect(invert.value(forKey: "inputImage") == nil)
    generator.removeExportedKey("inputBlur")
    equal(generator.exportedKeys.count, 2)
}
