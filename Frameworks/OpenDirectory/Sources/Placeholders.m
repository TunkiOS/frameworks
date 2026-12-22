// Placeholder bodies for what OpenDirectory declares and this repository has not written yet.
// Written by Scripts/scaffold-framework.py.
#import <OpenDirectory/OpenDirectory.h>
#import <OpenDirectory/NSOpenDirectory.h>
#import <OpenDirectory/ODAttributeMap.h>
#import <OpenDirectory/ODConfiguration.h>
#import <OpenDirectory/ODContext.h>
#import <OpenDirectory/ODMappings.h>
#import <OpenDirectory/ODModuleEntry.h>
#import <OpenDirectory/ODNode.h>
#import <OpenDirectory/ODQuery.h>
#import <OpenDirectory/ODRecord.h>
#import <OpenDirectory/ODRecordMap.h>
#import <OpenDirectory/ODSession.h>

// The frameworks the headers build on.
__asm__(".linker_option \"-framework\", \"Foundation\"");

#include <stdio.h>
#include <stdlib.h>

__attribute__((noreturn, unused)) static void Stop(const char *name) {
    fprintf(stderr, "OpenDirectory: %s is not implemented\n", name);
    abort();
}


@implementation ODAttributeMap
- (NSString *)customQueryFunction { Stop(__func__); }
- (void)setCustomQueryFunction:(NSString *)value { Stop(__func__); }
- (NSString *)customTranslationFunction { Stop(__func__); }
- (void)setCustomTranslationFunction:(NSString *)value { Stop(__func__); }
- (NSArray *)customAttributes { Stop(__func__); }
- (void)setCustomAttributes:(NSArray *)value { Stop(__func__); }
- (NSString *)value { Stop(__func__); }
- (void)setValue:(NSString *)value { Stop(__func__); }
+ (instancetype)attributeMapWithValue:(NSString *)value { Stop(__func__); }
+ (instancetype)attributeMapWithStaticValue:(NSString *)staticValue { Stop(__func__); }
- (void)setStaticValue:(NSString *)staticValue { Stop(__func__); }
- (void)setVariableSubstitution:(NSString *)variableSubstitution { Stop(__func__); }
@end

@implementation ODConfiguration
- (NSString *)nodeName { Stop(__func__); }
- (void)setNodeName:(NSString *)value { Stop(__func__); }
- (NSString *)comment { Stop(__func__); }
- (void)setComment:(NSString *)value { Stop(__func__); }
- (ODMappings *)defaultMappings { Stop(__func__); }
- (void)setDefaultMappings:(ODMappings *)value { Stop(__func__); }
- (NSString *)templateName { Stop(__func__); }
- (void)setTemplateName:(NSString *)value { Stop(__func__); }
- (NSArray *)virtualSubnodes { Stop(__func__); }
- (void)setVirtualSubnodes:(NSArray *)value { Stop(__func__); }
- (BOOL)hideRegistration { Stop(__func__); }
- (void)setHideRegistration:(BOOL)value { Stop(__func__); }
- (NSString *)preferredDestinationHostName { Stop(__func__); }
- (void)setPreferredDestinationHostName:(NSString *)value { Stop(__func__); }
- (uint16_t)preferredDestinationHostPort { Stop(__func__); }
- (void)setPreferredDestinationHostPort:(uint16_t)value { Stop(__func__); }
- (NSString *)trustAccount { Stop(__func__); }
- (NSString *)trustMetaAccount { Stop(__func__); }
- (NSString *)trustKerberosPrincipal { Stop(__func__); }
- (NSString *)trustType { Stop(__func__); }
- (BOOL)trustUsesMutualAuthentication { Stop(__func__); }
- (BOOL)trustUsesKerberosKeytab { Stop(__func__); }
- (BOOL)trustUsesSystemKeychain { Stop(__func__); }
- (NSInteger)packetSigning { Stop(__func__); }
- (void)setPacketSigning:(NSInteger)value { Stop(__func__); }
- (NSInteger)packetEncryption { Stop(__func__); }
- (void)setPacketEncryption:(NSInteger)value { Stop(__func__); }
- (BOOL)manInTheMiddleProtection { Stop(__func__); }
- (void)setManInTheMiddleProtection:(BOOL)value { Stop(__func__); }
- (NSInteger)queryTimeoutInSeconds { Stop(__func__); }
- (void)setQueryTimeoutInSeconds:(NSInteger)value { Stop(__func__); }
- (NSInteger)connectionSetupTimeoutInSeconds { Stop(__func__); }
- (void)setConnectionSetupTimeoutInSeconds:(NSInteger)value { Stop(__func__); }
- (NSInteger)connectionIdleTimeoutInSeconds { Stop(__func__); }
- (void)setConnectionIdleTimeoutInSeconds:(NSInteger)value { Stop(__func__); }
- (NSArray *)defaultModuleEntries { Stop(__func__); }
- (void)setDefaultModuleEntries:(NSArray *)value { Stop(__func__); }
- (NSArray *)authenticationModuleEntries { Stop(__func__); }
- (void)setAuthenticationModuleEntries:(NSArray *)value { Stop(__func__); }
- (NSArray *)discoveryModuleEntries { Stop(__func__); }
- (void)setDiscoveryModuleEntries:(NSArray *)value { Stop(__func__); }
- (NSArray *)generalModuleEntries { Stop(__func__); }
- (void)setGeneralModuleEntries:(NSArray *)value { Stop(__func__); }
+ (instancetype)configuration { Stop(__func__); }
+ (NSString *)suggestedTrustAccount:(NSString *)hostname { Stop(__func__); }
+ (NSString *)suggestedTrustPassword:(size_t)length { Stop(__func__); }
- (BOOL)saveUsingAuthorization:(SFAuthorization *)authorization error:(NSError * *)error { Stop(__func__); }
- (BOOL)addTrustType:(NSString *)trustType trustAccount:(NSString *)account trustPassword:(NSString *)accountPassword username:(NSString *)username password:(NSString *)password joinExisting:(BOOL)join error:(NSError * *)error { Stop(__func__); }
- (BOOL)removeTrustUsingUsername:(NSString *)username password:(NSString *)password deleteTrustAccount:(BOOL)deleteAccount error:(NSError * *)error { Stop(__func__); }
@end

@implementation ODContext
@end

@implementation ODMappings
- (NSString *)comment { Stop(__func__); }
- (void)setComment:(NSString *)value { Stop(__func__); }
- (NSString *)templateName { Stop(__func__); }
- (void)setTemplateName:(NSString *)value { Stop(__func__); }
- (NSString *)identifier { Stop(__func__); }
- (void)setIdentifier:(NSString *)value { Stop(__func__); }
- (NSArray *)recordTypes { Stop(__func__); }
- (NSString *)function { Stop(__func__); }
- (void)setFunction:(NSString *)value { Stop(__func__); }
- (NSArray *)functionAttributes { Stop(__func__); }
- (void)setFunctionAttributes:(NSArray *)value { Stop(__func__); }
+ (instancetype)mappings { Stop(__func__); }
- (ODRecordMap *)recordMapForStandardRecordType:(NSString *)stdType { Stop(__func__); }
- (void)setRecordMap:(ODRecordMap *)map forStandardRecordType:(NSString *)stdType { Stop(__func__); }
@end

@implementation ODModuleEntry
- (ODMappings *)mappings { Stop(__func__); }
- (void)setMappings:(ODMappings *)value { Stop(__func__); }
- (NSArray *)supportedOptions { Stop(__func__); }
- (NSString *)name { Stop(__func__); }
- (void)setName:(NSString *)value { Stop(__func__); }
- (NSString *)xpcServiceName { Stop(__func__); }
- (void)setXpcServiceName:(NSString *)value { Stop(__func__); }
- (NSString *)uuidString { Stop(__func__); }
- (void)setUuidString:(NSString *)value { Stop(__func__); }
+ (instancetype)moduleEntryWithName:(NSString *)name xpcServiceName:(NSString *)xpcServiceName { Stop(__func__); }
- (void)setOption:(NSString *)optionName value:(id)value { Stop(__func__); }
- (id)option:(NSString *)optionName { Stop(__func__); }
@end

@implementation ODNode
+ (instancetype)nodeWithSession:(ODSession *)inSession type:(ODNodeType)inType error:(NSError * *)outError { Stop(__func__); }
+ (instancetype)nodeWithSession:(ODSession *)inSession name:(NSString *)inName error:(NSError * *)outError { Stop(__func__); }
- (instancetype)initWithSession:(ODSession *)inSession type:(ODNodeType)inType error:(NSError * *)outError { Stop(__func__); }
- (instancetype)initWithSession:(ODSession *)inSession name:(NSString *)inName error:(NSError * *)outError { Stop(__func__); }
- (NSArray *)subnodeNamesAndReturnError:(NSError * *)outError { Stop(__func__); }
- (NSArray *)unreachableSubnodeNamesAndReturnError:(NSError * *)outError { Stop(__func__); }
- (NSString *)nodeName { Stop(__func__); }
- (NSDictionary *)nodeDetailsForKeys:(NSArray *)inKeys error:(NSError * *)outError { Stop(__func__); }
- (NSArray *)supportedRecordTypesAndReturnError:(NSError * *)outError { Stop(__func__); }
- (NSArray *)supportedAttributesForRecordType:(ODRecordType)inRecordType error:(NSError * *)outError { Stop(__func__); }
- (BOOL)setCredentialsWithRecordType:(ODRecordType)inRecordType recordName:(NSString *)inRecordName password:(NSString *)inPassword error:(NSError * *)outError { Stop(__func__); }
- (BOOL)setCredentialsWithRecordType:(ODRecordType)inRecordType authenticationType:(ODAuthenticationType)inType authenticationItems:(NSArray *)inItems continueItems:(NSArray * *)outItems context:(id *)outContext error:(NSError * *)outError { Stop(__func__); }
- (BOOL)setCredentialsUsingKerberosCache:(NSString *)inCacheName error:(NSError * *)outError { Stop(__func__); }
- (ODRecord *)createRecordWithRecordType:(ODRecordType)inRecordType name:(NSString *)inRecordName attributes:(NSDictionary *)inAttributes error:(NSError * *)outError { Stop(__func__); }
- (ODRecord *)recordWithRecordType:(ODRecordType)inRecordType name:(NSString *)inRecordName attributes:(id)inAttributes error:(NSError * *)outError { Stop(__func__); }
- (NSData *)customCall:(NSInteger)inCustomCode sendData:(NSData *)inSendData error:(NSError * *)outError { Stop(__func__); }
- (id)customFunction:(NSString *)function payload:(id)payload error:(NSError * *)error { Stop(__func__); }
- (ODConfiguration *)configuration { Stop(__func__); }
- (NSDictionary *)policiesAndReturnError:(NSError * *)error { Stop(__func__); }
- (NSDictionary *)supportedPoliciesAndReturnError:(NSError * *)error { Stop(__func__); }
- (BOOL)setPolicies:(NSDictionary *)policies error:(NSError * *)error { Stop(__func__); }
- (BOOL)setPolicy:(ODPolicyType)policy value:(id)value error:(NSError * *)error { Stop(__func__); }
- (BOOL)removePolicy:(ODPolicyType)policy error:(NSError * *)error { Stop(__func__); }
- (BOOL)addAccountPolicy:(NSDictionary *)policy toCategory:(ODPolicyCategoryType)category error:(NSError * *)error { Stop(__func__); }
- (BOOL)removeAccountPolicy:(NSDictionary *)policy fromCategory:(ODPolicyCategoryType)category error:(NSError * *)error { Stop(__func__); }
- (BOOL)setAccountPolicies:(NSDictionary *)policies error:(NSError * *)error { Stop(__func__); }
- (NSDictionary *)accountPoliciesAndReturnError:(NSError * *)error { Stop(__func__); }
- (BOOL)passwordContentCheck:(NSString *)password forRecordName:(NSString *)recordName error:(NSError * *)error { Stop(__func__); }
@end

@implementation ODQuery
+ (ODQuery *)queryWithNode:(ODNode *)inNode forRecordTypes:(id)inRecordTypeOrList attribute:(ODAttributeType)inAttribute matchType:(ODMatchType)inMatchType queryValues:(id)inQueryValueOrList returnAttributes:(id)inReturnAttributeOrList maximumResults:(NSInteger)inMaximumResults error:(NSError * *)outError { Stop(__func__); }
- (instancetype)initWithNode:(ODNode *)inNode forRecordTypes:(id)inRecordTypeOrList attribute:(ODAttributeType)inAttribute matchType:(ODMatchType)inMatchType queryValues:(id)inQueryValueOrList returnAttributes:(id)inReturnAttributeOrList maximumResults:(NSInteger)inMaximumResults error:(NSError * *)outError { Stop(__func__); }
- (NSArray *)resultsAllowingPartial:(BOOL)inAllowPartialResults error:(NSError * *)outError { Stop(__func__); }
- (id<ODQueryDelegate>)delegate { Stop(__func__); }
- (void)setDelegate:(id<ODQueryDelegate>)value { Stop(__func__); }
- (void)scheduleInRunLoop:(NSRunLoop *)inRunLoop forMode:(NSString *)inMode { Stop(__func__); }
- (void)removeFromRunLoop:(NSRunLoop *)inRunLoop forMode:(NSString *)inMode { Stop(__func__); }
- (void)synchronize { Stop(__func__); }
- (NSOperationQueue *)operationQueue { Stop(__func__); }
- (void)setOperationQueue:(NSOperationQueue *)value { Stop(__func__); }
- (nonnull id)copyWithZone:(nullable NSZone *)zone { Stop(__func__); }
@end

@implementation ODRecord
- (BOOL)setNodeCredentials:(NSString *)inUsername password:(NSString *)inPassword error:(NSError * *)outError { Stop(__func__); }
- (BOOL)setNodeCredentialsWithRecordType:(ODRecordType)inRecordType authenticationType:(ODAuthenticationType)inType authenticationItems:(NSArray *)inItems continueItems:(NSArray * *)outItems context:(id *)outContext error:(NSError * *)outError { Stop(__func__); }
- (BOOL)setNodeCredentialsUsingKerberosCache:(NSString *)inCacheName error:(NSError * *)outError { Stop(__func__); }
- (NSDictionary *)passwordPolicyAndReturnError:(NSError * *)outError { Stop(__func__); }
- (BOOL)verifyPassword:(NSString *)inPassword error:(NSError * *)outError { Stop(__func__); }
- (BOOL)verifyExtendedWithAuthenticationType:(ODAuthenticationType)inType authenticationItems:(NSArray *)inItems continueItems:(NSArray * *)outItems context:(id *)outContext error:(NSError * *)outError { Stop(__func__); }
- (BOOL)changePassword:(NSString *)oldPassword toPassword:(NSString *)newPassword error:(NSError * *)outError { Stop(__func__); }
- (BOOL)synchronizeAndReturnError:(NSError * *)outError { Stop(__func__); }
- (NSString *)recordType { Stop(__func__); }
- (NSString *)recordName { Stop(__func__); }
- (NSDictionary *)recordDetailsForAttributes:(NSArray *)inAttributes error:(NSError * *)outError { Stop(__func__); }
- (NSArray *)valuesForAttribute:(ODAttributeType)inAttribute error:(NSError * *)outError { Stop(__func__); }
- (BOOL)setValue:(id)inValueOrValues forAttribute:(ODAttributeType)inAttribute error:(NSError * *)outError { Stop(__func__); }
- (BOOL)removeValuesForAttribute:(ODAttributeType)inAttribute error:(NSError * *)outError { Stop(__func__); }
- (BOOL)addValue:(id)inValue toAttribute:(ODAttributeType)inAttribute error:(NSError * *)outError { Stop(__func__); }
- (BOOL)removeValue:(id)inValue fromAttribute:(ODAttributeType)inAttribute error:(NSError * *)outError { Stop(__func__); }
- (BOOL)deleteRecordAndReturnError:(NSError * *)outError { Stop(__func__); }
- (NSDictionary *)policiesAndReturnError:(NSError * *)error { Stop(__func__); }
- (NSDictionary *)effectivePoliciesAndReturnError:(NSError * *)error { Stop(__func__); }
- (NSDictionary *)supportedPoliciesAndReturnError:(NSError * *)error { Stop(__func__); }
- (BOOL)setPolicies:(NSDictionary *)policies error:(NSError * *)error { Stop(__func__); }
- (BOOL)setPolicy:(ODPolicyType)policy value:(id)value error:(NSError * *)error { Stop(__func__); }
- (BOOL)removePolicy:(ODPolicyType)policy error:(NSError * *)error { Stop(__func__); }
- (BOOL)addAccountPolicy:(NSDictionary *)policy toCategory:(ODPolicyCategoryType)category error:(NSError * *)error { Stop(__func__); }
- (BOOL)removeAccountPolicy:(NSDictionary *)policy fromCategory:(ODPolicyCategoryType)category error:(NSError * *)error { Stop(__func__); }
- (BOOL)setAccountPolicies:(NSDictionary *)policies error:(NSError * *)error { Stop(__func__); }
- (NSDictionary *)accountPoliciesAndReturnError:(NSError * *)error { Stop(__func__); }
- (BOOL)authenticationAllowedAndReturnError:(NSError * *)error { Stop(__func__); }
- (BOOL)passwordChangeAllowed:(NSString *)newPassword error:(NSError * *)error { Stop(__func__); }
- (BOOL)willPasswordExpire:(uint64_t)willExpireIn { Stop(__func__); }
- (BOOL)willAuthenticationsExpire:(uint64_t)willExpireIn { Stop(__func__); }
- (int64_t)secondsUntilPasswordExpires { Stop(__func__); }
- (int64_t)secondsUntilAuthenticationsExpire { Stop(__func__); }
- (BOOL)addMemberRecord:(ODRecord *)inRecord error:(NSError * *)outError { Stop(__func__); }
- (BOOL)removeMemberRecord:(ODRecord *)inRecord error:(NSError * *)outError { Stop(__func__); }
- (BOOL)isMemberRecord:(ODRecord *)inRecord error:(NSError * *)outError { Stop(__func__); }
@end

@implementation ODRecordMap
- (NSString *)native { Stop(__func__); }
- (void)setNative:(NSString *)value { Stop(__func__); }
- (NSDictionary *)odPredicate { Stop(__func__); }
- (void)setOdPredicate:(NSDictionary *)value { Stop(__func__); }
- (NSDictionary *)attributes { Stop(__func__); }
- (NSArray *)standardAttributeTypes { Stop(__func__); }
+ (instancetype)recordMap { Stop(__func__); }
- (ODAttributeMap *)attributeMapForStandardAttribute:(NSString *)standardAttribute { Stop(__func__); }
- (void)setAttributeMap:(ODAttributeMap *)attributeMap forStandardAttribute:(NSString *)standardAttribute { Stop(__func__); }
@end

@implementation ODSession
+ (ODSession *)defaultSession { Stop(__func__); }
+ (instancetype)sessionWithOptions:(NSDictionary *)inOptions error:(NSError * *)outError { Stop(__func__); }
- (instancetype)initWithOptions:(NSDictionary *)inOptions error:(NSError * *)outError { Stop(__func__); }
- (NSArray *)nodeNamesAndReturnError:(NSError * *)outError { Stop(__func__); }
- (NSArray *)configurationTemplateNames { Stop(__func__); }
- (NSArray *)mappingTemplateNames { Stop(__func__); }
- (SFAuthorization *)configurationAuthorizationAllowingUserInteraction:(BOOL)allowInteraction error:(NSError * *)error { Stop(__func__); }
- (ODConfiguration *)configurationForNodename:(NSString *)nodename { Stop(__func__); }
- (BOOL)addConfiguration:(ODConfiguration *)configuration authorization:(SFAuthorization *)authorization error:(NSError * *)error { Stop(__func__); }
- (BOOL)deleteConfiguration:(ODConfiguration *)configuration authorization:(SFAuthorization *)authorization error:(NSError * *)error { Stop(__func__); }
- (BOOL)deleteConfigurationWithNodename:(NSString *)nodename authorization:(SFAuthorization *)authorization error:(NSError * *)error { Stop(__func__); }
@end
