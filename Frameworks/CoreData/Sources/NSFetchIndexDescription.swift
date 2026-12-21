import Foundation
import CoreDataPrivate

@objc @implementation
extension NSFetchIndexDescription {
    @nonobjc final fileprivate unowned(unsafe) var owningEntity: NSEntityDescription?
    @nonobjc final private var storedName: String = ""
    @nonobjc final private var storedElements: [NSFetchIndexElementDescription] = []
    @nonobjc final private var storedPartialPredicate: NSPredicate?

    /// Creates an index with a name and its elements, which it becomes the owner of.
    @objc(initWithName:elements:)
    init(name: String, elements: [NSFetchIndexElementDescription]?) {
        super.init()
        storedName = name
        self.elements = elements ?? []
    }

    /// The index's name.
    @objc(name)
    var name: String {
        get { storedName }
        set { storedName = newValue }
    }

    /// The properties the index covers, in order. Setting them makes this index their owner.
    @objc(elements)
    var elements: [NSFetchIndexElementDescription] {
        get { storedElements }
        set {
            for element in storedElements where element.ownerIndex === self { element.ownerIndex = nil }
            storedElements = newValue
            for element in newValue { element.ownerIndex = self }
        }
    }

    /// The entity the index belongs to; not retained.
    @objc(entity)
    unowned(unsafe) var entity: NSEntityDescription? { owningEntity }

    /// The condition limiting the index to some objects, or nil for all of them.
    @objc(partialIndexPredicate)
    var partialIndexPredicate: NSPredicate? {
        get { storedPartialPredicate }
        set { storedPartialPredicate = newValue }
    }

    /// Archives the index's name, elements, predicate and entity.
    @objc(encodeWithCoder:)
    func encode(with coder: NSCoder) {
        coder.encodeObject(storedName, forKey: .indexName)
        coder.encodeObject(storedElements as NSArray, forKey: .indexElements)
        coder.encodeObject(storedPartialPredicate, forKey: .partialIndexPredicate)
        coder.encodeObject(owningEntity, forKey: .entity)
    }

    /// Reads an index archived by -encodeWithCoder:; the entity that holds it becomes its owner.
    @objc(initWithCoder:)
    public required init?(coder: NSCoder) {
        super.init()
        storedName = coder.decodeString(.indexName) ?? ""
        elements = coder.decodeDescriptionArray(.indexElements, of: NSFetchIndexElementDescription.self) ?? []
        storedPartialPredicate = coder.decodePredicate(.partialIndexPredicate)
    }

    /// An index with the same name, predicate and copies of the elements, in no entity.
    @objc(copyWithZone:)
    func copy(with zone: NSZone? = nil) -> Any {
        let copy = NSFetchIndexDescription(name: storedName, elements: storedElements.map { $0.copy() as! NSFetchIndexElementDescription })
        copy.storedPartialPredicate = storedPartialPredicate
        return copy
    }
}

extension NSFetchIndexDescription {
    /// The entity the index belongs to, or nil.
    @nonobjc final var ownerEntity: NSEntityDescription? {
        get { owningEntity }
        set { owningEntity = newValue }
    }
}
