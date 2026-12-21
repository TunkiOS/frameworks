#pragma once
#import <Foundation/NSArray.h>
#import <Foundation/NSDictionary.h>
#import <Foundation/NSSet.h>
#import <Foundation/NSError.h>
#import <Foundation/NSLock.h>
#import <CoreData/CoreDataDefines.h>

NS_ASSUME_NONNULL_BEGIN

@class NSURL;
@class NSValue;
@class NSManagedObjectID;
@class NSManagedObjectModel;
@class NSManagedObjectContext;
@class NSPersistentStore;
@class NSPersistentStoreRequest;
@class NSPersistentStoreDescription;
@class NSPersistentHistoryToken;

/// Store type name of the SQLite database store.
COREDATA_EXTERN NSString * const NSSQLiteStoreType API_AVAILABLE(macosx(10.4),ios(3.0));
/// Store type name of the XML file store.
COREDATA_EXTERN NSString * const NSXMLStoreType API_AVAILABLE(macosx(10.4)) API_UNAVAILABLE(ios);
/// Store type name of the binary archive store.
COREDATA_EXTERN NSString * const NSBinaryStoreType API_AVAILABLE(macosx(10.4),ios(3.0));
/// Store type name of the store kept only in memory.
COREDATA_EXTERN NSString * const NSInMemoryStoreType API_AVAILABLE(macosx(10.4),ios(3.0));

/// Metadata key holding a store's type name.
COREDATA_EXTERN NSString * const NSStoreTypeKey API_AVAILABLE(macosx(10.4),ios(3.0));

/// Metadata key holding a store's unique identifier.
COREDATA_EXTERN NSString * const NSStoreUUIDKey API_AVAILABLE(macosx(10.4),ios(3.0));

/// Posted before a coordinator's set of stores changes.
COREDATA_EXTERN NSString * const NSPersistentStoreCoordinatorStoresWillChangeNotification API_AVAILABLE(macosx(10.9),ios(7.0));

/// Posted after stores are added to or removed from a coordinator.
COREDATA_EXTERN NSString * const NSPersistentStoreCoordinatorStoresDidChangeNotification API_AVAILABLE(macosx(10.4),ios(3.0));

/// Posted before a coordinator removes a store.
COREDATA_EXTERN NSString * const NSPersistentStoreCoordinatorWillRemoveStoreNotification API_AVAILABLE(macosx(10.5),ios(3.0));

/// User-info key of the stores that were added.
COREDATA_EXTERN NSString * const NSAddedPersistentStoresKey API_AVAILABLE(macosx(10.4),ios(3.0));
/// User-info key of the stores that were removed.
COREDATA_EXTERN NSString * const NSRemovedPersistentStoresKey API_AVAILABLE(macosx(10.4),ios(3.0));

/// User-info key of the stores whose identifier changed.
COREDATA_EXTERN NSString * const NSUUIDChangedPersistentStoresKey API_AVAILABLE(macosx(10.4),ios(3.0));

/// Option that opens a store for reading only.
COREDATA_EXTERN NSString * const NSReadOnlyPersistentStoreOption API_AVAILABLE(macosx(10.4),ios(3.0));

/// Option that validates an XML store against its schema when it is read.
COREDATA_EXTERN NSString * const NSValidateXMLStoreOption API_AVAILABLE(macosx(10.4)) API_UNAVAILABLE(ios);

/// Option giving how long, in seconds, to wait for a store's lock.
COREDATA_EXTERN NSString * const NSPersistentStoreTimeoutOption API_AVAILABLE(macosx(10.5),ios(3.0));

/// Option giving a dictionary of SQLite pragmas to set when the store opens.
COREDATA_EXTERN NSString * const NSSQLitePragmasOption API_AVAILABLE(macosx(10.5),ios(3.0));

/// Option that runs SQLite's statistics analysis when the store opens.
COREDATA_EXTERN NSString * const NSSQLiteAnalyzeOption API_AVAILABLE(macosx(10.5),ios(3.0));

/// Option that compacts the SQLite database when the store opens.
COREDATA_EXTERN NSString * const NSSQLiteManualVacuumOption API_AVAILABLE(macosx(10.6),ios(3.0));

/// Option that opens a store without checking its model version.
COREDATA_EXTERN NSString * const NSIgnorePersistentStoreVersioningOption API_AVAILABLE(macosx(10.5),ios(3.0));

/// Option that migrates an older store to the current model when it is added.
COREDATA_EXTERN NSString * const NSMigratePersistentStoresAutomaticallyOption API_AVAILABLE(macosx(10.5),ios(3.0));

/// Option that derives a mapping model when migrating and none is found.
COREDATA_EXTERN NSString * const NSInferMappingModelAutomaticallyOption API_AVAILABLE(macosx(10.6),ios(3.0));

/// Metadata key of the entity version hashes the store was saved with.
COREDATA_EXTERN NSString * const NSStoreModelVersionHashesKey API_AVAILABLE(macosx(10.5),ios(3.0));

/// Metadata key of the model version identifiers the store was saved with.
COREDATA_EXTERN NSString * const NSStoreModelVersionIdentifiersKey API_AVAILABLE(macosx(10.5),ios(3.0));

/// Option naming the earliest system release a store's file format must stay readable by.
COREDATA_EXTERN NSString * const NSPersistentStoreOSCompatibility API_AVAILABLE(macosx(10.5),ios(3.0));

/// Option giving the most database connections a store keeps open.
COREDATA_EXTERN NSString * const NSPersistentStoreConnectionPoolMaxSizeKey API_AVAILABLE(macosx(10.12),ios(10.0),tvos(10.0),watchos(3.0));

/// Option giving the Spotlight indexer to attach to a store.
COREDATA_EXTERN NSString * const NSCoreDataCoreSpotlightExporter API_AVAILABLE(macosx(10.13),ios(11.0)) API_UNAVAILABLE(tvos,watchos);

/// Option giving the staged migration manager to migrate a store with.
COREDATA_EXTERN NSString * const NSPersistentStoreStagedMigrationManagerOptionKey API_AVAILABLE(macosx(14.0),ios(17.0),tvos(17.0),watchos(10.0));

/// External record format of property-list XML files.
COREDATA_EXTERN NSString * const NSXMLExternalRecordType API_DEPRECATED("External records for Spotlight are no longer supported; index with Core Spotlight.", macosx(10.6,10.13)) API_UNAVAILABLE(ios);
/// External record format of binary property-list files.
COREDATA_EXTERN NSString * const NSBinaryExternalRecordType API_DEPRECATED("External records for Spotlight are no longer supported; index with Core Spotlight.", macosx(10.6,10.13)) API_UNAVAILABLE(ios);

/// Option naming the file format of external records.
COREDATA_EXTERN NSString * const NSExternalRecordsFileFormatOption API_DEPRECATED("External records for Spotlight are no longer supported; index with Core Spotlight.", macosx(10.6,10.13)) API_UNAVAILABLE(ios);

/// Option giving the directory external records are written to.
COREDATA_EXTERN NSString * const NSExternalRecordsDirectoryOption API_DEPRECATED("External records for Spotlight are no longer supported; index with Core Spotlight.", macosx(10.6,10.13)) API_UNAVAILABLE(ios);

/// Option giving the file extension of external records.
COREDATA_EXTERN NSString * const NSExternalRecordExtensionOption API_DEPRECATED("External records for Spotlight are no longer supported; index with Core Spotlight.", macosx(10.6,10.13)) API_UNAVAILABLE(ios);

/// Key of the entity name read from an external record's location.
COREDATA_EXTERN NSString * const NSEntityNameInPathKey API_DEPRECATED("External records for Spotlight are no longer supported; index with Core Spotlight.", macosx(10.6,10.13)) API_UNAVAILABLE(ios);

/// Key of the store identifier read from an external record's location.
COREDATA_EXTERN NSString * const NSStoreUUIDInPathKey API_DEPRECATED("External records for Spotlight are no longer supported; index with Core Spotlight.", macosx(10.6,10.13)) API_UNAVAILABLE(ios);

/// Key of the store file path read from an external record's location.
COREDATA_EXTERN NSString * const NSStorePathKey API_DEPRECATED("External records for Spotlight are no longer supported; index with Core Spotlight.", macosx(10.6,10.13)) API_UNAVAILABLE(ios);

/// Key of the model file path read from an external record's location.
COREDATA_EXTERN NSString * const NSModelPathKey API_DEPRECATED("External records for Spotlight are no longer supported; index with Core Spotlight.", macosx(10.6,10.13)) API_UNAVAILABLE(ios);

/// Key of the object URI read from an external record's location.
COREDATA_EXTERN NSString * const NSObjectURIKey API_DEPRECATED("External records for Spotlight are no longer supported; index with Core Spotlight.", macosx(10.6,10.13)) API_UNAVAILABLE(ios);

/// Option that destroys a store even when it is open elsewhere.
COREDATA_EXTERN NSString * const NSPersistentStoreForceDestroyOption API_AVAILABLE(macosx(10.8),ios(6.0));

/// Option giving the data protection class of a store's files.
COREDATA_EXTERN NSString * const NSPersistentStoreFileProtectionKey API_AVAILABLE(ios(5.0)) API_UNAVAILABLE(macosx);

/// Option that records the history of changes made to a store.
COREDATA_EXTERN NSString * const NSPersistentHistoryTrackingKey API_AVAILABLE(macosx(10.13),ios(11.0),tvos(11.0),watchos(4.0));

/// Option giving the classes a binary store may decode.
COREDATA_EXTERN NSString * const NSBinaryStoreSecureDecodingClasses API_AVAILABLE(macosx(10.13),ios(11.0),tvos(11.0),watchos(4.0));

/// Option that lets a binary store decode without secure coding.
COREDATA_EXTERN NSString * const NSBinaryStoreInsecureDecodingCompatibilityOption API_AVAILABLE(macosx(10.13),ios(11.0),tvos(11.0),watchos(4.0));

/// Option that posts a remote-change notification when another process changes the store.
COREDATA_EXTERN NSString * const NSPersistentStoreRemoteChangeNotificationPostOptionKey API_AVAILABLE(macosx(10.15),ios(13.0),tvos(13.0),watchos(6.0));

/// Posted when a store was changed outside this coordinator.
COREDATA_EXTERN NSString * const NSPersistentStoreRemoteChangeNotification API_AVAILABLE(macosx(10.14),ios(12.0),tvos(12.0),watchos(5.0));

/// User-info key of the changed store's location.
COREDATA_EXTERN NSString * const NSPersistentStoreURLKey API_AVAILABLE(macosx(10.14),ios(12.0),tvos(12.0),watchos(5.0));
/// User-info key of the history token after a change.
COREDATA_EXTERN NSString * const NSPersistentHistoryTokenKey API_AVAILABLE(macosx(10.14),ios(12.0),tvos(12.0),watchos(5.0));

/// Option that defers the cleanup part of a lightweight migration until asked.
COREDATA_EXTERN NSString * const NSPersistentStoreDeferredLightweightMigrationOptionKey API_AVAILABLE(macosx(11.0),ios(14.0),tvos(14.0),watchos(7.0));

/// Metadata key of a checksum of the model the store was saved with.
COREDATA_EXTERN NSString * const NSPersistentStoreModelVersionChecksumKey API_AVAILABLE(macosx(15.0),ios(18.0),tvos(18.0),watchos(11.0),visionos(2.0));

/// Connects managed object contexts to persistent stores under one managed object model.
API_AVAILABLE(macosx(10.4),ios(3.0)) NS_SWIFT_SENDABLE
#if (TARGET_OS_OSX || TARGET_OS_IOS || TARGET_OS_MACCATALYST || TARGET_OS_VISION)
@interface NSPersistentStoreCoordinator : NSObject <NSLocking> {
#else
@interface NSPersistentStoreCoordinator : NSObject {
#endif
}

/// Creates a coordinator for a model, with no stores yet.
- (instancetype)initWithManagedObjectModel:(NSManagedObjectModel *)model NS_DESIGNATED_INITIALIZER;

/// The model of the coordinator's stores.
@property (readonly, strong) NSManagedObjectModel *managedObjectModel;

/// The stores the coordinator manages.
@property (readonly, strong) NSArray<__kindof NSPersistentStore *> *persistentStores;

/// A name for the coordinator, shown when debugging.
@property (nullable, copy) NSString *name  API_AVAILABLE(macosx(10.10),ios(8.0));

/// The store at a location, or nil if none is added.
- (nullable __kindof NSPersistentStore *)persistentStoreForURL:(NSURL *)URL;
/// The location of a store.
- (NSURL *)URLForPersistentStore:(NSPersistentStore *)store;

/// Moves a store to a new location; NO if it could not be moved.
- (BOOL)setURL:(NSURL*)url forPersistentStore:(NSPersistentStore *)store API_AVAILABLE(macosx(10.5),ios(3.0));

/// Opens a store of a type at a location and adds it; nil with an error on failure.
- (nullable __kindof NSPersistentStore *)addPersistentStoreWithType:(NSString *)storeType configuration:(nullable NSString *)configuration URL:(nullable NSURL *)storeURL options:(nullable NSDictionary *)options error:(NSError **)error NS_SWIFT_NAME(addPersistentStore(ofType:configurationName:at:options:));

/// Opens and adds the store a description names, then calls the handler with the outcome.
- (void)addPersistentStoreWithDescription:(NSPersistentStoreDescription *)storeDescription completionHandler:(void (^)(NSPersistentStoreDescription *, NSError * _Nullable))block API_AVAILABLE(macosx(10.12),ios(10.0),tvos(10.0),watchos(3.0)) NS_SWIFT_DISABLE_ASYNC;

/// Removes a store from the coordinator; NO with an error on failure.
- (BOOL)removePersistentStore:(NSPersistentStore *)store error:(NSError **)error NS_SWIFT_NAME(remove(_:));

/// Replaces a store's metadata, to be written at its next save.
- (void)setMetadata:(nullable NSDictionary<NSString *, id> *)metadata forPersistentStore:(NSPersistentStore *)store;

/// A store's metadata.
- (NSDictionary<NSString *, id> *)metadataForPersistentStore:(NSPersistentStore *)store;

/// The object identifier a URI stands for, or nil if no store matches it.
- (nullable NSManagedObjectID *)managedObjectIDForURIRepresentation:(NSURL *)url;

/// Runs a request against the stores on behalf of a context; nil with an error on failure.
- (nullable id)executeRequest:(NSPersistentStoreRequest *)request withContext:(NSManagedObjectContext *)context error:(NSError**)error API_AVAILABLE(macosx(10.7),ios(5.0));

/// Every known store type name, mapped to its store class.
@property(class, readonly, strong) NSDictionary<NSString *, NSValue *> *registeredStoreTypes API_AVAILABLE(macosx(10.5),ios(3.0));

/// Registers a store class under a type name, or removes the type when the class is nil.
+ (void)registerStoreClass:(nullable Class)storeClass forStoreType:(NSString *)storeType API_AVAILABLE(macosx(10.5),ios(3.0));

/// Reads the metadata of a store file of a type; nil with an error on failure.
+ (nullable NSDictionary<NSString *, id> *)metadataForPersistentStoreOfType:(NSString*)storeType URL:(NSURL *)url options:(nullable NSDictionary *)options error:(NSError **)error API_AVAILABLE(macosx(10.9),ios(7.0)) NS_SWIFT_NAME(metadataForPersistentStore(ofType:at:options:));
/// Writes metadata into a store file of a type; NO with an error on failure.
+ (BOOL)setMetadata:(nullable NSDictionary<NSString *, id> *)metadata forPersistentStoreOfType:(NSString*)storeType URL:(NSURL*)url options:(nullable NSDictionary*)options error:(NSError**)error API_AVAILABLE(macosx(10.9),ios(7.0)) NS_SWIFT_NAME(setMetadata(_:forPersistentStoreOfType:at:options:));

/// The model a store file was last opened with, when one is cached; nil with an error otherwise.
+ (nullable NSManagedObjectModel *)cachedModelForPersistentStoreAtURL:(NSURL *)url options:(nullable NSDictionary *)options error:(NSError **)error API_AVAILABLE(macosx(26.4),ios(26.4),watchos(26.4),tvos(26.4),visionos(26.4));

/// Splits an external record's location into its parts.
+ (NSDictionary *)elementsDerivedFromExternalRecordURL:(NSURL *)fileURL API_DEPRECATED("External records for Spotlight are no longer supported; index with Core Spotlight.", macosx(10.6,10.13)) API_UNAVAILABLE(ios) NS_SWIFT_NAME(elementsDerived(fromExternalRecordAt:));

/// Builds a new store from a directory of external records.
- (nullable NSPersistentStore *)importStoreWithIdentifier:(nullable NSString *)storeIdentifier fromExternalRecordsDirectory:(NSURL *)externalRecordsURL toURL:(NSURL *)destinationURL options:(nullable NSDictionary *)options withType:(NSString *)storeType error:(NSError **)error API_DEPRECATED("External records for Spotlight are no longer supported; index with Core Spotlight.", macosx(10.6,10.13)) API_UNAVAILABLE(ios) NS_SWIFT_NAME(importStore(withIdentifier:fromExternalRecordsDirectoryAt:to:options:ofType:));

/// Copies a store to a new location and type, replacing it in the coordinator; nil with an error on failure.
- (nullable NSPersistentStore *)migratePersistentStore:(NSPersistentStore *)store toURL:(NSURL *)URL options:(nullable NSDictionary *)options withType:(NSString *)storeType error:(NSError **)error;

/// Deletes the store of a type at a location; NO with an error on failure.
- (BOOL)destroyPersistentStoreAtURL:(NSURL *)url withType:(NSString *)storeType options:(nullable NSDictionary *)options error:(NSError**)error API_AVAILABLE(macosx(10.11),ios(9.0)) NS_SWIFT_NAME(destroyPersistentStore(at:ofType:options:));

/// Overwrites the store at one location with a copy of the store at another; NO with an error on failure.
- (BOOL)replacePersistentStoreAtURL:(NSURL *)destinationURL destinationOptions:(nullable NSDictionary *)destinationOptions withPersistentStoreFromURL:(NSURL *)sourceURL sourceOptions:(nullable NSDictionary *)sourceOptions storeType:(NSString *)storeType error:(NSError**)error API_AVAILABLE(macosx(10.11),ios(9.0)) NS_SWIFT_NAME(replacePersistentStore(at:destinationOptions:withPersistentStoreFrom:sourceOptions:ofType:));

/// Runs a block on the coordinator's queue and returns at once.
- (void)performBlock:(void (^NS_SWIFT_SENDABLE)(void))block  API_AVAILABLE(macosx(10.10),ios(8.0));

/// Runs a block on the coordinator's queue and waits for it to finish.
- (void)performBlockAndWait:(void (^NS_NOESCAPE NS_SWIFT_SENDABLE)(void))block  API_AVAILABLE(macosx(10.10),ios(8.0)) NS_SWIFT_NAME(performAndWait(_:));

/// The newest history token of the given stores, or of every store when nil.
- (nullable NSPersistentHistoryToken *)currentPersistentHistoryTokenFromStores:(nullable NSArray*)stores API_AVAILABLE(macosx(10.14),ios(12.0),tvos(12.0),watchos(5.0));

/// Completes lightweight migrations that were deferred; NO with an error on failure.
- (BOOL)finishDeferredLightweightMigration:(NSError **)error API_AVAILABLE(macosx(11.0),ios(14.0),tvos(14.0),watchos(7.0));

/// Completes one step of deferred lightweight migration work; NO with an error on failure.
- (BOOL)finishDeferredLightweightMigrationTask:(NSError **)error API_AVAILABLE(macosx(11.0),ios(14.0),tvos(14.0),watchos(7.0));

/// The object identifier a UTF-8 URI string of a length stands for.
- (NSManagedObjectID *)managedObjectIDFromUTF8String:(const char *)utf8string length:(NSUInteger)len API_AVAILABLE(macosx(10.8), ios(5.0)) API_UNAVAILABLE(watchos, tvos, visionos) NS_REFINED_FOR_SWIFT;

#if TARGET_OS_OSX || TARGET_OS_MACCATALYST
/// Reads the metadata of the store file at a location.
+ (nullable NSDictionary *)metadataForPersistentStoreWithURL:(NSURL *)url error:(NSError **)error API_DEPRECATED("Pass the store type and options to -metadataForPersistentStoreOfType:URL:options:error: instead.", macosx(10.4,10.5));
#endif

#if (TARGET_OS_OSX || TARGET_OS_IOS || TARGET_OS_MACCATALYST || TARGET_OS_VISION)
/// Takes the coordinator's lock.
- (void)lock API_DEPRECATED( "Serialize work with -performBlockAndWait: instead.", macosx(10.4,10.10), ios(3.0,8.0));
/// Releases the coordinator's lock.
- (void)unlock API_DEPRECATED( "Serialize work with -performBlockAndWait: instead.", macosx(10.4,10.10), ios(3.0,8.0));
/// Takes the coordinator's lock if it is free, returning whether it was taken.
- (BOOL)tryLock API_DEPRECATED( "Serialize work with -performBlock: instead.", macosx(10.4,10.10), ios(3.0,8.0));
#endif

/// Reads the metadata of a store file of a type.
+ (nullable NSDictionary<NSString *, id> *)metadataForPersistentStoreOfType:(nullable NSString *)storeType URL:(NSURL *)url error:(NSError **)error API_DEPRECATED("Pass the store's options to -metadataForPersistentStoreOfType:URL:options:error: instead.", macosx(10.5,10.11), ios(3.0,9.0)) NS_SWIFT_NAME(metadataForPersistentStore(ofType:at:));

/// Writes metadata into a store file of a type.
+ (BOOL)setMetadata:(nullable NSDictionary<NSString *, id> *)metadata forPersistentStoreOfType:(nullable NSString *)storeType URL:(NSURL*)url error:(NSError **)error API_DEPRECATED("Pass the store's options to -setMetadata:forPersistentStoreOfType:URL:options:error: instead.", macosx(10.5,10.11), ios(3.0,9.0)) NS_SWIFT_NAME(setMetadata(_:forPersistentStoreOfType:at:));

#if (TARGET_OS_OSX || TARGET_OS_IOS || TARGET_OS_MACCATALYST || TARGET_OS_VISION)

/// Deletes a store along with its iCloud ubiquitous content.
+ (BOOL)removeUbiquitousContentAndPersistentStoreAtURL:(NSURL *)storeURL options:(nullable NSDictionary *)options error:(NSError**)error API_DEPRECATED("iCloud ubiquitous content stores are no longer supported.", macosx(10.7,10.12), ios(5.0,10.0));

#endif

@end

#if (TARGET_OS_OSX || TARGET_OS_IOS || TARGET_OS_MACCATALYST || TARGET_OS_VISION)

/// What changed about an iCloud ubiquitous store.
typedef NS_ENUM(NSUInteger, NSPersistentStoreUbiquitousTransitionType) {
    /// An iCloud account was signed in.
    NSPersistentStoreUbiquitousTransitionTypeAccountAdded = 1,
    /// The iCloud account was signed out.
    NSPersistentStoreUbiquitousTransitionTypeAccountRemoved,
    /// The ubiquitous content was deleted.
    NSPersistentStoreUbiquitousTransitionTypeContentRemoved,
    /// The first import of ubiquitous content finished.
    NSPersistentStoreUbiquitousTransitionTypeInitialImportCompleted
} API_DEPRECATED("iCloud ubiquitous content stores are no longer supported.", macosx(10.9,10.12), ios(7.0,10.0));
#endif

#if (TARGET_OS_OSX || TARGET_OS_IOS || TARGET_OS_MACCATALYST || TARGET_OS_VISION)

/// Option naming a store's iCloud ubiquitous content.
COREDATA_EXTERN NSString * const NSPersistentStoreUbiquitousContentNameKey API_DEPRECATED("iCloud ubiquitous content stores are no longer supported.", macosx(10.7,10.12), ios(5.0,10.0));

/// Option giving where in the iCloud container a store's content lives.
COREDATA_EXTERN NSString * const NSPersistentStoreUbiquitousContentURLKey API_DEPRECATED("iCloud ubiquitous content stores are no longer supported.", macosx(10.7,10.12), ios(5.0,10.0));

/// Posted after changes from iCloud were imported into a store.
COREDATA_EXTERN NSString * const NSPersistentStoreDidImportUbiquitousContentChangesNotification API_DEPRECATED("iCloud ubiquitous content stores are no longer supported.", macosx(10.7,10.12), ios(5.0,10.0));

/// User-info key of the ubiquitous transition that happened.
COREDATA_EXTERN NSString * const NSPersistentStoreUbiquitousTransitionTypeKey API_DEPRECATED("iCloud ubiquitous content stores are no longer supported.", macosx(10.9,10.12), ios(7.0,10.0));

/// Option giving a token that tells this peer's ubiquitous content apart.
COREDATA_EXTERN NSString * const NSPersistentStoreUbiquitousPeerTokenOption API_DEPRECATED("iCloud ubiquitous content stores are no longer supported.", macosx(10.9,10.12), ios(7.0,10.0));

/// Option that strips the ubiquitous metadata from a store when it is migrated.
COREDATA_EXTERN NSString * const NSPersistentStoreRemoveUbiquitousMetadataOption API_DEPRECATED("iCloud ubiquitous content stores are no longer supported.", macosx(10.9,10.12), ios(7.0,10.0));

/// Option naming the iCloud container that holds a store's content.
COREDATA_EXTERN NSString * const NSPersistentStoreUbiquitousContainerIdentifierKey API_DEPRECATED("iCloud ubiquitous content stores are no longer supported.", macosx(10.9,10.12), ios(7.0,10.0));

/// Option that rebuilds a local store from its iCloud content.
COREDATA_EXTERN NSString * const NSPersistentStoreRebuildFromUbiquitousContentOption API_DEPRECATED("iCloud ubiquitous content stores are no longer supported.", macosx(10.9,10.12), ios(7.0,10.0));
#endif

NS_ASSUME_NONNULL_END
