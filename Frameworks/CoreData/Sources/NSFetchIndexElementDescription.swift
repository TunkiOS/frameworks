import Foundation
import CoreDataPrivate

@objc @implementation
extension NSFetchIndexElementDescription {
    @nonobjc final fileprivate unowned(unsafe) var owningIndex: NSFetchIndexDescription?
    @nonobjc final private var storedProperty: NSPropertyDescription?
    @nonobjc final private var storedPropertyName: String?
    @nonobjc final private var storedCollationType: NSFetchIndexElementType = .binary
    @nonobjc final private var storedAscending = true

    // QUIRK: making an element for a property with no name raises NSInvalidArgumentException.
    // Observed on macOS 27 by calling -initWithProperty:collationType: with a new
    // NSAttributeDescription; pinned by the "descriptions" block of Tests/main.swift.
    /// Creates an ascending index element for a property.
    @objc(initWithProperty:collationType:)
    init(property: NSPropertyDescription, collationType: NSFetchIndexElementType) {
        if property.name.isEmpty {
            NSException(name: .invalidArgumentException, reason: "Can't create an index element with an unnamed property", userInfo: nil).raise()
        }
        super.init()
        storedProperty = property
        storedPropertyName = property.name
        storedCollationType = collationType
    }

    /// The property the element indexes.
    @objc(property)
    var property: NSPropertyDescription? { storedProperty }

    /// The name of the property the element indexes.
    @objc(propertyName)
    var propertyName: String? { storedPropertyName }

    /// How the element's values are arranged in the index.
    @objc(collationType)
    var collationType: NSFetchIndexElementType {
        get { storedCollationType }
        set { storedCollationType = newValue }
    }

    /// Whether the index orders values from smallest to largest; true for a new element.
    @objc(ascending)
    var isAscending: Bool {
        @objc(isAscending) get { storedAscending }
        set { storedAscending = newValue }
    }

    /// The index the element belongs to; not retained.
    @objc(indexDescription)
    unowned(unsafe) var indexDescription: NSFetchIndexDescription? { owningIndex }

    /// Archives the element: the name of its property, its order and collation, and its index.
    @objc(encodeWithCoder:)
    func encode(with coder: NSCoder) {
        coder.encodeObject(storedPropertyName, forKey: .propertyName)
        coder.encodeBool(storedAscending, forKey: .ascending)
        coder.encodeInteger(Int(storedCollationType.rawValue), forKey: .collationType)
        coder.encodeObject(owningIndex, forKey: .fetchIndex)
    }

    /// Reads an element archived by -encodeWithCoder:. Only the property's name is archived; the
    /// entity that holds the element's index finds the property by that name.
    @objc(initWithCoder:)
    public required init?(coder: NSCoder) {
        super.init()
        storedPropertyName = coder.decodeString(.propertyName)
        storedAscending = coder.contains(.ascending) ? coder.decodeFlag(.ascending) : true
        storedCollationType = NSFetchIndexElementType(rawValue: UInt(clamping: coder.decodeInteger(.collationType))) ?? .binary
    }

    /// An element for the same property with the same settings, in no index.
    @objc(copyWithZone:)
    func copy(with zone: NSZone? = nil) -> Any {
        let copy = NSFetchIndexElementDescription(property: storedProperty!, collationType: storedCollationType)
        copy.storedAscending = storedAscending
        return copy
    }
}

extension NSFetchIndexElementDescription {
    /// Finds the element's property by name among an entity's properties, after the element was read
    /// from an archive.
    @nonobjc final func resolveProperty(in entity: NSEntityDescription) {
        guard storedProperty == nil, let name = storedPropertyName else { return }
        storedProperty = entity.propertiesByName[name]
    }

    /// The index the element belongs to, or nil.
    @nonobjc final var ownerIndex: NSFetchIndexDescription? {
        get { owningIndex }
        set { owningIndex = newValue }
    }
}
