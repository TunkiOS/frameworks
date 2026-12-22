#import "Values.h"
@class CNContact;

// Shares, and the people in them.

@implementation CKUserIdentityLookupInfo
CK_NO_INIT("initWithEmailAddress:")
- (instancetype)initWithEmailAddress:(NSString *)emailAddress {
    NSParameterAssert(emailAddress);
    if ((self = [super init])) _emailAddress = [emailAddress copy];
    return self;
}
- (instancetype)initWithPhoneNumber:(NSString *)phoneNumber {
    NSParameterAssert(phoneNumber);
    if ((self = [super init])) _phoneNumber = [phoneNumber copy];
    return self;
}
- (instancetype)initWithUserRecordID:(CKRecordID *)userRecordID {
    NSParameterAssert(userRecordID);
    if ((self = [super init])) _userRecordID = [userRecordID copy];
    return self;
}
static NSArray<CKUserIdentityLookupInfo *> *Infos(NSArray *values, id (^make)(id)) {
    NSMutableArray *infos = [NSMutableArray array];
    for (id value in values) [infos addObject:make(value)];
    return infos;
}
+ (NSArray<CKUserIdentityLookupInfo *> *)lookupInfosWithEmails:(NSArray<NSString *> *)emails {
    return Infos(emails, ^(NSString *email) { return [[CKUserIdentityLookupInfo alloc] initWithEmailAddress:email]; });
}
+ (NSArray<CKUserIdentityLookupInfo *> *)lookupInfosWithPhoneNumbers:(NSArray<NSString *> *)phoneNumbers {
    return Infos(phoneNumbers, ^(NSString *number) { return [[CKUserIdentityLookupInfo alloc] initWithPhoneNumber:number]; });
}
+ (NSArray<CKUserIdentityLookupInfo *> *)lookupInfosWithRecordIDs:(NSArray<CKRecordID *> *)recordIDs {
    return Infos(recordIDs, ^(CKRecordID *recordID) { return [[CKUserIdentityLookupInfo alloc] initWithUserRecordID:recordID]; });
}
CK_VALUE
@end

@implementation CKUserIdentity
- (instancetype)initWithRecordID:(CKRecordID *)recordID lookupInfo:(CKUserIdentityLookupInfo *)lookupInfo hasAccount:(BOOL)hasAccount {
    if ((self = [super init])) {
        _userRecordID = recordID;
        _lookupInfo = lookupInfo;
        _hasiCloudAccount = hasAccount;
        _nameComponents = [NSPersonNameComponents new];
        _contactIdentifiers = @[];
    }
    return self;
}
CK_VALUE
@end

@implementation CKShareParticipant {
    BOOL _isCurrentUser;
}
- (instancetype)initWithIdentity:(CKUserIdentity *)identity role:(CKShareParticipantRole)role permission:(CKShareParticipantPermission)permission
                          status:(CKShareParticipantAcceptanceStatus)status isCurrentUser:(BOOL)isCurrentUser {
    if ((self = [super init])) {
        _userIdentity = identity;
        _role = role;
        _permission = permission;
        _acceptanceStatus = status;
        _isCurrentUser = isCurrentUser;
        _participantID = NSUUID.UUID.UUIDString;
    }
    return self;
}
+ (instancetype)oneTimeURLParticipant {
    CKUserIdentity *identity = [[CKUserIdentity alloc] initWithRecordID:nil lookupInfo:nil hasAccount:NO];
    return [[self alloc] initWithIdentity:identity role:CKShareParticipantRolePrivateUser permission:CKShareParticipantPermissionReadOnly
                                   status:CKShareParticipantAcceptanceStatusPending isCurrentUser:NO];
}
- (BOOL)isCurrentUser { return _isCurrentUser; }
// The older name of the role, whose numbers are the same.
- (enum CKShareParticipantType)type { return (enum CKShareParticipantType)_role; }
- (void)setType:(enum CKShareParticipantType)type { _role = (CKShareParticipantRole)type; }
- (BOOL)isEqual:(id)object {
    return [object isKindOfClass:CKShareParticipant.class] && [_participantID isEqualToString:((CKShareParticipant *)object)->_participantID];
}
- (NSUInteger)hash { return _participantID.hash; }
- (id)copyWithZone:(NSZone *)zone { return CKCopyValues(self); }
CK_DESCRIBED
CK_CODED
@end

@implementation CKShareAccessRequester
- (CNContact *)contact { return nil; }
CK_VALUE
@end

@implementation CKShareBlockedIdentity
- (CNContact *)contact { return nil; }
CK_VALUE
@end

@implementation CKShareMetadata
- (CKShareParticipantType)participantType { return (CKShareParticipantType)_participantRole; }
CK_VALUE
@end

@implementation CKShare {
    NSArray<CKShareParticipant *> *_people;
    CKShareParticipantPermission _publicPermission;
    BOOL _allowsAccessRequests;
}

- (instancetype)initWithID:(CKRecordID *)recordID {
    if ((self = [super initWithRecordType:CKRecordTypeShare recordID:recordID])) {
        CKRecordID *user = [[CKRecordID alloc] initWithRecordName:CKCurrentUserDefaultName];
        CKUserIdentity *identity = [[CKUserIdentity alloc] initWithRecordID:user lookupInfo:nil hasAccount:YES];
        _people = @[[[CKShareParticipant alloc] initWithIdentity:identity role:CKShareParticipantRoleOwner permission:CKShareParticipantPermissionReadWrite
                                                          status:CKShareParticipantAcceptanceStatusAccepted isCurrentUser:YES]];
        _publicPermission = CKShareParticipantPermissionNone;
    }
    return self;
}
- (instancetype)initWithRootRecord:(CKRecord *)rootRecord {
    NSString *name = [@"Share-" stringByAppendingString:NSUUID.UUID.UUIDString];
    return [self initWithRootRecord:rootRecord shareID:[[CKRecordID alloc] initWithRecordName:name zoneID:rootRecord.recordID.zoneID]];
}
- (instancetype)initWithRootRecord:(CKRecord *)rootRecord shareID:(CKRecordID *)shareID {
    if ((self = [self initWithID:shareID])) [rootRecord shareWith:[[CKReference alloc] initWithRecord:self action:CKReferenceActionNone]];
    return self;
}
- (instancetype)initWithRecordZoneID:(CKRecordZoneID *)recordZoneID {
    return [self initWithID:[[CKRecordID alloc] initWithRecordName:CKRecordNameZoneWideShare zoneID:recordZoneID]];
}
+ (BOOL)supportsSecureCoding { return YES; }
- (instancetype)initWithCoder:(NSCoder *)coder { return [super initWithCoder:coder]; }
- (id)copyWithZone:(NSZone *)zone {
    CKShare *copy = [super copyWithZone:zone];
    // The people can change, so that a copy has its own.
    copy->_people = [[NSArray alloc] initWithArray:_people copyItems:YES];
    return copy;
}

- (CKShareParticipantPermission)publicPermission { return _publicPermission; }
- (void)setPublicPermission:(CKShareParticipantPermission)publicPermission { _publicPermission = publicPermission; }
- (NSURL *)URL { return nil; }
- (NSArray<CKShareParticipant *> *)participants { return _people; }
- (CKShareParticipant *)owner {
    for (CKShareParticipant *participant in _people) if (participant.role == CKShareParticipantRoleOwner) return participant;
    return nil;
}
- (CKShareParticipant *)currentUserParticipant {
    for (CKShareParticipant *participant in _people) if (participant.isCurrentUser) return participant;
    return nil;
}
- (void)addParticipant:(CKShareParticipant *)participant {
    if (![_people containsObject:participant]) _people = [_people arrayByAddingObject:participant];
}
- (void)removeParticipant:(CKShareParticipant *)participant {
    NSMutableArray *people = [_people mutableCopy];
    [people removeObject:participant];
    _people = [people copy];
}
- (NSURL *)oneTimeURLForParticipantID:(NSString *)participantID { return nil; }

// Only a server has people that ask, so that there is nobody to deny or to block.
- (NSArray<CKShareAccessRequester *> *)requesters { return @[]; }
- (NSArray<CKShareBlockedIdentity *> *)blockedIdentities { return @[]; }
- (BOOL)allowsAccessRequests { return _allowsAccessRequests; }
- (void)setAllowsAccessRequests:(BOOL)allowsAccessRequests { _allowsAccessRequests = allowsAccessRequests; }
- (void)denyRequesters:(NSArray<CKShareAccessRequester *> *)requesters {}
- (void)blockRequesters:(NSArray<CKShareAccessRequester *> *)requesters {}
- (void)unblockIdentities:(NSArray<CKShareBlockedIdentity *> *)blockedIdentities {}
@end

@implementation CKAllowedSharingOptions
- (instancetype)initWithAllowedParticipantPermissionOptions:(CKSharingParticipantPermissionOption)permissions
                            allowedParticipantAccessOptions:(CKSharingParticipantAccessOption)access {
    if ((self = [super init])) {
        _allowedParticipantPermissionOptions = permissions;
        _allowedParticipantAccessOptions = access;
    }
    return self;
}
+ (CKAllowedSharingOptions *)standardOptions {
    return [[self alloc] initWithAllowedParticipantPermissionOptions:CKSharingParticipantPermissionOptionAny
                                     allowedParticipantAccessOptions:CKSharingParticipantAccessOptionAny];
}
CK_CHANGING_VALUE
@end

/// The system has no view to share with, so that the blocks are kept and never called.
@implementation CKSystemSharingUIObserver
CK_NO_INIT("initWithContainer:")
- (instancetype)initWithContainer:(CKContainer *)container { return [super init]; }
@end

@implementation NSItemProvider (CKSharingSupport)
- (void)registerCKShareWithContainer:(CKContainer *)container allowedSharingOptions:(CKAllowedSharingOptions *)allowedOptions
                  preparationHandler:(CKSharePreparationHandler)preparationHandler {}
- (void)registerCKShare:(CKShare *)share container:(CKContainer *)container allowedSharingOptions:(CKAllowedSharingOptions *)allowedOptions {}
@end
