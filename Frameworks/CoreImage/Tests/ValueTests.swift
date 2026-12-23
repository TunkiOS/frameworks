import CoreImage
import Foundation

func vectorTests() {
    let vector = CIVector(x: 1, y: 2, z: 3, w: 4)
    equal([vector.x, vector.y, vector.z, vector.w, vector.value(at: 7)], [1, 2, 3, 4, 0])
    equal(vector.count, 4)
    equal(vector.cgRectValue, CGRect(x: 1, y: 2, width: 3, height: 4))
    equal(vector.stringRepresentation, "[1 2 3 4]")
    equal(vector.description, "[1 2 3 4]")
    let long = CIVector(cgAffineTransform: CGAffineTransform(a: 1, b: 2, c: 3, d: 4, tx: 5, ty: 6.5))
    equal(long.count, 6)
    equal(long.value(at: 5), 6.5)
    equal(long.cgAffineTransformValue.tx, 5)
    equal(CIVector(string: "1 2 3").count, 3)
    equal(CIVector(string: "[1 2, 3]").count, 2)
    equal(CIVector(string: "abc").count, 0)
    equal(CIVector(x: 1, y: 2), CIVector(cgPoint: CGPoint(x: 1, y: 2)))
    expect(CIVector(x: 1, y: 2) != CIVector(x: 1))
    equal(CIVector(x: 1, y: 2).hash, CIVector(x: 1, y: 2).hash)
    equal(archived(long), long)
}

func colorTests() {
    let color = CIColor(red: 0.1, green: 0.2, blue: 0.3, alpha: 0.4)
    equal(color.stringRepresentation, "0.1 0.2 0.3 0.4")
    expect(color.description.hasSuffix("(0.1 0.2 0.3 0.4) sRGB>"), color.description)
    equal(color.numberOfComponents, 4)
    equal([color.red, color.alpha], [0.1, 0.4])
    // Components are kept within 0...1.
    equal(CIColor(red: 2, green: -1, blue: 0).stringRepresentation, "1 0 0 1")
    equal(CIColor(red: 0.1, green: 0.2, blue: 0.3), CIColor(red: 0.1, green: 0.2, blue: 0.3, alpha: 1))
    expect(CIColor(red: 0.1, green: 0.2, blue: 0.3, colorSpace: CGColorSpaceCreateDeviceGray()) == nil)
    equal(CIColor(string: "0.5 0.25 1").alpha, 1)
    // Gray keeps its two components, and has a red.
    let gray = CIColor(cgColor: CGColor(colorSpace: CGColorSpace(name: CGColorSpace.genericGrayGamma2_2)!, components: [0.5, 1])!)
    equal(gray.numberOfComponents, 2)
    expect(abs(gray.red - 0.5) < 0.01 && gray.red == gray.blue)
    equal(CIColor.yellow.stringRepresentation, "1 1 0 1")
    equal(CIColor.clear.alpha, 0)
    equal(archived(color)?.stringRepresentation, color.stringRepresentation)
}

func shapeTests() {
    let shape = CIFilterShape(rect: CGRect(x: 1.5, y: 2, width: 3, height: 4))
    equal(shape.extent, CGRect(x: 1, y: 2, width: 4, height: 4))
    expect(shape.description.hasSuffix("extent [1 2 4 4]>"))
    equal(shape.insetBy(x: 1, y: 1).extent, CGRect(x: 2, y: 3, width: 2, height: 2))
    let half = CGAffineTransform(translationX: 0.5, y: 0)
    equal(shape.transform(by: half, interior: true).extent, CGRect(x: 2, y: 2, width: 3, height: 4))
    equal(shape.transform(by: half, interior: false).extent, CGRect(x: 1, y: 2, width: 5, height: 4))
    let other = CIFilterShape(rect: CGRect(x: 3, y: 3, width: 9, height: 1))
    equal(shape.union(with: other).extent, CGRect(x: 1, y: 2, width: 11, height: 4))
    equal(shape.intersect(with: other).extent, CGRect(x: 3, y: 3, width: 2, height: 1))
}

func descriptorTests() {
    let data = Data([1, 2])
    func qr(_ version: Int, _ mask: UInt8 = 1) -> CIQRCodeDescriptor? { CIQRCodeDescriptor(payload: data, symbolVersion: version, maskPattern: mask, errorCorrectionLevel: .levelQ) }
    expect(qr(0) == nil && qr(1) != nil && qr(40) != nil && qr(41) == nil && qr(1, 9) != nil)
    equal(qr(7)?.symbolVersion, 7)
    equal(qr(7)?.errorCorrectionLevel, .levelQ)
    equal(qr(7)?.errorCorrectedPayload, data)
    expect(qr(7) != qr(7))
    func aztec(_ layers: Int, _ words: Int, compact: Bool = true) -> CIAztecCodeDescriptor? {
        CIAztecCodeDescriptor(payload: data, isCompact: compact, layerCount: layers, dataCodewordCount: words)
    }
    expect(aztec(0, 1) == nil && aztec(32, 2048) != nil && aztec(33, 1) == nil && aztec(1, 0) == nil && aztec(1, 2049) == nil)
    func pdf(_ rows: Int, _ columns: Int) -> CIPDF417CodeDescriptor? { CIPDF417CodeDescriptor(payload: data, isCompact: false, rowCount: rows, columnCount: columns) }
    expect(pdf(2, 5) == nil && pdf(3, 1) != nil && pdf(90, 30) != nil && pdf(91, 5) == nil && pdf(5, 0) == nil && pdf(5, 31) == nil)
    equal(CIDataMatrixCodeDescriptor(payload: data, rowCount: 12, columnCount: 14, eccVersion: .v200)?.columnCount, 14)
    let copy = archived(aztec(3, 20)!)
    equal(copy?.layerCount, 3)
    equal(copy?.isCompact, true)
    equal(copy?.errorCorrectedPayload, data)
}

func detectorTests() {
    expect(CIDetector(ofType: "zz", context: nil, options: nil) == nil)
    let detector = CIDetector(ofType: CIDetectorTypeQRCode, context: nil, options: nil)
    equal(detector?.features(in: solid(.white, CGRect(x: 0, y: 0, width: 32, height: 32))).count, 0)
}
