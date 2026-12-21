import Foundation

@objc @implementation
extension NSAttributeDescription {
    @nonobjc final private var storedType: NSAttributeType = .undefinedAttributeType
    @nonobjc final private var explicitClassName: String?
    @nonobjc final private var storedDefaultValue: Any?
    @nonobjc final private var storedTransformerName: String?
    @nonobjc final private var storedExternalStorage = false
    @nonobjc final private var storedPreservesInHistory = false
    @nonobjc final private var storedCloudEncryption = false

    /// The kind of value the attribute holds; undefined for a new attribute. Setting it drops a
    /// value class name set earlier.
    @objc(attributeType)
    var attributeType: NSAttributeType {
        get { storedType }
        set {
            storedType = newValue
            explicitClassName = nil
        }
    }

    // QUIRK: until it is set, the value class name follows the attribute type: nil for a new
    // attribute, NSString once the type is string, and so on. Observed on macOS 27 by reading
    // attributeValueClassName of a new NSAttributeDescription before and after setting its type;
    // pinned by the "descriptions" block of Tests/main.swift.
    /// The name of the class of the attribute's values.
    @objc(attributeValueClassName)
    var attributeValueClassName: String? {
        get { explicitClassName ?? NSAttributeDescription.valueClassName(for: storedType) }
        set { explicitClassName = newValue }
    }

    /// The value a new object starts with.
    @objc(defaultValue)
    var defaultValue: Any? {
        get { storedDefaultValue }
        set { storedDefaultValue = newValue }
    }

    /// The name of the value transformer used for a transformable attribute.
    @objc(valueTransformerName)
    var valueTransformerName: String? {
        get { storedTransformerName }
        set { storedTransformerName = newValue }
    }

    /// Whether large binary values may be kept outside the store file.
    @objc(allowsExternalBinaryDataStorage)
    var allowsExternalBinaryDataStorage: Bool {
        get { storedExternalStorage }
        set { storedExternalStorage = newValue }
    }

    /// Whether persistent history keeps the value when the object is deleted.
    @objc(preservesValueInHistoryOnDeletion)
    var preservesValueInHistoryOnDeletion: Bool {
        get { storedPreservesInHistory }
        set { storedPreservesInHistory = newValue }
    }

    /// Whether the value is encrypted when mirrored to CloudKit.
    @objc(allowsCloudEncryption)
    var allowsCloudEncryption: Bool {
        get { storedCloudEncryption }
        set { storedCloudEncryption = newValue }
    }
}

extension NSAttributeDescription {
    /// The value class of each attribute type, or nil for types without a fixed class.
    @nonobjc static func valueClassName(for type: NSAttributeType) -> String? {
        switch type {
        case .integer16AttributeType, .integer32AttributeType, .integer64AttributeType,
             .doubleAttributeType, .floatAttributeType, .booleanAttributeType:
            return "NSNumber"
        case .decimalAttributeType: return "NSDecimalNumber"
        case .stringAttributeType: return "NSString"
        case .dateAttributeType: return "NSDate"
        case .binaryDataAttributeType: return "NSData"
        case .UUIDAttributeType: return "NSUUID"
        case .URIAttributeType: return "NSURL"
        case .objectIDAttributeType: return "NSManagedObjectID"
        default: return nil
        }
    }

    /// Gives another attribute this one's settings.
    @nonobjc final func copyAttributeSettings(to target: NSAttributeDescription) {
        target.storedType = storedType
        target.explicitClassName = explicitClassName
        target.storedDefaultValue = storedDefaultValue
        target.storedTransformerName = storedTransformerName
        target.storedExternalStorage = storedExternalStorage
        target.storedPreservesInHistory = storedPreservesInHistory
        target.storedCloudEncryption = storedCloudEncryption
    }
}
