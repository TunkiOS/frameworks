#import <Foundation/Foundation.h>
#import <objc/runtime.h>
#import <CoreData/CoreData.h>
#import <CoreData/NSPersistentCloudKitContainer_Sharing.h>

// The Objective-C side of the framework: exported constants, the class factory methods that Swift
// imports as initializers (and so cannot implement), the generic classes, which `@objc
// @implementation` cannot implement, and category methods whose types Swift cannot express.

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

// QUIRK: the system framework's models, entities, properties (of every kind), fetch indexes, index elements and
// fetch requests adopt NSSecureCoding, though their headers declare only NSCoding. Observed on
// macOS 27 by asking each class for NSSecureCoding conformance and +supportsSecureCoding; pinned
// by the secure round trip in Tests/Archiving.swift. Their coding is in Swift
// (Sources/ArchiveCoding.swift); these categories only declare that it is secure.
#define CD_SECURE_CODING(cls) \
    @interface cls (CDSecureCoding) <NSSecureCoding> @end \
    @implementation cls (CDSecureCoding) \
    + (BOOL)supportsSecureCoding { return YES; } \
    @end
CD_SECURE_CODING(NSManagedObjectModel)
CD_SECURE_CODING(NSEntityDescription)
CD_SECURE_CODING(NSPropertyDescription)
CD_SECURE_CODING(NSAttributeDescription)
CD_SECURE_CODING(NSDerivedAttributeDescription)
CD_SECURE_CODING(NSCompositeAttributeDescription)
CD_SECURE_CODING(NSRelationshipDescription)
CD_SECURE_CODING(NSFetchedPropertyDescription)
CD_SECURE_CODING(NSExpressionDescription)
CD_SECURE_CODING(NSFetchIndexDescription)
CD_SECURE_CODING(NSFetchIndexElementDescription)
CD_SECURE_CODING(NSFetchRequest)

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

/// The thread dictionary key under which a context's perform block keeps the context.
static NSString *const CDExecutingContextKey = @"NSManagedObjectContextExecuting";

// A fetch request of this framework's class, for Swift code here: a Swift reference to the generic
// class looks it up by name, which finds another framework's class when two are loaded.
NS_RETURNS_RETAINED NSFetchRequest *CDMakeFetchRequest(NSString *entityName);

// The class factory methods of models and mapping models, in Sources/NSManagedObjectModel.swift and
// Sources/NSMappingModel.swift. The Swift initializers of the same selectors give instance methods.
NSManagedObjectModel *CDModelByMerging(NSArray *models);
NSManagedObjectModel *CDModelByMergingForMetadata(NSArray *models, NSDictionary *metadata);
NSMappingModel *CDMappingModelFromBundles(NSArray *bundles, NSManagedObjectModel *source, NSManagedObjectModel *destination);

@implementation NSManagedObjectModel (CDFactories)
+ (NSManagedObjectModel *)modelByMergingModels:(NSArray *)models { return CDModelByMerging(models); }
+ (NSManagedObjectModel *)modelByMergingModels:(NSArray *)models forStoreMetadata:(NSDictionary *)metadata {
    return CDModelByMergingForMetadata(models, metadata);
}
@end

@implementation NSMappingModel (CDFactories)
+ (NSMappingModel *)mappingModelFromBundles:(NSArray *)bundles forSourceModel:(NSManagedObjectModel *)source
                           destinationModel:(NSManagedObjectModel *)destination {
    return CDMappingModelFromBundles(bundles, source, destination);
}
@end

// A store of a program's class, for Sources/CustomStores.swift: Swift cannot call an initializer
// that the class does not mark as required.
NS_RETURNS_RETAINED NSPersistentStore *CDMakeStore(Class cls, NSPersistentStoreCoordinator *coordinator, NSString *configuration,
                                                   NSURL *url, NSDictionary *options) {
    return [[cls alloc] initWithPersistentStoreCoordinator:coordinator configurationName:configuration URL:url options:options];
}

// The NSCoding work of fetch requests, in Sources/ArchiveCoding.swift.
void CDEncodeFetchRequest(NSFetchRequest *request, NSCoder *coder);
void CDDecodeFetchRequest(NSFetchRequest *request, NSCoder *coder);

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

/// Reads a request archived by -encodeWithCoder:, through the Swift side, which holds the keys.
- (nullable instancetype)initWithCoder:(NSCoder *)coder {
    self = [self init];
    if (self) CDDecodeFetchRequest(self, coder);
    return self;
}

/// Archives the request through the Swift side, which holds the keys.
- (void)encodeWithCoder:(NSCoder *)coder {
    CDEncodeFetchRequest(self, coder);
}

- (NSPersistentStoreRequestType)requestType {
    return NSFetchRequestType;
}

- (NSString *)entityName {
    return _entity ? _entity.name : _namedEntity;
}

// Runs the request in the context whose perform block is running on this thread.
- (nullable NSArray *)execute:(NSError **)error {
    NSManagedObjectContext *context = [NSThread currentThread].threadDictionary[CDExecutingContextKey];
    if (context == nil) {
        [NSException raise:NSInternalInconsistencyException
                    format:@"-execute: runs a fetch request in the context whose perform block is running, and none is"];
    }
    return [context executeFetchRequest:self error:error];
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

/// Makes the result of a fetch run for an asynchronous request.
__attribute__((visibility("hidden")))
NSAsynchronousFetchResult *CDMakeAsynchronousFetchResult(NSAsynchronousFetchRequest *request, NSArray *_Nullable objects) NS_RETURNS_RETAINED {
    NSAsynchronousFetchResult *result = [[NSAsynchronousFetchResult alloc] init];
    result->_fetchRequest = request;
    result->_finalResult = [objects copy];
    return result;
}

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
// Runs a copy of the request that asks for the number of matches.
- (NSUInteger)countForFetchRequest:(NSFetchRequest *)request error:(NSError **)error {
    NSFetchRequest *counting = [request copy];
    counting.resultType = NSCountResultType;
    NSArray *result = [self executeFetchRequest:counting error:error];
    if (result == nil) return NSNotFound;
    return [result.firstObject unsignedIntegerValue];
}
@end

#if TARGET_OS_OSX
// Swift does not import this long-deprecated method on macOS, so the Swift implementation cannot
// provide it there.
@interface NSPersistentStoreCoordinator (CDStoreMetadata)
@end

@implementation NSPersistentStoreCoordinator (CDStoreMetadata)
// Reads the metadata of an SQLite store, the only kind this older method knew.
+ (nullable NSDictionary *)metadataForPersistentStoreWithURL:(NSURL *)url error:(NSError **)error {
    return [self metadataForPersistentStoreOfType:NSSQLiteStoreType URL:url options:nil error:error];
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

/// One section of a fetched results controller's objects.
__attribute__((visibility("hidden")))
@interface CDSectionInfo : NSObject <NSFetchedResultsSectionInfo>
@property (nonatomic, copy) NSString *name;
@property (nullable, nonatomic, copy) NSString *indexTitle;
@property (nonatomic, strong) NSMutableArray *objects;
@end

@implementation CDSectionInfo
- (NSUInteger)numberOfObjects {
    return self.objects.count;
}
@end

static NSIndexPath *CDIndexPath(NSUInteger section, NSUInteger item) {
    NSUInteger indexes[2] = {section, item};
    return [NSIndexPath indexPathWithIndexes:indexes length:2];
}

@implementation NSFetchedResultsController {
    /// Each fetched object's index path.
    NSMapTable *_indexPaths;
    /// Whether the controller observes its context's changes.
    BOOL _observing;
}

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

- (void)dealloc {
    if (_observing) [[NSNotificationCenter defaultCenter] removeObserver:self];
}

// Fetches the objects and groups them into sections; with a delegate, the controller then follows
// the context's changes.
- (BOOL)performFetch:(NSError **)error {
    if (_fetchRequest.sortDescriptors == nil) {
        [NSException raise:NSInvalidArgumentException
                    format:@"A fetched results controller's fetch request needs sort descriptors"];
    }
    NSArray *objects = [_managedObjectContext executeFetchRequest:_fetchRequest error:error];
    if (objects == nil) return NO;
    [self takeObjects:objects];
    if (!_observing) {
        _observing = YES;
        [[NSNotificationCenter defaultCenter] addObserver:self selector:@selector(contextObjectsDidChange:)
                                                     name:NSManagedObjectContextObjectsDidChangeNotification object:_managedObjectContext];
    }
    return YES;
}

/// The section name of an object: the description of its value at the section key path.
- (NSString *)sectionNameOfObject:(id)object {
    if (_sectionNameKeyPath == nil) return @"";
    id value = [object valueForKeyPath:_sectionNameKeyPath];
    if (value == nil || value == [NSNull null]) return @"";
    return [value isKindOfClass:[NSString class]] ? value : [value description];
}

/// The index title of a section, as the delegate or the default rule gives it.
- (nullable NSString *)indexTitleForSectionName:(NSString *)name {
    id<NSFetchedResultsControllerDelegate> delegate = _delegate;
    if ([delegate respondsToSelector:@selector(controller:sectionIndexTitleForSectionName:)]) {
        return [delegate controller:self sectionIndexTitleForSectionName:name];
    }
    return [self sectionIndexTitleForSectionName:name];
}

/// Keeps the objects of a fetch, with their sections and index paths.
- (void)takeObjects:(NSArray *)objects {
    NSMutableArray<CDSectionInfo *> *sections = [NSMutableArray array];
    NSMapTable *paths = [NSMapTable strongToStrongObjectsMapTable];
    for (id object in objects) {
        NSString *name = [self sectionNameOfObject:object];
        CDSectionInfo *section = sections.lastObject;
        if (section == nil || ![section.name isEqualToString:name]) {
            section = [CDSectionInfo new];
            section.name = name;
            section.indexTitle = [self indexTitleForSectionName:name];
            section.objects = [NSMutableArray array];
            [sections addObject:section];
        }
        [paths setObject:CDIndexPath(sections.count - 1, section.objects.count) forKey:object];
        [section.objects addObject:object];
    }
    _fetchedObjects = [objects copy];
    _sections = [sections copy];
    _indexPaths = paths;
}

/// Fetches again after the context changed and tells the delegate what moved.
- (void)contextObjectsDidChange:(NSNotification *)notification {
    id<NSFetchedResultsControllerDelegate> delegate = _delegate;
    if (delegate == nil) return;
    NSArray *oldObjects = _fetchedObjects ?: @[];
    NSArray<CDSectionInfo *> *oldSections = (NSArray<CDSectionInfo *> *)_sections ?: @[];
    NSMapTable *oldPaths = _indexPaths;
    NSArray *objects = [_managedObjectContext executeFetchRequest:_fetchRequest error:NULL];
    if (objects == nil) return;

    NSMutableSet *updated = [NSMutableSet set];
    for (NSString *key in @[NSUpdatedObjectsKey, NSRefreshedObjectsKey]) {
        id changed = notification.userInfo[key];
        if (changed) [updated unionSet:changed];
    }
    NSSet *oldSet = [NSSet setWithArray:oldObjects];
    NSSet *newSet = [NSSet setWithArray:objects];
    BOOL relevant = ![oldObjects isEqualToArray:objects];
    for (id object in updated) {
        if ([oldSet containsObject:object]) { relevant = YES; break; }
    }
    if (!relevant) return;

    [self takeObjects:objects];
    NSArray<CDSectionInfo *> *newSections = (NSArray<CDSectionInfo *> *)_sections;
    if ([delegate respondsToSelector:@selector(controllerWillChangeContent:)]) [delegate controllerWillChangeContent:self];

    if ([delegate respondsToSelector:@selector(controller:didChangeSection:atIndex:forChangeType:)]) {
        NSArray *oldNames = [oldSections valueForKey:@"name"];
        NSArray *newNames = [newSections valueForKey:@"name"];
        [oldSections enumerateObjectsUsingBlock:^(CDSectionInfo *section, NSUInteger index, BOOL *stop) {
            if (![newNames containsObject:section.name])
                [delegate controller:self didChangeSection:section atIndex:index forChangeType:NSFetchedResultsChangeDelete];
        }];
        [newSections enumerateObjectsUsingBlock:^(CDSectionInfo *section, NSUInteger index, BOOL *stop) {
            if (![oldNames containsObject:section.name])
                [delegate controller:self didChangeSection:section atIndex:index forChangeType:NSFetchedResultsChangeInsert];
        }];
    }

    if ([delegate respondsToSelector:@selector(controller:didChangeObject:atIndexPath:forChangeType:newIndexPath:)]) {
        for (id object in oldObjects) {
            if (![newSet containsObject:object])
                [delegate controller:self didChangeObject:object atIndexPath:[oldPaths objectForKey:object]
                       forChangeType:NSFetchedResultsChangeDelete newIndexPath:nil];
        }
        for (id object in objects) {
            NSIndexPath *newPath = [_indexPaths objectForKey:object];
            if (![oldSet containsObject:object]) {
                [delegate controller:self didChangeObject:object atIndexPath:nil forChangeType:NSFetchedResultsChangeInsert newIndexPath:newPath];
                continue;
            }
            NSIndexPath *oldPath = [oldPaths objectForKey:object];
            BOOL moved = ![[oldSections[[oldPath indexAtPosition:0]] name] isEqualToString:[newSections[[newPath indexAtPosition:0]] name]];
            if (!moved && [updated containsObject:object]) {
                // An updated object moved if its place among the objects that stayed changed.
                NSUInteger oldRank = [[oldObjects filteredArrayUsingPredicate:[NSPredicate predicateWithBlock:^BOOL(id other, NSDictionary *bindings) {
                    return [newSet containsObject:other];
                }]] indexOfObjectIdenticalTo:object];
                NSUInteger newRank = [[objects filteredArrayUsingPredicate:[NSPredicate predicateWithBlock:^BOOL(id other, NSDictionary *bindings) {
                    return [oldSet containsObject:other];
                }]] indexOfObjectIdenticalTo:object];
                moved = oldRank != newRank;
            }
            if (moved) {
                [delegate controller:self didChangeObject:object atIndexPath:oldPath forChangeType:NSFetchedResultsChangeMove newIndexPath:newPath];
            } else if ([updated containsObject:object]) {
                [delegate controller:self didChangeObject:object atIndexPath:oldPath forChangeType:NSFetchedResultsChangeUpdate newIndexPath:newPath];
            }
        }
    }

    if ([delegate respondsToSelector:@selector(controllerDidChangeContent:)]) [delegate controllerDidChangeContent:self];
}

+ (void)deleteCacheWithName:(nullable NSString *)name {
    // Section information is not cached, so there is nothing to remove.
}

- (id)objectAtIndexPath:(NSIndexPath *)indexPath {
    NSUInteger section = [indexPath indexAtPosition:0], item = [indexPath indexAtPosition:1];
    NSArray<CDSectionInfo *> *sections = (NSArray<CDSectionInfo *> *)_sections;
    if (section >= sections.count || item >= sections[section].objects.count) {
        [NSException raise:NSInvalidArgumentException format:@"no object at index %lu in section at index %lu",
                           (unsigned long)item, (unsigned long)section];
    }
    return sections[section].objects[item];
}

- (nullable NSIndexPath *)indexPathForObject:(id)object {
    return [_indexPaths objectForKey:object];
}

- (nullable NSString *)sectionIndexTitleForSectionName:(NSString *)sectionName {
    // The documented default: the section name's first letter, capitalized.
    if (sectionName.length == 0) return nil;
    NSRange first = [sectionName rangeOfComposedCharacterSequenceAtIndex:0];
    return [[sectionName substringWithRange:first] capitalizedString];
}

- (NSArray<NSString *> *)sectionIndexTitles {
    NSMutableOrderedSet<NSString *> *titles = [NSMutableOrderedSet orderedSet];
    for (id<NSFetchedResultsSectionInfo> section in _sections) {
        if (section.indexTitle) [titles addObject:section.indexTitle];
    }
    return titles.array;
}

- (NSInteger)sectionForSectionIndexTitle:(NSString *)title atIndex:(NSInteger)sectionIndex {
    NSUInteger index = [_sections indexOfObjectPassingTest:^BOOL(id<NSFetchedResultsSectionInfo> section, NSUInteger i, BOOL *stop) {
        return [section.indexTitle isEqualToString:title];
    }];
    return index == NSNotFound ? sectionIndex : (NSInteger)index;
}

@end

#pragma mark - Helpers for the Swift implementation

/// Makes a context of the default kind, for +new.
__attribute__((visibility("hidden")))
NSManagedObjectContext *CDMakeContext(Class cls) NS_RETURNS_RETAINED {
    return [[cls alloc] initWithConcurrencyType:(NSManagedObjectContextConcurrencyType)0];
}

/// Makes an object of a class for an entity, through the class's designated initializer, as
/// objects read from a store are made.
__attribute__((visibility("hidden")))
NSManagedObject *CDMakeManagedObject(Class cls, NSEntityDescription *entity) NS_RETURNS_RETAINED {
    return [[cls alloc] initWithEntity:entity insertIntoManagedObjectContext:nil];
}

#pragma mark - CloudKit sharing

// Declared again here: when another module has loaded CloudKit without importing it, the
// declarations in the sharing header alone are not visible to this file.
@class CKContainer, CKRecordZone, CKRecordZoneID, CKShare, CKShareMetadata, CKShareParticipant, CKUserIdentityLookupInfo;

// QUIRK: in a container none of whose stores syncs with CloudKit, there are no shares or records:
// lookups give empty results, sharing calls back with error 134060, fetching participants calls
// back with none, and accepting invitations, purging a zone or saving a share raise
// NSInvalidArgumentException for the store. Observed on macOS 27 with a container whose store
// description has no CloudKit options; pinned by Tests/Remaining.swift. Stores here never sync.

/// The exception raised for a store that does not sync with CloudKit.
static void CDRaiseNotCloudKit(void) __attribute__((noreturn));
static void CDRaiseNotCloudKit(void) {
    [NSException raise:NSInvalidArgumentException format:@"The persistent store does not sync with CloudKit."];
    __builtin_unreachable();
}

@implementation NSPersistentCloudKitContainer (Sharing)

- (void)acceptShareInvitationsFromMetadata:(NSArray<CKShareMetadata *> *)metadata intoPersistentStore:(NSPersistentStore *)persistentStore completion:(void (^)(NSArray<CKShareMetadata *> *, NSError *))completion {
    CDRaiseNotCloudKit();
}

- (void)purgeObjectsAndRecordsInZoneWithID:(CKRecordZoneID *)zoneID inPersistentStore:(NSPersistentStore *)persistentStore completion:(void (^)(CKRecordZoneID *, NSError *))completion {
    CDRaiseNotCloudKit();
}

- (void)persistUpdatedShare:(CKShare *)share inPersistentStore:(NSPersistentStore *)persistentStore completion:(void (^)(CKShare *, NSError *))completion {
    CDRaiseNotCloudKit();
}

- (void)fetchParticipantsMatchingLookupInfos:(NSArray<CKUserIdentityLookupInfo *> *)lookupInfos intoPersistentStore:(NSPersistentStore *)persistentStore completion:(void (^)(NSArray<CKShareParticipant *> *, NSError *))completion {
    if (completion) completion(@[], nil);
}

- (nullable NSDictionary<NSManagedObjectID *, CKShare *> *)fetchSharesMatchingObjectIDs:(NSArray<NSManagedObjectID *> *)objectIDs error:(NSError **)error {
    return @{};
}

- (nullable NSArray<CKShare *> *)fetchSharesInPersistentStore:(nullable NSPersistentStore *)persistentStore error:(NSError **)error {
    return @[];
}

- (void)shareManagedObjects:(NSArray<NSManagedObject *> *)managedObjects toShare:(nullable CKShare *)share completion:(void (^)(NSSet<NSManagedObjectID *> *, CKShare *, CKContainer *, NSError *))completion {
    NSError *failure = [NSError errorWithDomain:NSCocoaErrorDomain code:NSCoreDataError
                                       userInfo:@{NSLocalizedFailureReasonErrorKey: @"There is no private CloudKit store to share from."}];
    if (completion) completion(nil, nil, nil, failure);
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
    return nil;
}

- (NSDictionary<NSManagedObjectID *, CKRecord *> *)recordsForManagedObjectIDs:(NSArray<NSManagedObjectID *> *)managedObjectIDs {
    return @{};
}

- (nullable CKRecordID *)recordIDForManagedObjectID:(NSManagedObjectID *)managedObjectID {
    return nil;
}

- (NSDictionary<NSManagedObjectID *, CKRecordID *> *)recordIDsForManagedObjectIDs:(NSArray<NSManagedObjectID *> *)managedObjectIDs {
    return @{};
}

@end

#pragma mark - Core Spotlight

#if (TARGET_OS_OSX || TARGET_OS_IOS || TARGET_OS_MACCATALYST || TARGET_OS_VISION)
@class CSSearchableIndex, CSSearchableItemAttributeSet;

// QUIRK: the base delegate gives no attribute set for an object. Observed on macOS 27 with an
// object of an entity whose attribute is indexed by Spotlight; pinned by Tests/Remaining.swift.
@implementation NSCoreDataCoreSpotlightDelegate (CDIndexing)

/// The attributes to index for an object; subclasses override it. The base class indexes none.
- (nullable CSSearchableItemAttributeSet *)attributeSetForObject:(NSManagedObject *)object {
    return nil;
}

/// Asked by Core Spotlight to index every item again; items are not handed over here, so this
/// only acknowledges.
- (void)searchableIndex:(CSSearchableIndex *)searchableIndex reindexAllSearchableItemsWithAcknowledgementHandler:(void (^)(void))acknowledgementHandler {
    if (acknowledgementHandler) acknowledgementHandler();
}

/// Asked by Core Spotlight to index some items again; this only acknowledges.
- (void)searchableIndex:(CSSearchableIndex *)searchableIndex reindexSearchableItemsWithIdentifiers:(NSArray<NSString *> *)identifiers
 acknowledgementHandler:(void (^)(void))acknowledgementHandler {
    if (acknowledgementHandler) acknowledgementHandler();
}

@end
#endif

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

NS_RETURNS_RETAINED NSFetchRequest *CDMakeFetchRequest(NSString *entityName) {
    return [[NSFetchRequest alloc] initWithEntityName:entityName];
}
