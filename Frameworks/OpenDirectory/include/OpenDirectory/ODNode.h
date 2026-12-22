#pragma once
#include <os/availability.h>
#include <OpenDirectory/OpenDirectory.h>
#ifdef __OBJC__

@class ODConfiguration;
@class ODRecord;

@interface ODNode : NSObject {
@private
    void *_internal;
}
+ (instancetype)nodeWithSession:(ODSession *)inSession type:(ODNodeType)inType error:(NSError * *)outError API_AVAILABLE(macos(10.6));
+ (instancetype)nodeWithSession:(ODSession *)inSession name:(NSString *)inName error:(NSError * *)outError API_AVAILABLE(macos(10.6));
- (instancetype)initWithSession:(ODSession *)inSession type:(ODNodeType)inType error:(NSError * *)outError API_AVAILABLE(macos(10.6));
- (instancetype)initWithSession:(ODSession *)inSession name:(NSString *)inName error:(NSError * *)outError API_AVAILABLE(macos(10.6));
- (NSArray *)subnodeNamesAndReturnError:(NSError * *)outError API_AVAILABLE(macos(10.6));
- (NSArray *)unreachableSubnodeNamesAndReturnError:(NSError * *)outError API_AVAILABLE(macos(10.6));
@property (readonly, copy, nonatomic) NSString *nodeName API_AVAILABLE(macos(10.6));
- (NSDictionary *)nodeDetailsForKeys:(NSArray *)inKeys error:(NSError * *)outError API_AVAILABLE(macos(10.6));
- (NSArray *)supportedRecordTypesAndReturnError:(NSError * *)outError API_AVAILABLE(macos(10.6));
- (NSArray *)supportedAttributesForRecordType:(ODRecordType)inRecordType error:(NSError * *)outError API_AVAILABLE(macos(10.6));
- (BOOL)setCredentialsWithRecordType:(ODRecordType)inRecordType recordName:(NSString *)inRecordName password:(NSString *)inPassword error:(NSError * *)outError API_AVAILABLE(macos(10.6));
- (BOOL)setCredentialsWithRecordType:(ODRecordType)inRecordType authenticationType:(ODAuthenticationType)inType authenticationItems:(NSArray *)inItems continueItems:(NSArray * *)outItems context:(id *)outContext error:(NSError * *)outError API_AVAILABLE(macos(10.6));
- (BOOL)setCredentialsUsingKerberosCache:(NSString *)inCacheName error:(NSError * *)outError API_DEPRECATED("No longer supported.", macos(10.6, 10.7));
- (ODRecord *)createRecordWithRecordType:(ODRecordType)inRecordType name:(NSString *)inRecordName attributes:(NSDictionary *)inAttributes error:(NSError * *)outError API_AVAILABLE(macos(10.6));
- (ODRecord *)recordWithRecordType:(ODRecordType)inRecordType name:(NSString *)inRecordName attributes:(id)inAttributes error:(NSError * *)outError API_AVAILABLE(macos(10.6));
- (NSData *)customCall:(NSInteger)inCustomCode sendData:(NSData *)inSendData error:(NSError * *)outError API_AVAILABLE(macos(10.6));
- (id)customFunction:(NSString *)function payload:(id)payload error:(NSError * *)error API_AVAILABLE(macos(10.9));
@property (readonly, strong) ODConfiguration *configuration;
- (NSDictionary *)policiesAndReturnError:(NSError * *)error API_DEPRECATED("No longer supported.", macos(10.9, 10.10));
- (NSDictionary *)supportedPoliciesAndReturnError:(NSError * *)error API_DEPRECATED("No longer supported.", macos(10.9, 10.10));
- (BOOL)setPolicies:(NSDictionary *)policies error:(NSError * *)error API_DEPRECATED("No longer supported.", macos(10.9, 10.10));
- (BOOL)setPolicy:(ODPolicyType)policy value:(id)value error:(NSError * *)error API_DEPRECATED("No longer supported.", macos(10.9, 10.10));
- (BOOL)removePolicy:(ODPolicyType)policy error:(NSError * *)error API_DEPRECATED("No longer supported.", macos(10.9, 10.10));
- (BOOL)addAccountPolicy:(NSDictionary *)policy toCategory:(ODPolicyCategoryType)category error:(NSError * *)error API_AVAILABLE(macos(10.10));
- (BOOL)removeAccountPolicy:(NSDictionary *)policy fromCategory:(ODPolicyCategoryType)category error:(NSError * *)error API_AVAILABLE(macos(10.10));
- (BOOL)setAccountPolicies:(NSDictionary *)policies error:(NSError * *)error API_AVAILABLE(macos(10.10));
- (NSDictionary *)accountPoliciesAndReturnError:(NSError * *)error API_AVAILABLE(macos(10.10));
- (BOOL)passwordContentCheck:(NSString *)password forRecordName:(NSString *)recordName error:(NSError * *)error API_AVAILABLE(macos(10.10));
@end

#endif

#ifdef __cplusplus
extern "C" {
#endif

#ifndef __OBJC__
int (id);
int (id);
int (id);
int (id);
int (NSArray);
int (NSArray);
int (NSDictionary);
int (NSArray);
int (NSArray);
int (BOOL);
int (BOOL);
int (BOOL);
int (ODRecord);
int (ODRecord);
int (NSData);
int (id);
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
#endif

#ifdef __cplusplus
}
#endif
