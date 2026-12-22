#import "Values.h"

// Subscriptions, and the notifications that a server sends for them.

@implementation CKNotificationInfo
CK_CHANGING_VALUE
@end

@interface CKSubscription ()
- (instancetype)initWithSubscriptionID:(CKSubscriptionID)subscriptionID type:(CKSubscriptionType)type;
@end

@implementation CKSubscription
- (instancetype)initWithSubscriptionID:(CKSubscriptionID)subscriptionID type:(CKSubscriptionType)type {
    CKCheckName(subscriptionID, @"subscriptionID", CKNameIdentifier);
    if ((self = [super init])) {
        _subscriptionID = [subscriptionID copy];
        _subscriptionType = type;
    }
    return self;
}
CK_CHANGING_VALUE
@end

@implementation CKQuerySubscription
- (instancetype)initWithRecordType:(CKRecordType)recordType predicate:(NSPredicate *)predicate options:(CKQuerySubscriptionOptions)options {
    return [self initWithRecordType:recordType predicate:predicate subscriptionID:NSUUID.UUID.UUIDString options:options];
}
- (instancetype)initWithRecordType:(CKRecordType)recordType predicate:(NSPredicate *)predicate subscriptionID:(CKSubscriptionID)subscriptionID
                           options:(CKQuerySubscriptionOptions)options {
    CKCheckName(recordType, @"recordType", CKNameSymbol);
    if (!CKFiresEver(options)) [NSException raise:NSInvalidArgumentException format:@"A query subscription has an option that it fires on"];
    if ((self = [super initWithSubscriptionID:subscriptionID type:CKSubscriptionTypeQuery])) {
        _recordType = [recordType copy];
        _predicate = [predicate copy];
        _querySubscriptionOptions = options;
    }
    return self;
}
+ (BOOL)supportsSecureCoding { return YES; }
- (instancetype)initWithCoder:(NSCoder *)coder { return [super initWithCoder:coder]; }
@end

@implementation CKRecordZoneSubscription
- (instancetype)initWithZoneID:(CKRecordZoneID *)zoneID { return [self initWithZoneID:zoneID subscriptionID:NSUUID.UUID.UUIDString]; }
- (instancetype)initWithZoneID:(CKRecordZoneID *)zoneID subscriptionID:(CKSubscriptionID)subscriptionID {
    if ((self = [super initWithSubscriptionID:subscriptionID type:CKSubscriptionTypeRecordZone])) _zoneID = [zoneID copy];
    return self;
}
+ (BOOL)supportsSecureCoding { return YES; }
- (instancetype)initWithCoder:(NSCoder *)coder { return [super initWithCoder:coder]; }
@end

@implementation CKDatabaseSubscription
+ (instancetype)new { return [[self alloc] init]; }
- (instancetype)init { return [self initWithSubscriptionID:NSUUID.UUID.UUIDString]; }
- (instancetype)initWithSubscriptionID:(CKSubscriptionID)subscriptionID {
    return [super initWithSubscriptionID:subscriptionID type:CKSubscriptionTypeDatabase];
}
+ (BOOL)supportsSecureCoding { return YES; }
- (instancetype)initWithCoder:(NSCoder *)coder { return [super initWithCoder:coder]; }
@end

@implementation CKNotificationID {
    NSString *_name;
}
- (instancetype)initWithName:(NSString *)name {
    if ((self = [super init])) _name = [name copy];
    return self;
}
CK_VALUE
@end

@implementation CKNotification {
    @package
    /// The parts of what the server sent, by names.
    NSDictionary<NSString *, id> *_parts;
    /// The alert, and what is beside it.
    NSDictionary<NSString *, id> *_alert, *_aps;
    /// A query's record, as far as it was sent.
    NSDictionary<NSString *, id> *_fields;
}
+ (instancetype)notificationFromRemoteNotificationDictionary:(NSDictionary *)notificationDictionary {
    NSDictionary *parts = CKReadPush(notificationDictionary);
    if (!parts) return nil;
    Class class = CKNotification.class;
    switch ([parts[@"kind"] integerValue]) {
    case CKNotificationTypeQuery: class = CKQueryNotification.class; break;
    case CKNotificationTypeRecordZone: class = CKRecordZoneNotification.class; break;
    case CKNotificationTypeDatabase: class = CKDatabaseNotification.class; break;
    }
    CKNotification *notification = [[class alloc] initPrivately];
    notification->_parts = parts;
    id aps = notificationDictionary[@"aps"], alert = [aps isKindOfClass:NSDictionary.class] ? aps[@"alert"] : nil;
    notification->_aps = [aps isKindOfClass:NSDictionary.class] ? [aps copy] : nil;
    // An alert may be its text alone.
    notification->_alert = [alert isKindOfClass:NSDictionary.class] ? [alert copy] : [alert isKindOfClass:NSString.class] ? @{@"body": [alert copy]} : nil;
    id fields = parts[@"fields"];
    notification->_fields = [fields isKindOfClass:NSDictionary.class] ? [fields copy] : nil;
    return notification;
}
- (instancetype)initPrivately { return [super init]; }
CK_DESCRIBED

- (CKNotificationType)notificationType { return [_parts[@"kind"] integerValue]; }
- (CKNotificationID *)notificationID { return _parts[@"notification"] ? [[CKNotificationID alloc] initWithName:_parts[@"notification"]] : nil; }
- (NSString *)containerIdentifier { return _parts[@"container"]; }
- (CKRecordID *)subscriptionOwnerUserRecordID {
    return [_parts[@"subscriber"] length] ? [[CKRecordID alloc] initWithRecordName:_parts[@"subscriber"]] : nil;
}
- (BOOL)isPruned { return [_parts[@"isPruned"] boolValue]; }
- (CKSubscriptionID)subscriptionID { return _parts[@"subscription"]; }

/// The zone that is told of, for which the name and the owner are needed.
- (CKRecordZoneID *)toldZoneID {
    NSString *zone = _parts[@"zone"], *owner = _parts[@"owner"];
    return zone.length && owner.length ? [[CKRecordZoneID alloc] initWithZoneName:zone ownerName:owner] : nil;
}

static NSString *Text(NSDictionary *values, NSString *key) { return [values[key] isKindOfClass:NSString.class] ? values[key] : nil; }
static NSArray *List(NSDictionary *values, NSString *key) { return [values[key] isKindOfClass:NSArray.class] ? values[key] : nil; }
- (NSString *)alertBody { return Text(_alert, @"body"); }
- (NSString *)alertLocalizationKey { return Text(_alert, @"loc-key"); }
- (NSArray<NSString *> *)alertLocalizationArgs { return List(_alert, @"loc-args"); }
- (NSString *)title { return Text(_alert, @"title"); }
- (NSString *)titleLocalizationKey { return Text(_alert, @"title-loc-key"); }
- (NSArray<NSString *> *)titleLocalizationArgs { return List(_alert, @"title-loc-args"); }
- (NSString *)subtitle { return Text(_alert, @"subtitle"); }
- (NSString *)subtitleLocalizationKey { return Text(_alert, @"subtitle-loc-key"); }
- (NSArray<NSString *> *)subtitleLocalizationArgs { return List(_alert, @"subtitle-loc-args"); }
- (NSString *)alertActionLocalizationKey { return Text(_alert, @"action-loc-key"); }
- (NSString *)alertLaunchImage { return Text(_alert, @"launch-image"); }
// QUIRK: the badge and the sound are nil even when "aps" has them. Observed on macOS 27.0 with a number and a name; `notifications` of
// the public tests pins it.
- (NSNumber *)badge { return nil; }
- (NSString *)soundName { return nil; }
- (NSString *)category { return Text(_aps, @"category"); }
@end

@implementation CKQueryNotification
- (CKQueryNotificationReason)queryNotificationReason { return [_parts[@"reason"] integerValue]; }
- (NSDictionary<NSString *, id> *)recordFields { return _fields; }
- (CKRecordID *)recordID {
    CKRecordZoneID *zone = [self toldZoneID];
    return zone && [_parts[@"record"] length] ? [[CKRecordID alloc] initWithRecordName:_parts[@"record"] zoneID:zone] : nil;
}
- (CKDatabaseScope)databaseScope { return [_parts[@"scope"] integerValue]; }
@end

@implementation CKRecordZoneNotification
- (CKRecordZoneID *)recordZoneID { return [self toldZoneID]; }
- (CKDatabaseScope)databaseScope { return [_parts[@"scope"] integerValue]; }
@end

@implementation CKDatabaseNotification
- (CKDatabaseScope)databaseScope { return [_parts[@"scope"] integerValue]; }
@end
