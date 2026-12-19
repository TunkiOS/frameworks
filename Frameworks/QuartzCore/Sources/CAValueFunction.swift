import Foundation
import QuartzCorePrivate

@objc @implementation
extension CAValueFunction {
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
    class func function(withName name: CAValueFunctionName) -> CAValueFunction? {
        CAValueFunction(name: name)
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
