import Foundation
import CoreDataPrivate

@objc @implementation
extension NSPropertyMapping {
    @nonobjc final private var storedName: String?
    @nonobjc final private var storedExpression: NSExpression?
    @nonobjc final private var storedUserInfo: [AnyHashable: Any]?

    /// The name of the destination property the mapping sets.
    @objc(name)
    var name: String? {
        get { storedName }
        set { storedName = newValue }
    }

    /// The expression whose value the destination property is given; evaluated with the migration's
    /// variables ($source, $manager, $entityMapping, $propertyMapping, $entityPolicy).
    @objc(valueExpression)
    var valueExpression: NSExpression? {
        get { storedExpression }
        set { storedExpression = newValue }
    }

    /// Information a program keeps with the mapping.
    @objc(userInfo)
    var userInfo: [AnyHashable : Any]? {
        get { storedUserInfo }
        set { storedUserInfo = newValue }
    }
}

extension NSPropertyMapping {
    /// Archives the mapping under the keys the system framework's mapping models use.
    @objc(encodeWithCoder:)
    func encode(with coder: NSCoder) {
        coder.encodeObject(storedName, forKey: .destinationPropertyName)
        coder.encodeObject(storedExpression, forKey: .valueExpression)
        coder.encodeObject(storedUserInfo.map { $0 as NSDictionary }, forKey: .userInfo)
    }

    /// Reads a mapping archived by -encodeWithCoder: or found in a compiled mapping model.
    @objc(initWithCoder:)
    convenience init?(coder: NSCoder) {
        self.init()
        storedName = coder.decodeString(.destinationPropertyName)
        storedExpression = coder.decodeExpression(.valueExpression)
        storedUserInfo = coder.decodePropertyList(.userInfo) as? [AnyHashable: Any]
    }
}
