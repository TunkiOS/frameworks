import CoreImage
import Foundation

// These tests also hold for the framework of macOS 27, where the values were recorded.

/// Contexts that mix the numbers as they are, and light.
let raw = CIContext(options: [.workingColorSpace: NSNull(), .useSoftwareRenderer: true, .workingFormat: CIFormat.RGBAf])
let managed = CIContext(options: [.useSoftwareRenderer: true, .workingFormat: CIFormat.RGBAf])
let sRGB = CGColorSpace(name: CGColorSpace.sRGB)!

/// An image of float RGBA rows, the top one first.
func image(_ values: [Float], width: Int, height: Int = 1, colorSpace: CGColorSpace? = nil) -> CIImage {
    CIImage(bitmapData: values.withUnsafeBytes { Data($0) }, bytesPerRow: width * 16, size: CGSize(width: width, height: height), format: .RGBAf, colorSpace: colorSpace)
}

/// The pixels of a rectangle, the top row first.
func pixels(_ image: CIImage?, _ rect: CGRect, in context: CIContext = raw, colorSpace: CGColorSpace? = nil) -> [Float] {
    var out = [Float](repeating: 0, count: Int(rect.width * rect.height) * 4)
    if let image { context.render(image, toBitmap: &out, rowBytes: Int(rect.width) * 16, bounds: rect, format: .RGBAf, colorSpace: colorSpace) }
    return out
}

/// The red of each pixel.
func reds(_ image: CIImage?, _ rect: CGRect, in context: CIContext = raw) -> [Float] {
    let all = pixels(image, rect, in: context)
    return stride(from: 0, to: all.count, by: 4).map { all[$0] }
}

var failures = 0

/// Notes a failure, and goes on.
func expect(_ passed: Bool, _ message: @autoclosure () -> String = "", file: String = #fileID, line: Int = #line) {
    if !passed { failures += 1; print("\(file):\(line): \(message())") }
}

func close(_ a: [Float], _ b: [Float], _ tolerance: Float = 0.003, file: String = #fileID, line: Int = #line) {
    expect(a.count == b.count && zip(a, b).allSatisfy { abs($0 - $1) <= tolerance }, "\(a) is not \(b)", file: file, line: line)
}

func equal<T: Equatable>(_ a: T, _ b: T, file: String = #fileID, line: Int = #line) { expect(a == b, "\(a) is not \(b)", file: file, line: line) }

/// A row of pixels whose reds are 0.1, 0.2 and so on from the top left.
func numbered(width: Int, height: Int) -> CIImage {
    image((1...width * height).flatMap { [Float($0) / 10, 0, 0, 1] }, width: width, height: height)
}

func solid(_ color: CIColor, _ rect: CGRect) -> CIImage { CIImage(color: color).cropped(to: rect) }

/// An archive's copy, read as this program's class: another library may have one of the same name.
func archived<T: NSObject & NSSecureCoding>(_ object: T) -> T? {
    guard let data = try? NSKeyedArchiver.archivedData(withRootObject: object, requiringSecureCoding: true),
          let reader = try? NSKeyedUnarchiver(forReadingFrom: data) else { return nil }
    for type in [CIVector.self, CIColor.self, CIImage.self, CIFilter.self, CIQRCodeDescriptor.self, CIAztecCodeDescriptor.self, CIFilterGenerator.self] as [AnyClass] {
        reader.setClass(type, forClassName: NSStringFromClass(type))
    }
    return reader.decodeObject(of: T.self, forKey: NSKeyedArchiveRootObjectKey)
}
