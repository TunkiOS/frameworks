import Foundation

@objc @implementation
extension NSManagedObject {
    @objc(contextShouldIgnoreUnmodeledPropertyChanges)
    class var contextShouldIgnoreUnmodeledPropertyChanges: Bool { fatalError("not implemented") }

    @objc(entity)
    class func entity() -> NSEntityDescription {
        fatalError("not implemented")
    }

    @objc(initWithEntity:insertIntoManagedObjectContext:)
    init(entity: NSEntityDescription, insertInto context: NSManagedObjectContext?) {
        fatalError("not implemented")
    }

    @objc(initWithContext:)
    convenience init(context moc: NSManagedObjectContext) {
        fatalError("not implemented")
    }

    @objc(managedObjectContext)
    unowned(unsafe) var managedObjectContext: NSManagedObjectContext? { fatalError("not implemented") }

    @objc(entity)
    var entity: NSEntityDescription { fatalError("not implemented") }

    @objc(objectID)
    var objectID: NSManagedObjectID { fatalError("not implemented") }

    @objc(inserted)
    var isInserted: Bool { @objc(isInserted) get { fatalError("not implemented") } }

    @objc(updated)
    var isUpdated: Bool { @objc(isUpdated) get { fatalError("not implemented") } }

    @objc(deleted)
    var isDeleted: Bool { @objc(isDeleted) get { fatalError("not implemented") } }

    @objc(hasChanges)
    var hasChanges: Bool { fatalError("not implemented") }

    @objc(hasPersistentChangedValues)
    var hasPersistentChangedValues: Bool { fatalError("not implemented") }

    @objc(fault)
    var isFault: Bool { @objc(isFault) get { fatalError("not implemented") } }

    @objc(hasFaultForRelationshipNamed:)
    func hasFault(forRelationshipNamed key: String) -> Bool {
        fatalError("not implemented")
    }

    @objc(objectIDsForRelationshipNamed:)
    func objectIDs(forRelationshipNamed key: String) -> [NSManagedObjectID] {
        fatalError("not implemented")
    }

    @objc(faultingState)
    var faultingState: UInt { fatalError("not implemented") }

    @objc(willAccessValueForKey:)
    func willAccessValue(forKey key: String?) {
        fatalError("not implemented")
    }

    @objc(didAccessValueForKey:)
    func didAccessValue(forKey key: String?) {
        fatalError("not implemented")
    }

    @objc(awakeFromFetch)
    func awakeFromFetch() {
        fatalError("not implemented")
    }

    @objc(awakeFromInsert)
    func awakeFromInsert() {
        fatalError("not implemented")
    }

    @objc(awakeFromSnapshotEvents:)
    func awake(fromSnapshotEvents flags: NSSnapshotEventType) {
        fatalError("not implemented")
    }

    @objc(prepareForDeletion)
    func prepareForDeletion() {
        fatalError("not implemented")
    }

    @objc(willSave)
    func willSave() {
        fatalError("not implemented")
    }

    @objc(didSave)
    func didSave() {
        fatalError("not implemented")
    }

    @objc(willTurnIntoFault)
    func willTurnIntoFault() {
        fatalError("not implemented")
    }

    @objc(didTurnIntoFault)
    func didTurnIntoFault() {
        fatalError("not implemented")
    }

    @objc(primitiveValueForKey:)
    func primitiveValue(forKey key: String) -> Any? {
        fatalError("not implemented")
    }

    @objc(setPrimitiveValue:forKey:)
    func setPrimitiveValue(_ value: Any?, forKey key: String) {
        fatalError("not implemented")
    }

    @objc(committedValuesForKeys:)
    func committedValues(forKeys keys: [String]?) -> [String : Any] {
        fatalError("not implemented")
    }

    @objc(changedValues)
    func changedValues() -> [String : Any] {
        fatalError("not implemented")
    }

    @objc(changedValuesForCurrentEvent)
    func changedValuesForCurrentEvent() -> [String : Any] {
        fatalError("not implemented")
    }

    @objc(validateForDelete:)
    func validateForDelete() throws {
        fatalError("not implemented")
    }

    @objc(validateForInsert:)
    func validateForInsert() throws {
        fatalError("not implemented")
    }

    @objc(validateForUpdate:)
    func validateForUpdate() throws {
        fatalError("not implemented")
    }

#if os(macOS) || targetEnvironment(macCatalyst)
    @objc(setObservationInfo:)
    func setObservationInfo(_ inObservationInfo: UnsafeMutableRawPointer?) {
        fatalError("not implemented")
    }

    @objc(observationInfo)
    func observationInfo() -> UnsafeMutableRawPointer? {
        fatalError("not implemented")
    }
#endif
}
