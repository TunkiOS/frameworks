import Foundation

@objc @implementation
extension NSDerivedAttributeDescription {
    @nonobjc final private var storedExpression: NSExpression?

    @objc(derivationExpression)
    var derivationExpression: NSExpression? {
        get { storedExpression }
        set { storedExpression = newValue }
    }
}
