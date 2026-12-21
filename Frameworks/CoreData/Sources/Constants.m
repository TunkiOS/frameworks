#import <Foundation/Foundation.h>
#import <objc/runtime.h>
#import <stdio.h>
#import <stdlib.h>
#import <CoreData/CoreData.h>
#import <CoreData/NSPersistentCloudKitContainer_Sharing.h>

// The Objective-C side of the framework: exported constants, the class factory methods that Swift
// imports as initializers (and so cannot implement), the generic classes, which `@objc
// @implementation` cannot implement, and category methods whose types Swift cannot express.

/// Stops the program in a method whose behavior is not written yet.
static void CDNotImplemented(const char *method) __attribute__((noreturn));
static void CDNotImplemented(const char *method) {
    fprintf(stderr, "CoreData: %s is not implemented\n", method);
    abort();
}

#pragma mark - Constants

// The values are the strings the system's framework holds under each name, recorded by printing
// every constant on macOS 27 and Mac Catalyst 27; Tests/main.swift pins a sample of them.

// QUIRK: the version number is the one the system's framework reports on macOS 27 (1629.1), read
// from NSCoreDataVersionNumber; programs compare it with the version constants of CoreDataDefines.h.
// Pinned by the "constants" block of Tests/main.swift.
double NSCoreDataVersionNumber = 1629.1;

// Errors.
NSString *const NSSQLiteErrorDomain = @"NSSQLiteErrorDomain";
NSString *const NSDetailedErrorsKey = @"NSDetailedErrors";
NSString *const NSValidationObjectErrorKey = @"NSValidationErrorObject";
NSString *const NSValidationKeyErrorKey = @"NSValidationErrorKey";
NSString *const NSValidationPredicateErrorKey = @"NSValidationErrorPredicate";
NSString *const NSValidationValueErrorKey = @"NSValidationErrorValue";
NSString *const NSAffectedStoresErrorKey = @"NSAffectedStoresErrorKey";
NSString *const NSAffectedObjectsErrorKey = @"NSAffectedObjectsErrorKey";
NSString *const NSPersistentStoreSaveConflictsErrorKey = @"conflictList";

// Context notifications and their keys.
NSNotificationName const NSManagedObjectContextWillSaveNotification = @"NSManagingContextWillSaveChangesNotification";
NSNotificationName const NSManagedObjectContextDidSaveNotification = @"NSManagingContextDidSaveChangesNotification";
NSNotificationName const NSManagedObjectContextObjectsDidChangeNotification = @"NSObjectsChangedInManagingContextNotification";
NSNotificationName const NSManagedObjectContextDidSaveObjectIDsNotification = @"NSManagedObjectContextDidSaveObjectIDsNotification";
NSNotificationName const NSManagedObjectContextDidMergeChangesObjectIDsNotification = @"NSManagedObjectContextDidMergeChangesObjectIDsNotification";
NSString *const NSInsertedObjectsKey = @"inserted";
NSString *const NSUpdatedObjectsKey = @"updated";
NSString *const NSDeletedObjectsKey = @"deleted";
NSString *const NSRefreshedObjectsKey = @"refreshed";
NSString *const NSInvalidatedObjectsKey = @"invalidated";
NSString *const NSManagedObjectContextQueryGenerationKey = @"newQueryGeneration";
NSString *const NSInvalidatedAllObjectsKey = @"invalidatedAll";
NSString *const NSInsertedObjectIDsKey = @"inserted_objectIDs";
NSString *const NSUpdatedObjectIDsKey = @"updated_objectIDs";
NSString *const NSDeletedObjectIDsKey = @"deleted_objectIDs";
NSString *const NSRefreshedObjectIDsKey = @"refreshed_objectIDs";
NSString *const NSInvalidatedObjectIDsKey = @"invalidated_objectIDs";

// Store types.
NSString *const NSSQLiteStoreType = @"SQLite";
NSString *const NSXMLStoreType = @"XML";
NSString *const NSBinaryStoreType = @"Binary";
NSString *const NSInMemoryStoreType = @"InMemory";

// Store metadata keys.
NSString *const NSStoreTypeKey = @"NSStoreType";
NSString *const NSStoreUUIDKey = @"NSStoreUUID";
NSString *const NSPersistentStoreOSCompatibility = @"NSPersistentStoreOSCompatibility";
NSString *const NSStoreModelVersionHashesKey = @"NSStoreModelVersionHashes";
NSString *const NSStoreModelVersionIdentifiersKey = @"NSStoreModelVersionIdentifiers";
NSString *const NSPersistentStoreModelVersionChecksumKey = @"NSStoreModelVersionChecksumKey";

// Coordinator notifications and their keys.
NSNotificationName const NSPersistentStoreCoordinatorStoresWillChangeNotification = @"NSPersistentStoreCoordinatorStoresWillChangeNotification";
NSNotificationName const NSPersistentStoreCoordinatorStoresDidChangeNotification = @"NSPersistentStoreCoordinatorStoresDidChangeNotification";
NSNotificationName const NSPersistentStoreCoordinatorWillRemoveStoreNotification = @"NSPersistentStoreCoordinatorWillRemoveStoreNotification";
NSString *const NSAddedPersistentStoresKey = @"added";
NSString *const NSRemovedPersistentStoresKey = @"removed";
NSString *const NSUUIDChangedPersistentStoresKey = @"changedUUID";
NSNotificationName const NSPersistentStoreRemoteChangeNotification = @"NSPersistentStoreRemoteChangeNotification";
NSString *const NSPersistentStoreURLKey = @"storeURL";
NSString *const NSPersistentHistoryTokenKey = @"historyToken";

// Store options.
NSString *const NSReadOnlyPersistentStoreOption = @"NSReadOnlyPersistentStoreOption";
NSString *const NSValidateXMLStoreOption = @"NSValidateXMLStoreOption";
NSString *const NSPersistentStoreTimeoutOption = @"NSPersistentStoreTimeoutOption";
NSString *const NSSQLitePragmasOption = @"NSSQLitePragmasOption";
NSString *const NSSQLiteAnalyzeOption = @"NSSQLiteAnalyzeOption";
NSString *const NSSQLiteManualVacuumOption = @"NSSQLiteManualVacuumOption";
NSString *const NSIgnorePersistentStoreVersioningOption = @"NSIgnorePersistentStoreVersioningOption";
NSString *const NSMigratePersistentStoresAutomaticallyOption = @"NSMigratePersistentStoresAutomaticallyOption";
NSString *const NSInferMappingModelAutomaticallyOption = @"NSInferMappingModelAutomaticallyOption";
NSString *const NSPersistentStoreRemoveUbiquitousMetadataOption = @"NSPersistentStoreRemoveUbiquitousMetadataOption";
NSString *const NSPersistentStoreUbiquitousContainerIdentifierKey = @"NSPersistentStoreUbiquitousContainerIdentifierKey";
NSString *const NSPersistentStoreRebuildFromUbiquitousContentOption = @"NSPersistentStoreRebuildFromUbiquitousContentOption";
NSString *const NSPersistentStoreUbiquitousContentNameKey = @"NSPersistentStoreUbiquitousContentNameKey";
NSString *const NSPersistentStoreUbiquitousContentURLKey = @"NSPersistentStoreUbiquitousContentURLKey";
NSNotificationName const NSPersistentStoreDidImportUbiquitousContentChangesNotification = @"com.apple.coredata.ubiquity.importer.didfinishimport";
NSString *const NSPersistentStoreUbiquitousPeerTokenOption = @"NSPersistentStoreUbiquitousPeerTokenOption";
NSString *const NSPersistentStoreUbiquitousTransitionTypeKey = @"NSPersistentStoreUbiquitousTransitionTypeKey";
NSString *const NSPersistentStoreConnectionPoolMaxSizeKey = @"NSPersistentStoreConnectionPoolMaxSize";
NSString *const NSPersistentStoreForceDestroyOption = @"NSPersistentStoreForceDestroyOption";
NSString *const NSPersistentStoreFileProtectionKey = @"NSPersistentStoreFileProtectionKey";
NSString *const NSPersistentHistoryTrackingKey = @"NSPersistentHistoryTrackingKey";
NSString *const NSBinaryStoreSecureDecodingClasses = @"NSBinaryStoreSecureDecodingClasses";
NSString *const NSBinaryStoreInsecureDecodingCompatibilityOption = @"_NSBinaryStoreInsecureDecodingCompatibilityOption";
NSString *const NSPersistentStoreRemoteChangeNotificationPostOptionKey = @"NSPersistentStoreRemoteChangeNotificationOptionKey";
NSString *const NSPersistentStoreDeferredLightweightMigrationOptionKey = @"NSPersistentStoreDeferredLightweightMigrationOptionKey";
NSString *const NSPersistentStoreStagedMigrationManagerOptionKey = @"NSPersistentStoreStagedMigrationManagerOptionKey";
NSString *const NSCoreDataCoreSpotlightExporter = @"NSCoreDataCoreSpotlightExporter";

// External records (macOS).
NSString *const NSXMLExternalRecordType = @"XML";
NSString *const NSBinaryExternalRecordType = @"Binary";
NSString *const NSExternalRecordsFileFormatOption = @"NSExternalRecordsFileFormatOption";
NSString *const NSExternalRecordsDirectoryOption = @"NSExternalRecordsDirectoryOption";
NSString *const NSExternalRecordExtensionOption = @"NSExternalRecordExtensionOption";
NSString *const NSEntityNameInPathKey = @"NSEntityNameInPath";
NSString *const NSStoreUUIDInPathKey = @"NSStoreUUIDInPath";
NSString *const NSStorePathKey = @"NSStorePath";
NSString *const NSModelPathKey = @"NSModelPath";
NSString *const NSObjectURIKey = @"NSObjectURI";

// Migration.
NSString *const NSMigrationManagerKey = @"manager";
NSString *const NSMigrationSourceObjectKey = @"source";
NSString *const NSMigrationDestinationObjectKey = @"destination";
NSString *const NSMigrationEntityMappingKey = @"entityMapping";
NSString *const NSMigrationPropertyMappingKey = @"propertyMapping";
NSString *const NSMigrationEntityPolicyKey = @"entityPolicy";

// CloudKit and Spotlight.
NSNotificationName const NSPersistentCloudKitContainerEventChangedNotification = @"NSPersistentCloudKitContainerEventChangedNotification";
NSString *const NSPersistentCloudKitContainerEventUserInfoKey = @"event";
NSNotificationName const NSCoreDataCoreSpotlightDelegateIndexDidUpdateNotification = @"NSCoreDataCoreSpotlightDelegateIndexDidUpdateNotification";

// The shared merge policies, one of each merge type. They are made when the image loads.
id NSErrorMergePolicy = nil;
id NSMergeByPropertyStoreTrumpMergePolicy = nil;
id NSMergeByPropertyObjectTrumpMergePolicy = nil;
id NSOverwriteMergePolicy = nil;
id NSRollbackMergePolicy = nil;

@interface NSMergePolicy (CDSharedPolicies)
@end

@implementation NSMergePolicy (CDSharedPolicies)
+ (void)load {
    NSErrorMergePolicy = [[NSMergePolicy alloc] initWithMergeType:NSErrorMergePolicyType];
    NSMergeByPropertyStoreTrumpMergePolicy = [[NSMergePolicy alloc] initWithMergeType:NSMergeByPropertyStoreTrumpMergePolicyType];
    NSMergeByPropertyObjectTrumpMergePolicy = [[NSMergePolicy alloc] initWithMergeType:NSMergeByPropertyObjectTrumpMergePolicyType];
    NSOverwriteMergePolicy = [[NSMergePolicy alloc] initWithMergeType:NSOverwriteMergePolicyType];
    NSRollbackMergePolicy = [[NSMergePolicy alloc] initWithMergeType:NSRollbackMergePolicyType];
}
@end

#pragma mark - Fetch results

// Conformances only: these classes can be the results of a fetch.
@implementation NSNumber (NSFetchedResultSupport)
@end
@implementation NSDictionary (NSFetchedResultSupport)
@end
@implementation NSManagedObject (NSFetchedResultSupport)
@end
@implementation NSManagedObjectID (NSFetchedResultSupport)
@end

#pragma mark - Fetch requests

@implementation NSFetchRequest {
    NSString *_namedEntity;
}

@synthesize entity = _entity;
@synthesize predicate = _predicate;
@synthesize sortDescriptors = _sortDescriptors;
@synthesize fetchLimit = _fetchLimit;
@synthesize resultType = _resultType;
@synthesize includesSubentities = _includesSubentities;
@synthesize includesPropertyValues = _includesPropertyValues;
@synthesize returnsObjectsAsFaults = _returnsObjectsAsFaults;
@synthesize relationshipKeyPathsForPrefetching = _relationshipKeyPathsForPrefetching;
@synthesize includesPendingChanges = _includesPendingChanges;
@synthesize returnsDistinctResults = _returnsDistinctResults;
@synthesize propertiesToFetch = _propertiesToFetch;
@synthesize fetchOffset = _fetchOffset;
@synthesize fetchBatchSize = _fetchBatchSize;
@synthesize shouldRefreshRefetchedObjects = _shouldRefreshRefetchedObjects;
@synthesize propertiesToGroupBy = _propertiesToGroupBy;
@synthesize havingPredicate = _havingPredicate;
@dynamic affectedStores;

+ (instancetype)fetchRequestWithEntityName:(NSString *)entityName {
    return [[self alloc] initWithEntityName:entityName];
}

- (instancetype)init {
    self = [super init];
    if (self) {
        // A new request includes subentities, property values and unsaved changes, and returns
        // faults, as the documentation of each property states.
        _includesSubentities = YES;
        _includesPropertyValues = YES;
        _returnsObjectsAsFaults = YES;
        _includesPendingChanges = YES;
    }
    return self;
}

- (instancetype)initWithEntityName:(NSString *)entityName {
    self = [self init];
    if (self) _namedEntity = [entityName copy];
    return self;
}

- (nullable instancetype)initWithCoder:(NSCoder *)coder {
    CDNotImplemented("-[NSFetchRequest initWithCoder:]");
}

- (void)encodeWithCoder:(NSCoder *)coder {
    CDNotImplemented("-[NSFetchRequest encodeWithCoder:]");
}

- (NSPersistentStoreRequestType)requestType {
    return NSFetchRequestType;
}

- (NSString *)entityName {
    return _entity ? _entity.name : _namedEntity;
}

- (nullable NSArray *)execute:(NSError **)error {
    CDNotImplemented("-[NSFetchRequest execute:]");
}

- (id)copyWithZone:(NSZone *)zone {
    NSFetchRequest *copy = [[[self class] allocWithZone:zone] init];
    copy->_namedEntity = _namedEntity;
    copy.affectedStores = self.affectedStores;
    copy.entity = _entity;
    copy.predicate = _predicate;
    copy.sortDescriptors = _sortDescriptors;
    copy.fetchLimit = _fetchLimit;
    copy.resultType = _resultType;
    copy.includesSubentities = _includesSubentities;
    copy.includesPropertyValues = _includesPropertyValues;
    copy.returnsObjectsAsFaults = _returnsObjectsAsFaults;
    copy.relationshipKeyPathsForPrefetching = _relationshipKeyPathsForPrefetching;
    copy.includesPendingChanges = _includesPendingChanges;
    copy.returnsDistinctResults = _returnsDistinctResults;
    copy.propertiesToFetch = _propertiesToFetch;
    copy.fetchOffset = _fetchOffset;
    copy.fetchBatchSize = _fetchBatchSize;
    copy.shouldRefreshRefetchedObjects = _shouldRefreshRefetchedObjects;
    copy.propertiesToGroupBy = _propertiesToGroupBy;
    copy.havingPredicate = _havingPredicate;
    return copy;
}

@end

@implementation NSAsynchronousFetchRequest

@synthesize fetchRequest = _fetchRequest;
@synthesize completionBlock = _completionBlock;
@synthesize estimatedResultCount = _estimatedResultCount;

- (instancetype)initWithFetchRequest:(NSFetchRequest *)request completionBlock:(nullable void (^)(NSAsynchronousFetchResult *))block {
    self = [super init];
    if (self) {
        _fetchRequest = request;
        _completionBlock = [block copy];
    }
    return self;
}

// QUIRK: an asynchronous fetch reports the fetch request type. Observed on macOS 27 by reading
// requestType of a new NSAsynchronousFetchRequest; pinned by the "requests" block of Tests/main.swift.
- (NSPersistentStoreRequestType)requestType {
    return NSFetchRequestType;
}

@end

@implementation NSAsynchronousFetchResult

@synthesize fetchRequest = _fetchRequest;
@synthesize finalResult = _finalResult;

@end

#pragma mark - Request types and factories

@implementation NSSaveChangesRequest (CDRequestType)
- (NSPersistentStoreRequestType)requestType { return NSSaveRequestType; }
@end

@implementation NSBatchInsertRequest (CDRequestType)
- (NSPersistentStoreRequestType)requestType { return NSBatchInsertRequestType; }

+ (instancetype)batchInsertRequestWithEntityName:(NSString *)entityName objects:(NSArray<NSDictionary<NSString *, id> *> *)dictionaries {
    return [[self alloc] initWithEntityName:entityName objects:dictionaries];
}

+ (instancetype)batchInsertRequestWithEntityName:(NSString *)entityName dictionaryHandler:(BOOL (^)(NSMutableDictionary<NSString *, id> *))handler {
    return [[self alloc] initWithEntityName:entityName dictionaryHandler:handler];
}

+ (instancetype)batchInsertRequestWithEntityName:(NSString *)entityName managedObjectHandler:(BOOL (^)(NSManagedObject *))handler {
    return [[self alloc] initWithEntityName:entityName managedObjectHandler:handler];
}
@end

@implementation NSBatchUpdateRequest (CDRequestType)
- (NSPersistentStoreRequestType)requestType { return NSBatchUpdateRequestType; }

+ (instancetype)batchUpdateRequestWithEntityName:(NSString *)entityName {
    return [[self alloc] initWithEntityName:entityName];
}
@end

@implementation NSBatchDeleteRequest (CDRequestType)
- (NSPersistentStoreRequestType)requestType { return NSBatchDeleteRequestType; }
@end

// QUIRK: history and CloudKit event requests report request types 8 and 11, values the
// enumeration does not name. Observed on macOS 27 by reading requestType of requests made with
// +fetchHistoryAfterDate: and +fetchEventsAfterDate:; pinned by the "requests" block of Tests/main.swift.
@implementation NSPersistentHistoryChangeRequest (CDRequestType)
- (NSPersistentStoreRequestType)requestType { return (NSPersistentStoreRequestType)8; }
@end

@implementation NSPersistentCloudKitContainerEventRequest (CDRequestType)
- (NSPersistentStoreRequestType)requestType { return (NSPersistentStoreRequestType)11; }
@end

@implementation NSPersistentContainer (NSDefaultDirectory)
// QUIRK: the default directory is the user's Application Support directory with the process name
// appended. Observed on macOS 27 by printing +defaultDirectoryURL from a command-line tool; pinned
// by the "container" block of Tests/main.swift.
+ (NSURL *)defaultDirectoryURL {
    NSURL *support = [[NSFileManager defaultManager] URLsForDirectory:NSApplicationSupportDirectory inDomains:NSUserDomainMask].firstObject;
    return [support URLByAppendingPathComponent:[NSProcessInfo processInfo].processName isDirectory:YES];
}
@end

@implementation NSPersistentContainer (CDFactories)
+ (instancetype)persistentContainerWithName:(NSString *)name {
    return [[self alloc] initWithName:name];
}

+ (instancetype)persistentContainerWithName:(NSString *)name managedObjectModel:(NSManagedObjectModel *)model {
    return [[self alloc] initWithName:name managedObjectModel:model];
}
@end

@implementation NSPersistentStoreDescription (CDFactories)
+ (instancetype)persistentStoreDescriptionWithURL:(NSURL *)URL {
    return [[self alloc] initWithURL:URL];
}
@end

#pragma mark - Members Swift cannot implement

@implementation NSManagedObjectContext (NSFetchCounting)
- (NSUInteger)countForFetchRequest:(NSFetchRequest *)request error:(NSError **)error {
    CDNotImplemented("-[NSManagedObjectContext countForFetchRequest:error:]");
}
@end

#if TARGET_OS_OSX
// Swift does not import this long-deprecated method on macOS, so the Swift implementation cannot
// provide it there.
@interface NSPersistentStoreCoordinator (CDStoreMetadata)
@end

@implementation NSPersistentStoreCoordinator (CDStoreMetadata)
+ (nullable NSDictionary *)metadataForPersistentStoreWithURL:(NSURL *)url error:(NSError **)error {
    CDNotImplemented("+[NSPersistentStoreCoordinator metadataForPersistentStoreWithURL:error:]");
}
@end
#endif

/// Key of the CloudKit options a store description carries.
static char CDCloudKitContainerOptionsKey;

@implementation NSPersistentStoreDescription (NSPersistentCloudKitContainerAdditions)
- (nullable NSPersistentCloudKitContainerOptions *)cloudKitContainerOptions {
    return objc_getAssociatedObject(self, &CDCloudKitContainerOptionsKey);
}

- (void)setCloudKitContainerOptions:(nullable NSPersistentCloudKitContainerOptions *)options {
    objc_setAssociatedObject(self, &CDCloudKitContainerOptionsKey, options, OBJC_ASSOCIATION_RETAIN);
}
@end

#pragma mark - Fetched results controller

@implementation NSFetchedResultsController

@synthesize fetchRequest = _fetchRequest;
@synthesize managedObjectContext = _managedObjectContext;
@synthesize sectionNameKeyPath = _sectionNameKeyPath;
@synthesize cacheName = _cacheName;
@synthesize delegate = _delegate;
@synthesize fetchedObjects = _fetchedObjects;
@synthesize sections = _sections;

- (instancetype)initWithFetchRequest:(NSFetchRequest *)fetchRequest managedObjectContext:(NSManagedObjectContext *)context sectionNameKeyPath:(nullable NSString *)sectionNameKeyPath cacheName:(nullable NSString *)name {
    self = [super init];
    if (self) {
        _fetchRequest = fetchRequest;
        _managedObjectContext = context;
        _sectionNameKeyPath = [sectionNameKeyPath copy];
        _cacheName = [name copy];
    }
    return self;
}

- (BOOL)performFetch:(NSError **)error {
    CDNotImplemented("-[NSFetchedResultsController performFetch:]");
}

+ (void)deleteCacheWithName:(nullable NSString *)name {
    // Section information is not cached, so there is nothing to remove.
}

- (id)objectAtIndexPath:(NSIndexPath *)indexPath {
    CDNotImplemented("-[NSFetchedResultsController objectAtIndexPath:]");
}

- (nullable NSIndexPath *)indexPathForObject:(id)object {
    CDNotImplemented("-[NSFetchedResultsController indexPathForObject:]");
}

- (nullable NSString *)sectionIndexTitleForSectionName:(NSString *)sectionName {
    // The documented default: the section name's first letter, capitalized.
    if (sectionName.length == 0) return nil;
    NSRange first = [sectionName rangeOfComposedCharacterSequenceAtIndex:0];
    return [[sectionName substringWithRange:first] capitalizedString];
}

- (NSArray<NSString *> *)sectionIndexTitles {
    CDNotImplemented("-[NSFetchedResultsController sectionIndexTitles]");
}

- (NSInteger)sectionForSectionIndexTitle:(NSString *)title atIndex:(NSInteger)sectionIndex {
    CDNotImplemented("-[NSFetchedResultsController sectionForSectionIndexTitle:atIndex:]");
}

@end

#pragma mark - CloudKit sharing

// Declared again here: when another module has loaded CloudKit without importing it, the
// declarations in the sharing header alone are not visible to this file.
@class CKContainer, CKRecordZone, CKRecordZoneID, CKShare, CKShareMetadata, CKShareParticipant, CKUserIdentityLookupInfo;

@implementation NSPersistentCloudKitContainer (Sharing)

- (void)acceptShareInvitationsFromMetadata:(NSArray<CKShareMetadata *> *)metadata intoPersistentStore:(NSPersistentStore *)persistentStore completion:(void (^)(NSArray<CKShareMetadata *> *, NSError *))completion {
    CDNotImplemented("-[NSPersistentCloudKitContainer acceptShareInvitationsFromMetadata:intoPersistentStore:completion:]");
}

- (void)purgeObjectsAndRecordsInZoneWithID:(CKRecordZoneID *)zoneID inPersistentStore:(NSPersistentStore *)persistentStore completion:(void (^)(CKRecordZoneID *, NSError *))completion {
    CDNotImplemented("-[NSPersistentCloudKitContainer purgeObjectsAndRecordsInZoneWithID:inPersistentStore:completion:]");
}

- (void)persistUpdatedShare:(CKShare *)share inPersistentStore:(NSPersistentStore *)persistentStore completion:(void (^)(CKShare *, NSError *))completion {
    CDNotImplemented("-[NSPersistentCloudKitContainer persistUpdatedShare:inPersistentStore:completion:]");
}

- (void)fetchParticipantsMatchingLookupInfos:(NSArray<CKUserIdentityLookupInfo *> *)lookupInfos intoPersistentStore:(NSPersistentStore *)persistentStore completion:(void (^)(NSArray<CKShareParticipant *> *, NSError *))completion {
    CDNotImplemented("-[NSPersistentCloudKitContainer fetchParticipantsMatchingLookupInfos:intoPersistentStore:completion:]");
}

- (nullable NSDictionary<NSManagedObjectID *, CKShare *> *)fetchSharesMatchingObjectIDs:(NSArray<NSManagedObjectID *> *)objectIDs error:(NSError **)error {
    CDNotImplemented("-[NSPersistentCloudKitContainer fetchSharesMatchingObjectIDs:error:]");
}

- (nullable NSArray<CKShare *> *)fetchSharesInPersistentStore:(nullable NSPersistentStore *)persistentStore error:(NSError **)error {
    CDNotImplemented("-[NSPersistentCloudKitContainer fetchSharesInPersistentStore:error:]");
}

- (void)shareManagedObjects:(NSArray<NSManagedObject *> *)managedObjects toShare:(nullable CKShare *)share completion:(void (^)(NSSet<NSManagedObjectID *> *, CKShare *, CKContainer *, NSError *))completion {
    CDNotImplemented("-[NSPersistentCloudKitContainer shareManagedObjects:toShare:completion:]");
}

@end

// The record lookups the Swift CloudKit overlay calls. Their header declares them for Swift only.
@class CKRecord, CKRecordID;

@interface NSPersistentCloudKitContainer (SwiftOverlay)
- (nullable CKRecord *)recordForManagedObjectID:(NSManagedObjectID *)managedObjectID;
- (NSDictionary<NSManagedObjectID *, CKRecord *> *)recordsForManagedObjectIDs:(NSArray<NSManagedObjectID *> *)managedObjectIDs;
- (nullable CKRecordID *)recordIDForManagedObjectID:(NSManagedObjectID *)managedObjectID;
- (NSDictionary<NSManagedObjectID *, CKRecordID *> *)recordIDsForManagedObjectIDs:(NSArray<NSManagedObjectID *> *)managedObjectIDs;
@end

@implementation NSPersistentCloudKitContainer (SwiftOverlay)

- (nullable CKRecord *)recordForManagedObjectID:(NSManagedObjectID *)managedObjectID {
    CDNotImplemented("-[NSPersistentCloudKitContainer recordForManagedObjectID:]");
}

- (NSDictionary<NSManagedObjectID *, CKRecord *> *)recordsForManagedObjectIDs:(NSArray<NSManagedObjectID *> *)managedObjectIDs {
    CDNotImplemented("-[NSPersistentCloudKitContainer recordsForManagedObjectIDs:]");
}

- (nullable CKRecordID *)recordIDForManagedObjectID:(NSManagedObjectID *)managedObjectID {
    CDNotImplemented("-[NSPersistentCloudKitContainer recordIDForManagedObjectID:]");
}

- (NSDictionary<NSManagedObjectID *, CKRecordID *> *)recordIDsForManagedObjectIDs:(NSArray<NSManagedObjectID *> *)managedObjectIDs {
    CDNotImplemented("-[NSPersistentCloudKitContainer recordIDsForManagedObjectIDs:]");
}

@end

// MARK: - Initializing entry points of the Swift convenience initializers

// The SDK exports two entry points for each of four Swift convenience initializers that the
// framework adds to Objective-C classes: the allocating one, which the Swift compiler emits, and
// the initializing one, which takes an object that is already allocated in the method's self
// register and which the compiler does not emit for an initializer in an extension. Each
// initializing entry below moves self from that register into the next ordinary argument register
// and jumps to a function that runs the class's designated initializer on it. The arguments that
// come before self keep their registers; self is consumed and the initialized object returned.

/// Initializes an allocated context with a concurrency type.
__attribute__((used)) static NSManagedObjectContext *CDContextInitializing(NSManagedObjectContextConcurrencyType type,
                                                                           __attribute__((ns_consumed)) NSManagedObjectContext *object) NS_RETURNS_RETAINED {
    return [object initWithConcurrencyType:type];
}

/// Initializes an allocated custom stage with its two model references.
__attribute__((used)) static NSCustomMigrationStage *CDCustomStageInitializing(NSManagedObjectModelReference *current,
                                                                               NSManagedObjectModelReference *next,
                                                                               __attribute__((ns_consumed)) NSCustomMigrationStage *object) NS_RETURNS_RETAINED {
    return [object initWithCurrentModelReference:current nextModelReference:next];
}

/// Initializes an allocated lightweight stage; the Swift side has already bridged the checksums.
NSLightweightMigrationStage *CDLightweightStageInitialize(__attribute__((ns_consumed)) NSLightweightMigrationStage *object,
                                                          NSArray<NSString *> *checksums) NS_RETURNS_RETAINED {
    return [object initWithVersionChecksums:checksums];
}

/// Initializes an allocated migration manager; the Swift side has already bridged the stages.
NSStagedMigrationManager *CDStagedManagerInitialize(__attribute__((ns_consumed)) NSStagedMigrationManager *object,
                                                    NSArray<NSMigrationStage *> *stages) NS_RETURNS_RETAINED {
    return [object initWithMigrationStages:stages];
}

#if defined(__arm64__) || defined(__aarch64__)
#define CD_INITIALIZING_ENTRY(symbol, selfRegister, target) \
    __asm__(".text\n.p2align 2\n.globl \"_" symbol "\"\n\"_" symbol "\":\n" \
            "  mov " selfRegister ", x20\n  b _" target "\n")
#define CD_SELF_ARG1 "x1"
#define CD_SELF_ARG2 "x2"
#elif defined(__x86_64__)
#define CD_INITIALIZING_ENTRY(symbol, selfRegister, target) \
    __asm__(".text\n.p2align 4\n.globl \"_" symbol "\"\n\"_" symbol "\":\n" \
            "  movq %r13, " selfRegister "\n  jmp _" target "\n")
#define CD_SELF_ARG1 "%rsi"
#define CD_SELF_ARG2 "%rdx"
#else
#error "Unsupported architecture"
#endif

// NSManagedObjectContext.init(_: NSManagedObjectContext.ConcurrencyType)
CD_INITIALIZING_ENTRY("$sSo22NSManagedObjectContextC8CoreDataEyA2bCE15ConcurrencyTypeVcfc", CD_SELF_ARG1, "CDContextInitializing");
// NSCustomMigrationStage.init(migratingFrom:to:)
CD_INITIALIZING_ENTRY("$sSo22NSCustomMigrationStageC8CoreDataE13migratingFrom2toABSo29NSManagedObjectModelReferenceC_AGtcfc", CD_SELF_ARG2, "CDCustomStageInitializing");
// NSLightweightMigrationStage.init(_: [String])
CD_INITIALIZING_ENTRY("$sSo27NSLightweightMigrationStageC8CoreDataEyABSaySSGcfc", CD_SELF_ARG1, "CDLightweightStageInitializing");
// NSStagedMigrationManager.init(_: [NSMigrationStage])
CD_INITIALIZING_ENTRY("$sSo24NSStagedMigrationManagerC8CoreDataEyABSaySo16NSMigrationStageCGcfc", CD_SELF_ARG1, "CDStagedManagerInitializing");
