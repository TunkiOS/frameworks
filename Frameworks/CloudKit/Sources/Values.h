#import <CloudKit/CloudKit.h>

// What the classes share. Most of them only hold values, so that they are copied, compared and archived by their instance
// variables.

#pragma clang diagnostic ignored "-Wunguarded-availability-new"
#pragma clang diagnostic ignored "-Wdeprecated-implementations"
#pragma clang diagnostic ignored "-Wdeprecated-declarations"
// Which initializers of the headers are designated isn't how these classes are made.
#pragma clang diagnostic ignored "-Wobjc-designated-initializers"

#define HIDDEN __attribute__((visibility("hidden")))

/// Another object of the same class with the same values.
extern HIDDEN id CKCopyValues(id object) NS_RETURNS_RETAINED;
/// Whether two objects are of one class and have equal values.
extern HIDDEN BOOL CKSameValues(id one, id other);
extern HIDDEN NSUInteger CKHashValues(id object);
/// The class and the values.
extern HIDDEN NSString *CKDescribeValues(id object);
/// Archives the values, but for the objects that can't be archived securely.
extern HIDDEN void CKEncodeValues(id object, NSCoder *coder);
extern HIDDEN void CKDecodeValues(id object, NSCoder *coder);
/// The classes that an archive of CloudKit's may have in it.
extern HIDDEN NSSet<Class> *CKArchivedClasses(void);

#define CK_CODED \
    + (BOOL)supportsSecureCoding { return YES; } \
    - (void)encodeWithCoder:(NSCoder *)coder { CKEncodeValues(self, coder); } \
    - (instancetype)initWithCoder:(NSCoder *)coder { \
        if ((self = [super init])) CKDecodeValues(self, coder); \
        return self; \
    }
#define CK_COMPARED \
    - (BOOL)isEqual:(id)object { return CKSameValues(self, object); } \
    - (NSUInteger)hash { return CKHashValues(self); }
#define CK_DESCRIBED - (NSString *)description { return CKDescribeValues(self); }
/// Values that never change need no copies.
#define CK_VALUE - (id)copyWithZone:(NSZone *)zone { return self; } CK_COMPARED CK_DESCRIBED CK_CODED
#define CK_CHANGING_VALUE - (id)copyWithZone:(NSZone *)zone { return CKCopyValues(self); } CK_COMPARED CK_DESCRIBED CK_CODED

/// Raises an exception, as `init` does in the classes that need more.
#define CK_NO_INIT(initializer) \
    - (instancetype)init { \
        [NSException raise:NSInvalidArgumentException format:@"A %@ is made with %@", self.class, @initializer]; \
        return nil; \
    }

/// The kinds of a name that is checked.
typedef NS_ENUM(NSInteger, CKNameRule) { CKNameIdentifier, CKNameSymbol, CKNameField };
/// Raises a CKException if a name isn't allowed.
extern HIDDEN void CKCheckName(NSString *name, NSString *label, CKNameRule rule);
/// CKErrorNotAuthenticated or CKErrorOperationCancelled, with its description.
extern HIDDEN NSError *CKFailure(CKErrorCode code);

@interface CKRecord (Internal)
- (void)shareWith:(CKReference *)share;
@end

@interface CKUserIdentity (Internal)
- (instancetype)initWithRecordID:(CKRecordID *)recordID lookupInfo:(CKUserIdentityLookupInfo *)lookupInfo hasAccount:(BOOL)hasAccount;
@end

@interface CKShareParticipant (Internal)
@property (readonly) BOOL isCurrentUser;
- (instancetype)initWithIdentity:(CKUserIdentity *)identity role:(CKShareParticipantRole)role permission:(CKShareParticipantPermission)permission
                          status:(CKShareParticipantAcceptanceStatus)status isCurrentUser:(BOOL)isCurrentUser;
@end

@interface CKOperation (Internal)
/// Tells the operation's own blocks that it failed. Subclasses with blocks have one of their own.
- (void)reportFailure:(NSError *)error;
@end

// The functions of Bridge.swift.

extern HIDDEN NSString *CKNameProblem(NSString *name, NSString *label, NSInteger rule) NS_RETURNS_RETAINED;
extern HIDDEN NSArray<NSString *> *CKTokens(NSString *text) NS_RETURNS_RETAINED;

/// Where a field's value is, and what it is.
typedef NS_ENUM(NSInteger, CKFieldStore) { CKFieldPlain, CKFieldEncrypted };
typedef NS_ENUM(NSInteger, CKFieldKind) { CKFieldUnsupported, CKFieldSimple, CKFieldReference, CKFieldAsset, CKFieldArray };
extern HIDDEN NSObject *CKNewFields(void) NS_RETURNS_RETAINED;
extern HIDDEN NSObject *CKFieldsFrom(NSDictionary *plain, NSDictionary *encrypted, NSArray *changes) NS_RETURNS_RETAINED;
extern HIDDEN NSObject *CKCopyFields(NSObject *fields) NS_RETURNS_RETAINED;
extern HIDDEN id CKFieldValue(NSObject *fields, NSString *key, NSInteger store) NS_RETURNS_RETAINED;
extern HIDDEN NSString *CKSetField(NSObject *fields, NSString *key, id value, NSInteger store) NS_RETURNS_RETAINED;
extern HIDDEN NSArray<NSString *> *CKFieldKeys(NSObject *fields, BOOL encryptedOnly, BOOL changed) NS_RETURNS_RETAINED;
extern HIDDEN NSString *CKValueProblem(NSInteger kind, NSString *name, NSInteger store) NS_RETURNS_RETAINED;
extern HIDDEN NSString *CKMemberProblem(NSArray<NSNumber *> *kinds, NSArray<NSString *> *names) NS_RETURNS_RETAINED;

/// A remote notification's part from CloudKit, by names, or nil if it has none.
extern HIDDEN NSDictionary<NSString *, id> *CKReadPush(NSDictionary *dictionary) NS_RETURNS_RETAINED;
extern HIDDEN NSString *CKFailureReason(NSInteger code) NS_RETURNS_RETAINED;
extern HIDDEN NSString *CKNewIdentifier(void) NS_RETURNS_RETAINED;
extern HIDDEN NSString *CKDefaultContainerName(void) NS_RETURNS_RETAINED;
extern HIDDEN BOOL CKFiresEver(NSUInteger options);

/// Whether a scope of a sync has a zone, or a record if there is one. A nil set isn't a limit.
extern HIDDEN BOOL CKScopeHas(NSSet *zones, NSSet *excluded, NSSet *records, CKRecordID *record, CKRecordZoneID *zone);
/// A list of changes that are yet to be sent.
extern HIDDEN NSObject *CKNewPending(void) NS_RETURNS_RETAINED;
extern HIDDEN void CKAddPending(NSObject *pending, NSObject *change, NSObject *identifier);
extern HIDDEN void CKRemovePending(NSObject *pending, NSObject *change, NSObject *identifier);
extern HIDDEN NSArray *CKPending(NSObject *pending) NS_RETURNS_RETAINED;
