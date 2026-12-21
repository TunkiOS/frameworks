import Foundation
import CoreDataPrivate

@objc @implementation
extension NSExpressionDescription {
    @nonobjc final private var storedExpression: NSExpression?
    @nonobjc final private var storedResultType: NSAttributeType = .undefinedAttributeType

    /// The expression whose value is fetched.
    @objc(expression)
    var expression: NSExpression? {
        get { storedExpression }
        set { storedExpression = newValue }
    }

    /// The type of the expression's value; undefined until set.
    @objc(expressionResultType)
    var expressionResultType: NSAttributeType {
        get { storedResultType }
        set { storedResultType = newValue }
    }
}

extension NSExpressionDescription {
    /// Archives the expression and the type of its value.
    @nonobjc final func encodeExpressionSettings(with coder: NSCoder) {
        coder.encodeObject(storedExpression, forKey: .expression)
        coder.encodeInteger(Int(storedResultType.rawValue), forKey: .expressionResultType)
    }

    /// Reads the settings `encodeExpressionSettings(with:)` archives.
    @nonobjc final func decodeExpressionSettings(from coder: NSCoder) {
        storedExpression = coder.decodeExpression(.expression)
        storedResultType = NSAttributeType(rawValue: UInt(clamping: coder.decodeInteger(.expressionResultType))) ?? .undefinedAttributeType
    }

    /// Gives another expression description this one's settings.
    @nonobjc final func copyExpressionSettings(to target: NSExpressionDescription) {
        target.storedExpression = storedExpression
        target.storedResultType = storedResultType
    }
}
