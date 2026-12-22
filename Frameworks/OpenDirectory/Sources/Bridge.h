#import <OpenDirectory/OpenDirectory.h>

// The functions of Bridge.swift, and what the classes give each other.

#define HIDDEN __attribute__((visibility("hidden")))

/// The nodes a session names.
extern HIDDEN NSArray *ODDirectoryNodeNames(void);
extern HIDDEN NSString *ODDirectoryNodeName(ODNodeType type);
extern HIDDEN BOOL ODDirectoryHasNode(NSString *name);
extern HIDDEN NSArray *ODDirectoryRecordTypes(void);
/// nil for a type that isn't known.
extern HIDDEN NSArray *ODDirectoryAttributes(NSString *type);
/// The record's entry, an object only these functions use, or nil.
extern HIDDEN id ODDirectoryEntry(NSString *type, NSString *name);
/// The entries a query finds, in an array, or nil when it asks for a type that isn't known.
extern HIDDEN NSArray *ODDirectoryFind(NSArray *types, NSString *attribute, ODMatchType match, NSArray *values, NSInteger limit);
/// 0, or the error for the password.
extern HIDDEN NSInteger ODDirectoryCheckPassword(NSString *user, NSString *password);

extern HIDDEN NSString *ODEntryName(id entry);
extern HIDDEN NSString *ODEntryType(id entry);
extern HIDDEN NSDictionary *ODEntryFound(id entry, NSArray *asked);
extern HIDDEN NSDictionary *ODEntryAttributes(id entry, NSArray *asked);
extern HIDDEN BOOL ODEntryHasMember(id entry, id other);
extern HIDDEN NSString *ODEntryDescription(NSDictionary *attributes);

extern HIDDEN NSString *ODTrustAccountName(NSString *host);
extern HIDDEN NSString *ODTrustPassword(NSInteger length);

/// Sets the error a method gives, if it was asked for, and answers NO.
HIDDEN BOOL ODFail(NSError **error, NSInteger code);
/// The strings of an argument that is one string or an array of them.
HIDDEN NSArray *ODStrings(id value);
/// The password in a list of what an authentication type needs, or nil for a type that can't be used here.
HIDDEN NSString *ODPasswordInItems(ODAuthenticationType type, NSArray *items, BOOL hasUser);
/// The answers about policies, which this directory doesn't have.
HIDDEN NSDictionary *ODNoPolicies(void);

@interface ODNode (Records)
/// Whether the system's users and groups are found here.
- (BOOL)hasRecords;
@end

@interface ODRecord (Making)
+ (ODRecord *)recordWithEntry:(id)entry asked:(NSArray *)asked;
@end
