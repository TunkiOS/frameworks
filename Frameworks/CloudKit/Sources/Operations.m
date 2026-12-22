#import "Values.h"

// Operations. Each keeps what it is asked for, and ends with the error of a device that isn't signed in.

@implementation CKOperationConfiguration
- (instancetype)init {
    if ((self = [super init])) {
        _qualityOfService = NSQualityOfServiceDefault;
        _allowsCellularAccess = YES;
        _timeoutIntervalForRequest = 60;
        _timeoutIntervalForResource = -1;
    }
    return self;
}
- (id)copyWithZone:(NSZone *)zone { return CKCopyValues(self); }
CK_DESCRIBED
@end

@implementation CKOperationGroup {
    CKOperationConfiguration *_configuration;
}
- (instancetype)init {
    if ((self = [super init])) _operationGroupID = CKNewIdentifier();
    return self;
}
- (CKOperationConfiguration *)defaultConfiguration {
    @synchronized(self) { return _configuration = _configuration ?: [CKOperationConfiguration new]; }
}
- (void)setDefaultConfiguration:(CKOperationConfiguration *)defaultConfiguration {
    @synchronized(self) { _configuration = [defaultConfiguration copy]; }
}
CK_CHANGING_VALUE
@end

/// How far an operation is.
typedef NS_ENUM(NSInteger, Stage) { StageWaiting, StageRunning, StageFinished };

@implementation CKOperation {
    CKOperationConfiguration *_configuration;
    Stage _stage;
}
- (instancetype)init {
    if ((self = [super init])) _operationID = CKNewIdentifier();
    return self;
}

- (CKOperationConfiguration *)configuration {
    @synchronized(self) { return _configuration = _configuration ?: [CKOperationConfiguration new]; }
}
- (void)setConfiguration:(CKOperationConfiguration *)configuration {
    @synchronized(self) { _configuration = [configuration copy]; }
}

// What was the operation's own before there were configurations.
- (CKContainer *)container { return self.configuration.container; }
- (void)setContainer:(CKContainer *)container { self.configuration.container = container; }
- (BOOL)allowsCellularAccess { return self.configuration.allowsCellularAccess; }
- (void)setAllowsCellularAccess:(BOOL)allowsCellularAccess { self.configuration.allowsCellularAccess = allowsCellularAccess; }
- (BOOL)isLongLived { return self.configuration.isLongLived; }
- (void)setLongLived:(BOOL)longLived { self.configuration.longLived = longLived; }
- (NSTimeInterval)timeoutIntervalForRequest { return self.configuration.timeoutIntervalForRequest; }
- (void)setTimeoutIntervalForRequest:(NSTimeInterval)interval { self.configuration.timeoutIntervalForRequest = interval; }
- (NSTimeInterval)timeoutIntervalForResource { return self.configuration.timeoutIntervalForResource; }
- (void)setTimeoutIntervalForResource:(NSTimeInterval)interval { self.configuration.timeoutIntervalForResource = interval; }
- (NSQualityOfService)qualityOfService { return self.configuration.qualityOfService; }
- (void)setQualityOfService:(NSQualityOfService)qualityOfService { self.configuration.qualityOfService = qualityOfService; }

- (BOOL)isAsynchronous { return YES; }
- (BOOL)isExecuting { @synchronized(self) { return _stage == StageRunning; } }
- (BOOL)isFinished { @synchronized(self) { return _stage == StageFinished; } }

- (void)goTo:(Stage)stage {
    [self willChangeValueForKey:@"isExecuting"];
    if (stage == StageFinished) [self willChangeValueForKey:@"isFinished"];
    @synchronized(self) { _stage = stage; }
    if (stage == StageFinished) [self didChangeValueForKey:@"isFinished"];
    [self didChangeValueForKey:@"isExecuting"];
}

- (void)start {
    @synchronized(self) {
        if (_stage != StageWaiting) return;
    }
    [self goTo:StageRunning];
    dispatch_async(dispatch_get_global_queue(QOS_CLASS_DEFAULT, 0), ^{
        [self reportFailure:CKFailure(self.isCancelled ? CKErrorOperationCancelled : CKErrorNotAuthenticated)];
        [self goTo:StageFinished];
    });
}
- (void)reportFailure:(NSError *)error {}
@end

@implementation CKDatabaseOperation
@end

/// Calls a block of the operation if it has one.
#define TELL(block, ...) \
    do { \
        typeof(block) told = block; \
        if (told) told(__VA_ARGS__); \
    } while (0)

@implementation CKQueryOperation
- (instancetype)init { return [super init]; }
- (instancetype)initWithQuery:(CKQuery *)query {
    if ((self = [self init])) _query = [query copy];
    return self;
}
- (instancetype)initWithCursor:(CKQueryCursor *)cursor {
    if ((self = [self init])) _cursor = [cursor copy];
    return self;
}
- (void)reportFailure:(NSError *)error { TELL(self.queryCompletionBlock, nil, error); }
@end

@implementation CKFetchRecordsOperation
- (instancetype)init { return [super init]; }
- (instancetype)initWithRecordIDs:(NSArray<CKRecordID *> *)recordIDs {
    if ((self = [self init])) _recordIDs = [recordIDs copy];
    return self;
}
+ (instancetype)fetchCurrentUserRecordOperation { return [self new]; }
- (void)reportFailure:(NSError *)error { TELL(self.fetchRecordsCompletionBlock, nil, error); }
@end

@implementation CKModifyRecordsOperation
- (instancetype)init {
    if ((self = [super init])) _atomic = YES;
    return self;
}
- (instancetype)initWithRecordsToSave:(NSArray<CKRecord *> *)records recordIDsToDelete:(NSArray<CKRecordID *> *)recordIDs {
    if ((self = [self init])) {
        _recordsToSave = [records copy];
        _recordIDsToDelete = [recordIDs copy];
    }
    return self;
}
- (void)reportFailure:(NSError *)error { TELL(self.modifyRecordsCompletionBlock, nil, nil, error); }
@end

@implementation CKFetchRecordZonesOperation
- (instancetype)init { return [super init]; }
- (instancetype)initWithRecordZoneIDs:(NSArray<CKRecordZoneID *> *)zoneIDs {
    if ((self = [self init])) _recordZoneIDs = [zoneIDs copy];
    return self;
}
+ (instancetype)fetchAllRecordZonesOperation { return [self new]; }
- (void)reportFailure:(NSError *)error { TELL(self.fetchRecordZonesCompletionBlock, nil, error); }
@end

@implementation CKModifyRecordZonesOperation
- (instancetype)init { return [super init]; }
- (instancetype)initWithRecordZonesToSave:(NSArray<CKRecordZone *> *)zones recordZoneIDsToDelete:(NSArray<CKRecordZoneID *> *)zoneIDs {
    if ((self = [self init])) {
        _recordZonesToSave = [zones copy];
        _recordZoneIDsToDelete = [zoneIDs copy];
    }
    return self;
}
- (void)reportFailure:(NSError *)error { TELL(self.modifyRecordZonesCompletionBlock, nil, nil, error); }
@end

@implementation CKFetchSubscriptionsOperation
- (instancetype)init { return [super init]; }
- (instancetype)initWithSubscriptionIDs:(NSArray<CKSubscriptionID> *)subscriptionIDs {
    if ((self = [self init])) _subscriptionIDs = [subscriptionIDs copy];
    return self;
}
+ (instancetype)fetchAllSubscriptionsOperation { return [self new]; }
- (void)reportFailure:(NSError *)error { TELL(self.fetchSubscriptionCompletionBlock, nil, error); }
@end

@implementation CKModifySubscriptionsOperation
- (instancetype)init { return [super init]; }
- (instancetype)initWithSubscriptionsToSave:(NSArray<CKSubscription *> *)subscriptions subscriptionIDsToDelete:(NSArray<CKSubscriptionID> *)subscriptionIDs {
    if ((self = [self init])) {
        _subscriptionsToSave = [subscriptions copy];
        _subscriptionIDsToDelete = [subscriptionIDs copy];
    }
    return self;
}
- (void)reportFailure:(NSError *)error { TELL(self.modifySubscriptionsCompletionBlock, nil, nil, error); }
@end

// MARK: Changes

@implementation CKFetchRecordZoneChangesConfiguration
CK_CHANGING_VALUE
@end

@implementation CKFetchRecordZoneChangesOptions
CK_CHANGING_VALUE
@end

@implementation CKFetchRecordZoneChangesOperation {
    NSDictionary<CKRecordZoneID *, CKFetchRecordZoneChangesOptions *> *_options;
}
- (instancetype)init {
    if ((self = [super init])) _fetchAllChanges = YES;
    return self;
}
- (instancetype)initWithRecordZoneIDs:(NSArray<CKRecordZoneID *> *)recordZoneIDs
         configurationsByRecordZoneID:(NSDictionary<CKRecordZoneID *, CKFetchRecordZoneChangesConfiguration *> *)configurations {
    if ((self = [self init])) {
        _recordZoneIDs = [recordZoneIDs copy];
        _configurationsByRecordZoneID = [configurations copy];
    }
    return self;
}
- (instancetype)initWithRecordZoneIDs:(NSArray<CKRecordZoneID *> *)recordZoneIDs
                optionsByRecordZoneID:(NSDictionary<CKRecordZoneID *, CKFetchRecordZoneChangesOptions *> *)options {
    if ((self = [self initWithRecordZoneIDs:recordZoneIDs configurationsByRecordZoneID:nil])) _options = [options copy];
    return self;
}
- (NSDictionary<CKRecordZoneID *, CKFetchRecordZoneChangesOptions *> *)optionsByRecordZoneID { return _options; }
- (void)setOptionsByRecordZoneID:(NSDictionary<CKRecordZoneID *, CKFetchRecordZoneChangesOptions *> *)options { _options = [options copy]; }
/// Each zone ends with the error, then the operation does.
- (void)reportFailure:(NSError *)error {
    for (CKRecordZoneID *zone in self.recordZoneIDs) TELL(self.recordZoneFetchCompletionBlock, zone, nil, nil, NO, error);
    TELL(self.fetchRecordZoneChangesCompletionBlock, error);
}
@end

@implementation CKFetchRecordChangesOperation
- (instancetype)init { return [super init]; }
- (instancetype)initWithRecordZoneID:(CKRecordZoneID *)recordZoneID previousServerChangeToken:(CKServerChangeToken *)token {
    if ((self = [self init])) {
        _recordZoneID = [recordZoneID copy];
        _previousServerChangeToken = [token copy];
    }
    return self;
}
- (void)reportFailure:(NSError *)error { TELL(self.fetchRecordChangesCompletionBlock, nil, nil, error); }
@end

@implementation CKFetchDatabaseChangesOperation
- (instancetype)init {
    if ((self = [super init])) _fetchAllChanges = YES;
    return self;
}
- (instancetype)initWithPreviousServerChangeToken:(CKServerChangeToken *)previousServerChangeToken {
    if ((self = [self init])) _previousServerChangeToken = [previousServerChangeToken copy];
    return self;
}
- (void)reportFailure:(NSError *)error { TELL(self.fetchDatabaseChangesCompletionBlock, nil, NO, error); }
@end

// MARK: People and shares

@implementation CKDiscoverAllUserIdentitiesOperation
- (instancetype)init { return [super init]; }
- (void)reportFailure:(NSError *)error { TELL(self.discoverAllUserIdentitiesCompletionBlock, error); }
@end

@implementation CKDiscoverUserIdentitiesOperation
- (instancetype)init { return [super init]; }
- (instancetype)initWithUserIdentityLookupInfos:(NSArray<CKUserIdentityLookupInfo *> *)userIdentityLookupInfos {
    if ((self = [self init])) _userIdentityLookupInfos = [userIdentityLookupInfos copy];
    return self;
}
- (void)reportFailure:(NSError *)error { TELL(self.discoverUserIdentitiesCompletionBlock, error); }
@end

@implementation CKFetchShareParticipantsOperation
- (instancetype)init { return [super init]; }
- (instancetype)initWithUserIdentityLookupInfos:(NSArray<CKUserIdentityLookupInfo *> *)userIdentityLookupInfos {
    if ((self = [self init])) _userIdentityLookupInfos = [userIdentityLookupInfos copy];
    return self;
}
- (void)reportFailure:(NSError *)error { TELL(self.fetchShareParticipantsCompletionBlock, error); }
@end

@implementation CKFetchShareMetadataOperation
- (instancetype)init { return [super init]; }
- (instancetype)initWithShareURLs:(NSArray<NSURL *> *)shareURLs {
    if ((self = [self init])) _shareURLs = [shareURLs copy];
    return self;
}
- (void)reportFailure:(NSError *)error { TELL(self.fetchShareMetadataCompletionBlock, error); }
@end

@implementation CKAcceptSharesOperation
- (instancetype)init { return [super init]; }
- (instancetype)initWithShareMetadatas:(NSArray<CKShareMetadata *> *)shareMetadatas {
    if ((self = [self init])) _shareMetadatas = [shareMetadatas copy];
    return self;
}
- (void)reportFailure:(NSError *)error { TELL(self.acceptSharesCompletionBlock, error); }
@end

@implementation CKShareRequestAccessOperation
- (instancetype)init { return [super init]; }
- (instancetype)initWithShareURLs:(NSArray<NSURL *> *)shareURLs {
    if ((self = [self init])) _shareURLs = [shareURLs copy];
    return self;
}
- (void)reportFailure:(NSError *)error { TELL(self.shareRequestAccessCompletionBlock, error); }
@end

@implementation CKFetchWebAuthTokenOperation
- (instancetype)init { return [super init]; }
- (instancetype)initWithAPIToken:(NSString *)APIToken {
    if ((self = [self init])) _APIToken = [APIToken copy];
    return self;
}
- (void)reportFailure:(NSError *)error { TELL(self.fetchWebAuthTokenCompletionBlock, nil, error); }
@end

// Apple's servers stopped answering these, and nothing of them is left to ask for.

@implementation CKFetchNotificationChangesOperation
@end

@implementation CKMarkNotificationsReadOperation
@end

@implementation CKModifyBadgeOperation
@end
