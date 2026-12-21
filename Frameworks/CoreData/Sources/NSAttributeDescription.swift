import Foundation
import CoreDataPrivate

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
        ArchiveLayout.valueClassName(forAttributeType: type.rawValue)
    }

    /// Archives the attribute's settings, and those of a derived or composite attribute.
    @nonobjc final func encodeAttributeSettings(with coder: NSCoder) {
        coder.encodeInteger(Int(storedType.rawValue), forKey: .attributeType)
        coder.encodeObject(attributeValueClassName, forKey: .attributeValueClassName)
        coder.encodeObject(storedDefaultValue, forKey: .defaultValue)
        coder.encodeObject(storedTransformerName, forKey: .valueTransformerName)
        coder.encodeFlag(storedExternalStorage, forKey: .allowsExternalBinaryDataStorage)
        coder.encodeFlag(storedPreservesInHistory, forKey: .preservesValueInHistoryOnDeletion)
        coder.encodeFlag(storedCloudEncryption, forKey: .allowsCloudEncryption)
        if let derived = self as? NSDerivedAttributeDescription {
            coder.encodeObject(derived.derivationExpression, forKey: .derivationExpression)
        }
        if let composite = self as? NSCompositeAttributeDescription {
            coder.encodeObject(composite.elements as NSArray, forKey: .compositeElements)
        }
    }

    /// Reads the settings `encodeAttributeSettings(with:)` archives.
    @nonobjc final func decodeAttributeSettings(from coder: NSCoder) {
        let code = UInt(clamping: coder.decodeInteger(.attributeType))
        storedType = NSAttributeType(rawValue: code) ?? .undefinedAttributeType
        explicitClassName = ArchiveLayout.explicitValueClassName(archived: coder.decodeString(.attributeValueClassName), attributeType: code)
        storedDefaultValue = coder.decodePropertyList(.defaultValue)
        storedTransformerName = coder.decodeString(.valueTransformerName)
        storedExternalStorage = coder.decodeFlag(.allowsExternalBinaryDataStorage)
        storedPreservesInHistory = coder.decodeFlag(.preservesValueInHistoryOnDeletion)
        storedCloudEncryption = coder.decodeFlag(.allowsCloudEncryption)
        if let derived = self as? NSDerivedAttributeDescription {
            derived.derivationExpression = coder.decodeExpression(.derivationExpression)
        }
        if let composite = self as? NSCompositeAttributeDescription {
            composite.elements = coder.decodeDescriptionArray(.compositeElements, of: NSAttributeDescription.self) ?? []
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
        if let derived = self as? NSDerivedAttributeDescription, let copy = target as? NSDerivedAttributeDescription {
            copy.derivationExpression = derived.derivationExpression
        }
        if let composite = self as? NSCompositeAttributeDescription, let copy = target as? NSCompositeAttributeDescription {
            copy.elements = composite.elements.map { $0.copy() as! NSAttributeDescription }
        }
    }
}
