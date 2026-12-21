import Foundation
import Combine
import CoreDataPrivate

@available(swift 5.8)
@available(macOS 14, iOS 17, tvOS 17, watchOS 10, *)
extension CoreData::NSStagedMigrationManager {
  @available(swift 5.8)
  @available(macOS 14, iOS 17, tvOS 17, watchOS 10, *)
  /// Makes a manager that runs the stages in order.
  convenience public init(_ stages: [CoreData::NSMigrationStage]) { self.init(__migrationStages: stages) }
}
@available(macOS 10.12, iOS 10.0, tvOS 10.0, watchOS 3.0, *)
extension CoreData::NSManagedObject {
  /// A fetch request for the objects of the class's entity.
  @_disfavoredOverload @objc dynamic public class func fetchRequest() -> CoreData::NSFetchRequest<any CoreData::NSFetchRequestResult> {
    CoreData::NSFetchRequest<any CoreData::NSFetchRequestResult>(entityName: entity().name ?? NSStringFromClass(self))
  }
}
@available(macOS 10.15, iOS 13.0, tvOS 13.0, watchOS 6.0, *)
extension CoreData::NSManagedObject : Foundation::ObservableObject {
  /// The publisher that announces each change to the object's modeled properties, before it is made.
  nonisolated public var objectWillChange: Combine::ObservableObjectPublisher {
    get {
      if let publisher = willChangePublisher as? Combine::ObservableObjectPublisher { return publisher }
      let publisher = Combine::ObservableObjectPublisher()
      willChangePublisher = publisher
      return publisher
    }
  }
  @available(macOS 10.15, iOS 13.0, tvOS 13.0, watchOS 6.0, *)
  public typealias ObjectWillChangePublisher = Combine::ObservableObjectPublisher
}
@available(macOS 15.0, iOS 18.0, tvOS 18.0, watchOS 11.0, *)
extension CoreData::NSManagedObject {
  /// A property's value by name, through key-value coding.
  nonisolated public subscript(key: Swift::String) -> Any? {
    get { value(forKey: key) }
    set { setValue(newValue, forKey: key) }
  }
}
@available(swift 5.8)
@available(macOS 14, iOS 17, tvOS 17, watchOS 10, *)
extension CoreData::NSLightweightMigrationStage {
  @available(swift 5.8)
  @available(macOS 14, iOS 17, tvOS 17, watchOS 10, *)
  /// Makes a stage for the model versions with these checksums.
  convenience public init(_ checksums: [Swift::String]) { self.init(__versionChecksums: checksums) }
}
@available(iOS 15.0, macOS 12.0, *)
@available(tvOS, unavailable)
@available(watchOS, unavailable)
extension CoreData::NSCoreDataCoreSpotlightDelegate {
  public static var indexDidUpdateNotification: Foundation::Notification.Foundation::Name { fatalError("not implemented") }
}
@available(macOS 27.0, iOS 27.0, *)
@available(tvOS, unavailable)
@available(watchOS, unavailable)
extension CoreData::NSCoreDataCoreSpotlightDelegate {
  public struct IndexDidUpdateMessage : Foundation::NotificationCenter.Foundation::AsyncMessage {
    public typealias Subject = CoreData::NSCoreDataCoreSpotlightDelegate
    public static var name: Foundation::Notification.Foundation::Name { fatalError("not implemented") }
    /// The message's `storeUUID` value.
    public var storeUUID: Swift::String
    /// The message's `historyToken` value.
    public var historyToken: CoreData::NSPersistentHistoryToken?
    public static func makeMessage(_ notification: Foundation::Notification) -> CoreData::NSCoreDataCoreSpotlightDelegate.CoreData::IndexDidUpdateMessage? { fatalError("not implemented") }
    public static func makeNotification(_ message: CoreData::NSCoreDataCoreSpotlightDelegate.CoreData::IndexDidUpdateMessage) -> Foundation::Notification { fatalError("not implemented") }
  }
}
@available(macOS 27.0, iOS 27.0, *)
@available(tvOS, unavailable)
@available(watchOS, unavailable)
extension Foundation::NotificationCenter.Foundation::MessageIdentifier where Self == Foundation::NotificationCenter.Foundation::BaseMessageIdentifier<CoreData::NSCoreDataCoreSpotlightDelegate.CoreData::IndexDidUpdateMessage> {
  public static var indexDidUpdate: Foundation::NotificationCenter.Foundation::BaseMessageIdentifier<CoreData::NSCoreDataCoreSpotlightDelegate.CoreData::IndexDidUpdateMessage> {
    get { fatalError("not implemented") }
  }
}
@available(macOS 12.0, iOS 15.0, tvOS 15.0, watchOS 8.0, *)
extension CoreData::NSMigrationManager {
  public func migrateStore(from sourceURL: Foundation::URL, type sourceType: CoreData::NSPersistentStore.CoreData::StoreType, options sourceOptions: [Swift::AnyHashable : Any]? = nil, mapping: CoreData::NSMappingModel, to destinationURL: Foundation::URL, type destinationType: CoreData::NSPersistentStore.CoreData::StoreType, options destinationOptions: [Swift::AnyHashable : Any]? = nil) throws { fatalError("not implemented") }
}
@available(macOS 12.0, iOS 15.0, tvOS 15.0, watchOS 8.0, *)
extension CoreData::NSPersistentStore {
  /// A persistent store type, named by its string.
  public struct StoreType : Swift::Hashable, Swift::Equatable, Swift::RawRepresentable {
    /// The wrapped value.
    public var rawValue: Swift::String
    /// Wraps a value.
    public init(rawValue: Swift::String) { self.rawValue = rawValue }
    @available(macOS 12.0, iOS 15.0, tvOS 15.0, watchOS 8.0, *)
    public typealias RawValue = Swift::String
  }
}
@available(macOS 12.0, iOS 15.0, tvOS 15.0, watchOS 8.0, *)
extension CoreData::NSPersistentStore.CoreData::StoreType {
  /// The `NSSQLiteStoreType` store type.
  public static var sqlite: CoreData::NSPersistentStore.CoreData::StoreType { .init(rawValue: NSSQLiteStoreType) }
  /// The `NSBinaryStoreType` store type.
  public static var binary: CoreData::NSPersistentStore.CoreData::StoreType { .init(rawValue: NSBinaryStoreType) }
  /// The `NSInMemoryStoreType` store type.
  public static var inMemory: CoreData::NSPersistentStore.CoreData::StoreType { .init(rawValue: NSInMemoryStoreType) }
  #if os(macOS)
  /// The `NSXMLStoreType` store type.
  @available(macCatalyst, unavailable)
  public static var xml: CoreData::NSPersistentStore.CoreData::StoreType { .init(rawValue: NSXMLStoreType) }
  #endif
}
@available(macOS 15, iOS 18, tvOS 18, watchOS 11, visionOS 2, *)
extension CoreData::NSPersistentStoreCoordinator {
  /// The ID a URI string names, if it is one of this coordinator's stores.
  public func managedObjectID(for string: Swift::String) -> CoreData::NSManagedObjectID? { managedObjectID(forURIString: string) }
}
@available(macOS 12.0, iOS 15.0, tvOS 15.0, watchOS 8.0, *)
extension CoreData::NSPersistentStoreCoordinator {
  /// Adds a store of the type at the URL.
  public func addPersistentStore(type: CoreData::NSPersistentStore.CoreData::StoreType, configuration: Swift::String? = nil, at storeURL: Foundation::URL, options: [Swift::AnyHashable : Any]? = nil) throws -> CoreData::NSPersistentStore {
    try addPersistentStore(ofType: type.rawValue, configurationName: configuration, at: storeURL, options: options)
  }
  /// Registers the class that implements stores of the type.
  public class func registerStoreClass(_ storeClass: Swift::AnyClass?, type: CoreData::NSPersistentStore.CoreData::StoreType) {
    registerStoreClass(storeClass, forStoreType: type.rawValue)
  }
  /// Reads the metadata of the store of the type at the URL.
  public class func metadataForPersistentStore(type storeType: CoreData::NSPersistentStore.CoreData::StoreType, at storeURL: Foundation::URL, options: [Swift::AnyHashable : Any]? = nil) throws -> [Swift::String : Any] {
    try metadataForPersistentStore(ofType: storeType.rawValue, at: storeURL, options: options)
  }
  /// Writes the metadata of the store of the type at the URL.
  public class func setMetadata(_ metadata: [Swift::String : Any]?, type storeType: CoreData::NSPersistentStore.CoreData::StoreType, at storeURL: Foundation::URL, options: [Swift::AnyHashable : Any]? = nil) throws {
    try setMetadata(metadata, forPersistentStoreOfType: storeType.rawValue, at: storeURL, options: options)
  }
  public func migratePersistentStore(_ store: CoreData::NSPersistentStore, to storeURL: Foundation::URL, options: [Swift::AnyHashable : Any]? = nil, type storeType: CoreData::NSPersistentStore.CoreData::StoreType) throws -> CoreData::NSPersistentStore { fatalError("not implemented") }
  /// Deletes the store of the type at the URL.
  public func destroyPersistentStore(at url: Foundation::URL, type storeType: CoreData::NSPersistentStore.CoreData::StoreType, options: [Swift::AnyHashable : Any]? = nil) throws {
    try destroyPersistentStore(at: url, ofType: storeType.rawValue, options: options)
  }
  /// Replaces the store at the destination with a copy of the store at the source.
  public func replacePersistentStore(at destinationURL: Foundation::URL, destinationOptions: [Swift::AnyHashable : Any]? = nil, withPersistentStoreFrom sourceURL: Foundation::URL, sourceOptions: [Swift::AnyHashable : Any]? = nil, type sourceType: CoreData::NSPersistentStore.CoreData::StoreType) throws {
    try replacePersistentStore(at: destinationURL, destinationOptions: destinationOptions, withPersistentStoreFrom: sourceURL, sourceOptions: sourceOptions, ofType: sourceType.rawValue)
  }
}
@available(macOS 12.0, iOS 15.0, tvOS 15.0, watchOS 8.0, *)
extension CoreData::NSPersistentStoreCoordinator {
  @available(macOS 12.0, iOS 15.0, tvOS 15.0, watchOS 8.0, *)
  /// Runs a block with the coordinator locked and returns its result.
  @preconcurrency public func performAndWait<T>(_ block: @Sendable () throws -> T) rethrows -> T {
    try BlockResults.runAndWait(block, rescue: { throw $0 }) { work in performAndWait(work) }
  }
  @available(macOS 12.0, iOS 15.0, tvOS 15.0, watchOS 8.0, *)
  /// Runs a block on the coordinator's queue and returns its result.
  @preconcurrency public func perform<T>(_ block: @escaping @Sendable () throws -> T) async rethrows -> T {
    let result: Swift::Result<T, any Swift::Error> = await withCheckedContinuation { continuation in
      perform { continuation.resume(returning: Swift::Result { try block() }) }
    }
    return try BlockResults.value(of: result, rescue: { throw $0 })
  }
}
@available(macOS 27.0, iOS 27.0, tvOS 27.0, watchOS 27.0, visionOS 27.0, *)
extension CoreData::NSPersistentStoreCoordinator {
  public struct StoresDidChangeMessage : Foundation::NotificationCenter.Foundation::MainActorMessage {
    public typealias Subject = CoreData::NSPersistentStoreCoordinator
    public static var name: Foundation::Notification.Foundation::Name { fatalError("not implemented") }
    /// The message's `persistentStoreCoordinator` value.
    public var persistentStoreCoordinator: CoreData::NSPersistentStoreCoordinator
    public var addedStores: [CoreData::NSPersistentStore] {
    get { fatalError("not implemented") }
  }
    public var removedStores: [CoreData::NSPersistentStore] {
    get { fatalError("not implemented") }
  }
    public var uuidChangedStores: (oldValue: CoreData::NSPersistentStore, newValue: CoreData::NSPersistentStore)? {
    get { fatalError("not implemented") }
  }
    @_Concurrency::MainActor public static func makeMessage(_ notification: Foundation::Notification) -> CoreData::NSPersistentStoreCoordinator.CoreData::StoresDidChangeMessage? { fatalError("not implemented") }
    @_Concurrency::MainActor public static func makeNotification(_ message: CoreData::NSPersistentStoreCoordinator.CoreData::StoresDidChangeMessage) -> Foundation::Notification { fatalError("not implemented") }
  }
  public struct StoresDidChangeAsyncMessage : Foundation::NotificationCenter.Foundation::AsyncMessage {
    public typealias Subject = CoreData::NSPersistentStoreCoordinator
    public static var name: Foundation::Notification.Foundation::Name { fatalError("not implemented") }
    /// The message's `persistentStoreCoordinator` value.
    public var persistentStoreCoordinator: CoreData::NSPersistentStoreCoordinator
    public var addedStores: [CoreData::NSPersistentStore] {
    get { fatalError("not implemented") }
  }
    public var removedStores: [CoreData::NSPersistentStore] {
    get { fatalError("not implemented") }
  }
    public var uuidChangedStores: (oldValue: CoreData::NSPersistentStore, newValue: CoreData::NSPersistentStore)? {
    get { fatalError("not implemented") }
  }
    public static func makeMessage(_ notification: Foundation::Notification) -> CoreData::NSPersistentStoreCoordinator.CoreData::StoresDidChangeAsyncMessage? { fatalError("not implemented") }
    public static func makeNotification(_ message: CoreData::NSPersistentStoreCoordinator.CoreData::StoresDidChangeAsyncMessage) -> Foundation::Notification { fatalError("not implemented") }
  }
  public struct RemoteChangeMessage : Foundation::NotificationCenter.Foundation::AsyncMessage {
    public typealias Subject = CoreData::NSPersistentStoreCoordinator
    public static var name: Foundation::Notification.Foundation::Name { fatalError("not implemented") }
    /// The message's `persistentStoreCoordinator` value.
    public var persistentStoreCoordinator: CoreData::NSPersistentStoreCoordinator
    /// The message's `storeUUID` value.
    public var storeUUID: Swift::String
    /// The message's `storeURL` value.
    public var storeURL: Foundation::URL
    /// The message's `historyToken` value.
    public var historyToken: CoreData::NSPersistentHistoryToken?
    public static func makeMessage(_ notification: Foundation::Notification) -> CoreData::NSPersistentStoreCoordinator.CoreData::RemoteChangeMessage? { fatalError("not implemented") }
    public static func makeNotification(_ message: CoreData::NSPersistentStoreCoordinator.CoreData::RemoteChangeMessage) -> Foundation::Notification { fatalError("not implemented") }
  }
}
@available(macOS 27.0, iOS 27.0, tvOS 27.0, watchOS 27.0, visionOS 27.0, *)
extension Foundation::NotificationCenter.Foundation::MessageIdentifier where Self == Foundation::NotificationCenter.Foundation::BaseMessageIdentifier<CoreData::NSPersistentStoreCoordinator.CoreData::StoresDidChangeMessage> {
  public static var storesDidChange: Foundation::NotificationCenter.Foundation::BaseMessageIdentifier<CoreData::NSPersistentStoreCoordinator.CoreData::StoresDidChangeMessage> {
    get { fatalError("not implemented") }
  }
}
@available(macOS 27.0, iOS 27.0, tvOS 27.0, watchOS 27.0, visionOS 27.0, *)
extension Foundation::NotificationCenter.Foundation::MessageIdentifier where Self == Foundation::NotificationCenter.Foundation::BaseMessageIdentifier<CoreData::NSPersistentStoreCoordinator.CoreData::StoresDidChangeAsyncMessage> {
  public static var storesDidChangeAsync: Foundation::NotificationCenter.Foundation::BaseMessageIdentifier<CoreData::NSPersistentStoreCoordinator.CoreData::StoresDidChangeAsyncMessage> {
    get { fatalError("not implemented") }
  }
}
@available(macOS 27.0, iOS 27.0, tvOS 27.0, watchOS 27.0, visionOS 27.0, *)
extension Foundation::NotificationCenter.Foundation::MessageIdentifier where Self == Foundation::NotificationCenter.Foundation::BaseMessageIdentifier<CoreData::NSPersistentStoreCoordinator.CoreData::RemoteChangeMessage> {
  public static var remoteChange: Foundation::NotificationCenter.Foundation::BaseMessageIdentifier<CoreData::NSPersistentStoreCoordinator.CoreData::RemoteChangeMessage> {
    get { fatalError("not implemented") }
  }
}
@available(macOS 27.0, iOS 27.0, tvOS 27.0, watchOS 27.0, visionOS 27.0, *)
extension CoreData::NSPersistentCloudKitContainer {
  public struct EventChangedMessage : Foundation::NotificationCenter.Foundation::AsyncMessage {
    public typealias Subject = CoreData::NSPersistentCloudKitContainer
    public static var name: Foundation::NSNotification.Foundation::Name { fatalError("not implemented") }
    /// The message's `event` value.
    public var event: CoreData::NSPersistentCloudKitContainer.CoreData::Event
    public static func makeMessage(_ notification: Foundation::Notification) -> CoreData::NSPersistentCloudKitContainer.CoreData::EventChangedMessage? { fatalError("not implemented") }
    public static func makeNotification(_ message: CoreData::NSPersistentCloudKitContainer.CoreData::EventChangedMessage) -> Foundation::Notification { fatalError("not implemented") }
  }
}
@available(macOS 27.0, iOS 27.0, tvOS 27.0, watchOS 27.0, visionOS 27.0, *)
extension Foundation::NotificationCenter.Foundation::MessageIdentifier where Self == Foundation::NotificationCenter.Foundation::BaseMessageIdentifier<CoreData::NSPersistentCloudKitContainer.CoreData::EventChangedMessage> {
  public static var eventChanged: Foundation::NotificationCenter.Foundation::BaseMessageIdentifier<CoreData::NSPersistentCloudKitContainer.CoreData::EventChangedMessage> {
    get { fatalError("not implemented") }
  }
}
@available(macOS 10.4, iOS 3.0, tvOS 3.0, watchOS 1.0, *)
extension Foundation::CocoaError.Foundation::Code {
  /// The Core Data error code `NSManagedObjectValidationError` as a Cocoa error code.
  public static var managedObjectValidation: Foundation::CocoaError.Foundation::Code {
    get { Foundation::CocoaError.Foundation::Code(rawValue: NSManagedObjectValidationError) }
  }
  /// The Core Data error code `NSValidationMultipleErrorsError` as a Cocoa error code.
  public static var validationMultipleErrors: Foundation::CocoaError.Foundation::Code {
    get { Foundation::CocoaError.Foundation::Code(rawValue: NSValidationMultipleErrorsError) }
  }
  /// The Core Data error code `NSValidationMissingMandatoryPropertyError` as a Cocoa error code.
  public static var validationMissingMandatoryProperty: Foundation::CocoaError.Foundation::Code {
    get { Foundation::CocoaError.Foundation::Code(rawValue: NSValidationMissingMandatoryPropertyError) }
  }
  /// The Core Data error code `NSValidationRelationshipLacksMinimumCountError` as a Cocoa error code.
  public static var validationRelationshipLacksMinimumCount: Foundation::CocoaError.Foundation::Code {
    get { Foundation::CocoaError.Foundation::Code(rawValue: NSValidationRelationshipLacksMinimumCountError) }
  }
  /// The Core Data error code `NSValidationRelationshipExceedsMaximumCountError` as a Cocoa error code.
  public static var validationRelationshipExceedsMaximumCount: Foundation::CocoaError.Foundation::Code {
    get { Foundation::CocoaError.Foundation::Code(rawValue: NSValidationRelationshipExceedsMaximumCountError) }
  }
  /// The Core Data error code `NSValidationRelationshipDeniedDeleteError` as a Cocoa error code.
  public static var validationRelationshipDeniedDelete: Foundation::CocoaError.Foundation::Code {
    get { Foundation::CocoaError.Foundation::Code(rawValue: NSValidationRelationshipDeniedDeleteError) }
  }
  /// The Core Data error code `NSValidationNumberTooLargeError` as a Cocoa error code.
  public static var validationNumberTooLarge: Foundation::CocoaError.Foundation::Code {
    get { Foundation::CocoaError.Foundation::Code(rawValue: NSValidationNumberTooLargeError) }
  }
  /// The Core Data error code `NSValidationNumberTooSmallError` as a Cocoa error code.
  public static var validationNumberTooSmall: Foundation::CocoaError.Foundation::Code {
    get { Foundation::CocoaError.Foundation::Code(rawValue: NSValidationNumberTooSmallError) }
  }
  /// The Core Data error code `NSValidationDateTooLateError` as a Cocoa error code.
  public static var validationDateTooLate: Foundation::CocoaError.Foundation::Code {
    get { Foundation::CocoaError.Foundation::Code(rawValue: NSValidationDateTooLateError) }
  }
  /// The Core Data error code `NSValidationDateTooSoonError` as a Cocoa error code.
  public static var validationDateTooSoon: Foundation::CocoaError.Foundation::Code {
    get { Foundation::CocoaError.Foundation::Code(rawValue: NSValidationDateTooSoonError) }
  }
  /// The Core Data error code `NSValidationInvalidDateError` as a Cocoa error code.
  public static var validationInvalidDate: Foundation::CocoaError.Foundation::Code {
    get { Foundation::CocoaError.Foundation::Code(rawValue: NSValidationInvalidDateError) }
  }
  /// The Core Data error code `NSValidationStringTooLongError` as a Cocoa error code.
  public static var validationStringTooLong: Foundation::CocoaError.Foundation::Code {
    get { Foundation::CocoaError.Foundation::Code(rawValue: NSValidationStringTooLongError) }
  }
  /// The Core Data error code `NSValidationStringTooShortError` as a Cocoa error code.
  public static var validationStringTooShort: Foundation::CocoaError.Foundation::Code {
    get { Foundation::CocoaError.Foundation::Code(rawValue: NSValidationStringTooShortError) }
  }
  /// The Core Data error code `NSValidationStringPatternMatchingError` as a Cocoa error code.
  public static var validationStringPatternMatching: Foundation::CocoaError.Foundation::Code {
    get { Foundation::CocoaError.Foundation::Code(rawValue: NSValidationStringPatternMatchingError) }
  }
  /// The Core Data error code `NSManagedObjectContextLockingError` as a Cocoa error code.
  public static var managedObjectContextLocking: Foundation::CocoaError.Foundation::Code {
    get { Foundation::CocoaError.Foundation::Code(rawValue: NSManagedObjectContextLockingError) }
  }
  /// The Core Data error code `NSPersistentStoreCoordinatorLockingError` as a Cocoa error code.
  public static var persistentStoreCoordinatorLocking: Foundation::CocoaError.Foundation::Code {
    get { Foundation::CocoaError.Foundation::Code(rawValue: NSPersistentStoreCoordinatorLockingError) }
  }
  /// The Core Data error code `NSManagedObjectReferentialIntegrityError` as a Cocoa error code.
  public static var managedObjectReferentialIntegrity: Foundation::CocoaError.Foundation::Code {
    get { Foundation::CocoaError.Foundation::Code(rawValue: NSManagedObjectReferentialIntegrityError) }
  }
  /// The Core Data error code `NSManagedObjectExternalRelationshipError` as a Cocoa error code.
  public static var managedObjectExternalRelationship: Foundation::CocoaError.Foundation::Code {
    get { Foundation::CocoaError.Foundation::Code(rawValue: NSManagedObjectExternalRelationshipError) }
  }
  /// The Core Data error code `NSManagedObjectMergeError` as a Cocoa error code.
  public static var managedObjectMerge: Foundation::CocoaError.Foundation::Code {
    get { Foundation::CocoaError.Foundation::Code(rawValue: NSManagedObjectMergeError) }
  }
  /// The Core Data error code `NSManagedObjectConstraintMergeError` as a Cocoa error code.
  public static var managedObjectConstraintMerge: Foundation::CocoaError.Foundation::Code {
    get { Foundation::CocoaError.Foundation::Code(rawValue: NSManagedObjectConstraintMergeError) }
  }
  /// The Core Data error code `NSPersistentStoreInvalidTypeError` as a Cocoa error code.
  public static var persistentStoreInvalidType: Foundation::CocoaError.Foundation::Code {
    get { Foundation::CocoaError.Foundation::Code(rawValue: NSPersistentStoreInvalidTypeError) }
  }
  /// The Core Data error code `NSPersistentStoreTypeMismatchError` as a Cocoa error code.
  public static var persistentStoreTypeMismatch: Foundation::CocoaError.Foundation::Code {
    get { Foundation::CocoaError.Foundation::Code(rawValue: NSPersistentStoreTypeMismatchError) }
  }
  /// The Core Data error code `NSPersistentStoreIncompatibleSchemaError` as a Cocoa error code.
  public static var persistentStoreIncompatibleSchema: Foundation::CocoaError.Foundation::Code {
    get { Foundation::CocoaError.Foundation::Code(rawValue: NSPersistentStoreIncompatibleSchemaError) }
  }
  /// The Core Data error code `NSPersistentStoreSaveError` as a Cocoa error code.
  public static var persistentStoreSave: Foundation::CocoaError.Foundation::Code {
    get { Foundation::CocoaError.Foundation::Code(rawValue: NSPersistentStoreSaveError) }
  }
  /// The Core Data error code `NSPersistentStoreIncompleteSaveError` as a Cocoa error code.
  public static var persistentStoreIncompleteSave: Foundation::CocoaError.Foundation::Code {
    get { Foundation::CocoaError.Foundation::Code(rawValue: NSPersistentStoreIncompleteSaveError) }
  }
  /// The Core Data error code `NSPersistentStoreSaveConflictsError` as a Cocoa error code.
  public static var persistentStoreSaveConflicts: Foundation::CocoaError.Foundation::Code {
    get { Foundation::CocoaError.Foundation::Code(rawValue: NSPersistentStoreSaveConflictsError) }
  }
  /// The Core Data error code `NSCoreDataError` as a Cocoa error code.
  public static var coreData: Foundation::CocoaError.Foundation::Code {
    get { Foundation::CocoaError.Foundation::Code(rawValue: NSCoreDataError) }
  }
  /// The Core Data error code `NSPersistentStoreOperationError` as a Cocoa error code.
  public static var persistentStoreOperation: Foundation::CocoaError.Foundation::Code {
    get { Foundation::CocoaError.Foundation::Code(rawValue: NSPersistentStoreOperationError) }
  }
  /// The Core Data error code `NSPersistentStoreOpenError` as a Cocoa error code.
  public static var persistentStoreOpen: Foundation::CocoaError.Foundation::Code {
    get { Foundation::CocoaError.Foundation::Code(rawValue: NSPersistentStoreOpenError) }
  }
  /// The Core Data error code `NSPersistentStoreTimeoutError` as a Cocoa error code.
  public static var persistentStoreTimeout: Foundation::CocoaError.Foundation::Code {
    get { Foundation::CocoaError.Foundation::Code(rawValue: NSPersistentStoreTimeoutError) }
  }
  /// The Core Data error code `NSPersistentStoreUnsupportedRequestTypeError` as a Cocoa error code.
  public static var persistentStoreUnsupportedRequestType: Foundation::CocoaError.Foundation::Code {
    get { Foundation::CocoaError.Foundation::Code(rawValue: NSPersistentStoreUnsupportedRequestTypeError) }
  }
  /// The Core Data error code `NSPersistentStoreIncompatibleVersionHashError` as a Cocoa error code.
  public static var persistentStoreIncompatibleVersionHash: Foundation::CocoaError.Foundation::Code {
    get { Foundation::CocoaError.Foundation::Code(rawValue: NSPersistentStoreIncompatibleVersionHashError) }
  }
  /// The Core Data error code `NSMigrationError` as a Cocoa error code.
  public static var migration: Foundation::CocoaError.Foundation::Code {
    get { Foundation::CocoaError.Foundation::Code(rawValue: NSMigrationError) }
  }
  /// The Core Data error code `NSMigrationCancelledError` as a Cocoa error code.
  public static var migrationCancelled: Foundation::CocoaError.Foundation::Code {
    get { Foundation::CocoaError.Foundation::Code(rawValue: NSMigrationCancelledError) }
  }
  /// The Core Data error code `NSMigrationMissingSourceModelError` as a Cocoa error code.
  public static var migrationMissingSourceModel: Foundation::CocoaError.Foundation::Code {
    get { Foundation::CocoaError.Foundation::Code(rawValue: NSMigrationMissingSourceModelError) }
  }
  /// The Core Data error code `NSMigrationMissingMappingModelError` as a Cocoa error code.
  public static var migrationMissingMappingModel: Foundation::CocoaError.Foundation::Code {
    get { Foundation::CocoaError.Foundation::Code(rawValue: NSMigrationMissingMappingModelError) }
  }
  /// The Core Data error code `NSMigrationManagerSourceStoreError` as a Cocoa error code.
  public static var migrationManagerSourceStore: Foundation::CocoaError.Foundation::Code {
    get { Foundation::CocoaError.Foundation::Code(rawValue: NSMigrationManagerSourceStoreError) }
  }
  /// The Core Data error code `NSMigrationManagerDestinationStoreError` as a Cocoa error code.
  public static var migrationManagerDestinationStore: Foundation::CocoaError.Foundation::Code {
    get { Foundation::CocoaError.Foundation::Code(rawValue: NSMigrationManagerDestinationStoreError) }
  }
  /// The Core Data error code `NSEntityMigrationPolicyError` as a Cocoa error code.
  public static var entityMigrationPolicy: Foundation::CocoaError.Foundation::Code {
    get { Foundation::CocoaError.Foundation::Code(rawValue: NSEntityMigrationPolicyError) }
  }
  /// The Core Data error code `NSSQLiteError` as a Cocoa error code.
  public static var sqlite: Foundation::CocoaError.Foundation::Code {
    get { Foundation::CocoaError.Foundation::Code(rawValue: NSSQLiteError) }
  }
  /// The Core Data error code `NSInferredMappingModelError` as a Cocoa error code.
  public static var inferredMappingModel: Foundation::CocoaError.Foundation::Code {
    get { Foundation::CocoaError.Foundation::Code(rawValue: NSInferredMappingModelError) }
  }
  /// The Core Data error code `NSExternalRecordImportError` as a Cocoa error code.
  public static var externalRecordImport: Foundation::CocoaError.Foundation::Code {
    get { Foundation::CocoaError.Foundation::Code(rawValue: NSExternalRecordImportError) }
  }
}
@available(macOS 10.4, iOS 3.0, tvOS 3.0, watchOS 1.0, *)
extension Foundation::CocoaError.Foundation::Code {
  @available(*, deprecated, renamed: "managedObjectValidation")
  /// The Core Data error code `NSManagedObjectValidationError` as a Cocoa error code.
  public static var managedObjectValidationError: Foundation::CocoaError.Foundation::Code {
    get { Foundation::CocoaError.Foundation::Code(rawValue: NSManagedObjectValidationError) }
  }
  @available(*, deprecated, renamed: "validationMultipleErrors")
  /// The Core Data error code `NSValidationMultipleErrorsError` as a Cocoa error code.
  public static var validationMultipleErrorsError: Foundation::CocoaError.Foundation::Code {
    get { Foundation::CocoaError.Foundation::Code(rawValue: NSValidationMultipleErrorsError) }
  }
  @available(*, deprecated, renamed: "validationMissingMandatoryProperty")
  /// The Core Data error code `NSValidationMissingMandatoryPropertyError` as a Cocoa error code.
  public static var validationMissingMandatoryPropertyError: Foundation::CocoaError.Foundation::Code {
    get { Foundation::CocoaError.Foundation::Code(rawValue: NSValidationMissingMandatoryPropertyError) }
  }
  @available(*, deprecated, renamed: "validationRelationshipLacksMinimumCount")
  /// The Core Data error code `NSValidationRelationshipLacksMinimumCountError` as a Cocoa error code.
  public static var validationRelationshipLacksMinimumCountError: Foundation::CocoaError.Foundation::Code {
    get { Foundation::CocoaError.Foundation::Code(rawValue: NSValidationRelationshipLacksMinimumCountError) }
  }
  @available(*, deprecated, renamed: "validationRelationshipExceedsMaximumCount")
  /// The Core Data error code `NSValidationRelationshipExceedsMaximumCountError` as a Cocoa error code.
  public static var validationRelationshipExceedsMaximumCountError: Foundation::CocoaError.Foundation::Code {
    get { Foundation::CocoaError.Foundation::Code(rawValue: NSValidationRelationshipExceedsMaximumCountError) }
  }
  @available(*, deprecated, renamed: "validationRelationshipDeniedDelete")
  /// The Core Data error code `NSValidationRelationshipDeniedDeleteError` as a Cocoa error code.
  public static var validationRelationshipDeniedDeleteError: Foundation::CocoaError.Foundation::Code {
    get { Foundation::CocoaError.Foundation::Code(rawValue: NSValidationRelationshipDeniedDeleteError) }
  }
  @available(*, deprecated, renamed: "validationNumberTooLarge")
  /// The Core Data error code `NSValidationNumberTooLargeError` as a Cocoa error code.
  public static var validationNumberTooLargeError: Foundation::CocoaError.Foundation::Code {
    get { Foundation::CocoaError.Foundation::Code(rawValue: NSValidationNumberTooLargeError) }
  }
  @available(*, deprecated, renamed: "validationNumberTooSmall")
  /// The Core Data error code `NSValidationNumberTooSmallError` as a Cocoa error code.
  public static var validationNumberTooSmallError: Foundation::CocoaError.Foundation::Code {
    get { Foundation::CocoaError.Foundation::Code(rawValue: NSValidationNumberTooSmallError) }
  }
  @available(*, deprecated, renamed: "validationDateTooLate")
  /// The Core Data error code `NSValidationDateTooLateError` as a Cocoa error code.
  public static var validationDateTooLateError: Foundation::CocoaError.Foundation::Code {
    get { Foundation::CocoaError.Foundation::Code(rawValue: NSValidationDateTooLateError) }
  }
  @available(*, deprecated, renamed: "validationDateTooSoon")
  /// The Core Data error code `NSValidationDateTooSoonError` as a Cocoa error code.
  public static var validationDateTooSoonError: Foundation::CocoaError.Foundation::Code {
    get { Foundation::CocoaError.Foundation::Code(rawValue: NSValidationDateTooSoonError) }
  }
  @available(*, deprecated, renamed: "validationInvalidDate")
  /// The Core Data error code `NSValidationInvalidDateError` as a Cocoa error code.
  public static var validationInvalidDateError: Foundation::CocoaError.Foundation::Code {
    get { Foundation::CocoaError.Foundation::Code(rawValue: NSValidationInvalidDateError) }
  }
  @available(*, deprecated, renamed: "validationStringTooLong")
  /// The Core Data error code `NSValidationStringTooLongError` as a Cocoa error code.
  public static var validationStringTooLongError: Foundation::CocoaError.Foundation::Code {
    get { Foundation::CocoaError.Foundation::Code(rawValue: NSValidationStringTooLongError) }
  }
  @available(*, deprecated, renamed: "validationStringTooShort")
  /// The Core Data error code `NSValidationStringTooShortError` as a Cocoa error code.
  public static var validationStringTooShortError: Foundation::CocoaError.Foundation::Code {
    get { Foundation::CocoaError.Foundation::Code(rawValue: NSValidationStringTooShortError) }
  }
  @available(*, deprecated, renamed: "validationStringPatternMatching")
  /// The Core Data error code `NSValidationStringPatternMatchingError` as a Cocoa error code.
  public static var validationStringPatternMatchingError: Foundation::CocoaError.Foundation::Code {
    get { Foundation::CocoaError.Foundation::Code(rawValue: NSValidationStringPatternMatchingError) }
  }
  @available(*, deprecated, renamed: "managedObjectContextLocking")
  /// The Core Data error code `NSManagedObjectContextLockingError` as a Cocoa error code.
  public static var managedObjectContextLockingError: Foundation::CocoaError.Foundation::Code {
    get { Foundation::CocoaError.Foundation::Code(rawValue: NSManagedObjectContextLockingError) }
  }
  @available(*, deprecated, renamed: "persistentStoreCoordinatorLocking")
  /// The Core Data error code `NSPersistentStoreCoordinatorLockingError` as a Cocoa error code.
  public static var persistentStoreCoordinatorLockingError: Foundation::CocoaError.Foundation::Code {
    get { Foundation::CocoaError.Foundation::Code(rawValue: NSPersistentStoreCoordinatorLockingError) }
  }
  @available(*, deprecated, renamed: "managedObjectReferentialIntegrity")
  /// The Core Data error code `NSManagedObjectReferentialIntegrityError` as a Cocoa error code.
  public static var managedObjectReferentialIntegrityError: Foundation::CocoaError.Foundation::Code {
    get { Foundation::CocoaError.Foundation::Code(rawValue: NSManagedObjectReferentialIntegrityError) }
  }
  @available(*, deprecated, renamed: "managedObjectExternalRelationship")
  /// The Core Data error code `NSManagedObjectExternalRelationshipError` as a Cocoa error code.
  public static var managedObjectExternalRelationshipError: Foundation::CocoaError.Foundation::Code {
    get { Foundation::CocoaError.Foundation::Code(rawValue: NSManagedObjectExternalRelationshipError) }
  }
  @available(*, deprecated, renamed: "managedObjectMerge")
  /// The Core Data error code `NSManagedObjectMergeError` as a Cocoa error code.
  public static var managedObjectMergeError: Foundation::CocoaError.Foundation::Code {
    get { Foundation::CocoaError.Foundation::Code(rawValue: NSManagedObjectMergeError) }
  }
  @available(*, deprecated, renamed: "managedObjectConstraintMerge")
  /// The Core Data error code `NSManagedObjectConstraintMergeError` as a Cocoa error code.
  public static var managedObjectConstraintMergeError: Foundation::CocoaError.Foundation::Code {
    get { Foundation::CocoaError.Foundation::Code(rawValue: NSManagedObjectConstraintMergeError) }
  }
  @available(*, deprecated, renamed: "persistentStoreInvalidType")
  /// The Core Data error code `NSPersistentStoreInvalidTypeError` as a Cocoa error code.
  public static var persistentStoreInvalidTypeError: Foundation::CocoaError.Foundation::Code {
    get { Foundation::CocoaError.Foundation::Code(rawValue: NSPersistentStoreInvalidTypeError) }
  }
  @available(*, deprecated, renamed: "persistentStoreTypeMismatch")
  /// The Core Data error code `NSPersistentStoreTypeMismatchError` as a Cocoa error code.
  public static var persistentStoreTypeMismatchError: Foundation::CocoaError.Foundation::Code {
    get { Foundation::CocoaError.Foundation::Code(rawValue: NSPersistentStoreTypeMismatchError) }
  }
  @available(*, deprecated, renamed: "persistentStoreIncompatibleSchema")
  /// The Core Data error code `NSPersistentStoreIncompatibleSchemaError` as a Cocoa error code.
  public static var persistentStoreIncompatibleSchemaError: Foundation::CocoaError.Foundation::Code {
    get { Foundation::CocoaError.Foundation::Code(rawValue: NSPersistentStoreIncompatibleSchemaError) }
  }
  @available(*, deprecated, renamed: "persistentStoreSave")
  /// The Core Data error code `NSPersistentStoreSaveError` as a Cocoa error code.
  public static var persistentStoreSaveError: Foundation::CocoaError.Foundation::Code {
    get { Foundation::CocoaError.Foundation::Code(rawValue: NSPersistentStoreSaveError) }
  }
  @available(*, deprecated, renamed: "persistentStoreIncompleteSave")
  /// The Core Data error code `NSPersistentStoreIncompleteSaveError` as a Cocoa error code.
  public static var persistentStoreIncompleteSaveError: Foundation::CocoaError.Foundation::Code {
    get { Foundation::CocoaError.Foundation::Code(rawValue: NSPersistentStoreIncompleteSaveError) }
  }
  @available(*, deprecated, renamed: "persistentStoreSaveConflicts")
  /// The Core Data error code `NSPersistentStoreSaveConflictsError` as a Cocoa error code.
  public static var persistentStoreSaveConflictsError: Foundation::CocoaError.Foundation::Code {
    get { Foundation::CocoaError.Foundation::Code(rawValue: NSPersistentStoreSaveConflictsError) }
  }
  @available(*, deprecated, renamed: "coreData")
  /// The Core Data error code `NSCoreDataError` as a Cocoa error code.
  public static var coreDataError: Foundation::CocoaError.Foundation::Code {
    get { Foundation::CocoaError.Foundation::Code(rawValue: NSCoreDataError) }
  }
  @available(*, deprecated, renamed: "persistentStoreOperation")
  /// The Core Data error code `NSPersistentStoreOperationError` as a Cocoa error code.
  public static var persistentStoreOperationError: Foundation::CocoaError.Foundation::Code {
    get { Foundation::CocoaError.Foundation::Code(rawValue: NSPersistentStoreOperationError) }
  }
  @available(*, deprecated, renamed: "persistentStoreOpen")
  /// The Core Data error code `NSPersistentStoreOpenError` as a Cocoa error code.
  public static var persistentStoreOpenError: Foundation::CocoaError.Foundation::Code {
    get { Foundation::CocoaError.Foundation::Code(rawValue: NSPersistentStoreOpenError) }
  }
  @available(*, deprecated, renamed: "persistentStoreTimeout")
  /// The Core Data error code `NSPersistentStoreTimeoutError` as a Cocoa error code.
  public static var persistentStoreTimeoutError: Foundation::CocoaError.Foundation::Code {
    get { Foundation::CocoaError.Foundation::Code(rawValue: NSPersistentStoreTimeoutError) }
  }
  @available(*, deprecated, renamed: "persistentStoreUnsupportedRequestType")
  /// The Core Data error code `NSPersistentStoreUnsupportedRequestTypeError` as a Cocoa error code.
  public static var persistentStoreUnsupportedRequestTypeError: Foundation::CocoaError.Foundation::Code {
    get { Foundation::CocoaError.Foundation::Code(rawValue: NSPersistentStoreUnsupportedRequestTypeError) }
  }
  @available(*, deprecated, renamed: "persistentStoreIncompatibleVersionHash")
  /// The Core Data error code `NSPersistentStoreIncompatibleVersionHashError` as a Cocoa error code.
  public static var persistentStoreIncompatibleVersionHashError: Foundation::CocoaError.Foundation::Code {
    get { Foundation::CocoaError.Foundation::Code(rawValue: NSPersistentStoreIncompatibleVersionHashError) }
  }
  @available(*, deprecated, renamed: "migration")
  /// The Core Data error code `NSMigrationError` as a Cocoa error code.
  public static var migrationError: Foundation::CocoaError.Foundation::Code {
    get { Foundation::CocoaError.Foundation::Code(rawValue: NSMigrationError) }
  }
  @available(*, deprecated, renamed: "migrationCancelled")
  /// The Core Data error code `NSMigrationCancelledError` as a Cocoa error code.
  public static var migrationCancelledError: Foundation::CocoaError.Foundation::Code {
    get { Foundation::CocoaError.Foundation::Code(rawValue: NSMigrationCancelledError) }
  }
  @available(*, deprecated, renamed: "migrationMissingSourceModel")
  /// The Core Data error code `NSMigrationMissingSourceModelError` as a Cocoa error code.
  public static var migrationMissingSourceModelError: Foundation::CocoaError.Foundation::Code {
    get { Foundation::CocoaError.Foundation::Code(rawValue: NSMigrationMissingSourceModelError) }
  }
  @available(*, deprecated, renamed: "migrationMissingMappingModel")
  /// The Core Data error code `NSMigrationMissingMappingModelError` as a Cocoa error code.
  public static var migrationMissingMappingModelError: Foundation::CocoaError.Foundation::Code {
    get { Foundation::CocoaError.Foundation::Code(rawValue: NSMigrationMissingMappingModelError) }
  }
  @available(*, deprecated, renamed: "migrationManagerSourceStore")
  /// The Core Data error code `NSMigrationManagerSourceStoreError` as a Cocoa error code.
  public static var migrationManagerSourceStoreError: Foundation::CocoaError.Foundation::Code {
    get { Foundation::CocoaError.Foundation::Code(rawValue: NSMigrationManagerSourceStoreError) }
  }
  @available(*, deprecated, renamed: "migrationManagerDestinationStore")
  /// The Core Data error code `NSMigrationManagerDestinationStoreError` as a Cocoa error code.
  public static var migrationManagerDestinationStoreError: Foundation::CocoaError.Foundation::Code {
    get { Foundation::CocoaError.Foundation::Code(rawValue: NSMigrationManagerDestinationStoreError) }
  }
  @available(*, deprecated, renamed: "entityMigrationPolicy")
  /// The Core Data error code `NSEntityMigrationPolicyError` as a Cocoa error code.
  public static var entityMigrationPolicyError: Foundation::CocoaError.Foundation::Code {
    get { Foundation::CocoaError.Foundation::Code(rawValue: NSEntityMigrationPolicyError) }
  }
  @available(*, deprecated, renamed: "sqlite")
  /// The Core Data error code `NSSQLiteError` as a Cocoa error code.
  public static var sqliteError: Foundation::CocoaError.Foundation::Code {
    get { Foundation::CocoaError.Foundation::Code(rawValue: NSSQLiteError) }
  }
  @available(*, deprecated, renamed: "inferredMappingModel")
  /// The Core Data error code `NSInferredMappingModelError` as a Cocoa error code.
  public static var inferredMappingModelError: Foundation::CocoaError.Foundation::Code {
    get { Foundation::CocoaError.Foundation::Code(rawValue: NSInferredMappingModelError) }
  }
  @available(*, deprecated, renamed: "externalRecordImport")
  /// The Core Data error code `NSExternalRecordImportError` as a Cocoa error code.
  public static var externalRecordImportError: Foundation::CocoaError.Foundation::Code {
    get { Foundation::CocoaError.Foundation::Code(rawValue: NSExternalRecordImportError) }
  }
}
@available(macOS 10.4, iOS 3.0, tvOS 3.0, watchOS 1.0, *)
extension Foundation::CocoaError {
  /// The Core Data error code `NSManagedObjectValidationError` as a Cocoa error code.
  public static var managedObjectValidation: Foundation::CocoaError.Foundation::Code {
    get { Foundation::CocoaError.Foundation::Code(rawValue: NSManagedObjectValidationError) }
  }
  /// The Core Data error code `NSValidationMultipleErrorsError` as a Cocoa error code.
  public static var validationMultipleErrors: Foundation::CocoaError.Foundation::Code {
    get { Foundation::CocoaError.Foundation::Code(rawValue: NSValidationMultipleErrorsError) }
  }
  /// The Core Data error code `NSValidationMissingMandatoryPropertyError` as a Cocoa error code.
  public static var validationMissingMandatoryProperty: Foundation::CocoaError.Foundation::Code {
    get { Foundation::CocoaError.Foundation::Code(rawValue: NSValidationMissingMandatoryPropertyError) }
  }
  /// The Core Data error code `NSValidationRelationshipLacksMinimumCountError` as a Cocoa error code.
  public static var validationRelationshipLacksMinimumCount: Foundation::CocoaError.Foundation::Code {
    get { Foundation::CocoaError.Foundation::Code(rawValue: NSValidationRelationshipLacksMinimumCountError) }
  }
  /// The Core Data error code `NSValidationRelationshipExceedsMaximumCountError` as a Cocoa error code.
  public static var validationRelationshipExceedsMaximumCount: Foundation::CocoaError.Foundation::Code {
    get { Foundation::CocoaError.Foundation::Code(rawValue: NSValidationRelationshipExceedsMaximumCountError) }
  }
  /// The Core Data error code `NSValidationRelationshipDeniedDeleteError` as a Cocoa error code.
  public static var validationRelationshipDeniedDelete: Foundation::CocoaError.Foundation::Code {
    get { Foundation::CocoaError.Foundation::Code(rawValue: NSValidationRelationshipDeniedDeleteError) }
  }
  /// The Core Data error code `NSValidationNumberTooLargeError` as a Cocoa error code.
  public static var validationNumberTooLarge: Foundation::CocoaError.Foundation::Code {
    get { Foundation::CocoaError.Foundation::Code(rawValue: NSValidationNumberTooLargeError) }
  }
  /// The Core Data error code `NSValidationNumberTooSmallError` as a Cocoa error code.
  public static var validationNumberTooSmall: Foundation::CocoaError.Foundation::Code {
    get { Foundation::CocoaError.Foundation::Code(rawValue: NSValidationNumberTooSmallError) }
  }
  /// The Core Data error code `NSValidationDateTooLateError` as a Cocoa error code.
  public static var validationDateTooLate: Foundation::CocoaError.Foundation::Code {
    get { Foundation::CocoaError.Foundation::Code(rawValue: NSValidationDateTooLateError) }
  }
  /// The Core Data error code `NSValidationDateTooSoonError` as a Cocoa error code.
  public static var validationDateTooSoon: Foundation::CocoaError.Foundation::Code {
    get { Foundation::CocoaError.Foundation::Code(rawValue: NSValidationDateTooSoonError) }
  }
  /// The Core Data error code `NSValidationInvalidDateError` as a Cocoa error code.
  public static var validationInvalidDate: Foundation::CocoaError.Foundation::Code {
    get { Foundation::CocoaError.Foundation::Code(rawValue: NSValidationInvalidDateError) }
  }
  /// The Core Data error code `NSValidationStringTooLongError` as a Cocoa error code.
  public static var validationStringTooLong: Foundation::CocoaError.Foundation::Code {
    get { Foundation::CocoaError.Foundation::Code(rawValue: NSValidationStringTooLongError) }
  }
  /// The Core Data error code `NSValidationStringTooShortError` as a Cocoa error code.
  public static var validationStringTooShort: Foundation::CocoaError.Foundation::Code {
    get { Foundation::CocoaError.Foundation::Code(rawValue: NSValidationStringTooShortError) }
  }
  /// The Core Data error code `NSValidationStringPatternMatchingError` as a Cocoa error code.
  public static var validationStringPatternMatching: Foundation::CocoaError.Foundation::Code {
    get { Foundation::CocoaError.Foundation::Code(rawValue: NSValidationStringPatternMatchingError) }
  }
  /// The Core Data error code `NSManagedObjectContextLockingError` as a Cocoa error code.
  public static var managedObjectContextLocking: Foundation::CocoaError.Foundation::Code {
    get { Foundation::CocoaError.Foundation::Code(rawValue: NSManagedObjectContextLockingError) }
  }
  /// The Core Data error code `NSPersistentStoreCoordinatorLockingError` as a Cocoa error code.
  public static var persistentStoreCoordinatorLocking: Foundation::CocoaError.Foundation::Code {
    get { Foundation::CocoaError.Foundation::Code(rawValue: NSPersistentStoreCoordinatorLockingError) }
  }
  /// The Core Data error code `NSManagedObjectReferentialIntegrityError` as a Cocoa error code.
  public static var managedObjectReferentialIntegrity: Foundation::CocoaError.Foundation::Code {
    get { Foundation::CocoaError.Foundation::Code(rawValue: NSManagedObjectReferentialIntegrityError) }
  }
  /// The Core Data error code `NSManagedObjectExternalRelationshipError` as a Cocoa error code.
  public static var managedObjectExternalRelationship: Foundation::CocoaError.Foundation::Code {
    get { Foundation::CocoaError.Foundation::Code(rawValue: NSManagedObjectExternalRelationshipError) }
  }
  /// The Core Data error code `NSManagedObjectMergeError` as a Cocoa error code.
  public static var managedObjectMerge: Foundation::CocoaError.Foundation::Code {
    get { Foundation::CocoaError.Foundation::Code(rawValue: NSManagedObjectMergeError) }
  }
  /// The Core Data error code `NSManagedObjectConstraintMergeError` as a Cocoa error code.
  public static var managedObjectConstraintMerge: Foundation::CocoaError.Foundation::Code {
    get { Foundation::CocoaError.Foundation::Code(rawValue: NSManagedObjectConstraintMergeError) }
  }
  /// The Core Data error code `NSPersistentStoreInvalidTypeError` as a Cocoa error code.
  public static var persistentStoreInvalidType: Foundation::CocoaError.Foundation::Code {
    get { Foundation::CocoaError.Foundation::Code(rawValue: NSPersistentStoreInvalidTypeError) }
  }
  /// The Core Data error code `NSPersistentStoreTypeMismatchError` as a Cocoa error code.
  public static var persistentStoreTypeMismatch: Foundation::CocoaError.Foundation::Code {
    get { Foundation::CocoaError.Foundation::Code(rawValue: NSPersistentStoreTypeMismatchError) }
  }
  /// The Core Data error code `NSPersistentStoreIncompatibleSchemaError` as a Cocoa error code.
  public static var persistentStoreIncompatibleSchema: Foundation::CocoaError.Foundation::Code {
    get { Foundation::CocoaError.Foundation::Code(rawValue: NSPersistentStoreIncompatibleSchemaError) }
  }
  /// The Core Data error code `NSPersistentStoreSaveError` as a Cocoa error code.
  public static var persistentStoreSave: Foundation::CocoaError.Foundation::Code {
    get { Foundation::CocoaError.Foundation::Code(rawValue: NSPersistentStoreSaveError) }
  }
  /// The Core Data error code `NSPersistentStoreIncompleteSaveError` as a Cocoa error code.
  public static var persistentStoreIncompleteSave: Foundation::CocoaError.Foundation::Code {
    get { Foundation::CocoaError.Foundation::Code(rawValue: NSPersistentStoreIncompleteSaveError) }
  }
  /// The Core Data error code `NSPersistentStoreSaveConflictsError` as a Cocoa error code.
  public static var persistentStoreSaveConflicts: Foundation::CocoaError.Foundation::Code {
    get { Foundation::CocoaError.Foundation::Code(rawValue: NSPersistentStoreSaveConflictsError) }
  }
  /// The Core Data error code `NSCoreDataError` as a Cocoa error code.
  public static var coreData: Foundation::CocoaError.Foundation::Code {
    get { Foundation::CocoaError.Foundation::Code(rawValue: NSCoreDataError) }
  }
  /// The Core Data error code `NSPersistentStoreOperationError` as a Cocoa error code.
  public static var persistentStoreOperation: Foundation::CocoaError.Foundation::Code {
    get { Foundation::CocoaError.Foundation::Code(rawValue: NSPersistentStoreOperationError) }
  }
  /// The Core Data error code `NSPersistentStoreOpenError` as a Cocoa error code.
  public static var persistentStoreOpen: Foundation::CocoaError.Foundation::Code {
    get { Foundation::CocoaError.Foundation::Code(rawValue: NSPersistentStoreOpenError) }
  }
  /// The Core Data error code `NSPersistentStoreTimeoutError` as a Cocoa error code.
  public static var persistentStoreTimeout: Foundation::CocoaError.Foundation::Code {
    get { Foundation::CocoaError.Foundation::Code(rawValue: NSPersistentStoreTimeoutError) }
  }
  /// The Core Data error code `NSPersistentStoreUnsupportedRequestTypeError` as a Cocoa error code.
  public static var persistentStoreUnsupportedRequestType: Foundation::CocoaError.Foundation::Code {
    get { Foundation::CocoaError.Foundation::Code(rawValue: NSPersistentStoreUnsupportedRequestTypeError) }
  }
  /// The Core Data error code `NSPersistentStoreIncompatibleVersionHashError` as a Cocoa error code.
  public static var persistentStoreIncompatibleVersionHash: Foundation::CocoaError.Foundation::Code {
    get { Foundation::CocoaError.Foundation::Code(rawValue: NSPersistentStoreIncompatibleVersionHashError) }
  }
  /// The Core Data error code `NSMigrationError` as a Cocoa error code.
  public static var migration: Foundation::CocoaError.Foundation::Code {
    get { Foundation::CocoaError.Foundation::Code(rawValue: NSMigrationError) }
  }
  /// The Core Data error code `NSMigrationCancelledError` as a Cocoa error code.
  public static var migrationCancelled: Foundation::CocoaError.Foundation::Code {
    get { Foundation::CocoaError.Foundation::Code(rawValue: NSMigrationCancelledError) }
  }
  /// The Core Data error code `NSMigrationMissingSourceModelError` as a Cocoa error code.
  public static var migrationMissingSourceModel: Foundation::CocoaError.Foundation::Code {
    get { Foundation::CocoaError.Foundation::Code(rawValue: NSMigrationMissingSourceModelError) }
  }
  /// The Core Data error code `NSMigrationMissingMappingModelError` as a Cocoa error code.
  public static var migrationMissingMappingModel: Foundation::CocoaError.Foundation::Code {
    get { Foundation::CocoaError.Foundation::Code(rawValue: NSMigrationMissingMappingModelError) }
  }
  /// The Core Data error code `NSMigrationManagerSourceStoreError` as a Cocoa error code.
  public static var migrationManagerSourceStore: Foundation::CocoaError.Foundation::Code {
    get { Foundation::CocoaError.Foundation::Code(rawValue: NSMigrationManagerSourceStoreError) }
  }
  /// The Core Data error code `NSMigrationManagerDestinationStoreError` as a Cocoa error code.
  public static var migrationManagerDestinationStore: Foundation::CocoaError.Foundation::Code {
    get { Foundation::CocoaError.Foundation::Code(rawValue: NSMigrationManagerDestinationStoreError) }
  }
  /// The Core Data error code `NSEntityMigrationPolicyError` as a Cocoa error code.
  public static var entityMigrationPolicy: Foundation::CocoaError.Foundation::Code {
    get { Foundation::CocoaError.Foundation::Code(rawValue: NSEntityMigrationPolicyError) }
  }
  /// The Core Data error code `NSSQLiteError` as a Cocoa error code.
  public static var sqlite: Foundation::CocoaError.Foundation::Code {
    get { Foundation::CocoaError.Foundation::Code(rawValue: NSSQLiteError) }
  }
  /// The Core Data error code `NSInferredMappingModelError` as a Cocoa error code.
  public static var inferredMappingModel: Foundation::CocoaError.Foundation::Code {
    get { Foundation::CocoaError.Foundation::Code(rawValue: NSInferredMappingModelError) }
  }
  /// The Core Data error code `NSExternalRecordImportError` as a Cocoa error code.
  public static var externalRecordImport: Foundation::CocoaError.Foundation::Code {
    get { Foundation::CocoaError.Foundation::Code(rawValue: NSExternalRecordImportError) }
  }
}
@available(macOS 10.4, iOS 3.0, tvOS 3.0, watchOS 1.0, *)
extension Foundation::CocoaError {
  @available(*, deprecated, renamed: "managedObjectValidation")
  /// The Core Data error code `NSManagedObjectValidationError` as a Cocoa error code.
  public static var managedObjectValidationError: Foundation::CocoaError.Foundation::Code {
    get { Foundation::CocoaError.Foundation::Code(rawValue: NSManagedObjectValidationError) }
  }
  @available(*, deprecated, renamed: "validationMultipleErrors")
  /// The Core Data error code `NSValidationMultipleErrorsError` as a Cocoa error code.
  public static var validationMultipleErrorsError: Foundation::CocoaError.Foundation::Code {
    get { Foundation::CocoaError.Foundation::Code(rawValue: NSValidationMultipleErrorsError) }
  }
  @available(*, deprecated, renamed: "validationMissingMandatoryProperty")
  /// The Core Data error code `NSValidationMissingMandatoryPropertyError` as a Cocoa error code.
  public static var validationMissingMandatoryPropertyError: Foundation::CocoaError.Foundation::Code {
    get { Foundation::CocoaError.Foundation::Code(rawValue: NSValidationMissingMandatoryPropertyError) }
  }
  @available(*, deprecated, renamed: "validationRelationshipLacksMinimumCount")
  /// The Core Data error code `NSValidationRelationshipLacksMinimumCountError` as a Cocoa error code.
  public static var validationRelationshipLacksMinimumCountError: Foundation::CocoaError.Foundation::Code {
    get { Foundation::CocoaError.Foundation::Code(rawValue: NSValidationRelationshipLacksMinimumCountError) }
  }
  @available(*, deprecated, renamed: "validationRelationshipExceedsMaximumCount")
  /// The Core Data error code `NSValidationRelationshipExceedsMaximumCountError` as a Cocoa error code.
  public static var validationRelationshipExceedsMaximumCountError: Foundation::CocoaError.Foundation::Code {
    get { Foundation::CocoaError.Foundation::Code(rawValue: NSValidationRelationshipExceedsMaximumCountError) }
  }
  @available(*, deprecated, renamed: "validationRelationshipDeniedDelete")
  /// The Core Data error code `NSValidationRelationshipDeniedDeleteError` as a Cocoa error code.
  public static var validationRelationshipDeniedDeleteError: Foundation::CocoaError.Foundation::Code {
    get { Foundation::CocoaError.Foundation::Code(rawValue: NSValidationRelationshipDeniedDeleteError) }
  }
  @available(*, deprecated, renamed: "validationNumberTooLarge")
  /// The Core Data error code `NSValidationNumberTooLargeError` as a Cocoa error code.
  public static var validationNumberTooLargeError: Foundation::CocoaError.Foundation::Code {
    get { Foundation::CocoaError.Foundation::Code(rawValue: NSValidationNumberTooLargeError) }
  }
  @available(*, deprecated, renamed: "validationNumberTooSmall")
  /// The Core Data error code `NSValidationNumberTooSmallError` as a Cocoa error code.
  public static var validationNumberTooSmallError: Foundation::CocoaError.Foundation::Code {
    get { Foundation::CocoaError.Foundation::Code(rawValue: NSValidationNumberTooSmallError) }
  }
  @available(*, deprecated, renamed: "validationDateTooLate")
  /// The Core Data error code `NSValidationDateTooLateError` as a Cocoa error code.
  public static var validationDateTooLateError: Foundation::CocoaError.Foundation::Code {
    get { Foundation::CocoaError.Foundation::Code(rawValue: NSValidationDateTooLateError) }
  }
  @available(*, deprecated, renamed: "validationDateTooSoon")
  /// The Core Data error code `NSValidationDateTooSoonError` as a Cocoa error code.
  public static var validationDateTooSoonError: Foundation::CocoaError.Foundation::Code {
    get { Foundation::CocoaError.Foundation::Code(rawValue: NSValidationDateTooSoonError) }
  }
  @available(*, deprecated, renamed: "validationInvalidDate")
  /// The Core Data error code `NSValidationInvalidDateError` as a Cocoa error code.
  public static var validationInvalidDateError: Foundation::CocoaError.Foundation::Code {
    get { Foundation::CocoaError.Foundation::Code(rawValue: NSValidationInvalidDateError) }
  }
  @available(*, deprecated, renamed: "validationStringTooLong")
  /// The Core Data error code `NSValidationStringTooLongError` as a Cocoa error code.
  public static var validationStringTooLongError: Foundation::CocoaError.Foundation::Code {
    get { Foundation::CocoaError.Foundation::Code(rawValue: NSValidationStringTooLongError) }
  }
  @available(*, deprecated, renamed: "validationStringTooShort")
  /// The Core Data error code `NSValidationStringTooShortError` as a Cocoa error code.
  public static var validationStringTooShortError: Foundation::CocoaError.Foundation::Code {
    get { Foundation::CocoaError.Foundation::Code(rawValue: NSValidationStringTooShortError) }
  }
  @available(*, deprecated, renamed: "validationStringPatternMatching")
  /// The Core Data error code `NSValidationStringPatternMatchingError` as a Cocoa error code.
  public static var validationStringPatternMatchingError: Foundation::CocoaError.Foundation::Code {
    get { Foundation::CocoaError.Foundation::Code(rawValue: NSValidationStringPatternMatchingError) }
  }
  @available(*, deprecated, renamed: "managedObjectContextLocking")
  /// The Core Data error code `NSManagedObjectContextLockingError` as a Cocoa error code.
  public static var managedObjectContextLockingError: Foundation::CocoaError.Foundation::Code {
    get { Foundation::CocoaError.Foundation::Code(rawValue: NSManagedObjectContextLockingError) }
  }
  @available(*, deprecated, renamed: "persistentStoreCoordinatorLocking")
  /// The Core Data error code `NSPersistentStoreCoordinatorLockingError` as a Cocoa error code.
  public static var persistentStoreCoordinatorLockingError: Foundation::CocoaError.Foundation::Code {
    get { Foundation::CocoaError.Foundation::Code(rawValue: NSPersistentStoreCoordinatorLockingError) }
  }
  @available(*, deprecated, renamed: "managedObjectReferentialIntegrity")
  /// The Core Data error code `NSManagedObjectReferentialIntegrityError` as a Cocoa error code.
  public static var managedObjectReferentialIntegrityError: Foundation::CocoaError.Foundation::Code {
    get { Foundation::CocoaError.Foundation::Code(rawValue: NSManagedObjectReferentialIntegrityError) }
  }
  @available(*, deprecated, renamed: "managedObjectExternalRelationship")
  /// The Core Data error code `NSManagedObjectExternalRelationshipError` as a Cocoa error code.
  public static var managedObjectExternalRelationshipError: Foundation::CocoaError.Foundation::Code {
    get { Foundation::CocoaError.Foundation::Code(rawValue: NSManagedObjectExternalRelationshipError) }
  }
  @available(*, deprecated, renamed: "managedObjectMerge")
  /// The Core Data error code `NSManagedObjectMergeError` as a Cocoa error code.
  public static var managedObjectMergeError: Foundation::CocoaError.Foundation::Code {
    get { Foundation::CocoaError.Foundation::Code(rawValue: NSManagedObjectMergeError) }
  }
  @available(*, deprecated, renamed: "managedObjectConstraintMerge")
  /// The Core Data error code `NSManagedObjectConstraintMergeError` as a Cocoa error code.
  public static var managedObjectConstraintMergeError: Foundation::CocoaError.Foundation::Code {
    get { Foundation::CocoaError.Foundation::Code(rawValue: NSManagedObjectConstraintMergeError) }
  }
  @available(*, deprecated, renamed: "persistentStoreInvalidType")
  /// The Core Data error code `NSPersistentStoreInvalidTypeError` as a Cocoa error code.
  public static var persistentStoreInvalidTypeError: Foundation::CocoaError.Foundation::Code {
    get { Foundation::CocoaError.Foundation::Code(rawValue: NSPersistentStoreInvalidTypeError) }
  }
  @available(*, deprecated, renamed: "persistentStoreTypeMismatch")
  /// The Core Data error code `NSPersistentStoreTypeMismatchError` as a Cocoa error code.
  public static var persistentStoreTypeMismatchError: Foundation::CocoaError.Foundation::Code {
    get { Foundation::CocoaError.Foundation::Code(rawValue: NSPersistentStoreTypeMismatchError) }
  }
  @available(*, deprecated, renamed: "persistentStoreIncompatibleSchema")
  /// The Core Data error code `NSPersistentStoreIncompatibleSchemaError` as a Cocoa error code.
  public static var persistentStoreIncompatibleSchemaError: Foundation::CocoaError.Foundation::Code {
    get { Foundation::CocoaError.Foundation::Code(rawValue: NSPersistentStoreIncompatibleSchemaError) }
  }
  @available(*, deprecated, renamed: "persistentStoreSave")
  /// The Core Data error code `NSPersistentStoreSaveError` as a Cocoa error code.
  public static var persistentStoreSaveError: Foundation::CocoaError.Foundation::Code {
    get { Foundation::CocoaError.Foundation::Code(rawValue: NSPersistentStoreSaveError) }
  }
  @available(*, deprecated, renamed: "persistentStoreIncompleteSave")
  /// The Core Data error code `NSPersistentStoreIncompleteSaveError` as a Cocoa error code.
  public static var persistentStoreIncompleteSaveError: Foundation::CocoaError.Foundation::Code {
    get { Foundation::CocoaError.Foundation::Code(rawValue: NSPersistentStoreIncompleteSaveError) }
  }
  @available(*, deprecated, renamed: "persistentStoreSaveConflicts")
  /// The Core Data error code `NSPersistentStoreSaveConflictsError` as a Cocoa error code.
  public static var persistentStoreSaveConflictsError: Foundation::CocoaError.Foundation::Code {
    get { Foundation::CocoaError.Foundation::Code(rawValue: NSPersistentStoreSaveConflictsError) }
  }
  @available(*, deprecated, renamed: "coreData")
  /// The Core Data error code `NSCoreDataError` as a Cocoa error code.
  public static var coreDataError: Foundation::CocoaError.Foundation::Code {
    get { Foundation::CocoaError.Foundation::Code(rawValue: NSCoreDataError) }
  }
  @available(*, deprecated, renamed: "persistentStoreOperation")
  /// The Core Data error code `NSPersistentStoreOperationError` as a Cocoa error code.
  public static var persistentStoreOperationError: Foundation::CocoaError.Foundation::Code {
    get { Foundation::CocoaError.Foundation::Code(rawValue: NSPersistentStoreOperationError) }
  }
  @available(*, deprecated, renamed: "persistentStoreOpen")
  /// The Core Data error code `NSPersistentStoreOpenError` as a Cocoa error code.
  public static var persistentStoreOpenError: Foundation::CocoaError.Foundation::Code {
    get { Foundation::CocoaError.Foundation::Code(rawValue: NSPersistentStoreOpenError) }
  }
  @available(*, deprecated, renamed: "persistentStoreTimeout")
  /// The Core Data error code `NSPersistentStoreTimeoutError` as a Cocoa error code.
  public static var persistentStoreTimeoutError: Foundation::CocoaError.Foundation::Code {
    get { Foundation::CocoaError.Foundation::Code(rawValue: NSPersistentStoreTimeoutError) }
  }
  @available(*, deprecated, renamed: "persistentStoreUnsupportedRequestType")
  /// The Core Data error code `NSPersistentStoreUnsupportedRequestTypeError` as a Cocoa error code.
  public static var persistentStoreUnsupportedRequestTypeError: Foundation::CocoaError.Foundation::Code {
    get { Foundation::CocoaError.Foundation::Code(rawValue: NSPersistentStoreUnsupportedRequestTypeError) }
  }
  @available(*, deprecated, renamed: "persistentStoreIncompatibleVersionHash")
  /// The Core Data error code `NSPersistentStoreIncompatibleVersionHashError` as a Cocoa error code.
  public static var persistentStoreIncompatibleVersionHashError: Foundation::CocoaError.Foundation::Code {
    get { Foundation::CocoaError.Foundation::Code(rawValue: NSPersistentStoreIncompatibleVersionHashError) }
  }
  @available(*, deprecated, renamed: "migration")
  /// The Core Data error code `NSMigrationError` as a Cocoa error code.
  public static var migrationError: Foundation::CocoaError.Foundation::Code {
    get { Foundation::CocoaError.Foundation::Code(rawValue: NSMigrationError) }
  }
  @available(*, deprecated, renamed: "migrationCancelled")
  /// The Core Data error code `NSMigrationCancelledError` as a Cocoa error code.
  public static var migrationCancelledError: Foundation::CocoaError.Foundation::Code {
    get { Foundation::CocoaError.Foundation::Code(rawValue: NSMigrationCancelledError) }
  }
  @available(*, deprecated, renamed: "migrationMissingSourceModel")
  /// The Core Data error code `NSMigrationMissingSourceModelError` as a Cocoa error code.
  public static var migrationMissingSourceModelError: Foundation::CocoaError.Foundation::Code {
    get { Foundation::CocoaError.Foundation::Code(rawValue: NSMigrationMissingSourceModelError) }
  }
  @available(*, deprecated, renamed: "migrationMissingMappingModel")
  /// The Core Data error code `NSMigrationMissingMappingModelError` as a Cocoa error code.
  public static var migrationMissingMappingModelError: Foundation::CocoaError.Foundation::Code {
    get { Foundation::CocoaError.Foundation::Code(rawValue: NSMigrationMissingMappingModelError) }
  }
  @available(*, deprecated, renamed: "migrationManagerSourceStore")
  /// The Core Data error code `NSMigrationManagerSourceStoreError` as a Cocoa error code.
  public static var migrationManagerSourceStoreError: Foundation::CocoaError.Foundation::Code {
    get { Foundation::CocoaError.Foundation::Code(rawValue: NSMigrationManagerSourceStoreError) }
  }
  @available(*, deprecated, renamed: "migrationManagerDestinationStore")
  /// The Core Data error code `NSMigrationManagerDestinationStoreError` as a Cocoa error code.
  public static var migrationManagerDestinationStoreError: Foundation::CocoaError.Foundation::Code {
    get { Foundation::CocoaError.Foundation::Code(rawValue: NSMigrationManagerDestinationStoreError) }
  }
  @available(*, deprecated, renamed: "entityMigrationPolicy")
  /// The Core Data error code `NSEntityMigrationPolicyError` as a Cocoa error code.
  public static var entityMigrationPolicyError: Foundation::CocoaError.Foundation::Code {
    get { Foundation::CocoaError.Foundation::Code(rawValue: NSEntityMigrationPolicyError) }
  }
  @available(*, deprecated, renamed: "sqlite")
  /// The Core Data error code `NSSQLiteError` as a Cocoa error code.
  public static var sqliteError: Foundation::CocoaError.Foundation::Code {
    get { Foundation::CocoaError.Foundation::Code(rawValue: NSSQLiteError) }
  }
  @available(*, deprecated, renamed: "inferredMappingModel")
  /// The Core Data error code `NSInferredMappingModelError` as a Cocoa error code.
  public static var inferredMappingModelError: Foundation::CocoaError.Foundation::Code {
    get { Foundation::CocoaError.Foundation::Code(rawValue: NSInferredMappingModelError) }
  }
  @available(*, deprecated, renamed: "externalRecordImport")
  /// The Core Data error code `NSExternalRecordImportError` as a Cocoa error code.
  public static var externalRecordImportError: Foundation::CocoaError.Foundation::Code {
    get { Foundation::CocoaError.Foundation::Code(rawValue: NSExternalRecordImportError) }
  }
}
@available(macOS 10.4, iOS 3.0, tvOS 3.0, watchOS 1.0, *)
extension Foundation::CocoaError {
  public var validationObject: Any? {
    get { fatalError("not implemented") }
  }
  public var validationKey: Swift::String? {
    get { fatalError("not implemented") }
  }
  public var validationPredicate: Foundation::NSPredicate? {
    get { fatalError("not implemented") }
  }
  public var validationValue: Any? {
    get { fatalError("not implemented") }
  }
  public var affectedStores: [Swift::AnyObject]? {
    get { fatalError("not implemented") }
  }
  public var affectedObjects: [Swift::AnyObject]? {
    get { fatalError("not implemented") }
  }
  public var persistentStoreSaveConflicts: [CoreData::NSMergeConflict]? {
    get { fatalError("not implemented") }
  }
}
extension Foundation::CocoaError {
  @available(*, unavailable, renamed: "managedObjectValidation")
  /// The Core Data error code `NSManagedObjectValidationError` as a Cocoa error code.
  public static var ManagedObjectValidationError: Foundation::CocoaError.Foundation::Code {
    get { Foundation::CocoaError.Foundation::Code(rawValue: NSManagedObjectValidationError) }
  }
  @available(*, unavailable, renamed: "validationMultipleErrors")
  /// The Core Data error code `NSValidationMultipleErrorsError` as a Cocoa error code.
  public static var ValidationMultipleErrorsError: Foundation::CocoaError.Foundation::Code {
    get { Foundation::CocoaError.Foundation::Code(rawValue: NSValidationMultipleErrorsError) }
  }
  @available(*, unavailable, renamed: "validationMissingMandatoryProperty")
  /// The Core Data error code `NSValidationMissingMandatoryPropertyError` as a Cocoa error code.
  public static var ValidationMissingMandatoryPropertyError: Foundation::CocoaError.Foundation::Code {
    get { Foundation::CocoaError.Foundation::Code(rawValue: NSValidationMissingMandatoryPropertyError) }
  }
  @available(*, unavailable, renamed: "validationRelationshipLacksMinimumCount")
  /// The Core Data error code `NSValidationRelationshipLacksMinimumCountError` as a Cocoa error code.
  public static var ValidationRelationshipLacksMinimumCountError: Foundation::CocoaError.Foundation::Code {
    get { Foundation::CocoaError.Foundation::Code(rawValue: NSValidationRelationshipLacksMinimumCountError) }
  }
  @available(*, unavailable, renamed: "validationRelationshipExceedsMaximumCount")
  /// The Core Data error code `NSValidationRelationshipExceedsMaximumCountError` as a Cocoa error code.
  public static var ValidationRelationshipExceedsMaximumCountError: Foundation::CocoaError.Foundation::Code {
    get { Foundation::CocoaError.Foundation::Code(rawValue: NSValidationRelationshipExceedsMaximumCountError) }
  }
  @available(*, unavailable, renamed: "validationRelationshipDeniedDelete")
  /// The Core Data error code `NSValidationRelationshipDeniedDeleteError` as a Cocoa error code.
  public static var ValidationRelationshipDeniedDeleteError: Foundation::CocoaError.Foundation::Code {
    get { Foundation::CocoaError.Foundation::Code(rawValue: NSValidationRelationshipDeniedDeleteError) }
  }
  @available(*, unavailable, renamed: "validationNumberTooLarge")
  /// The Core Data error code `NSValidationNumberTooLargeError` as a Cocoa error code.
  public static var ValidationNumberTooLargeError: Foundation::CocoaError.Foundation::Code {
    get { Foundation::CocoaError.Foundation::Code(rawValue: NSValidationNumberTooLargeError) }
  }
  @available(*, unavailable, renamed: "validationNumberTooSmall")
  /// The Core Data error code `NSValidationNumberTooSmallError` as a Cocoa error code.
  public static var ValidationNumberTooSmallError: Foundation::CocoaError.Foundation::Code {
    get { Foundation::CocoaError.Foundation::Code(rawValue: NSValidationNumberTooSmallError) }
  }
  @available(*, unavailable, renamed: "validationDateTooLate")
  /// The Core Data error code `NSValidationDateTooLateError` as a Cocoa error code.
  public static var ValidationDateTooLateError: Foundation::CocoaError.Foundation::Code {
    get { Foundation::CocoaError.Foundation::Code(rawValue: NSValidationDateTooLateError) }
  }
  @available(*, unavailable, renamed: "validationDateTooSoon")
  /// The Core Data error code `NSValidationDateTooSoonError` as a Cocoa error code.
  public static var ValidationDateTooSoonError: Foundation::CocoaError.Foundation::Code {
    get { Foundation::CocoaError.Foundation::Code(rawValue: NSValidationDateTooSoonError) }
  }
  @available(*, unavailable, renamed: "validationInvalidDate")
  /// The Core Data error code `NSValidationInvalidDateError` as a Cocoa error code.
  public static var ValidationInvalidDateError: Foundation::CocoaError.Foundation::Code {
    get { Foundation::CocoaError.Foundation::Code(rawValue: NSValidationInvalidDateError) }
  }
  @available(*, unavailable, renamed: "validationStringTooLong")
  /// The Core Data error code `NSValidationStringTooLongError` as a Cocoa error code.
  public static var ValidationStringTooLongError: Foundation::CocoaError.Foundation::Code {
    get { Foundation::CocoaError.Foundation::Code(rawValue: NSValidationStringTooLongError) }
  }
  @available(*, unavailable, renamed: "validationStringTooShort")
  /// The Core Data error code `NSValidationStringTooShortError` as a Cocoa error code.
  public static var ValidationStringTooShortError: Foundation::CocoaError.Foundation::Code {
    get { Foundation::CocoaError.Foundation::Code(rawValue: NSValidationStringTooShortError) }
  }
  @available(*, unavailable, renamed: "validationStringPatternMatching")
  /// The Core Data error code `NSValidationStringPatternMatchingError` as a Cocoa error code.
  public static var ValidationStringPatternMatchingError: Foundation::CocoaError.Foundation::Code {
    get { Foundation::CocoaError.Foundation::Code(rawValue: NSValidationStringPatternMatchingError) }
  }
  @available(*, unavailable, renamed: "managedObjectContextLocking")
  /// The Core Data error code `NSManagedObjectContextLockingError` as a Cocoa error code.
  public static var ManagedObjectContextLockingError: Foundation::CocoaError.Foundation::Code {
    get { Foundation::CocoaError.Foundation::Code(rawValue: NSManagedObjectContextLockingError) }
  }
  @available(*, unavailable, renamed: "persistentStoreCoordinatorLocking")
  /// The Core Data error code `NSPersistentStoreCoordinatorLockingError` as a Cocoa error code.
  public static var PersistentStoreCoordinatorLockingError: Foundation::CocoaError.Foundation::Code {
    get { Foundation::CocoaError.Foundation::Code(rawValue: NSPersistentStoreCoordinatorLockingError) }
  }
  @available(*, unavailable, renamed: "managedObjectReferentialIntegrity")
  /// The Core Data error code `NSManagedObjectReferentialIntegrityError` as a Cocoa error code.
  public static var ManagedObjectReferentialIntegrityError: Foundation::CocoaError.Foundation::Code {
    get { Foundation::CocoaError.Foundation::Code(rawValue: NSManagedObjectReferentialIntegrityError) }
  }
  @available(*, unavailable, renamed: "managedObjectExternalRelationship")
  /// The Core Data error code `NSManagedObjectExternalRelationshipError` as a Cocoa error code.
  public static var ManagedObjectExternalRelationshipError: Foundation::CocoaError.Foundation::Code {
    get { Foundation::CocoaError.Foundation::Code(rawValue: NSManagedObjectExternalRelationshipError) }
  }
  @available(*, unavailable, renamed: "managedObjectMerge")
  /// The Core Data error code `NSManagedObjectMergeError` as a Cocoa error code.
  public static var ManagedObjectMergeError: Foundation::CocoaError.Foundation::Code {
    get { Foundation::CocoaError.Foundation::Code(rawValue: NSManagedObjectMergeError) }
  }
  @available(*, unavailable, renamed: "managedObjectConstraintMerge")
  /// The Core Data error code `NSManagedObjectConstraintMergeError` as a Cocoa error code.
  public static var ManagedObjectConstraintMergeError: Foundation::CocoaError.Foundation::Code {
    get { Foundation::CocoaError.Foundation::Code(rawValue: NSManagedObjectConstraintMergeError) }
  }
  @available(*, unavailable, renamed: "persistentStoreInvalidType")
  /// The Core Data error code `NSPersistentStoreInvalidTypeError` as a Cocoa error code.
  public static var PersistentStoreInvalidTypeError: Foundation::CocoaError.Foundation::Code {
    get { Foundation::CocoaError.Foundation::Code(rawValue: NSPersistentStoreInvalidTypeError) }
  }
  @available(*, unavailable, renamed: "persistentStoreTypeMismatch")
  /// The Core Data error code `NSPersistentStoreTypeMismatchError` as a Cocoa error code.
  public static var PersistentStoreTypeMismatchError: Foundation::CocoaError.Foundation::Code {
    get { Foundation::CocoaError.Foundation::Code(rawValue: NSPersistentStoreTypeMismatchError) }
  }
  @available(*, unavailable, renamed: "persistentStoreIncompatibleSchema")
  /// The Core Data error code `NSPersistentStoreIncompatibleSchemaError` as a Cocoa error code.
  public static var PersistentStoreIncompatibleSchemaError: Foundation::CocoaError.Foundation::Code {
    get { Foundation::CocoaError.Foundation::Code(rawValue: NSPersistentStoreIncompatibleSchemaError) }
  }
  @available(*, unavailable, renamed: "persistentStoreSave")
  /// The Core Data error code `NSPersistentStoreSaveError` as a Cocoa error code.
  public static var PersistentStoreSaveError: Foundation::CocoaError.Foundation::Code {
    get { Foundation::CocoaError.Foundation::Code(rawValue: NSPersistentStoreSaveError) }
  }
  @available(*, unavailable, renamed: "persistentStoreIncompleteSave")
  /// The Core Data error code `NSPersistentStoreIncompleteSaveError` as a Cocoa error code.
  public static var PersistentStoreIncompleteSaveError: Foundation::CocoaError.Foundation::Code {
    get { Foundation::CocoaError.Foundation::Code(rawValue: NSPersistentStoreIncompleteSaveError) }
  }
  @available(*, unavailable, renamed: "persistentStoreSaveConflicts")
  /// The Core Data error code `NSPersistentStoreSaveConflictsError` as a Cocoa error code.
  public static var PersistentStoreSaveConflictsError: Foundation::CocoaError.Foundation::Code {
    get { Foundation::CocoaError.Foundation::Code(rawValue: NSPersistentStoreSaveConflictsError) }
  }
  @available(*, unavailable, renamed: "coreData")
  /// The Core Data error code `NSCoreDataError` as a Cocoa error code.
  public static var CoreDataError: Foundation::CocoaError.Foundation::Code {
    get { Foundation::CocoaError.Foundation::Code(rawValue: NSCoreDataError) }
  }
  @available(*, unavailable, renamed: "persistentStoreOperation")
  /// The Core Data error code `NSPersistentStoreOperationError` as a Cocoa error code.
  public static var PersistentStoreOperationError: Foundation::CocoaError.Foundation::Code {
    get { Foundation::CocoaError.Foundation::Code(rawValue: NSPersistentStoreOperationError) }
  }
  @available(*, unavailable, renamed: "persistentStoreOpen")
  /// The Core Data error code `NSPersistentStoreOpenError` as a Cocoa error code.
  public static var PersistentStoreOpenError: Foundation::CocoaError.Foundation::Code {
    get { Foundation::CocoaError.Foundation::Code(rawValue: NSPersistentStoreOpenError) }
  }
  @available(*, unavailable, renamed: "persistentStoreTimeout")
  /// The Core Data error code `NSPersistentStoreTimeoutError` as a Cocoa error code.
  public static var PersistentStoreTimeoutError: Foundation::CocoaError.Foundation::Code {
    get { Foundation::CocoaError.Foundation::Code(rawValue: NSPersistentStoreTimeoutError) }
  }
  @available(*, unavailable, renamed: "persistentStoreUnsupportedRequestType")
  /// The Core Data error code `NSPersistentStoreUnsupportedRequestTypeError` as a Cocoa error code.
  public static var PersistentStoreUnsupportedRequestTypeError: Foundation::CocoaError.Foundation::Code {
    get { Foundation::CocoaError.Foundation::Code(rawValue: NSPersistentStoreUnsupportedRequestTypeError) }
  }
  @available(*, unavailable, renamed: "persistentStoreIncompatibleVersionHash")
  /// The Core Data error code `NSPersistentStoreIncompatibleVersionHashError` as a Cocoa error code.
  public static var PersistentStoreIncompatibleVersionHashError: Foundation::CocoaError.Foundation::Code {
    get { Foundation::CocoaError.Foundation::Code(rawValue: NSPersistentStoreIncompatibleVersionHashError) }
  }
  @available(*, unavailable, renamed: "migration")
  /// The Core Data error code `NSMigrationError` as a Cocoa error code.
  public static var MigrationError: Foundation::CocoaError.Foundation::Code {
    get { Foundation::CocoaError.Foundation::Code(rawValue: NSMigrationError) }
  }
  @available(*, unavailable, renamed: "migrationCancelled")
  /// The Core Data error code `NSMigrationCancelledError` as a Cocoa error code.
  public static var MigrationCancelledError: Foundation::CocoaError.Foundation::Code {
    get { Foundation::CocoaError.Foundation::Code(rawValue: NSMigrationCancelledError) }
  }
  @available(*, unavailable, renamed: "migrationMissingSourceModel")
  /// The Core Data error code `NSMigrationMissingSourceModelError` as a Cocoa error code.
  public static var MigrationMissingSourceModelError: Foundation::CocoaError.Foundation::Code {
    get { Foundation::CocoaError.Foundation::Code(rawValue: NSMigrationMissingSourceModelError) }
  }
  @available(*, unavailable, renamed: "migrationMissingMappingModel")
  /// The Core Data error code `NSMigrationMissingMappingModelError` as a Cocoa error code.
  public static var MigrationMissingMappingModelError: Foundation::CocoaError.Foundation::Code {
    get { Foundation::CocoaError.Foundation::Code(rawValue: NSMigrationMissingMappingModelError) }
  }
  @available(*, unavailable, renamed: "migrationManagerSourceStore")
  /// The Core Data error code `NSMigrationManagerSourceStoreError` as a Cocoa error code.
  public static var MigrationManagerSourceStoreError: Foundation::CocoaError.Foundation::Code {
    get { Foundation::CocoaError.Foundation::Code(rawValue: NSMigrationManagerSourceStoreError) }
  }
  @available(*, unavailable, renamed: "migrationManagerDestinationStore")
  /// The Core Data error code `NSMigrationManagerDestinationStoreError` as a Cocoa error code.
  public static var MigrationManagerDestinationStoreError: Foundation::CocoaError.Foundation::Code {
    get { Foundation::CocoaError.Foundation::Code(rawValue: NSMigrationManagerDestinationStoreError) }
  }
  @available(*, unavailable, renamed: "entityMigrationPolicy")
  /// The Core Data error code `NSEntityMigrationPolicyError` as a Cocoa error code.
  public static var EntityMigrationPolicyError: Foundation::CocoaError.Foundation::Code {
    get { Foundation::CocoaError.Foundation::Code(rawValue: NSEntityMigrationPolicyError) }
  }
  @available(*, unavailable, renamed: "sqlite")
  /// The Core Data error code `NSSQLiteError` as a Cocoa error code.
  public static var SQLiteError: Foundation::CocoaError.Foundation::Code {
    get { Foundation::CocoaError.Foundation::Code(rawValue: NSSQLiteError) }
  }
  @available(*, unavailable, renamed: "inferredMappingModel")
  /// The Core Data error code `NSInferredMappingModelError` as a Cocoa error code.
  public static var InferredMappingModelError: Foundation::CocoaError.Foundation::Code {
    get { Foundation::CocoaError.Foundation::Code(rawValue: NSInferredMappingModelError) }
  }
  @available(*, unavailable, renamed: "externalRecordImport")
  /// The Core Data error code `NSExternalRecordImportError` as a Cocoa error code.
  public static var ExternalRecordImportError: Foundation::CocoaError.Foundation::Code {
    get { Foundation::CocoaError.Foundation::Code(rawValue: NSExternalRecordImportError) }
  }
}
@available(macOS 12.0, iOS 15.0, tvOS 15.0, watchOS 8.0, *)
extension CoreData::NSPersistentContainer {
  /// The directory where stores are kept by default.
  public class var defaultDirectoryURL: Foundation::URL {
    get { BlockResults.defaultDirectoryURL(of: self) }
  }
}
@available(macOS 12.0, iOS 15.0, tvOS 15.0, watchOS 8.0, *)
extension CoreData::NSPersistentContainer {
  @available(macOS 12.0, iOS 15.0, tvOS 15.0, watchOS 8.0, *)
  /// Runs a block on a new background context's queue and returns its result.
  public func performBackgroundTask<T>(_ block: @escaping (CoreData::NSManagedObjectContext) throws -> T) async rethrows -> T {
    let context = newBackgroundContext()
    let result: Swift::Result<T, any Swift::Error> = await withCheckedContinuation { continuation in
      context.perform { continuation.resume(returning: Swift::Result { try block(context) }) }
    }
    return try BlockResults.value(of: result, rescue: { throw $0 })
  }
}
@available(swift 5.8)
@available(macOS 14, iOS 17, tvOS 17, watchOS 10, *)
extension CoreData::NSCustomMigrationStage {
  @available(swift 5.8)
  @available(macOS 14, iOS 17, tvOS 17, watchOS 10, *)
  /// Makes a stage that migrates from the current model to the next one.
  convenience public init(migratingFrom currentModel: CoreData::NSManagedObjectModelReference, to nextModel: CoreData::NSManagedObjectModelReference) { self.init(__currentModelReference: currentModel, nextModelReference: nextModel) }
  @available(swift 5.8)
  @available(macOS 14, iOS 17, tvOS 17, watchOS 10, *)
  public var willMigrateHandler: ((_ migrationManager: CoreData::NSStagedMigrationManager, _ migrationStage: CoreData::NSCustomMigrationStage) throws -> Swift::Void)? {
    get { fatalError("not implemented") }
    set { fatalError("not implemented") }
  }
  @available(swift 5.8)
  @available(macOS 14, iOS 17, tvOS 17, watchOS 10, *)
  public var didMigrateHandler: ((_ migrationManager: CoreData::NSStagedMigrationManager, _ migrationStage: CoreData::NSCustomMigrationStage) throws -> Swift::Void)? {
    get { fatalError("not implemented") }
    set { fatalError("not implemented") }
  }
}
@available(macOS 12.0, iOS 15.0, tvOS 15.0, watchOS 8.0, *)
extension CoreData::NSExpressionDescription {
  /// The type of the expression's result, as the Swift wrapper.
  public var resultType: CoreData::NSAttributeDescription.CoreData::AttributeType {
    get { .init(rawValue: expressionResultType) }
    set { expressionResultType = newValue.rawValue }
  }
}
@available(macOS 12.0, iOS 15.0, tvOS 15.0, watchOS 8.0, *)
extension CoreData::NSAttributeDescription {
  /// An attribute type, wrapping the Objective-C attribute type value.
  public struct AttributeType : Swift::Hashable, Swift::Equatable, Swift::RawRepresentable {
    /// The wrapped value.
    public var rawValue: CoreData::NSAttributeType
    /// Wraps a value.
    public init(rawValue: CoreData::NSAttributeType) { self.rawValue = rawValue }
    @available(macOS 12.0, iOS 15.0, tvOS 15.0, watchOS 8.0, *)
    public typealias RawValue = CoreData::NSAttributeType
  }
  /// The attribute's type, as the Swift wrapper.
  public var type: CoreData::NSAttributeDescription.CoreData::AttributeType {
    get { .init(rawValue: attributeType) }
    set { attributeType = newValue.rawValue }
  }
}
@available(macOS 12.0, iOS 15.0, tvOS 15.0, watchOS 8.0, *)
extension CoreData::NSAttributeDescription.CoreData::AttributeType {
  /// The `undefinedAttributeType` attribute type.
  public static var undefined: CoreData::NSAttributeDescription.CoreData::AttributeType { .init(rawValue: .undefinedAttributeType) }
  /// The `integer16AttributeType` attribute type.
  public static var integer16: CoreData::NSAttributeDescription.CoreData::AttributeType { .init(rawValue: .integer16AttributeType) }
  /// The `integer32AttributeType` attribute type.
  public static var integer32: CoreData::NSAttributeDescription.CoreData::AttributeType { .init(rawValue: .integer32AttributeType) }
  /// The `integer64AttributeType` attribute type.
  public static var integer64: CoreData::NSAttributeDescription.CoreData::AttributeType { .init(rawValue: .integer64AttributeType) }
  /// The `decimalAttributeType` attribute type.
  public static var decimal: CoreData::NSAttributeDescription.CoreData::AttributeType { .init(rawValue: .decimalAttributeType) }
  /// The `doubleAttributeType` attribute type.
  public static var double: CoreData::NSAttributeDescription.CoreData::AttributeType { .init(rawValue: .doubleAttributeType) }
  /// The `floatAttributeType` attribute type.
  public static var float: CoreData::NSAttributeDescription.CoreData::AttributeType { .init(rawValue: .floatAttributeType) }
  /// The `stringAttributeType` attribute type.
  public static var string: CoreData::NSAttributeDescription.CoreData::AttributeType { .init(rawValue: .stringAttributeType) }
  /// The `booleanAttributeType` attribute type.
  public static var boolean: CoreData::NSAttributeDescription.CoreData::AttributeType { .init(rawValue: .booleanAttributeType) }
  /// The `dateAttributeType` attribute type.
  public static var date: CoreData::NSAttributeDescription.CoreData::AttributeType { .init(rawValue: .dateAttributeType) }
  /// The `binaryDataAttributeType` attribute type.
  public static var binaryData: CoreData::NSAttributeDescription.CoreData::AttributeType { .init(rawValue: .binaryDataAttributeType) }
  /// The `UUIDAttributeType` attribute type.
  public static var uuid: CoreData::NSAttributeDescription.CoreData::AttributeType { .init(rawValue: .UUIDAttributeType) }
  /// The `URIAttributeType` attribute type.
  public static var uri: CoreData::NSAttributeDescription.CoreData::AttributeType { .init(rawValue: .URIAttributeType) }
  /// The `transformableAttributeType` attribute type.
  public static var transformable: CoreData::NSAttributeDescription.CoreData::AttributeType { .init(rawValue: .transformableAttributeType) }
  /// The `objectIDAttributeType` attribute type.
  public static var objectID: CoreData::NSAttributeDescription.CoreData::AttributeType { .init(rawValue: .objectIDAttributeType) }
  @available(macOS 14.0, iOS 17.0, tvOS 17.0, watchOS 10.0, *)
  /// The `compositeAttributeType` attribute type.
  public static var composite: CoreData::NSAttributeDescription.CoreData::AttributeType { .init(rawValue: .compositeAttributeType) }
}
@available(macOS 10.4, iOS 3.0, tvOS 3.0, watchOS 1.0, *)
extension CoreData::NSManagedObjectContext {
  @available(macOS 10.4, iOS 3.0, tvOS 3.0, watchOS 1.0, *)
  /// Runs a fetch request, its results typed as the request says.
  nonisolated public func fetch<T>(_ request: CoreData::NSFetchRequest<T>) throws -> [T] where T : CoreData::NSFetchRequestResult {
    try __execute(unsafeBitCast(request, to: CoreData::NSFetchRequest<any CoreData::NSFetchRequestResult>.self)).map { $0 as! T }
  }
  @available(macOS 12.0, iOS 15.0, tvOS 15.0, watchOS 8.0, *)
  /// Runs a fetch request.
  @_disfavoredOverload nonisolated public func fetch(_ request: CoreData::NSFetchRequest<any CoreData::NSFetchRequestResult>) throws -> [Any] {
    try __execute(request)
  }
  @available(macOS 10.5, iOS 3.0, tvOS 3.0, watchOS 1.0, *)
  /// The number of objects a fetch request would return.
  nonisolated public func count<T>(for request: CoreData::NSFetchRequest<T>) throws -> Swift::Int where T : CoreData::NSFetchRequestResult {
    let counting = unsafeBitCast(request.copy() as AnyObject, to: CoreData::NSFetchRequest<any CoreData::NSFetchRequestResult>.self)
    counting.resultType = .countResultType
    return (try __execute(counting).first as? Foundation::NSNumber)?.intValue ?? 0
  }
}
@available(macOS 10.4, iOS 3.0, tvOS 3.0, watchOS 1.0, *)
extension CoreData::NSManagedObjectContext {
  @available(macOS 10.5, iOS 3.0, tvOS 3.0, watchOS 1.0, *)
  /// The notification name `NSManagedObjectContextWillSaveNotification`.
  public static var willSaveObjectsNotification: Foundation::Notification.Foundation::Name { .NSManagedObjectContextWillSave }
  @available(macOS 10.4, iOS 3.0, tvOS 3.0, watchOS 1.0, *)
  /// The notification name `NSManagedObjectContextDidSaveNotification`.
  public static var didSaveObjectsNotification: Foundation::Notification.Foundation::Name { .NSManagedObjectContextDidSave }
  @available(macOS 10.4, iOS 3.0, tvOS 3.0, watchOS 1.0, *)
  /// The notification name `NSManagedObjectContextObjectsDidChangeNotification`.
  public static var didChangeObjectsNotification: Foundation::Notification.Foundation::Name { .NSManagedObjectContextObjectsDidChange }
  @available(macOS 10.12, iOS 10.3, tvOS 10.2, watchOS 3.2, *)
  /// The notification name `NSManagedObjectContextDidSaveObjectIDsNotification`.
  public static var didSaveObjectIDsNotification: Foundation::Notification.Foundation::Name { .NSManagedObjectContextDidSaveObjectIDs }
  @available(macOS 10.12, iOS 10.3, tvOS 10.2, watchOS 3.2, *)
  /// The notification name `NSManagedObjectContextDidMergeChangesObjectIDsNotification`.
  public static var didMergeChangesObjectIDsNotification: Foundation::Notification.Foundation::Name { .NSManagedObjectContextDidMergeChangesObjectIDs }
  @available(macOS 10.4, iOS 3.0, tvOS 3.0, watchOS 1.0, *)
  /// The keys of a context notification's userInfo.
  public enum NotificationKey : Swift::String {
    @available(macOS 10.12, iOS 10.0, tvOS 10.0, watchOS 3.0, *)
    case queryGeneration
    @available(macOS 10.5, iOS 3.0, tvOS 3.0, watchOS 1.0, *)
    case invalidatedAllObjects
    @available(macOS 10.4, iOS 3.0, tvOS 3.0, watchOS 1.0, *)
    case insertedObjects
    @available(macOS 10.4, iOS 3.0, tvOS 3.0, watchOS 1.0, *)
    case updatedObjects
    @available(macOS 10.4, iOS 3.0, tvOS 3.0, watchOS 1.0, *)
    case deletedObjects
    @available(macOS 10.5, iOS 3.0, tvOS 3.0, watchOS 1.0, *)
    case refreshedObjects
    @available(macOS 10.5, iOS 3.0, tvOS 3.0, watchOS 1.0, *)
    case invalidatedObjects
    @available(macOS 10.12, iOS 10.3, tvOS 10.2, watchOS 3.2, *)
    case insertedObjectIDs
    @available(macOS 10.12, iOS 10.3, tvOS 10.2, watchOS 3.2, *)
    case updatedObjectIDs
    @available(macOS 10.12, iOS 10.3, tvOS 10.2, watchOS 3.2, *)
    case deletedObjectIDs
    @available(macOS 10.12, iOS 10.3, tvOS 10.2, watchOS 3.2, *)
    case refreshedObjectIDs
    @available(macOS 10.12, iOS 10.3, tvOS 10.2, watchOS 3.2, *)
    case invalidatedObjectIDs
    /// The key whose string is the given one, or nil when no key has it.
    public init?(rawValue: Swift::String) {
      guard let key = Self.allKeys.first(where: { $0.rawValue == rawValue }) else { return nil }
      self = key
    }
    @available(macOS 10.4, iOS 3.0, tvOS 3.0, watchOS 1.0, *)
    public typealias RawValue = Swift::String
    /// The userInfo key string, the same as the Objective-C key constant.
    public var rawValue: Swift::String {
      switch self {
      case .queryGeneration: return NSManagedObjectContextQueryGenerationKey
      case .invalidatedAllObjects: return NSInvalidatedAllObjectsKey
      case .insertedObjects: return NSInsertedObjectsKey
      case .updatedObjects: return NSUpdatedObjectsKey
      case .deletedObjects: return NSDeletedObjectsKey
      case .refreshedObjects: return NSRefreshedObjectsKey
      case .invalidatedObjects: return NSInvalidatedObjectsKey
      case .insertedObjectIDs: return NSInsertedObjectIDsKey
      case .updatedObjectIDs: return NSUpdatedObjectIDsKey
      case .deletedObjectIDs: return NSDeletedObjectIDsKey
      case .refreshedObjectIDs: return NSRefreshedObjectIDsKey
      case .invalidatedObjectIDs: return NSInvalidatedObjectIDsKey
      }
    }
    private static let allKeys: [Self] = [.queryGeneration, .invalidatedAllObjects, .insertedObjects, .updatedObjects, .deletedObjects, .refreshedObjects, .invalidatedObjects, .insertedObjectIDs, .updatedObjectIDs, .deletedObjectIDs, .refreshedObjectIDs, .invalidatedObjectIDs]
  }
}
@available(macOS 12.0, iOS 15.0, tvOS 15.0, watchOS 8.0, *)
extension CoreData::NSManagedObjectContext.CoreData::ConcurrencyType {
  /// The `privateQueueConcurrencyType` concurrency type.
  public static var privateQueue: CoreData::NSManagedObjectContext.CoreData::ConcurrencyType { .init(rawValue: .privateQueueConcurrencyType) }
  /// The `mainQueueConcurrencyType` concurrency type.
  public static var mainQueue: CoreData::NSManagedObjectContext.CoreData::ConcurrencyType { .init(rawValue: .mainQueueConcurrencyType) }
}
@available(macOS 12.0, iOS 15.0, tvOS 15.0, watchOS 8.0, *)
extension CoreData::NSManagedObjectContext {
  /// A context concurrency type, wrapping the Objective-C value.
  public struct ConcurrencyType : Swift::Hashable, Swift::Equatable, Swift::RawRepresentable {
    /// The wrapped value.
    public var rawValue: CoreData::NSManagedObjectContextConcurrencyType
    /// Wraps a value.
    public init(rawValue: CoreData::NSManagedObjectContextConcurrencyType) { self.rawValue = rawValue }
    @available(macOS 12.0, iOS 15.0, tvOS 15.0, watchOS 8.0, *)
    public typealias RawValue = CoreData::NSManagedObjectContextConcurrencyType
  }
  /// When a block given to `perform(schedule:_:)` runs.
  public enum ScheduledTaskType {
    /// Runs at once when already on the context's queue, otherwise as soon as the queue allows.
    case immediate
    /// Always added to the end of the context's queue.
    case enqueued
    /// Whether two scheduling choices are the same.
    public static func == (a: CoreData::NSManagedObjectContext.CoreData::ScheduledTaskType, b: CoreData::NSManagedObjectContext.CoreData::ScheduledTaskType) -> Swift::Bool {
      switch (a, b) {
      case (.immediate, .immediate), (.enqueued, .enqueued): return true
      default: return false
      }
    }
    /// Feeds the choice to a hasher.
    public func hash(into hasher: inout Swift::Hasher) { hasher.combine(self == .immediate ? 0 : 1) }
    /// The choice's hash.
    public var hashValue: Swift::Int {
    get { var hasher = Swift::Hasher(); hash(into: &hasher); return hasher.finalize() }
  }
  }
  /// Makes a context of the concurrency type.
  convenience nonisolated public init(_ type: CoreData::NSManagedObjectContext.CoreData::ConcurrencyType) { self.init(concurrencyType: type.rawValue) }
}
@available(macOS 12.0, iOS 15.0, tvOS 15.0, watchOS 8.0, *)
extension CoreData::NSManagedObjectContext {
  /// Runs a block on the context's queue, waiting for it, and returns its result.
  @preconcurrency nonisolated public func performAndWait<T>(_ block: @Sendable () throws -> T) rethrows -> T {
    try BlockResults.runAndWait(block, rescue: { throw $0 }) { work in performAndWait(work) }
  }
  /// Runs a block on the context's queue and returns its result: at once if already on the
  /// queue and the schedule allows, otherwise at the end of the queue.
  @preconcurrency nonisolated public func perform<T>(schedule: CoreData::NSManagedObjectContext.CoreData::ScheduledTaskType = .immediate, _ block: @escaping @Sendable () throws -> T) async rethrows -> T {
    let result: Swift::Result<T, any Swift::Error> = await withCheckedContinuation { continuation in
      if schedule == .immediate, isOnContextQueue {
        run { continuation.resume(returning: Swift::Result { try block() }) }
      } else {
        perform { continuation.resume(returning: Swift::Result { try block() }) }
      }
    }
    return try BlockResults.value(of: result, rescue: { throw $0 })
  }
}
@available(macOS 27.0, iOS 27.0, tvOS 27.0, watchOS 27.0, visionOS 27.0, *)
extension CoreData::NSManagedObjectContext {
  public struct WillSaveMessage : Foundation::NotificationCenter.Foundation::MainActorMessage {
    public typealias Subject = CoreData::NSManagedObjectContext
    public static var name: Foundation::Notification.Foundation::Name { fatalError("not implemented") }
    /// The message's `context` value.
    public var context: CoreData::NSManagedObjectContext
    @_Concurrency::MainActor public static func makeMessage(_ notification: Foundation::Notification) -> CoreData::NSManagedObjectContext.CoreData::WillSaveMessage? { fatalError("not implemented") }
    @_Concurrency::MainActor public static func makeNotification(_ message: CoreData::NSManagedObjectContext.CoreData::WillSaveMessage) -> Foundation::Notification { fatalError("not implemented") }
  }
  public struct DidSaveMessage : Foundation::NotificationCenter.Foundation::MainActorMessage {
    public typealias Subject = CoreData::NSManagedObjectContext
    public static var name: Foundation::Notification.Foundation::Name { fatalError("not implemented") }
    /// The message's `context` value.
    public var context: CoreData::NSManagedObjectContext
    public var inserted: Swift::Set<CoreData::NSManagedObject> {
    get { fatalError("not implemented") }
  }
    public var updated: Swift::Set<CoreData::NSManagedObject> {
    get { fatalError("not implemented") }
  }
    public var deleted: Swift::Set<CoreData::NSManagedObject> {
    get { fatalError("not implemented") }
  }
    public var queryGeneration: CoreData::NSQueryGenerationToken? { fatalError("not implemented") }
    public var historyToken: CoreData::NSPersistentHistoryToken? { fatalError("not implemented") }
    @_Concurrency::MainActor public static func makeMessage(_ notification: Foundation::Notification) -> CoreData::NSManagedObjectContext.CoreData::DidSaveMessage? { fatalError("not implemented") }
    @_Concurrency::MainActor public static func makeNotification(_ message: CoreData::NSManagedObjectContext.CoreData::DidSaveMessage) -> Foundation::Notification { fatalError("not implemented") }
  }
  public struct ObjectsDidChangeMessage : Foundation::NotificationCenter.Foundation::MainActorMessage {
    public typealias Subject = CoreData::NSManagedObjectContext
    public static var name: Foundation::Notification.Foundation::Name { fatalError("not implemented") }
    /// The message's `context` value.
    public var context: CoreData::NSManagedObjectContext
    public var inserted: Swift::Set<CoreData::NSManagedObject> {
    get { fatalError("not implemented") }
  }
    public var updated: Swift::Set<CoreData::NSManagedObject> {
    get { fatalError("not implemented") }
  }
    public var deleted: Swift::Set<CoreData::NSManagedObject> {
    get { fatalError("not implemented") }
  }
    public var refreshed: Swift::Set<CoreData::NSManagedObject> {
    get { fatalError("not implemented") }
  }
    public var invalidated: Swift::Set<CoreData::NSManagedObject> {
    get { fatalError("not implemented") }
  }
    public var invalidatedAll: Swift::Bool? { fatalError("not implemented") }
    @_Concurrency::MainActor public static func makeMessage(_ notification: Foundation::Notification) -> CoreData::NSManagedObjectContext.CoreData::ObjectsDidChangeMessage? { fatalError("not implemented") }
    @_Concurrency::MainActor public static func makeNotification(_ message: CoreData::NSManagedObjectContext.CoreData::ObjectsDidChangeMessage) -> Foundation::Notification { fatalError("not implemented") }
  }
  public struct DidSaveObjectIDsMessage : Foundation::NotificationCenter.Foundation::MainActorMessage {
    public typealias Subject = CoreData::NSManagedObjectContext
    public static var name: Foundation::Notification.Foundation::Name { fatalError("not implemented") }
    /// The message's `context` value.
    public var context: CoreData::NSManagedObjectContext
    /// The message's `insertedIDs` value.
    public var insertedIDs: Swift::Set<CoreData::NSManagedObjectID>
    /// The message's `updatedIDs` value.
    public var updatedIDs: Swift::Set<CoreData::NSManagedObjectID>
    /// The message's `deletedIDs` value.
    public var deletedIDs: Swift::Set<CoreData::NSManagedObjectID>
    /// The message's `refreshedIDs` value.
    public var refreshedIDs: Swift::Set<CoreData::NSManagedObjectID>
    /// The message's `invalidatedIDs` value.
    public var invalidatedIDs: Swift::Set<CoreData::NSManagedObjectID>
    /// The message's `queryGeneration` value.
    public var queryGeneration: CoreData::NSQueryGenerationToken?
    /// The message's `historyToken` value.
    public var historyToken: CoreData::NSPersistentHistoryToken?
    @_Concurrency::MainActor public static func makeMessage(_ notification: Foundation::Notification) -> CoreData::NSManagedObjectContext.CoreData::DidSaveObjectIDsMessage? { fatalError("not implemented") }
    @_Concurrency::MainActor public static func makeNotification(_ message: CoreData::NSManagedObjectContext.CoreData::DidSaveObjectIDsMessage) -> Foundation::Notification { fatalError("not implemented") }
  }
  public struct DidSaveObjectIDsAsyncMessage : Foundation::NotificationCenter.Foundation::AsyncMessage {
    public typealias Subject = CoreData::NSManagedObjectContext
    public static var name: Foundation::Notification.Foundation::Name { fatalError("not implemented") }
    /// The message's `context` value.
    public var context: CoreData::NSManagedObjectContext
    /// The message's `insertedIDs` value.
    public var insertedIDs: Swift::Set<CoreData::NSManagedObjectID>
    /// The message's `updatedIDs` value.
    public var updatedIDs: Swift::Set<CoreData::NSManagedObjectID>
    /// The message's `deletedIDs` value.
    public var deletedIDs: Swift::Set<CoreData::NSManagedObjectID>
    /// The message's `refreshedIDs` value.
    public var refreshedIDs: Swift::Set<CoreData::NSManagedObjectID>
    /// The message's `invalidatedIDs` value.
    public var invalidatedIDs: Swift::Set<CoreData::NSManagedObjectID>
    /// The message's `queryGeneration` value.
    public var queryGeneration: CoreData::NSQueryGenerationToken?
    /// The message's `historyToken` value.
    public var historyToken: CoreData::NSPersistentHistoryToken?
    public static func makeMessage(_ notification: Foundation::Notification) -> CoreData::NSManagedObjectContext.CoreData::DidSaveObjectIDsAsyncMessage? { fatalError("not implemented") }
    public static func makeNotification(_ message: CoreData::NSManagedObjectContext.CoreData::DidSaveObjectIDsAsyncMessage) -> Foundation::Notification { fatalError("not implemented") }
  }
  public struct DidMergeChangesMessage : Foundation::NotificationCenter.Foundation::MainActorMessage {
    public typealias Subject = CoreData::NSManagedObjectContext
    public static var name: Foundation::Notification.Foundation::Name { fatalError("not implemented") }
    /// The message's `context` value.
    public var context: CoreData::NSManagedObjectContext
    /// The message's `insertedIDs` value.
    public var insertedIDs: Swift::Set<CoreData::NSManagedObjectID>
    /// The message's `updatedIDs` value.
    public var updatedIDs: Swift::Set<CoreData::NSManagedObjectID>
    /// The message's `deletedIDs` value.
    public var deletedIDs: Swift::Set<CoreData::NSManagedObjectID>
    /// The message's `refreshedIDs` value.
    public var refreshedIDs: Swift::Set<CoreData::NSManagedObjectID>
    /// The message's `invalidatedIDs` value.
    public var invalidatedIDs: Swift::Set<CoreData::NSManagedObjectID>
    /// The message's `queryGeneration` value.
    public var queryGeneration: CoreData::NSQueryGenerationToken?
    /// The message's `historyToken` value.
    public var historyToken: CoreData::NSPersistentHistoryToken?
    @_Concurrency::MainActor public static func makeMessage(_ notification: Foundation::Notification) -> CoreData::NSManagedObjectContext.CoreData::DidMergeChangesMessage? { fatalError("not implemented") }
    @_Concurrency::MainActor public static func makeNotification(_ message: CoreData::NSManagedObjectContext.CoreData::DidMergeChangesMessage) -> Foundation::Notification { fatalError("not implemented") }
  }
  public struct DidMergeChangesAsyncMessage : Foundation::NotificationCenter.Foundation::AsyncMessage {
    public typealias Subject = CoreData::NSManagedObjectContext
    public static var name: Foundation::Notification.Foundation::Name { fatalError("not implemented") }
    /// The message's `context` value.
    public var context: CoreData::NSManagedObjectContext
    /// The message's `insertedIDs` value.
    public var insertedIDs: Swift::Set<CoreData::NSManagedObjectID>
    /// The message's `updatedIDs` value.
    public var updatedIDs: Swift::Set<CoreData::NSManagedObjectID>
    /// The message's `deletedIDs` value.
    public var deletedIDs: Swift::Set<CoreData::NSManagedObjectID>
    /// The message's `refreshedIDs` value.
    public var refreshedIDs: Swift::Set<CoreData::NSManagedObjectID>
    /// The message's `invalidatedIDs` value.
    public var invalidatedIDs: Swift::Set<CoreData::NSManagedObjectID>
    /// The message's `queryGeneration` value.
    public var queryGeneration: CoreData::NSQueryGenerationToken?
    /// The message's `historyToken` value.
    public var historyToken: CoreData::NSPersistentHistoryToken?
    public static func makeMessage(_ notification: Foundation::Notification) -> CoreData::NSManagedObjectContext.CoreData::DidMergeChangesAsyncMessage? { fatalError("not implemented") }
    public static func makeNotification(_ message: CoreData::NSManagedObjectContext.CoreData::DidMergeChangesAsyncMessage) -> Foundation::Notification { fatalError("not implemented") }
  }
}
@available(macOS 27.0, iOS 27.0, tvOS 27.0, watchOS 27.0, visionOS 27.0, *)
extension Foundation::NotificationCenter.Foundation::MessageIdentifier where Self == Foundation::NotificationCenter.Foundation::BaseMessageIdentifier<CoreData::NSManagedObjectContext.CoreData::WillSaveMessage> {
  public static var willSave: Foundation::NotificationCenter.Foundation::BaseMessageIdentifier<CoreData::NSManagedObjectContext.CoreData::WillSaveMessage> {
    get { fatalError("not implemented") }
  }
}
@available(macOS 27.0, iOS 27.0, tvOS 27.0, watchOS 27.0, visionOS 27.0, *)
extension Foundation::NotificationCenter.Foundation::MessageIdentifier where Self == Foundation::NotificationCenter.Foundation::BaseMessageIdentifier<CoreData::NSManagedObjectContext.CoreData::DidSaveMessage> {
  public static var didSave: Foundation::NotificationCenter.Foundation::BaseMessageIdentifier<CoreData::NSManagedObjectContext.CoreData::DidSaveMessage> {
    get { fatalError("not implemented") }
  }
}
@available(macOS 27.0, iOS 27.0, tvOS 27.0, watchOS 27.0, visionOS 27.0, *)
extension Foundation::NotificationCenter.Foundation::MessageIdentifier where Self == Foundation::NotificationCenter.Foundation::BaseMessageIdentifier<CoreData::NSManagedObjectContext.CoreData::ObjectsDidChangeMessage> {
  public static var objectsDidChange: Foundation::NotificationCenter.Foundation::BaseMessageIdentifier<CoreData::NSManagedObjectContext.CoreData::ObjectsDidChangeMessage> {
    get { fatalError("not implemented") }
  }
}
@available(macOS 27.0, iOS 27.0, tvOS 27.0, watchOS 27.0, visionOS 27.0, *)
extension Foundation::NotificationCenter.Foundation::MessageIdentifier where Self == Foundation::NotificationCenter.Foundation::BaseMessageIdentifier<CoreData::NSManagedObjectContext.CoreData::DidSaveObjectIDsMessage> {
  public static var didSaveObjectIDs: Foundation::NotificationCenter.Foundation::BaseMessageIdentifier<CoreData::NSManagedObjectContext.CoreData::DidSaveObjectIDsMessage> {
    get { fatalError("not implemented") }
  }
}
@available(macOS 27.0, iOS 27.0, tvOS 27.0, watchOS 27.0, visionOS 27.0, *)
extension Foundation::NotificationCenter.Foundation::MessageIdentifier where Self == Foundation::NotificationCenter.Foundation::BaseMessageIdentifier<CoreData::NSManagedObjectContext.CoreData::DidSaveObjectIDsAsyncMessage> {
  public static var didSaveObjectIDsAsync: Foundation::NotificationCenter.Foundation::BaseMessageIdentifier<CoreData::NSManagedObjectContext.CoreData::DidSaveObjectIDsAsyncMessage> {
    get { fatalError("not implemented") }
  }
}
@available(macOS 27.0, iOS 27.0, tvOS 27.0, watchOS 27.0, visionOS 27.0, *)
extension Foundation::NotificationCenter.Foundation::MessageIdentifier where Self == Foundation::NotificationCenter.Foundation::BaseMessageIdentifier<CoreData::NSManagedObjectContext.CoreData::DidMergeChangesMessage> {
  public static var didMergeChanges: Foundation::NotificationCenter.Foundation::BaseMessageIdentifier<CoreData::NSManagedObjectContext.CoreData::DidMergeChangesMessage> {
    get { fatalError("not implemented") }
  }
}
@available(macOS 27.0, iOS 27.0, tvOS 27.0, watchOS 27.0, visionOS 27.0, *)
extension Foundation::NotificationCenter.Foundation::MessageIdentifier where Self == Foundation::NotificationCenter.Foundation::BaseMessageIdentifier<CoreData::NSManagedObjectContext.CoreData::DidMergeChangesAsyncMessage> {
  public static var didMergeChangesAsync: Foundation::NotificationCenter.Foundation::BaseMessageIdentifier<CoreData::NSManagedObjectContext.CoreData::DidMergeChangesAsyncMessage> {
    get { fatalError("not implemented") }
  }
}
@available(macOS 10.4, iOS 3.0, tvOS 3.0, watchOS 1.0, *)
extension CoreData::NSManagedObjectContext.CoreData::NotificationKey : Swift::Equatable {}
@available(macOS 10.4, iOS 3.0, tvOS 3.0, watchOS 1.0, *)
extension CoreData::NSManagedObjectContext.CoreData::NotificationKey : Swift::Hashable {}
@available(macOS 10.4, iOS 3.0, tvOS 3.0, watchOS 1.0, *)
extension CoreData::NSManagedObjectContext.CoreData::NotificationKey : Swift::RawRepresentable {}
@available(macOS 12.0, iOS 15.0, tvOS 15.0, watchOS 8.0, *)
extension CoreData::NSManagedObjectContext.CoreData::ScheduledTaskType : Swift::Equatable {}
@available(macOS 12.0, iOS 15.0, tvOS 15.0, watchOS 8.0, *)
extension CoreData::NSManagedObjectContext.CoreData::ScheduledTaskType : Swift::Hashable {}


/// Helpers giving the results of blocks run on a queue back to their callers.
enum BlockResults {
  /// Runs a block through a runner that waits for it, returning its value or rethrowing its error.
  static func runAndWait<T>(_ block: () throws -> T, rescue: (any Swift::Error) throws -> Swift::Void,
                            through runner: (@Sendable () -> Swift::Void) -> Swift::Void) rethrows -> T {
    var outcome: Swift::Result<T, any Swift::Error>?
    withoutActuallyEscaping(block) { escapable in
      let box = UnsafeTransfer(escapable)
      runner { outcome = Swift::Result { try box.value() } }
    }
    return try value(of: outcome!, rescue: rescue)
  }

  /// A result's value, or its error passed to the rescue block.
  static func value<T>(of result: Swift::Result<T, any Swift::Error>, rescue: (any Swift::Error) throws -> Swift::Void) rethrows -> T {
    switch result {
    case .success(let value): return value
    case .failure(let error):
      try rescue(error)
      fatalError("the rescue block must throw")
    }
  }

  /// The default directory the Objective-C class method gives.
  static func defaultDirectoryURL(of container: CoreData::NSPersistentContainer.Type) -> Foundation::URL {
    let method: () -> Foundation::URL = container.defaultDirectoryURL
    return method()
  }
}

/// A value passed to a block that the compiler cannot prove is used on one thread at a time.
struct UnsafeTransfer<Value>: @unchecked Sendable {
  let value: Value
  init(_ value: Value) { self.value = value }
}
