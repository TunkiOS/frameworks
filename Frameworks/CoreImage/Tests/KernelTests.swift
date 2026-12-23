import CoreImage
import Foundation

/// The kernels, with what they make of the three pixels below and where, for a 3 by 3 image over one moved by (2, 1).
private let kernels: [(CIBlendKernel, String, [Float], CGRect)] = {
    let both = CGRect(x: 0, y: 0, width: 5, height: 4), common = CGRect(x: 2, y: 1, width: 1, height: 2)
    let front = CGRect(x: 0, y: 0, width: 3, height: 3), back = CGRect(x: 2, y: 1, width: 3, height: 3)
    return [
        (.componentAdd, "_add", [0.8, 0.8, 0.9, 2, 0.7, 0.6, 0.9, 1.5, 1, 1.1, 0.5, 1.5], both),
        (.componentMultiply, "_multiply", [0.12, 0.15, 0.08, 1, 0.1, 0.05, 0.2, 0.5, 0.09, 0.18, 0.06, 0.5], common),
        (.componentMin, "_min", [0.2, 0.3, 0.1, 1, 0.2, 0.1, 0.4, 0.5, 0.1, 0.2, 0.2, 0.5], common),
        (.componentMax, "_max", [0.6, 0.5, 0.8, 1, 0.5, 0.5, 0.5, 1, 0.9, 0.9, 0.3, 1], both),
        (.clear, "_clear", [0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0], both),
        (.source, "_src", [0.6, 0.3, 0.1, 1, 0.2, 0.1, 0.4, 0.5, 0.9, 0.9, 0.2, 1], both),
        (.destination, "_dst", [0.2, 0.5, 0.8, 1, 0.5, 0.5, 0.5, 1, 0.1, 0.2, 0.3, 0.5], back),
        (.sourceOver, "_srcOver", [0.6, 0.3, 0.1, 1, 0.45, 0.35, 0.65, 1, 0.9, 0.9, 0.2, 1], both),
        (.destinationOver, "_dstOver", [0.2, 0.5, 0.8, 1, 0.5, 0.5, 0.5, 1, 0.55, 0.65, 0.4, 1], both),
        (.sourceIn, "_srcIn", [0.6, 0.3, 0.1, 1, 0.2, 0.1, 0.4, 0.5, 0.45, 0.45, 0.1, 0.5], common),
        (.destinationIn, "_dstIn", [0.2, 0.5, 0.8, 1, 0.25, 0.25, 0.25, 0.5, 0.1, 0.2, 0.3, 0.5], common),
        (.sourceOut, "_srcOut", [0, 0, 0, 0, 0, 0, 0, 0, 0.45, 0.45, 0.1, 0.5], front),
        (.destinationOut, "_dstOut", [0, 0, 0, 0, 0.25, 0.25, 0.25, 0.5, 0, 0, 0, 0], back),
        (.sourceAtop, "_srcAtop", [0.6, 0.3, 0.1, 1, 0.45, 0.35, 0.65, 1, 0.45, 0.45, 0.1, 0.5], back),
        (.destinationAtop, "_dstAtop", [0.2, 0.5, 0.8, 1, 0.25, 0.25, 0.25, 0.5, 0.55, 0.65, 0.4, 1], front),
        (.exclusiveOr, "_exclusiveOr", [0, 0, 0, 0, 0.25, 0.25, 0.25, 0.5, 0.45, 0.45, 0.1, 0.5], both),
        (.multiply, "_multiplyBlendMode", [0.12, 0.15, 0.08, 1, 0.35, 0.3, 0.45, 1, 0.54, 0.63, 0.16, 1], both),
        (.softLight, "_softLightBlendMode", [0.2496, 0.4, 0.672, 1, 0.475, 0.425, 0.5621, 1, 0.6492, 0.743, 0.328, 1], both),
        (.hue, "_hueBlendMode", [0.7214, 0.3614, 0.1214, 1, 0.5, 0.5, 0.5, 1, 0.653, 0.653, 0.103, 1], both),
        (.saturation, "_saturationBlendMode", [0.2405, 0.4905, 0.7405, 1, 0.5, 0.5, 0.5, 1, 0.4893, 0.6643, 0.4893, 1], both),
        (.luminosity, "_luminosityBlendMode", [0.125, 0.425, 0.725, 1, 0.413, 0.413, 0.413, 1, 0.8013, 0.8756, 0.6, 1], both),
        (.hardMix, "_hardMixBlendMode", [0, 0, 0, 1, 0.25, 0.25, 0.75, 1, 0.95, 0.95, 0.1, 1], both),
        (.darkerColor, "_darkerColorBlendMode", [0.6, 0.3, 0.1, 1, 0.45, 0.35, 0.65, 1, 0.55, 0.65, 0.4, 1], both),
        (.lighterColor, "_lighterColorBlendMode", [0.2, 0.5, 0.8, 1, 0.5, 0.5, 0.5, 1, 0.9, 0.9, 0.2, 1], both),
    ]
}()

func kernelTests() {
    let front = image([0.6, 0.3, 0.1, 1, 0.2, 0.1, 0.4, 0.5, 0.9, 0.9, 0.2, 1], width: 3)
    let back = image([0.2, 0.5, 0.8, 1, 0.5, 0.5, 0.5, 1, 0.1, 0.2, 0.3, 0.5], width: 3)
    let square = solid(.red, CGRect(x: 0, y: 0, width: 3, height: 3))
    for (kernel, name, values, extent) in kernels {
        equal(kernel.name, name)
        close(pixels(kernel.apply(foreground: front, background: back), front.extent), values)
        equal(kernel.apply(foreground: square, background: square.transformed(by: CGAffineTransform(translationX: 2, y: 1)))?.extent, extent)
    }
    expect(CIKernel(source: "garbage") == nil)
    equal(CIKernel.kernelNames(fromMetalLibraryData: Data()).count, 0)

    let sampler = CISampler(image: front)
    equal(sampler.extent, front.extent)
    equal(sampler.definition.extent, front.extent)
    expect(CISampler(image: front, options: [kCISamplerWrapMode: kCISamplerWrapClamp]).extent.width > 1e300)
}

/// Writes a pixel's column and row, and the red of its input.
final class Columns: CIImageProcessorKernel {
    override class var outputFormat: CIFormat { .RGBAf }
    override class func formatForInput(at input: Int32) -> CIFormat { .RGBAf }
    override class func process(with inputs: [CIImageProcessorInput]?, arguments: [String: Any]?, output: CIImageProcessorOutput) throws {
        let input = inputs![0]
        equal(input.region, output.region)
        equal(arguments?["scale"] as? Int, 2)
        for y in 0..<Int(output.region.height) {
            for x in 0..<Int(output.region.width) {
                let to = (output.baseAddress + y * output.bytesPerRow + x * 16).assumingMemoryBound(to: Float.self)
                let from = (input.baseAddress + y * input.bytesPerRow + x * 16).assumingMemoryBound(to: Float.self)
                (to[0], to[1], to[2], to[3]) = (Float(x) / 10, Float(y) / 10, from[0], 1)
            }
        }
    }
}

final class Failing: CIImageProcessorKernel {
    struct Failure: Error {}
    override class func process(with inputs: [CIImageProcessorInput]?, arguments: [String: Any]?, output: CIImageProcessorOutput) throws { throw Failure() }
}

final class Provider: NSObject {
    override func provideImageData(_ data: UnsafeMutableRawPointer, bytesPerRow: Int, origin x: Int, _ y: Int, size width: Int, _ height: Int, userInfo: Any?) {
        equal(userInfo as? String, "info")
        for v in 0..<height {
            for u in 0..<width {
                let to = (data + v * bytesPerRow + u * 16).assumingMemoryBound(to: Float.self)
                (to[0], to[1], to[2], to[3]) = (Float(u + x) / 10, Float(v + y) / 10, 0, 1)
            }
        }
    }
}

func processorTests() {
    let area = CGRect(x: 0, y: 0, width: 2, height: 2)
    let made = try! Columns.apply(withExtent: area, inputs: [numbered(width: 2, height: 2)], arguments: ["scale": 2])
    close(pixels(made, area), [0, 0, 0.1, 1, 0.1, 0, 0.2, 1, 0, 0.1, 0.3, 1, 0.1, 0.1, 0.4, 1])
    // One that fails is found out when it is rendered, and is clear.
    let failed = try! Failing.apply(withExtent: area, inputs: [made], arguments: nil)
    close(pixels(failed, area), [Float](repeating: 0, count: 16))
    equal(Failing.outputFormat.rawValue, 0)
    equal(Failing.roi(forInput: 0, arguments: nil, outputRect: area), area)

    let provided = CIImage(imageProvider: Provider(), size: 2, 2, format: .RGBAf, colorSpace: nil, options: [.providerUserInfo: "info"])
    close(pixels(provided, area), [0, 0, 0, 1, 0.1, 0, 0, 1, 0, 0.1, 0, 1, 0.1, 0.1, 0, 1])
}

func destinationTests() {
    let one = CGRect(x: 0, y: 0, width: 1, height: 1), half = solid(CIColor(red: 1, green: 0.5, blue: 0, alpha: 0.5), one)
    func near(_ a: [UInt8], _ b: [Int], file: String = #fileID, line: Int = #line) { expect(zip(a, b).allSatisfy { abs(Int($0) - $1) <= 1 }, "\(a) is not \(b)", file: file, line: line) }
    var bytes = [UInt8](repeating: 0, count: 4)
    bytes.withUnsafeMutableBytes { memory in
        let destination = CIRenderDestination(bitmapData: memory.baseAddress!, width: 1, height: 1, bytesPerRow: 4, format: .RGBA8)
        equal(destination.alphaMode, .premultiplied)
        expect(destination.isFlipped && destination.isClamped && destination.colorSpace != nil)
        for (mode, expected) in [(CIRenderDestinationAlphaMode.none, [128, 64, 0, 255]), (.premultiplied, [128, 64, 0, 128]), (.unpremultiplied, [255, 128, 0, 128])] {
            destination.alphaMode = mode
            _ = try! managed.startTask(toRender: half, to: destination).waitUntilCompleted()
            near(Array(memory), expected)
        }
        destination.alphaMode = .premultiplied
        memory.copyBytes(from: [0, 0, 255, 255])
        destination.blendKernel = .sourceOver
        destination.blendsInDestinationColorSpace = true
        _ = try! managed.startTask(toRender: half, to: destination).waitUntilCompleted()
        near(Array(memory), [128, 64, 127, 255])
    }
    var picture = [UInt8](repeating: 5, count: 64)
    let numbers = image((1...16).flatMap { [Float($0) * 10 / 255, 0, 0, 1] }, width: 4, height: 4)
    picture.withUnsafeMutableBytes { memory in
        func reds() -> [UInt8] { (0..<16).map { memory[$0 * 4] } }
        let destination = CIRenderDestination(bitmapData: memory.baseAddress!, width: 4, height: 4, bytesPerRow: 16, format: .RGBA8)
        destination.colorSpace = nil
        // An image keeps its place, and what it doesn't cover is left.
        _ = try! raw.startTask(toRender: numbers.transformed(by: CGAffineTransform(translationX: 1, y: 1)), to: destination).waitUntilCompleted()
        equal(reds(), [5, 50, 60, 70, 5, 90, 100, 110, 5, 130, 140, 150, 5, 5, 5, 5])
        memory.initializeMemory(as: UInt8.self, repeating: 5)
        _ = try! raw.startTask(toRender: numbers, from: CGRect(x: 1, y: 2, width: 2, height: 2), to: destination, at: CGPoint(x: 0, y: 1)).waitUntilCompleted()
        equal(reds(), [5, 5, 5, 5, 20, 30, 5, 5, 60, 70, 5, 5, 5, 5, 5, 5])
        destination.isFlipped = false
        _ = try! raw.startTask(toRender: numbers, to: destination).waitUntilCompleted()
        equal(Array(reds()[0..<5]), [130, 140, 150, 160, 90])
        _ = try! raw.startTask(toClear: destination).waitUntilCompleted()
        equal(reds(), [UInt8](repeating: 0, count: 16))
    }
}
