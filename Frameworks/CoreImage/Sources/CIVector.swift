import CoreGraphics
import CoreImagePrivate
import Foundation

@objc @implementation
extension CIVector {
    @nonobjc private var storage: [CGFloat] = []

    /// Makes a vector of the first `count` numbers at `values`.
    @objc(initWithValues:count:)
    init(values: UnsafePointer<CGFloat>, count: Int) {
        super.init()
        storage = count > 0 ? Array(UnsafeBufferPointer(start: values, count: count)) : []
    }

    /// Makes a vector of one number.
    @objc(initWithX:) convenience init(x: CGFloat) { self.init(array: [x]) }
    /// Makes a vector of two numbers.
    @objc(initWithX:Y:) convenience init(x: CGFloat, y: CGFloat) { self.init(array: [x, y]) }
    /// Makes a vector of three numbers.
    @objc(initWithX:Y:Z:) convenience init(x: CGFloat, y: CGFloat, z: CGFloat) { self.init(array: [x, y, z]) }
    /// Makes a vector of four numbers.
    @objc(initWithX:Y:Z:W:) convenience init(x: CGFloat, y: CGFloat, z: CGFloat, w: CGFloat) { self.init(array: [x, y, z, w]) }
    /// Makes a vector of two numbers from a point.
    @objc(initWithCGPoint:) convenience init(cgPoint p: CGPoint) { self.init(array: [p.x, p.y]) }
    /// Makes a vector of four numbers from a rectangle.
    @objc(initWithCGRect:) convenience init(cgRect r: CGRect) { self.init(array: TextValues.values(of: r)) }
    /// Makes a vector of six numbers from an affine transform.
    @objc(initWithCGAffineTransform:) convenience init(cgAffineTransform t: CGAffineTransform) { self.init(array: TextValues.values(of: t)) }
    /// Makes a vector from text such as "[1 2 3]".
    @objc(initWithString:) convenience init(string representation: String) { self.init(array: TextValues.numbers(in: representation)) }

    /// Makes a vector of a list of numbers.
    @nonobjc convenience init(array: [CGFloat]) {
        self.init(values: array, count: array.count)
    }

    @objc(vectorWithValues:count:) class func vector(values: UnsafePointer<CGFloat>, count: Int) -> Self { self.init(values: values, count: count) }
    @objc(vectorWithX:) class func vector(x: CGFloat) -> Self { self.init(x: x) }
    @objc(vectorWithX:Y:) class func vector(x: CGFloat, y: CGFloat) -> Self { self.init(x: x, y: y) }
    @objc(vectorWithX:Y:Z:) class func vector(x: CGFloat, y: CGFloat, z: CGFloat) -> Self { self.init(x: x, y: y, z: z) }
    @objc(vectorWithX:Y:Z:W:) class func vector(x: CGFloat, y: CGFloat, z: CGFloat, w: CGFloat) -> Self { self.init(x: x, y: y, z: z, w: w) }
    @objc(vectorWithCGPoint:) class func vector(cgPoint p: CGPoint) -> Self { self.init(cgPoint: p) }
    @objc(vectorWithCGRect:) class func vector(cgRect r: CGRect) -> Self { self.init(cgRect: r) }
    @objc(vectorWithCGAffineTransform:) class func vector(cgAffineTransform t: CGAffineTransform) -> Self { self.init(cgAffineTransform: t) }
    @objc(vectorWithString:) class func vector(string: String) -> Self { self.init(string: string) }

    /// The numbers, for the code of this framework.
    @nonobjc final var numbers: [CGFloat] { storage }

    /// The number at an index; 0 for an index past the end.
    @objc(valueAtIndex:) func value(at index: Int) -> CGFloat { index >= 0 && index < storage.count ? storage[index] : 0 }
    /// How many numbers the vector holds.
    @objc var count: Int { storage.count }
    /// The first number, or 0.
    @objc(X) var x: CGFloat { value(at: 0) }
    /// The second number, or 0.
    @objc(Y) var y: CGFloat { value(at: 1) }
    /// The third number, or 0.
    @objc(Z) var z: CGFloat { value(at: 2) }
    /// The fourth number, or 0.
    @objc(W) var w: CGFloat { value(at: 3) }
    /// The first two numbers as a point.
    @objc(CGPointValue) var cgPointValue: CGPoint { CGPoint(x: value(at: 0), y: value(at: 1)) }
    /// The first four numbers as a rectangle.
    @objc(CGRectValue) var cgRectValue: CGRect { CGRect(x: value(at: 0), y: value(at: 1), width: value(at: 2), height: value(at: 3)) }
    /// The first six numbers as an affine transform.
    @objc(CGAffineTransformValue) var cgAffineTransformValue: CGAffineTransform {
        CGAffineTransform(a: value(at: 0), b: value(at: 1), c: value(at: 2), d: value(at: 3), tx: value(at: 4), ty: value(at: 5))
    }

    /// The numbers as text in brackets.
    @objc var stringRepresentation: String { "[" + storage.map(TextValues.format).joined(separator: " ") + "]" }

    /// Vectors are immutable, so a copy is the vector itself.
    @objc(copyWithZone:) func copy(with zone: NSZone?) -> Any { self }

    /// Archiving is secure.
    @objc class var supportsSecureCoding: Bool { true }

    /// Archives the numbers.
    @objc(encodeWithCoder:) func encode(with coder: NSCoder) {
        coder.encode(storage.map { NSNumber(value: Double($0)) } as NSArray, forKey: "CIVectorValues")
    }

    /// Makes the vector from an archive; nil when it holds no list of numbers.
    @objc(initWithCoder:) public required convenience init?(coder: NSCoder) {
        guard let values = coder.decodeObject(of: [NSArray.self, NSNumber.self], forKey: "CIVectorValues") as? [NSNumber] else { return nil }
        self.init(array: values.map { CGFloat($0.doubleValue) })
    }

    /// Whether another vector holds the same numbers.
    @objc(isEqual:) public override func isEqual(_ object: Any?) -> Bool {
        guard let other = object as? CIVector else { return false }
        return other === self || other.numbers == storage
    }

    /// A hash of the numbers.
    @objc public override var hash: Int { storage.reduce(into: Hasher()) { $0.combine($1) }.finalize() }

    /// The text form, for logs.
    @objc public override var description: String { stringRepresentation }
}
