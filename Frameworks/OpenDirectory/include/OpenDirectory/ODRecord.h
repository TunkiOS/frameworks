#pragma once
#include <os/availability.h>
#include <OpenDirectory/OpenDirectory.h>
#ifdef __OBJC__

@interface ODRecord : NSObject
- (BOOL)setNodeCredentials:(NSString *)inUsername password:(NSString *)inPassword error:(NSError * *)outError API_AVAILABLE(macos(10.6));
- (BOOL)setNodeCredentialsWithRecordType:(ODRecordType)inRecordType authenticationType:(ODAuthenticationType)inType authenticationItems:(NSArray *)inItems continueItems:(NSArray * *)outItems context:(id *)outContext error:(NSError * *)outError API_AVAILABLE(macos(10.6));
- (BOOL)setNodeCredentialsUsingKerberosCache:(NSString *)inCacheName error:(NSError * *)outError API_DEPRECATED("No longer supported.", macos(10.6, 10.7));
- (NSDictionary *)passwordPolicyAndReturnError:(NSError * *)outError API_DEPRECATED("No longer supported.", macos(10.6, 10.9));
- (BOOL)verifyPassword:(NSString *)inPassword error:(NSError * *)outError API_AVAILABLE(macos(10.6));
- (BOOL)verifyExtendedWithAuthenticationType:(ODAuthenticationType)inType authenticationItems:(NSArray *)inItems continueItems:(NSArray * *)outItems context:(id *)outContext error:(NSError * *)outError API_AVAILABLE(macos(10.6));
- (BOOL)changePassword:(NSString *)oldPassword toPassword:(NSString *)newPassword error:(NSError * *)outError API_AVAILABLE(macos(10.6));
- (BOOL)synchronizeAndReturnError:(NSError * *)outError API_AVAILABLE(macos(10.6));
@property (readonly, copy, nonatomic) NSString *recordType API_AVAILABLE(macos(10.6));
@property (readonly, copy, nonatomic) NSString *recordName API_AVAILABLE(macos(10.6));
- (NSDictionary *)recordDetailsForAttributes:(NSArray *)inAttributes error:(NSError * *)outError API_AVAILABLE(macos(10.6));
- (NSArray *)valuesForAttribute:(ODAttributeType)inAttribute error:(NSError * *)outError API_AVAILABLE(macos(10.6));
- (BOOL)setValue:(id)inValueOrValues forAttribute:(ODAttributeType)inAttribute error:(NSError * *)outError API_AVAILABLE(macos(10.6));
- (BOOL)removeValuesForAttribute:(ODAttributeType)inAttribute error:(NSError * *)outError API_AVAILABLE(macos(10.6));
- (BOOL)addValue:(id)inValue toAttribute:(ODAttributeType)inAttribute error:(NSError * *)outError API_AVAILABLE(macos(10.6));
- (BOOL)removeValue:(id)inValue fromAttribute:(ODAttributeType)inAttribute error:(NSError * *)outError API_AVAILABLE(macos(10.6));
- (BOOL)deleteRecordAndReturnError:(NSError * *)outError API_AVAILABLE(macos(10.6));
- (NSDictionary *)policiesAndReturnError:(NSError * *)error API_DEPRECATED("No longer supported.", macos(10.9, 10.10));
- (NSDictionary *)effectivePoliciesAndReturnError:(NSError * *)error API_DEPRECATED("No longer supported.", macos(10.9, 10.10));
- (NSDictionary *)supportedPoliciesAndReturnError:(NSError * *)error API_DEPRECATED("No longer supported.", macos(10.9, 10.10));
- (BOOL)setPolicies:(NSDictionary *)policies error:(NSError * *)error API_DEPRECATED("No longer supported.", macos(10.9, 10.10));
- (BOOL)setPolicy:(ODPolicyType)policy value:(id)value error:(NSError * *)error API_DEPRECATED("No longer supported.", macos(10.9, 10.10));
- (BOOL)removePolicy:(ODPolicyType)policy error:(NSError * *)error API_DEPRECATED("No longer supported.", macos(10.9, 10.10));
- (BOOL)addAccountPolicy:(NSDictionary *)policy toCategory:(ODPolicyCategoryType)category error:(NSError * *)error API_AVAILABLE(macos(10.10));
- (BOOL)removeAccountPolicy:(NSDictionary *)policy fromCategory:(ODPolicyCategoryType)category error:(NSError * *)error API_AVAILABLE(macos(10.10));
- (BOOL)setAccountPolicies:(NSDictionary *)policies error:(NSError * *)error API_AVAILABLE(macos(10.10));
- (NSDictionary *)accountPoliciesAndReturnError:(NSError * *)error API_AVAILABLE(macos(10.10));
- (BOOL)authenticationAllowedAndReturnError:(NSError * *)error API_AVAILABLE(macos(10.10));
- (BOOL)passwordChangeAllowed:(NSString *)newPassword error:(NSError * *)error API_AVAILABLE(macos(10.10));
- (BOOL)willPasswordExpire:(uint64_t)willExpireIn API_AVAILABLE(macos(10.10));
- (BOOL)willAuthenticationsExpire:(uint64_t)willExpireIn API_AVAILABLE(macos(10.10));
@property (readonly) int64_t secondsUntilPasswordExpires API_AVAILABLE(macos(10.10));
@property (readonly) int64_t secondsUntilAuthenticationsExpire API_AVAILABLE(macos(10.10));
@end

#endif

#ifdef __cplusplus
extern "C" {
#endif

#ifndef __OBJC__
int (BOOL);
int (BOOL);
int (NSDictionary);
int (BOOL);
int (BOOL);
int (BOOL);
int (BOOL);
int (NSDictionary);
int (NSArray);
int (BOOL);
int (BOOL);
int (BOOL);
int (BOOL);
int (BOOL);
int (NSDictionary);
int (NSDictionary);
int (NSDictionary);
int (BOOL);
int (BOOL);
int (BOOL);
int (BOOL);
int (BOOL);
int (BOOL);
int (NSDictionary);
int (BOOL);
int (BOOL);
int (BOOL);
int (BOOL);
#else

@interface ODRecord(ODRecordGroupExtensions)
- (BOOL)addMemberRecord:(ODRecord *)inRecord error:(NSError * *)outError API_AVAILABLE(macos(10.6));
- (BOOL)removeMemberRecord:(ODRecord *)inRecord error:(NSError * *)outError API_AVAILABLE(macos(10.6));
- (BOOL)isMemberRecord:(ODRecord *)inRecord error:(NSError * *)outError API_AVAILABLE(macos(10.6));
@end

#endif
#ifndef __OBJC__
int (BOOL);
int (BOOL);
#endif

#ifdef __cplusplus
}
#endif
