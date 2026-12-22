#import "Values.h"

// The names of zones and records, references to them, and the files that they have.

@implementation CKRecordZoneID
CK_NO_INIT("initWithZoneName:ownerName:")
- (instancetype)initWithZoneName:(NSString *)zoneName ownerName:(NSString *)ownerName {
    CKCheckName(zoneName, @"zoneName", CKNameIdentifier);
    CKCheckName(ownerName, @"ownerName", CKNameIdentifier);
    if ((self = [super init])) {
        _zoneName = [zoneName copy];
        _ownerName = [ownerName copy];
    }
    return self;
}
CK_VALUE
@end

@implementation CKRecordID
CK_NO_INIT("initWithRecordName:")
- (instancetype)initWithRecordName:(NSString *)recordName { return [self initWithRecordName:recordName zoneID:CKRecordZone.defaultRecordZone.zoneID]; }
- (instancetype)initWithRecordName:(NSString *)recordName zoneID:(CKRecordZoneID *)zoneID {
    CKCheckName(recordName, @"recordName", CKNameIdentifier);
    if ((self = [super init])) {
        _recordName = [recordName copy];
        _zoneID = [zoneID copy] ?: CKRecordZone.defaultRecordZone.zoneID;
    }
    return self;
}
CK_VALUE
@end

@implementation CKRecordZone
+ (CKRecordZone *)defaultRecordZone {
    static CKRecordZone *zone;
    static dispatch_once_t once;
    dispatch_once(&once, ^{ zone = [[CKRecordZone alloc] initWithZoneName:CKRecordZoneDefaultName]; });
    return zone;
}
CK_NO_INIT("initWithZoneName:")
- (instancetype)initWithZoneName:(NSString *)zoneName {
    return [self initWithZoneID:[[CKRecordZoneID alloc] initWithZoneName:zoneName ownerName:CKCurrentUserDefaultName]];
}
- (instancetype)initWithZoneID:(CKRecordZoneID *)zoneID {
    if ((self = [super init])) _zoneID = [zoneID copy];
    return self;
}
- (id)copyWithZone:(NSZone *)zone { return CKCopyValues(self); }
CK_DESCRIBED
CK_CODED
@end

@implementation CKReference
CK_NO_INIT("initWithRecordID:action:")
- (instancetype)initWithRecord:(CKRecord *)record action:(CKReferenceAction)action { return [self initWithRecordID:record.recordID action:action]; }
- (instancetype)initWithRecordID:(CKRecordID *)recordID action:(CKReferenceAction)action {
    if (!recordID) [NSException raise:@"CKException" format:@"recordID can not be nil"];
    if ((self = [super init])) {
        _recordID = [recordID copy];
        _referenceAction = action;
    }
    return self;
}
CK_VALUE
@end

// Archives of records have their assets in them.
@interface CKAsset () <NSSecureCoding>
@end

@implementation CKAsset
CK_NO_INIT("initWithFileURL:")
- (instancetype)initWithFileURL:(NSURL *)fileURL {
    if (!fileURL.isFileURL) [NSException raise:NSInvalidArgumentException format:fileURL ? @"Non-file URL" : @"Null fileURL"];
    if ((self = [super init])) _fileURL = [fileURL copy];
    return self;
}
CK_DESCRIBED
CK_CODED
@end

// What a server hands out, so that there are none yet.

@implementation CKServerChangeToken {
    NSData *_data;
}
CK_VALUE
@end

@implementation CKQueryCursor {
    NSData *_data;
}
CK_VALUE
@end

@implementation CKQuery
CK_NO_INIT("initWithRecordType:predicate:")
- (instancetype)initWithRecordType:(CKRecordType)recordType predicate:(NSPredicate *)predicate {
    CKCheckName(recordType, @"recordType", CKNameSymbol);
    if (!predicate) [NSException raise:@"CKException" format:@"predicate can not be nil"];
    // A block can't be sent to a server.
    if ([predicate.predicateFormat hasPrefix:@"BLOCKPREDICATE"]) {
        [NSException raise:NSInvalidArgumentException format:@"Predicate format incompatible with CloudKit"];
    }
    if ((self = [super init])) {
        _recordType = [recordType copy];
        _predicate = [predicate copy];
    }
    return self;
}
- (id)copyWithZone:(NSZone *)zone { return CKCopyValues(self); }
CK_DESCRIBED
CK_CODED
@end

@implementation CKLocationSortDescriptor
- (instancetype)initWithKey:(NSString *)key relativeLocation:(CLLocation *)relativeLocation {
    if ((self = [super initWithKey:key ascending:YES])) _relativeLocation = [relativeLocation copy];
    return self;
}
+ (BOOL)supportsSecureCoding { return YES; }
- (instancetype)initWithCoder:(NSCoder *)coder {
    if ((self = [super initWithCoder:coder])) _relativeLocation = [coder decodeObjectOfClass:CLLocation.class forKey:@"relativeLocation"];
    return self;
}
- (void)encodeWithCoder:(NSCoder *)coder {
    [super encodeWithCoder:coder];
    [coder encodeObject:_relativeLocation forKey:@"relativeLocation"];
}
- (id)copyWithZone:(NSZone *)zone { return self; }
/// The nearest is first.
- (NSComparisonResult)compareObject:(id)object toObject:(id)other {
    CLLocation *place = [object valueForKeyPath:self.key], *otherPlace = [other valueForKeyPath:self.key];
    return [@([place distanceFromLocation:_relativeLocation]) compare:@([otherPlace distanceFromLocation:_relativeLocation])];
}
@end
