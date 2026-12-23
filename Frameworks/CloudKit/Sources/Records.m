#import "Values.h"

// Records, and the values in their fields.

/// What a value is, for the rules on what a field holds.
static CKFieldKind Kind(id value) {
    if ([value isKindOfClass:CKReference.class]) return CKFieldReference;
    if ([value isKindOfClass:CKAsset.class]) return CKFieldAsset;
    if ([value isKindOfClass:NSArray.class]) return CKFieldArray;
    for (Class class in @[NSString.class, NSNumber.class, NSData.class, NSDate.class, CLLocation.class]) {
        if ([value isKindOfClass:class]) return CKFieldSimple;
    }
    return CKFieldUnsupported;
}

/// The class that a value is known by, as those of Foundation's have others behind them.
static NSString *KindName(id value) {
    for (Class class in @[NSString.class, NSNumber.class, NSData.class, NSDate.class, NSArray.class]) {
        if ([value isKindOfClass:class]) return NSStringFromClass(class);
    }
    return NSStringFromClass([value class]);
}

static void SetField(NSObject *fields, NSString *key, id value, CKFieldStore store) {
    CKCheckName(key, @"recordKey", CKNameField);
    NSString *problem = value ? CKValueProblem(Kind(value), KindName(value), store) : nil;
    if (!problem && [value isKindOfClass:NSArray.class]) {
        NSMutableArray *kinds = [NSMutableArray array], *names = [NSMutableArray array];
        for (id member in value) {
            [kinds addObject:@(Kind(member))];
            [names addObject:KindName(member)];
            problem = problem ?: CKValueProblem(Kind(member), KindName(member), store);
        }
        problem = CKMemberProblem(kinds, names) ?: problem;
        if (problem) [NSException raise:@"CKException" format:@"%@", problem];
    }
    if ([value conformsToProtocol:@protocol(NSCopying)]) value = [value copy];
    problem = problem ?: CKSetField(fields, key, value, store);
    if (problem) [NSException raise:NSInvalidArgumentException format:@"%@", problem];
}

/// A record's encrypted fields, which are among the others by name alone.
HIDDEN @interface CKEncryptedFields : NSObject <CKRecordKeyValueSetting>
@end

@implementation CKEncryptedFields {
    NSObject *_fields;
}
- (instancetype)initWithFields:(NSObject *)fields {
    if ((self = [super init])) _fields = fields;
    return self;
}
- (id)objectForKey:(CKRecordFieldKey)key { return key ? CKFieldValue(_fields, key, CKFieldEncrypted) : nil; }
- (void)setObject:(id)object forKey:(CKRecordFieldKey)key { SetField(_fields, key, object, CKFieldEncrypted); }
- (id)objectForKeyedSubscript:(CKRecordFieldKey)key { return [self objectForKey:key]; }
- (void)setObject:(id)object forKeyedSubscript:(CKRecordFieldKey)key { [self setObject:object forKey:key]; }
- (NSArray<CKRecordFieldKey> *)allKeys { return CKFieldKeys(_fields, YES, NO); }
- (NSArray<CKRecordFieldKey> *)changedKeys { return CKFieldKeys(_fields, YES, YES); }
@end

@implementation CKRecord {
    NSObject *_fields;
    CKReference *_parent;
}
CK_NO_INIT("initWithRecordType:")
- (instancetype)initWithRecordType:(CKRecordType)recordType { return [self initWithRecordType:recordType zoneID:CKRecordZone.defaultRecordZone.zoneID]; }
- (instancetype)initWithRecordType:(CKRecordType)recordType zoneID:(CKRecordZoneID *)zoneID {
    return [self initWithRecordType:recordType recordID:[[CKRecordID alloc] initWithRecordName:NSUUID.UUID.UUIDString zoneID:zoneID]];
}
- (instancetype)initWithRecordType:(CKRecordType)recordType recordID:(CKRecordID *)recordID {
    CKCheckName(recordType, @"recordType", CKNameSymbol);
    if (!recordID) [NSException raise:@"CKException" format:@"recordID can not be nil"];
    if ((self = [super init])) {
        _recordType = [recordType copy];
        _recordID = [recordID copy];
        _fields = CKNewFields();
    }
    return self;
}

- (id)objectForKey:(CKRecordFieldKey)key { return key ? CKFieldValue(_fields, key, CKFieldPlain) : nil; }
- (void)setObject:(id)object forKey:(CKRecordFieldKey)key { SetField(_fields, key, object, CKFieldPlain); }
- (id)objectForKeyedSubscript:(CKRecordFieldKey)key { return [self objectForKey:key]; }
- (void)setObject:(id)object forKeyedSubscript:(CKRecordFieldKey)key { [self setObject:object forKey:key]; }
- (NSArray<CKRecordFieldKey> *)allKeys { return CKFieldKeys(_fields, NO, NO); }
- (NSArray<CKRecordFieldKey> *)changedKeys { return CKFieldKeys(_fields, NO, YES); }
- (id<CKRecordKeyValueSetting>)encryptedValues { return [[CKEncryptedFields alloc] initWithFields:_fields]; }

// QUIRK: the tokens of the fields that are text, marks among them, and nil if there are none. Texts in arrays have no part in it.
// Observed on macOS 27.0 with a few sentences; NameTests and `records` of the public tests pin it.
- (NSArray<NSString *> *)allTokens {
    NSMutableOrderedSet<NSString *> *tokens = [NSMutableOrderedSet orderedSet];
    for (NSString *key in self.allKeys) {
        id value = [self objectForKey:key];
        if ([value isKindOfClass:NSString.class]) [tokens addObjectsFromArray:CKTokens(value)];
    }
    return tokens.count ? tokens.array : nil;
}

- (CKReference *)parent { return _parent; }
- (void)setParent:(CKReference *)parent {
    if (parent.referenceAction != CKReferenceActionNone) {
        [NSException raise:NSInternalInconsistencyException format:@"A parent reference has the action CKReferenceActionNone"];
    }
    if (parent && ![parent.recordID.zoneID isEqual:_recordID.zoneID]) {
        [NSException raise:NSInternalInconsistencyException format:@"A parent record is in the zone of the record"];
    }
    _parent = [parent copy];
}
- (void)setParentReferenceFromRecord:(CKRecord *)parentRecord { [self setParentReferenceFromRecordID:parentRecord.recordID]; }
- (void)setParentReferenceFromRecordID:(CKRecordID *)parentRecordID {
    self.parent = parentRecordID ? [[CKReference alloc] initWithRecordID:parentRecordID action:CKReferenceActionNone] : nil;
}
- (void)shareWith:(CKReference *)share { _share = share; }

- (id)copyWithZone:(NSZone *)zone {
    CKRecord *copy = CKCopyValues(self);
    copy->_fields = CKCopyFields(_fields);
    return copy;
}
- (NSString *)description {
    NSMutableDictionary *values = [NSMutableDictionary dictionary];
    for (NSString *key in self.allKeys) values[key] = [self objectForKey:key] ?: @"(encrypted)";
    return [NSString stringWithFormat:@"<%@: %p; recordType=%@, recordID=%@, values=%@>", self.class, self, _recordType, _recordID, values];
}

+ (BOOL)supportsSecureCoding { return YES; }
/// All but the fields, which aren't archived as a value.
- (void)encodeSystemFieldsWithCoder:(NSCoder *)coder { CKEncodeValues(self, coder); }
- (void)encodeWithCoder:(NSCoder *)coder {
    [self encodeSystemFieldsWithCoder:coder];
    NSMutableDictionary *plain = [NSMutableDictionary dictionary], *encrypted = [NSMutableDictionary dictionary];
    for (NSString *key in self.allKeys) {
        plain[key] = CKFieldValue(_fields, key, CKFieldPlain);
        encrypted[key] = CKFieldValue(_fields, key, CKFieldEncrypted);
    }
    [coder encodeObject:plain forKey:@"plainFields"];
    [coder encodeObject:encrypted forKey:@"encryptedFields"];
    [coder encodeObject:self.changedKeys forKey:@"changedFields"];
}
- (instancetype)initWithCoder:(NSCoder *)coder {
    if ((self = [super init])) {
        CKDecodeValues(self, coder);
        id (^decode)(NSString *) = ^(NSString *key) { return [coder decodeObjectOfClasses:CKArchivedClasses() forKey:key]; };
        _fields = CKFieldsFrom(decode(@"plainFields"), decode(@"encryptedFields"), decode(@"changedFields"));
        if (!_recordType || !_recordID) return nil;
    }
    return self;
}
@end

// The classes that a field takes say so with a protocol that has no methods.
@implementation NSString (CKRecordValue)
@end
@implementation NSNumber (CKRecordValue)
@end
@implementation NSArray (CKRecordValue)
@end
@implementation NSDate (CKRecordValue)
@end
@implementation NSData (CKRecordValue)
@end
@implementation CKReference (CKRecordValue)
@end
@implementation CKAsset (CKRecordValue)
@end
@implementation CLLocation (CKRecordValue)
@end
