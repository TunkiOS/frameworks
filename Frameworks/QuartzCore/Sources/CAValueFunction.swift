import Foundation
import ObjectiveC
import QuartzCorePrivate

@objc @implementation
extension CAValueFunction {
    // Declared first so they sit at the offsets Constants.m exports for the header's two protected ivars.
    @nonobjc final fileprivate var _string: NSString?
    @nonobjc final fileprivate var _impl: UnsafeMutableRawPointer?
    @nonobjc private let storedName = NameBox()

    /// Makes a function with no name, which gives the identity.
    @objc override init() { super.init() }

    /// Makes the function with a name; nil for a name that is none of the constants.
    @objc(initWithName:)
    convenience init?(name: CAValueFunctionName) {
        guard ValueFunction.names.contains(name.rawValue) else { return nil }
        self.init()
        storedName.value = name.rawValue
    }

    /// The function with a name; nil for a name that is none of the constants.
    @objc(functionWithName:)
    class func function(withName name: CAValueFunctionName) -> Self? {
        let selector = sel_registerName("initWithName:")
        typealias Initialize = @convention(c) (UnsafeRawPointer, Selector, NSString) -> UnsafeRawPointer?
        let initialize = unsafeBitCast(class_getMethodImplementation(self, selector)!, to: Initialize.self)
        let raw = allocateForFactory(self)
        return initialize(raw, selector, name.rawValue as NSString).map { Unmanaged<Self>.fromOpaque($0).takeRetainedValue() }
    }

    /// Archiving is secure.
    @objc class var supportsSecureCoding: Bool { true }

    /// Archives the name.
    @objc(encodeWithCoder:) func encode(with coder: NSCoder) { coder.encode(storedName.value, forKey: "name") }

    /// Makes the function from an archive; nil when the name is none of the constants.
    @objc(initWithCoder:) public required convenience init?(coder: NSCoder) {
        guard let name = coder.decodeObject(of: NSString.self, forKey: "name") as String? else { return nil }
        self.init(name: CAValueFunctionName(rawValue: name))
    }

    /// The name the function was made with.
    @objc var name: CAValueFunctionName { CAValueFunctionName(rawValue: storedName.value) }

    /// The transform the function makes of numbers, as 16 numbers row by row.
    @objc(_compatTransformEntriesForValues:)
    func _compatTransformEntries(forValues values: [NSNumber]) -> [NSNumber] {
        ValueFunction.transformEntries(named: storedName.value, values: values.map { $0.doubleValue }).map { NSNumber(value: $0) }
    }
}

/// A name in an object of its own.
final class NameBox { var value = "" }
