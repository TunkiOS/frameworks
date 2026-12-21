import Foundation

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

    @objc(encodeWithCoder:)
    func encode(with coder: NSCoder) {
        fatalError("not implemented")
    }

    @objc(initWithCoder:)
    public required init?(coder: NSCoder) {
        fatalError("not implemented")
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
    /// The index the element belongs to, or nil.
    @nonobjc final var ownerIndex: NSFetchIndexDescription? {
        get { owningIndex }
        set { owningIndex = newValue }
    }
}
