import Foundation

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
    /// Gives another expression description this one's settings.
    @nonobjc final func copyExpressionSettings(to target: NSExpressionDescription) {
        target.storedExpression = storedExpression
        target.storedResultType = storedResultType
    }
}
