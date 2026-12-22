// Placeholder bodies for what CryptoTokenKit declares and this repository has not written yet.
// Written by Scripts/scaffold-framework.py.
#import <CryptoTokenKit/CryptoTokenKit.h>

// The frameworks the headers build on.
__asm__(".linker_option \"-framework\", \"Foundation\"");
__asm__(".linker_option \"-framework\", \"Security\"");

#include <stdio.h>
#include <stdlib.h>

__attribute__((noreturn, unused)) static void Stop(const char *name) {
    fprintf(stderr, "CryptoTokenKit: %s is not implemented\n", name);
    abort();
}


@implementation TKBERTLVRecord
+ (nonnull NSData *)dataForTag:(TKTLVTag)tag { Stop(__func__); }
- (nonnull instancetype)initWithTag:(TKTLVTag)tag value:(nonnull NSData *)value { Stop(__func__); }
- (nonnull instancetype)initWithTag:(TKTLVTag)tag records:(nonnull NSArray<TKTLVRecord *> *)records { Stop(__func__); }
@end

@implementation TKCompactTLVRecord
- (nonnull instancetype)initWithTag:(UInt8)tag value:(nonnull NSData *)value { Stop(__func__); }
@end

@implementation TKSimpleTLVRecord
- (nonnull instancetype)initWithTag:(UInt8)tag value:(nonnull NSData *)value { Stop(__func__); }
@end

@implementation TKSmartCard
- (TKSmartCardSlot *)slot { Stop(__func__); }
- (BOOL)valid { Stop(__func__); }
- (TKSmartCardProtocol)allowedProtocols { Stop(__func__); }
- (void)setAllowedProtocols:(TKSmartCardProtocol)value { Stop(__func__); }
- (TKSmartCardProtocol)currentProtocol { Stop(__func__); }
- (BOOL)sensitive { Stop(__func__); }
- (void)setSensitive:(BOOL)value { Stop(__func__); }
- (id)context { Stop(__func__); }
- (void)setContext:(id)value { Stop(__func__); }
- (void)beginSessionWithReply:(nonnull void (^)(BOOL, NSError * _Nullable))reply { Stop(__func__); }
- (void)transmitRequest:(nonnull NSData *)request reply:(nonnull void (^)(NSData * _Nullable __strong, NSError * _Nullable))reply { Stop(__func__); }
- (void)endSession { Stop(__func__); }
- (nullable TKSmartCardUserInteractionForSecurePINVerification *)userInteractionForSecurePINVerificationWithPINFormat:(nonnull TKSmartCardPINFormat *)PINFormat APDU:(nonnull NSData *)APDU PINByteOffset:(NSInteger)PINByteOffset { Stop(__func__); }
- (nullable TKSmartCardUserInteractionForSecurePINChange *)userInteractionForSecurePINChangeWithPINFormat:(nonnull TKSmartCardPINFormat *)PINFormat APDU:(nonnull NSData *)APDU currentPINByteOffset:(NSInteger)currentPINByteOffset newPINByteOffset:(NSInteger)newPINByteOffset { Stop(__func__); }
- (UInt8)cla { Stop(__func__); }
- (void)setCla:(UInt8)value { Stop(__func__); }
- (BOOL)useExtendedLength { Stop(__func__); }
- (void)setUseExtendedLength:(BOOL)value { Stop(__func__); }
- (BOOL)useCommandChaining { Stop(__func__); }
- (void)setUseCommandChaining:(BOOL)value { Stop(__func__); }
- (void)sendIns:(UInt8)ins p1:(UInt8)p1 p2:(UInt8)p2 data:(nullable NSData *)requestData le:(nullable NSNumber *)le reply:(nonnull void (^)(NSData * _Nullable __strong, UInt16, NSError * _Nullable))reply { Stop(__func__); }
- (BOOL)inSessionWithError:(NSError * _Nullable * _Nullable)error executeBlock:(nonnull BOOL (^)(NSError * _Nullable * _Nullable))block { Stop(__func__); }
- (nullable NSData *)sendIns:(UInt8)ins p1:(UInt8)p1 p2:(UInt8)p2 data:(nullable NSData *)requestData le:(nullable NSNumber *)le sw:(nonnull UInt16 *)sw error:(NSError * _Nullable * _Nullable)error { Stop(__func__); }
@end

@implementation TKSmartCardATR
- (nullable instancetype)initWithBytes:(nonnull NSData *)bytes { Stop(__func__); }
- (nullable instancetype)initWithSource:(nonnull int (^)(void))source { Stop(__func__); }
- (NSData *)bytes { Stop(__func__); }
- (NSArray<NSNumber *> *)protocols { Stop(__func__); }
- (nullable TKSmartCardATRInterfaceGroup *)interfaceGroupAtIndex:(NSInteger)index { Stop(__func__); }
- (nullable TKSmartCardATRInterfaceGroup *)interfaceGroupForProtocol:(TKSmartCardProtocol)protocol { Stop(__func__); }
- (NSData *)historicalBytes { Stop(__func__); }
- (NSArray<TKCompactTLVRecord *> *)historicalRecords { Stop(__func__); }
@end

@implementation TKSmartCardATRInterfaceGroup
- (NSNumber *)TA { Stop(__func__); }
- (NSNumber *)TB { Stop(__func__); }
- (NSNumber *)TC { Stop(__func__); }
- (NSNumber *)protocol { Stop(__func__); }
@end

@implementation TKSmartCardPINFormat
- (TKSmartCardPINCharset)charset { Stop(__func__); }
- (void)setCharset:(TKSmartCardPINCharset)value { Stop(__func__); }
- (TKSmartCardPINEncoding)encoding { Stop(__func__); }
- (void)setEncoding:(TKSmartCardPINEncoding)value { Stop(__func__); }
- (NSInteger)minPINLength { Stop(__func__); }
- (void)setMinPINLength:(NSInteger)value { Stop(__func__); }
- (NSInteger)maxPINLength { Stop(__func__); }
- (void)setMaxPINLength:(NSInteger)value { Stop(__func__); }
- (NSInteger)PINBlockByteLength { Stop(__func__); }
- (void)setPINBlockByteLength:(NSInteger)value { Stop(__func__); }
- (TKSmartCardPINJustification)PINJustification { Stop(__func__); }
- (void)setPINJustification:(TKSmartCardPINJustification)value { Stop(__func__); }
- (NSInteger)PINBitOffset { Stop(__func__); }
- (void)setPINBitOffset:(NSInteger)value { Stop(__func__); }
- (NSInteger)PINLengthBitOffset { Stop(__func__); }
- (void)setPINLengthBitOffset:(NSInteger)value { Stop(__func__); }
- (NSInteger)PINLengthBitSize { Stop(__func__); }
- (void)setPINLengthBitSize:(NSInteger)value { Stop(__func__); }
@end

@implementation TKSmartCardSlot
- (TKSmartCardSlotState)state { Stop(__func__); }
- (TKSmartCardATR *)ATR { Stop(__func__); }
- (NSString *)name { Stop(__func__); }
- (NSInteger)maxInputLength { Stop(__func__); }
- (NSInteger)maxOutputLength { Stop(__func__); }
- (nullable TKSmartCard *)makeSmartCard { Stop(__func__); }
@end

@implementation TKSmartCardSlotManager
+ (TKSmartCardSlotManager *)defaultManager { Stop(__func__); }
- (NSArray<NSString *> *)slotNames { Stop(__func__); }
- (void)getSlotWithName:(nonnull NSString *)name reply:(nonnull void (^)(TKSmartCardSlot * _Nullable))reply { Stop(__func__); }
- (nullable TKSmartCardSlot *)slotNamed:(nonnull NSString *)name { Stop(__func__); }
@end

@implementation TKSmartCardToken
- (nonnull instancetype)initWithSmartCard:(nonnull TKSmartCard *)smartCard AID:(nullable NSData *)AID instanceID:(nonnull NSString *)instanceID tokenDriver:(nonnull TKSmartCardTokenDriver *)tokenDriver { Stop(__func__); }
- (NSData *)AID { Stop(__func__); }
@end

@implementation TKSmartCardTokenDriver
@end

@implementation TKSmartCardTokenSession
- (TKSmartCard *)smartCard { Stop(__func__); }
- (nullable TKSmartCard *)getSmartCardWithError:(NSError * _Nullable * _Nullable)error { Stop(__func__); }
@end

@implementation TKSmartCardUserInteraction
- (id<TKSmartCardUserInteractionDelegate>)delegate { Stop(__func__); }
- (void)setDelegate:(id<TKSmartCardUserInteractionDelegate>)value { Stop(__func__); }
- (NSTimeInterval)initialTimeout { Stop(__func__); }
- (void)setInitialTimeout:(NSTimeInterval)value { Stop(__func__); }
- (NSTimeInterval)interactionTimeout { Stop(__func__); }
- (void)setInteractionTimeout:(NSTimeInterval)value { Stop(__func__); }
- (void)runWithReply:(nonnull void (^)(BOOL, NSError * _Nullable))reply { Stop(__func__); }
- (BOOL)cancel { Stop(__func__); }
@end

@implementation TKSmartCardUserInteractionForPINOperation
- (TKSmartCardPINCompletion)PINCompletion { Stop(__func__); }
- (void)setPINCompletion:(TKSmartCardPINCompletion)value { Stop(__func__); }
- (NSArray<NSNumber *> *)PINMessageIndices { Stop(__func__); }
- (void)setPINMessageIndices:(NSArray<NSNumber *> *)value { Stop(__func__); }
- (NSLocale *)locale { Stop(__func__); }
- (void)setLocale:(NSLocale *)value { Stop(__func__); }
- (UInt16)resultSW { Stop(__func__); }
- (void)setResultSW:(UInt16)value { Stop(__func__); }
- (NSData *)resultData { Stop(__func__); }
- (void)setResultData:(NSData *)value { Stop(__func__); }
@end

@implementation TKSmartCardUserInteractionForSecurePINChange
- (TKSmartCardPINConfirmation)PINConfirmation { Stop(__func__); }
- (void)setPINConfirmation:(TKSmartCardPINConfirmation)value { Stop(__func__); }
@end

@implementation TKSmartCardUserInteractionForSecurePINVerification
@end

@implementation TKTLVRecord
- (TKTLVTag)tag { Stop(__func__); }
- (NSData *)value { Stop(__func__); }
- (NSData *)data { Stop(__func__); }
+ (nullable instancetype)recordFromData:(nonnull NSData *)data { Stop(__func__); }
+ (nullable NSArray<TKTLVRecord *> *)sequenceOfRecordsFromData:(nonnull NSData *)data { Stop(__func__); }
@end

@implementation TKToken
- (nonnull instancetype)initWithTokenDriver:(nonnull TKTokenDriver *)tokenDriver instanceID:(nonnull TKTokenInstanceID)instanceID { Stop(__func__); }
- (TKTokenDriver *)tokenDriver { Stop(__func__); }
- (id<TKTokenDelegate>)delegate { Stop(__func__); }
- (void)setDelegate:(id<TKTokenDelegate>)value { Stop(__func__); }
- (TKTokenConfiguration *)configuration { Stop(__func__); }
- (TKTokenKeychainContents *)keychainContents { Stop(__func__); }
@end

@implementation TKTokenAuthOperation
- (BOOL)finishWithError:(NSError * _Nullable * _Nullable)error { Stop(__func__); }
- (void)encodeWithCoder:(nonnull NSCoder *)coder { Stop(__func__); }
- (nullable instancetype)initWithCoder:(nonnull NSCoder *)coder { Stop(__func__); }
+ (BOOL)supportsSecureCoding { Stop(__func__); }
@end

@implementation TKTokenConfiguration
- (TKTokenInstanceID)instanceID { Stop(__func__); }
- (NSData *)configurationData { Stop(__func__); }
- (void)setConfigurationData:(NSData *)value { Stop(__func__); }
- (NSArray<__kindof TKTokenKeychainItem *> *)keychainItems { Stop(__func__); }
- (void)setKeychainItems:(NSArray<__kindof TKTokenKeychainItem *> *)value { Stop(__func__); }
- (nullable TKTokenKeychainKey *)keyForObjectID:(nonnull TKTokenObjectID)objectID error:(NSError * _Nullable * _Nullable)error { Stop(__func__); }
- (nullable TKTokenKeychainCertificate *)certificateForObjectID:(nonnull TKTokenObjectID)objectID error:(NSError * _Nullable * _Nullable)error { Stop(__func__); }
@end

@implementation TKTokenDriver
- (id<TKTokenDriverDelegate>)delegate { Stop(__func__); }
- (void)setDelegate:(id<TKTokenDriverDelegate>)value { Stop(__func__); }
@end

@implementation TKTokenDriverConfiguration
+ (NSDictionary<TKTokenDriverClassID,TKTokenDriverConfiguration *> *)driverConfigurations { Stop(__func__); }
- (TKTokenDriverClassID)classID { Stop(__func__); }
- (NSDictionary<TKTokenInstanceID,TKTokenConfiguration *> *)tokenConfigurations { Stop(__func__); }
- (nonnull TKTokenConfiguration *)addTokenConfigurationForTokenInstanceID:(nonnull TKTokenInstanceID)instanceID { Stop(__func__); }
- (void)removeTokenConfigurationForTokenInstanceID:(nonnull TKTokenInstanceID)instanceID { Stop(__func__); }
@end

@implementation TKTokenKeyAlgorithm
- (BOOL)isAlgorithm:(nonnull SecKeyAlgorithm)algorithm { Stop(__func__); }
- (BOOL)supportsAlgorithm:(nonnull SecKeyAlgorithm)algorithm { Stop(__func__); }
@end

@implementation TKTokenKeyExchangeParameters
- (NSInteger)requestedSize { Stop(__func__); }
- (NSData *)sharedInfo { Stop(__func__); }
@end

@implementation TKTokenKeychainCertificate
- (nullable instancetype)initWithCertificate:(nonnull SecCertificateRef)certificateRef objectID:(nonnull TKTokenObjectID)objectID { Stop(__func__); }
- (NSData *)data { Stop(__func__); }
@end

@implementation TKTokenKeychainContents
- (void)fillWithItems:(nonnull NSArray<TKTokenKeychainItem *> *)items { Stop(__func__); }
- (NSArray<TKTokenKeychainItem *> *)items { Stop(__func__); }
- (nullable TKTokenKeychainKey *)keyForObjectID:(nonnull TKTokenObjectID)objectID error:(NSError * _Nullable * _Nullable)error { Stop(__func__); }
- (nullable TKTokenKeychainCertificate *)certificateForObjectID:(nonnull TKTokenObjectID)objectID error:(NSError * _Nullable * _Nullable)error { Stop(__func__); }
@end

@implementation TKTokenKeychainItem
- (nonnull instancetype)initWithObjectID:(nonnull TKTokenObjectID)objectID { Stop(__func__); }
- (TKTokenObjectID)objectID { Stop(__func__); }
- (NSString *)label { Stop(__func__); }
- (void)setLabel:(NSString *)value { Stop(__func__); }
- (NSDictionary<NSNumber *,TKTokenOperationConstraint> *)constraints { Stop(__func__); }
- (void)setConstraints:(NSDictionary<NSNumber *,TKTokenOperationConstraint> *)value { Stop(__func__); }
@end

@implementation TKTokenKeychainKey
- (nullable instancetype)initWithCertificate:(nullable SecCertificateRef)certificateRef objectID:(nonnull TKTokenObjectID)objectID { Stop(__func__); }
- (NSString *)keyType { Stop(__func__); }
- (void)setKeyType:(NSString *)value { Stop(__func__); }
- (NSData *)applicationTag { Stop(__func__); }
- (void)setApplicationTag:(NSData *)value { Stop(__func__); }
- (NSInteger)keySizeInBits { Stop(__func__); }
- (void)setKeySizeInBits:(NSInteger)value { Stop(__func__); }
- (NSData *)publicKeyData { Stop(__func__); }
- (void)setPublicKeyData:(NSData *)value { Stop(__func__); }
- (NSData *)publicKeyHash { Stop(__func__); }
- (void)setPublicKeyHash:(NSData *)value { Stop(__func__); }
- (BOOL)canDecrypt { Stop(__func__); }
- (void)setCanDecrypt:(BOOL)value { Stop(__func__); }
- (BOOL)canSign { Stop(__func__); }
- (void)setCanSign:(BOOL)value { Stop(__func__); }
- (BOOL)canPerformKeyExchange { Stop(__func__); }
- (void)setCanPerformKeyExchange:(BOOL)value { Stop(__func__); }
- (BOOL)isSuitableForLogin { Stop(__func__); }
- (void)setSuitableForLogin:(BOOL)value { Stop(__func__); }
@end

@implementation TKTokenPasswordAuthOperation
- (NSString *)password { Stop(__func__); }
- (void)setPassword:(NSString *)value { Stop(__func__); }
@end

@implementation TKTokenSession
- (nonnull instancetype)initWithToken:(nonnull TKToken *)token { Stop(__func__); }
- (TKToken *)token { Stop(__func__); }
- (id<TKTokenSessionDelegate>)delegate { Stop(__func__); }
- (void)setDelegate:(id<TKTokenSessionDelegate>)value { Stop(__func__); }
@end

@implementation TKTokenSmartCardPINAuthOperation
- (TKSmartCardPINFormat *)PINFormat { Stop(__func__); }
- (void)setPINFormat:(TKSmartCardPINFormat *)value { Stop(__func__); }
- (NSData *)APDUTemplate { Stop(__func__); }
- (void)setAPDUTemplate:(NSData *)value { Stop(__func__); }
- (NSInteger)PINByteOffset { Stop(__func__); }
- (void)setPINByteOffset:(NSInteger)value { Stop(__func__); }
- (TKSmartCard *)smartCard { Stop(__func__); }
- (void)setSmartCard:(TKSmartCard *)value { Stop(__func__); }
- (NSString *)PIN { Stop(__func__); }
- (void)setPIN:(NSString *)value { Stop(__func__); }
@end

@implementation TKTokenWatcher
- (NSArray<NSString *> *)tokenIDs { Stop(__func__); }
- (nonnull instancetype)init { Stop(__func__); }
- (nonnull instancetype)initWithInsertionHandler:(nonnull void (^)(NSString * _Nonnull))insertionHandler { Stop(__func__); }
- (void)setInsertionHandler:(nonnull void (^)(NSString * _Nonnull))insertionHandler { Stop(__func__); }
- (void)addRemovalHandler:(nonnull void (^)(NSString * _Nonnull))removalHandler forTokenID:(nonnull NSString *)tokenID { Stop(__func__); }
- (nullable TKTokenWatcherTokenInfo *)tokenInfoForTokenID:(nonnull NSString *)tokenID { Stop(__func__); }
@end

@implementation TKTokenWatcherTokenInfo
- (NSString *)tokenID { Stop(__func__); }
- (NSString *)slotName { Stop(__func__); }
- (NSString *)driverName { Stop(__func__); }
@end
