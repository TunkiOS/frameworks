import Foundation

@objc @implementation
extension NSCompositeAttributeDescription {
    @nonobjc final private var storedElements: [NSAttributeDescription] = []

    @objc(elements)
    var elements: [NSAttributeDescription] {
        get { storedElements }
        set { storedElements = newValue }
    }
}
