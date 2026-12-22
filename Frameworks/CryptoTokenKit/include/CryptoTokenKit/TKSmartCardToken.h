#pragma once
#include <os/availability.h>
#import <CryptoTokenKit/TKToken.h>
#import <CryptoTokenKit/TKSmartCard.h>

@class TKSmartCardTokenSession;
@class TKSmartCardToken;
@protocol TKSmartCardTokenDriverDelegate;
@class TKSmartCardTokenDriver;

#ifdef __cplusplus
extern "C" {
#endif

API_AVAILABLE(macos(10.12), ios(10.0), tvos(11.0), watchos(4.0))
@interface TKTokenSmartCardPINAuthOperation : TKTokenAuthOperation
@property TKSmartCardPINFormat * _Nonnull PINFormat;
@property (copy, nullable) NSData *APDUTemplate;
@property NSInteger PINByteOffset;
@property (nullable) TKSmartCard *smartCard;
@property (copy, nullable) NSString *PIN;
@end

API_AVAILABLE(macos(10.12), ios(10.0), tvos(11.0), watchos(4.0))
@interface TKSmartCardTokenSession : TKTokenSession
@property (readonly) TKSmartCard * _Nonnull smartCard API_DEPRECATED("No longer supported.", ios(10.0, 26.0), macos(10.12, 26.0), tvos(11.0, 26.0), watchos(4.0, 26.0), visionos(1.0, 26.0));
- (nullable TKSmartCard *)getSmartCardWithError:(NSError * _Nullable * _Nullable)error API_AVAILABLE(macos(26.0), ios(26.0), tvos(26.0), watchos(26.0), visionos(26.0));
@end

API_AVAILABLE(macos(10.12), ios(10.0), tvos(11.0), watchos(4.0))
@interface TKSmartCardToken : TKToken
- (nonnull instancetype)initWithSmartCard:(nonnull TKSmartCard *)smartCard AID:(nullable NSData *)AID instanceID:(nonnull NSString *)instanceID tokenDriver:(nonnull TKSmartCardTokenDriver *)tokenDriver __attribute__((objc_designated_initializer));
@property (readonly, nullable) NSData *AID;
- (nonnull instancetype)initWithTokenDriver:(nonnull TKTokenDriver *)tokenDriver instanceID:(nonnull NSString *)instanceID __attribute__((unavailable));
@end

API_AVAILABLE(macos(10.12), ios(10.0), tvos(11.0), watchos(4.0))
@interface TKSmartCardTokenDriver : TKTokenDriver
@end

@protocol TKSmartCardTokenDriverDelegate <TKTokenDriverDelegate>
- (nullable TKSmartCardToken *)tokenDriver:(nonnull TKSmartCardTokenDriver *)driver createTokenForSmartCard:(nonnull TKSmartCard *)smartCard AID:(nullable NSData *)AID error:(NSError * _Nullable * _Nullable)error;
@end

#ifdef __cplusplus
}
#endif
