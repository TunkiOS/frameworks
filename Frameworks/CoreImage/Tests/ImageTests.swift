import CoreImage
import Foundation
import ImageIO
import Metal

private let row = CGRect(x: 0, y: 0, width: 3, height: 1)

func imageTests() {
    equal(CIImage.empty().extent.size, .zero)
    expect(CIImage(color: .red).extent.isInfinite)
    let picture = numbered(width: 3, height: 2)
    equal(picture.extent, CGRect(x: 0, y: 0, width: 3, height: 2))
    expect(picture.cgImage == nil && picture.url == nil && picture.colorSpace == nil)
    expect(picture.description.hasSuffix("extent [0 0 3 2]>"))
    // The first row of memory is the top one.
    close(reds(picture, row), [0.4, 0.5, 0.6])
    close(reds(picture, picture.extent), [0.1, 0.2, 0.3, 0.4, 0.5, 0.6])
    equal(picture.cropped(to: CGRect(x: 1, y: 0, width: 9, height: 1)).extent, CGRect(x: 1, y: 0, width: 2, height: 1))
    let moved = picture.transformed(by: CGAffineTransform(translationX: 2, y: 1))
    equal(moved.extent, CGRect(x: 2, y: 1, width: 3, height: 2))
    close(reds(moved, CGRect(x: 1, y: 1, width: 3, height: 1)), [0, 0.4, 0.5])
    expect(picture.clampedToExtent().extent.isInfinite)
    close(reds(picture.clampedToExtent(), CGRect(x: -2, y: -5, width: 3, height: 1)), [0.4, 0.4, 0.4])
    close(reds(picture.cropped(to: CGRect(x: 0, y: 0, width: 1, height: 1)).composited(over: solid(.white, row)), row), [0.4, 1, 1])
    equal(picture.settingProperties(["a": 1]).properties["a"] as? Int, 1)
    expect(CIImage(data: Data([1, 2, 3])) == nil)
    expect(CIImage(contentsOf: URL(fileURLWithPath: "/nowhere.png")) == nil)
    // QUIRK: the hint, which no header declares, isn't kept.
    moved.setValue(true, forKey: "cacheHint")
    equal(moved.value(forKey: "cacheHint") as? Bool, false)
    let copy = archived(moved)
    equal(copy?.extent, moved.extent)
    // The numbers were taken as light, and are stored as sRGB.
    close(reds(copy, moved.extent), [0.349, 0.485, 0.584, 0.665, 0.735, 0.797], 0.004)
}

func orientationTests() {
    let picture = numbered(width: 3, height: 2)
    let turned = picture.oriented(forExifOrientation: 6)
    equal(turned.extent, CGRect(x: 0, y: 0, width: 2, height: 3))
    close(reds(turned, turned.extent), [0.4, 0.1, 0.5, 0.2, 0.6, 0.3])
    close(reds(picture.oriented(.up), picture.extent), reds(picture, picture.extent))
    close(reds(picture.oriented(.down), picture.extent), [0.6, 0.5, 0.4, 0.3, 0.2, 0.1])
    // An image that isn't at the origin turns as if it were.
    let moved = solid(.red, CGRect(x: 3, y: 5, width: 4, height: 2))
    equal(moved.oriented(forExifOrientation: 2).extent, CGRect(x: -3, y: 5, width: 4, height: 2))
    equal(moved.oriented(forExifOrientation: 6).extent, CGRect(x: 5, y: -3, width: 2, height: 4))
}

func alphaTests() {
    let half = image([0.2, 0.1, 0.4, 0.5], width: 1)
    let one = CGRect(x: 0, y: 0, width: 1, height: 1)
    close(pixels(half.premultiplyingAlpha(), one), [0.1, 0.05, 0.2, 0.5])
    close(pixels(half.unpremultiplyingAlpha(), one), [0.4, 0.2, 0.8, 0.5])
    close(pixels(half.settingAlphaOne(in: one), one), [0.2, 0.1, 0.4, 1])
    let color = image([0.2, 0.5, 0.8, 1], width: 1)
    let lab = CIImage.instancesRespond(to: NSSelectorFromString("imageByConvertingWorkingSpaceToLab")) ? color.convertingWorkingSpaceToLab() : nil
    close(pixels(lab, one), [72.985, -12.423, -28.665, 1], 0.05)
    close(pixels(lab?.convertingLabToWorkingSpace(), one), [0.2, 0.5, 0.8, 1])
    // Without color management there is nothing to match.
    close(pixels(color.matchedToWorkingSpace(from: sRGB), one), [0.2, 0.5, 0.8, 1])
    close(pixels(color.matchedToWorkingSpace(from: sRGB), one, in: managed), [0.0331, 0.2140, 0.6038, 1])
}

func contextTests() {
    let picture = image([0.6, 0.3, 0.1, 1, 0.2, 0.1, 0.4, 0.5], width: 2, colorSpace: sRGB)
    // Numbers of the working space: light, or as they are stored.
    close(pixels(picture, CGRect(x: 0, y: 0, width: 1, height: 1), in: managed), [0.3185, 0.0732, 0.01, 1])
    close(pixels(picture, CGRect(x: 0, y: 0, width: 1, height: 1)), [0.6, 0.3, 0.1, 1])
    close(pixels(picture, CGRect(x: 0, y: 0, width: 2, height: 1), in: managed, colorSpace: sRGB), [0.6, 0.3, 0.1, 1, 0.2, 0.1, 0.4, 0.5])
    equal(CIContext().workingColorSpace?.name, CGColorSpace.extendedLinearSRGB)
    expect(raw.workingColorSpace == nil)
    equal(CIContext().workingFormat, .RGBAh)

    let made = managed.createCGImage(picture, from: CGRect(x: 0.5, y: 0.5, width: 2.2, height: 2.2))
    equal([made?.width, made?.height, made?.bitsPerComponent, made?.bitsPerPixel], [3, 3, 8, 32])
    expect(managed.createCGImage(picture, from: .zero) == nil)
    let half = managed.createCGImage(picture, from: picture.extent, format: .RGBAh, colorSpace: sRGB)
    equal([half?.bitsPerComponent, half?.bitsPerPixel], [16, 64])
    expect(managed.createCGImage(picture, from: picture.extent, format: .R8, colorSpace: sRGB) == nil)
    let read = CIImage(cgImage: made!)
    expect(read.cgImage != nil && read.colorSpace != nil)
    equal(read.extent, CGRect(x: 0, y: 0, width: 3, height: 3))

    // Only the part within the bounds is written, at its own place.
    var buffer: CVPixelBuffer!
    CVPixelBufferCreate(nil, 4, 4, kCVPixelFormatType_32BGRA, nil, &buffer)
    func red() -> [UInt8] {
        CVPixelBufferLockBaseAddress(buffer, .readOnly)
        defer { CVPixelBufferUnlockBaseAddress(buffer, .readOnly) }
        let base = CVPixelBufferGetBaseAddress(buffer)!, rowBytes = CVPixelBufferGetBytesPerRow(buffer)
        return (0..<16).map { base.load(fromByteOffset: $0 / 4 * rowBytes + $0 % 4 * 4 + 2, as: UInt8.self) }
    }
    raw.render(solid(.black, CGRect(x: 0, y: 0, width: 4, height: 4)), to: buffer, bounds: CGRect(x: 0, y: 0, width: 4, height: 4), colorSpace: nil)
    let numbers = image((1...16).flatMap { [Float($0) * 10 / 255, 0, 0, 1] }, width: 4, height: 4)
    raw.render(numbers, to: buffer, bounds: CGRect(x: 1, y: 2, width: 2, height: 2), colorSpace: nil)
    equal(red(), [0, 20, 30, 0, 0, 60, 70, 0, 0, 0, 0, 0, 0, 0, 0, 0])
    close(reds(CIImage(cvPixelBuffer: buffer), CGRect(x: 1, y: 2, width: 2, height: 1)), [60 / 255, 70 / 255])
}

func fileTests() {
    let picture = solid(CIColor(red: 0.8, green: 0.4, blue: 0.2), CGRect(x: 0, y: 0, width: 4, height: 2))
    func check(_ data: Data?, _ tolerance: Float = 0.01, file: String = #fileID, line: Int = #line) {
        let read = data.flatMap { CIImage(data: $0) }
        equal(read?.extent, picture.extent, file: file, line: line)
        expect(read!.properties.isEmpty == false, file: file, line: line)
        close(pixels(read, CGRect(x: 1, y: 1, width: 1, height: 1), in: managed, colorSpace: sRGB), [0.8, 0.4, 0.2, 1], tolerance, file: file, line: line)
    }
    check(managed.pngRepresentation(of: picture, format: .RGBA8, colorSpace: sRGB))
    check(managed.pngRepresentation(of: picture, format: .RGBA16, colorSpace: sRGB))
    check(managed.tiffRepresentation(of: picture, format: .RGBA8, colorSpace: sRGB))
    check(managed.jpegRepresentation(of: picture, colorSpace: sRGB), 0.03)
    expect(managed.pngRepresentation(of: CIImage(color: .red), format: .RGBA8, colorSpace: sRGB) == nil)
    let url = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString + ".png")
    defer { try? FileManager.default.removeItem(at: url) }
    try! managed.writePNGRepresentation(of: picture, to: url, format: .RGBA8, colorSpace: sRGB)
    equal(CIImage(contentsOf: url)?.extent, picture.extent)
}

func textureTests() {
    guard let device = MTLCreateSystemDefaultDevice() else { return }
    let description = MTLTextureDescriptor.texture2DDescriptor(pixelFormat: .rgba32Float, width: 2, height: 2, mipmapped: false)
    description.usage = [.shaderRead, .shaderWrite, .renderTarget]
    description.storageMode = .shared
    guard let texture = device.makeTexture(descriptor: description) else { return }
    let numbers = numbered(width: 2, height: 2), region = MTLRegionMake2D(0, 0, 2, 2)
    pixels(numbers, numbers.extent).withUnsafeBytes { texture.replace(region: region, mipmapLevel: 0, withBytes: $0.baseAddress!, bytesPerRow: 32) }
    // The texture's first row is the image's bottom one.
    close(reds(CIImage(mtlTexture: texture, options: [.colorSpace: NSNull()]), numbers.extent), [0.3, 0.4, 0.1, 0.2])
    let context = CIContext(mtlDevice: device, options: [.workingColorSpace: NSNull()])
    let commands = device.makeCommandQueue()!.makeCommandBuffer()!
    context.render(numbers, to: texture, commandBuffer: commands, bounds: numbers.extent, colorSpace: sRGB)
    commands.commit()
    commands.waitUntilCompleted()
    var out = [Float](repeating: 0, count: 16)
    texture.getBytes(&out, bytesPerRow: 32, from: region, mipmapLevel: 0)
    close([out[0], out[4], out[8], out[12]], [0.3, 0.4, 0.1, 0.2])
}

func accumulatorTests() {
    let accumulator = CIImageAccumulator(extent: row, format: .RGBAf)!
    equal(accumulator.extent, row)
    equal(accumulator.format, .RGBAf)
    close(reds(accumulator.image(), row), [0, 0, 0])
    accumulator.setImage(solid(.red, row))
    accumulator.setImage(solid(.black, row), dirtyRect: CGRect(x: 1, y: 0, width: 1, height: 1))
    close(reds(accumulator.image(), row), [1, 0, 1])
    // Its own image, changed, can be put back.
    accumulator.setImage(accumulator.image().transformed(by: CGAffineTransform(translationX: 1, y: 0)))
    close(reds(accumulator.image(), row), [0, 1, 0])
    accumulator.clear()
    close(pixels(accumulator.image(), row), [Float](repeating: 0, count: 12))
    expect(CIImageAccumulator(extent: .zero, format: .RGBAf) == nil)
}
