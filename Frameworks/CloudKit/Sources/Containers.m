#import "Values.h"

// Containers and their databases. No account is signed in, which programs are told on another queue, as a server would answer.

static void Answer(dispatch_block_t block) { dispatch_async(dispatch_get_global_queue(QOS_CLASS_DEFAULT, 0), block); }

/// Answers a request for something with an error.
#define FAIL(handler) \
    do { \
        void (^answer)(id, NSError *) = (id)handler; \
        if (answer) Answer(^{ answer(nil, CKFailure(CKErrorNotAuthenticated)); }); \
    } while (0)

@interface CKDatabase ()
- (instancetype)initWithContainer:(CKContainer *)container scope:(CKDatabaseScope)scope;
@end

@implementation CKContainer {
    NSOperationQueue *_operations;
    NSArray<CKDatabase *> *_databases;
}
+ (CKContainer *)defaultContainer { return [self containerWithIdentifier:CKDefaultContainerName()]; }
+ (CKContainer *)containerWithIdentifier:(NSString *)containerIdentifier {
    if (!containerIdentifier) [NSException raise:@"CKException" format:@"containerIdentifier can not be nil"];
    static NSMutableDictionary<NSString *, CKContainer *> *containers;
    static dispatch_once_t once;
    dispatch_once(&once, ^{ containers = [NSMutableDictionary dictionary]; });
    @synchronized(containers) {
        CKContainer *container = containers[containerIdentifier];
        if (!container) containers[containerIdentifier] = container = [[self alloc] initWithIdentifier:containerIdentifier];
        return container;
    }
}
- (instancetype)initWithIdentifier:(NSString *)identifier {
    if ((self = [super init])) {
        _containerIdentifier = [identifier copy];
        _operations = [NSOperationQueue new];
        NSMutableArray *databases = [NSMutableArray array];
        for (NSInteger scope = CKDatabaseScopePublic; scope <= CKDatabaseScopeShared; scope++) {
            [databases addObject:[[CKDatabase alloc] initWithContainer:self scope:scope]];
        }
        _databases = databases;
    }
    return self;
}
CK_NO_INIT("containerWithIdentifier:")
- (void)addOperation:(CKOperation *)operation {
    operation.configuration.container = operation.configuration.container ?: self;
    [_operations addOperation:operation];
}

- (CKDatabase *)databaseWithDatabaseScope:(CKDatabaseScope)databaseScope {
    if (databaseScope < CKDatabaseScopePublic || databaseScope > CKDatabaseScopeShared) {
        [NSException raise:NSInvalidArgumentException format:@"There is no database with the scope %ld", (long)databaseScope];
    }
    return _databases[databaseScope - CKDatabaseScopePublic];
}
- (CKDatabase *)publicCloudDatabase { return [self databaseWithDatabaseScope:CKDatabaseScopePublic]; }
- (CKDatabase *)privateCloudDatabase { return [self databaseWithDatabaseScope:CKDatabaseScopePrivate]; }
- (CKDatabase *)sharedCloudDatabase { return [self databaseWithDatabaseScope:CKDatabaseScopeShared]; }

- (void)accountStatusWithCompletionHandler:(void (^)(CKAccountStatus, NSError *))completionHandler {
    if (completionHandler) Answer(^{ completionHandler(CKAccountStatusNoAccount, nil); });
}
- (void)statusForApplicationPermission:(CKApplicationPermissions)permission completionHandler:(CKApplicationPermissionBlock)completionHandler {
    if (completionHandler) Answer(^{ completionHandler(CKApplicationPermissionStatusCouldNotComplete, CKFailure(CKErrorNotAuthenticated)); });
}
- (void)requestApplicationPermission:(CKApplicationPermissions)permission completionHandler:(CKApplicationPermissionBlock)completionHandler {
    [self statusForApplicationPermission:permission completionHandler:completionHandler];
}

- (void)fetchUserRecordIDWithCompletionHandler:(void (^)(CKRecordID *, NSError *))completionHandler { FAIL(completionHandler); }
- (void)discoverAllIdentitiesWithCompletionHandler:(void (^)(NSArray<CKUserIdentity *> *, NSError *))completionHandler { FAIL(completionHandler); }
- (void)discoverUserIdentityWithEmailAddress:(NSString *)email completionHandler:(void (^)(CKUserIdentity *, NSError *))completionHandler {
    FAIL(completionHandler);
}
- (void)discoverUserIdentityWithPhoneNumber:(NSString *)phoneNumber completionHandler:(void (^)(CKUserIdentity *, NSError *))completionHandler {
    FAIL(completionHandler);
}
- (void)discoverUserIdentityWithUserRecordID:(CKRecordID *)userRecordID completionHandler:(void (^)(CKUserIdentity *, NSError *))completionHandler {
    FAIL(completionHandler);
}
- (void)fetchShareParticipantWithEmailAddress:(NSString *)emailAddress completionHandler:(void (^)(CKShareParticipant *, NSError *))completionHandler {
    FAIL(completionHandler);
}
- (void)fetchShareParticipantWithPhoneNumber:(NSString *)phoneNumber completionHandler:(void (^)(CKShareParticipant *, NSError *))completionHandler {
    FAIL(completionHandler);
}
- (void)fetchShareParticipantWithUserRecordID:(CKRecordID *)userRecordID completionHandler:(void (^)(CKShareParticipant *, NSError *))completionHandler {
    FAIL(completionHandler);
}
- (void)fetchShareMetadataWithURL:(NSURL *)url completionHandler:(void (^)(CKShareMetadata *, NSError *))completionHandler { FAIL(completionHandler); }
- (void)acceptShareMetadata:(CKShareMetadata *)metadata completionHandler:(void (^)(CKShare *, NSError *))completionHandler { FAIL(completionHandler); }

// No operation goes on after the program ends.
- (void)fetchAllLongLivedOperationIDsWithCompletionHandler:(void (^)(NSArray<CKOperationID> *, NSError *))completionHandler {
    if (completionHandler) Answer(^{ completionHandler(@[], nil); });
}
- (void)fetchLongLivedOperationWithID:(CKOperationID)operationID completionHandler:(void (^)(CKOperation *, NSError *))completionHandler {
    if (completionHandler) Answer(^{ completionHandler(nil, nil); });
}
@end

@implementation CKDatabase {
    __weak CKContainer *_container;
}
CK_NO_INIT("[CKContainer databaseWithDatabaseScope:]")
- (instancetype)initWithContainer:(CKContainer *)container scope:(CKDatabaseScope)scope {
    if ((self = [super init])) {
        _container = container;
        _databaseScope = scope;
    }
    return self;
}
- (void)addOperation:(CKDatabaseOperation *)operation {
    operation.database = self;
    [_container addOperation:operation];
}

- (void)fetchRecordWithID:(CKRecordID *)recordID completionHandler:(void (^)(CKRecord *, NSError *))completionHandler { FAIL(completionHandler); }
- (void)saveRecord:(CKRecord *)record completionHandler:(void (^)(CKRecord *, NSError *))completionHandler { FAIL(completionHandler); }
- (void)deleteRecordWithID:(CKRecordID *)recordID completionHandler:(void (^)(CKRecordID *, NSError *))completionHandler { FAIL(completionHandler); }
- (void)performQuery:(CKQuery *)query inZoneWithID:(CKRecordZoneID *)zoneID
   completionHandler:(void (^)(NSArray<CKRecord *> *, NSError *))completionHandler { FAIL(completionHandler); }
- (void)fetchAllRecordZonesWithCompletionHandler:(void (^)(NSArray<CKRecordZone *> *, NSError *))completionHandler { FAIL(completionHandler); }
- (void)fetchRecordZoneWithID:(CKRecordZoneID *)zoneID completionHandler:(void (^)(CKRecordZone *, NSError *))completionHandler { FAIL(completionHandler); }
- (void)saveRecordZone:(CKRecordZone *)zone completionHandler:(void (^)(CKRecordZone *, NSError *))completionHandler { FAIL(completionHandler); }
- (void)deleteRecordZoneWithID:(CKRecordZoneID *)zoneID completionHandler:(void (^)(CKRecordZoneID *, NSError *))completionHandler {
    FAIL(completionHandler);
}
- (void)fetchSubscriptionWithID:(CKSubscriptionID)subscriptionID completionHandler:(void (^)(CKSubscription *, NSError *))completionHandler {
    FAIL(completionHandler);
}
- (void)fetchAllSubscriptionsWithCompletionHandler:(void (^)(NSArray<CKSubscription *> *, NSError *))completionHandler { FAIL(completionHandler); }
- (void)saveSubscription:(CKSubscription *)subscription completionHandler:(void (^)(CKSubscription *, NSError *))completionHandler {
    FAIL(completionHandler);
}
- (void)deleteSubscriptionWithID:(CKSubscriptionID)subscriptionID completionHandler:(void (^)(CKSubscriptionID, NSError *))completionHandler {
    FAIL(completionHandler);
}
@end
