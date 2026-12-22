#pragma once
#include <os/availability.h>
#include <OpenDirectory/OpenDirectory.h>
#ifdef __OBJC__

/// Something in a directory, such as a user or a group.
@interface ODRecord : NSObject
/// Signs in at the record's node with a password.
- (BOOL)setNodeCredentials:(NSString *)inUsername password:(NSString *)inPassword error:(NSError * *)outError API_AVAILABLE(macos(10.6));
/// Signs in at the record's node with another method.
- (BOOL)setNodeCredentialsWithRecordType:(ODRecordType)inRecordType authenticationType:(ODAuthenticationType)inType authenticationItems:(NSArray *)inItems continueItems:(NSArray * *)outItems context:(id *)outContext error:(NSError * *)outError API_AVAILABLE(macos(10.6));
/// Signs in at the record's node with a ticket.
- (BOOL)setNodeCredentialsUsingKerberosCache:(NSString *)inCacheName error:(NSError * *)outError API_DEPRECATED("No longer supported.", macos(10.6, 10.7));
/// The older kind of rules for the account's password.
- (NSDictionary *)passwordPolicyAndReturnError:(NSError * *)outError API_DEPRECATED("No longer supported.", macos(10.6, 10.9));
/// Whether a password is the account's.
- (BOOL)verifyPassword:(NSString *)inPassword error:(NSError * *)outError API_AVAILABLE(macos(10.6));
/// Checks who someone is with another method, which may take several steps.
- (BOOL)verifyExtendedWithAuthenticationType:(ODAuthenticationType)inType authenticationItems:(NSArray *)inItems continueItems:(NSArray * *)outItems context:(id *)outContext error:(NSError * *)outError API_AVAILABLE(macos(10.6));
/// Changes the password. The old one may be nil if the node's user is allowed to do that.
- (BOOL)changePassword:(NSString *)oldPassword toPassword:(NSString *)newPassword error:(NSError * *)outError API_AVAILABLE(macos(10.6));
/// Writes changes now, and fetches the record again.
- (BOOL)synchronizeAndReturnError:(NSError * *)outError API_AVAILABLE(macos(10.6));
/// The type of the record.
@property (readonly, copy, nonatomic) NSString *recordType API_AVAILABLE(macos(10.6));
/// The first name of the record.
@property (readonly, copy, nonatomic) NSString *recordName API_AVAILABLE(macos(10.6));
/// The values of some attributes, or of those fetched so far with nil.
- (NSDictionary *)recordDetailsForAttributes:(NSArray *)inAttributes error:(NSError * *)outError API_AVAILABLE(macos(10.6));
/// The values of an attribute.
- (NSArray *)valuesForAttribute:(ODAttributeType)inAttribute error:(NSError * *)outError API_AVAILABLE(macos(10.6));
/// Sets the value or values of an attribute.
- (BOOL)setValue:(id)inValueOrValues forAttribute:(ODAttributeType)inAttribute error:(NSError * *)outError API_AVAILABLE(macos(10.6));
/// Removes an attribute.
- (BOOL)removeValuesForAttribute:(ODAttributeType)inAttribute error:(NSError * *)outError API_AVAILABLE(macos(10.6));
/// Adds a value to an attribute.
- (BOOL)addValue:(id)inValue toAttribute:(ODAttributeType)inAttribute error:(NSError * *)outError API_AVAILABLE(macos(10.6));
/// Removes a value from an attribute.
- (BOOL)removeValue:(id)inValue fromAttribute:(ODAttributeType)inAttribute error:(NSError * *)outError API_AVAILABLE(macos(10.6));
/// Deletes the record from its node.
- (BOOL)deleteRecordAndReturnError:(NSError * *)outError API_AVAILABLE(macos(10.6));
/// The older kind of rules for this account alone.
- (NSDictionary *)policiesAndReturnError:(NSError * *)error API_DEPRECATED("No longer supported.", macos(10.9, 10.10));
/// The rules that count for this account, with those of the node.
- (NSDictionary *)effectivePoliciesAndReturnError:(NSError * *)error API_DEPRECATED("No longer supported.", macos(10.9, 10.10));
/// The rules that the account's node knows.
- (NSDictionary *)supportedPoliciesAndReturnError:(NSError * *)error API_DEPRECATED("No longer supported.", macos(10.9, 10.10));
/// Sets all rules for this account.
- (BOOL)setPolicies:(NSDictionary *)policies error:(NSError * *)error API_DEPRECATED("No longer supported.", macos(10.9, 10.10));
/// Sets a rule for this account.
- (BOOL)setPolicy:(ODPolicyType)policy value:(id)value error:(NSError * *)error API_DEPRECATED("No longer supported.", macos(10.9, 10.10));
/// Removes a rule for this account.
- (BOOL)removePolicy:(ODPolicyType)policy error:(NSError * *)error API_DEPRECATED("No longer supported.", macos(10.9, 10.10));
/// Adds a rule for this account to a category.
- (BOOL)addAccountPolicy:(NSDictionary *)policy toCategory:(ODPolicyCategoryType)category error:(NSError * *)error API_AVAILABLE(macos(10.10));
/// Removes a rule for this account from a category.
- (BOOL)removeAccountPolicy:(NSDictionary *)policy fromCategory:(ODPolicyCategoryType)category error:(NSError * *)error API_AVAILABLE(macos(10.10));
/// Sets this account's rules of all categories.
- (BOOL)setAccountPolicies:(NSDictionary *)policies error:(NSError * *)error API_AVAILABLE(macos(10.10));
/// This account's rules by category.
- (NSDictionary *)accountPoliciesAndReturnError:(NSError * *)error API_AVAILABLE(macos(10.10));
/// Whether the rules let the account sign in now.
- (BOOL)authenticationAllowedAndReturnError:(NSError * *)error API_AVAILABLE(macos(10.10));
/// Whether the rules let the account have a new password.
- (BOOL)passwordChangeAllowed:(NSString *)newPassword error:(NSError * *)error API_AVAILABLE(macos(10.10));
/// Whether the password ends within some seconds.
- (BOOL)willPasswordExpire:(uint64_t)willExpireIn API_AVAILABLE(macos(10.10));
/// Whether the account can no longer sign in after some seconds.
- (BOOL)willAuthenticationsExpire:(uint64_t)willExpireIn API_AVAILABLE(macos(10.10));
/// The seconds until the password ends, or a negative number if it doesn't.
@property (readonly) int64_t secondsUntilPasswordExpires API_AVAILABLE(macos(10.10));
/// The seconds until the account can no longer sign in, or a negative number if that doesn't happen.
@property (readonly) int64_t secondsUntilAuthenticationsExpire API_AVAILABLE(macos(10.10));
@end

#endif

#ifdef __cplusplus
extern "C" {
#endif

#ifndef __OBJC__
#else

/// The members of a group.
@interface ODRecord(ODRecordGroupExtensions)
/// Adds a member.
- (BOOL)addMemberRecord:(ODRecord *)inRecord error:(NSError * *)outError API_AVAILABLE(macos(10.6));
/// Removes a member.
- (BOOL)removeMemberRecord:(ODRecord *)inRecord error:(NSError * *)outError API_AVAILABLE(macos(10.6));
/// Whether a record is a member, itself or through another group.
- (BOOL)isMemberRecord:(ODRecord *)inRecord error:(NSError * *)outError API_AVAILABLE(macos(10.6));
@end

#endif
#ifndef __OBJC__
#endif

#ifdef __cplusplus
}
#endif
