#pragma once
#include <os/availability.h>
#include <OpenDirectory/OpenDirectory.h>
#ifdef __OBJC__

@class ODConfiguration;
@class ODRecord;

/// A directory, such as this computer's own or one on a server.
@interface ODNode : NSObject {
@private
    void *_internal;
}
/// Opens a node of a type.
+ (instancetype)nodeWithSession:(ODSession *)inSession type:(ODNodeType)inType error:(NSError * *)outError API_AVAILABLE(macos(10.6));
/// Opens the node with a name.
+ (instancetype)nodeWithSession:(ODSession *)inSession name:(NSString *)inName error:(NSError * *)outError API_AVAILABLE(macos(10.6));
/// Opens a node of a type.
- (instancetype)initWithSession:(ODSession *)inSession type:(ODNodeType)inType error:(NSError * *)outError API_AVAILABLE(macos(10.6));
/// Opens the node with a name.
- (instancetype)initWithSession:(ODSession *)inSession name:(NSString *)inName error:(NSError * *)outError API_AVAILABLE(macos(10.6));
/// The names of the nodes that this one searches.
- (NSArray *)subnodeNamesAndReturnError:(NSError * *)outError API_AVAILABLE(macos(10.6));
/// The names of those that can't be reached now.
- (NSArray *)unreachableSubnodeNamesAndReturnError:(NSError * *)outError API_AVAILABLE(macos(10.6));
/// The name of the node.
@property (readonly, copy, nonatomic) NSString *nodeName API_AVAILABLE(macos(10.6));
/// Attributes of the node itself, or all with nil.
- (NSDictionary *)nodeDetailsForKeys:(NSArray *)inKeys error:(NSError * *)outError API_AVAILABLE(macos(10.6));
/// The types of records that the node can have.
- (NSArray *)supportedRecordTypesAndReturnError:(NSError * *)outError API_AVAILABLE(macos(10.6));
/// The attributes that records of a type can have, or those of any type with nil.
- (NSArray *)supportedAttributesForRecordType:(ODRecordType)inRecordType error:(NSError * *)outError API_AVAILABLE(macos(10.6));
/// Signs in with a password, for what is done with the node from now on.
- (BOOL)setCredentialsWithRecordType:(ODRecordType)inRecordType recordName:(NSString *)inRecordName password:(NSString *)inPassword error:(NSError * *)outError API_AVAILABLE(macos(10.6));
/// Signs in with another method, which may take several steps.
- (BOOL)setCredentialsWithRecordType:(ODRecordType)inRecordType authenticationType:(ODAuthenticationType)inType authenticationItems:(NSArray *)inItems continueItems:(NSArray * *)outItems context:(id *)outContext error:(NSError * *)outError API_AVAILABLE(macos(10.6));
/// Signs in with a ticket.
- (BOOL)setCredentialsUsingKerberosCache:(NSString *)inCacheName error:(NSError * *)outError API_DEPRECATED("No longer supported.", macos(10.6, 10.7));
/// Makes a record. Without a name it gets one.
- (ODRecord *)createRecordWithRecordType:(ODRecordType)inRecordType name:(NSString *)inRecordName attributes:(NSDictionary *)inAttributes error:(NSError * *)outError API_AVAILABLE(macos(10.6));
/// The record with a name, or nil. The attributes are fetched with it.
- (ODRecord *)recordWithRecordType:(ODRecordType)inRecordType name:(NSString *)inRecordName attributes:(id)inAttributes error:(NSError * *)outError API_AVAILABLE(macos(10.6));
/// Sends a message that only this kind of node understands.
- (NSData *)customCall:(NSInteger)inCustomCode sendData:(NSData *)inSendData error:(NSError * *)outError API_AVAILABLE(macos(10.6));
/// Calls a function that only this kind of node has.
- (id)customFunction:(NSString *)function payload:(id)payload error:(NSError * *)error API_AVAILABLE(macos(10.9));
/// How the node is reached, if it was configured.
@property (readonly, strong) ODConfiguration *configuration;
/// The older kind of rules for all accounts.
- (NSDictionary *)policiesAndReturnError:(NSError * *)error API_DEPRECATED("No longer supported.", macos(10.9, 10.10));
/// The rules that the node knows.
- (NSDictionary *)supportedPoliciesAndReturnError:(NSError * *)error API_DEPRECATED("No longer supported.", macos(10.9, 10.10));
/// Sets all rules for all accounts.
- (BOOL)setPolicies:(NSDictionary *)policies error:(NSError * *)error API_DEPRECATED("No longer supported.", macos(10.9, 10.10));
/// Sets a rule for all accounts.
- (BOOL)setPolicy:(ODPolicyType)policy value:(id)value error:(NSError * *)error API_DEPRECATED("No longer supported.", macos(10.9, 10.10));
/// Removes a rule for all accounts.
- (BOOL)removePolicy:(ODPolicyType)policy error:(NSError * *)error API_DEPRECATED("No longer supported.", macos(10.9, 10.10));
/// Adds a rule for all accounts to a category.
- (BOOL)addAccountPolicy:(NSDictionary *)policy toCategory:(ODPolicyCategoryType)category error:(NSError * *)error API_AVAILABLE(macos(10.10));
/// Removes a rule for all accounts from a category.
- (BOOL)removeAccountPolicy:(NSDictionary *)policy fromCategory:(ODPolicyCategoryType)category error:(NSError * *)error API_AVAILABLE(macos(10.10));
/// Sets the rules of all categories.
- (BOOL)setAccountPolicies:(NSDictionary *)policies error:(NSError * *)error API_AVAILABLE(macos(10.10));
/// The rules by category.
- (NSDictionary *)accountPoliciesAndReturnError:(NSError * *)error API_AVAILABLE(macos(10.10));
/// Whether the rules allow a password for an account.
- (BOOL)passwordContentCheck:(NSString *)password forRecordName:(NSString *)recordName error:(NSError * *)error API_AVAILABLE(macos(10.10));
@end

#endif

#ifdef __cplusplus
extern "C" {
#endif

#ifndef __OBJC__
#endif

#ifdef __cplusplus
}
#endif
