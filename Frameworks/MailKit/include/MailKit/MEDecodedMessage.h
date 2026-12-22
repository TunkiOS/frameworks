#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>

@class MEDecodedMessageBanner;
@class MEMessageSecurityInformation;

#ifdef __cplusplus
extern "C" {
#endif

API_AVAILABLE(macos(12.0)) API_UNAVAILABLE(ios, watchos, macCatalyst, tvos)
@interface MEDecodedMessage : NSObject <NSSecureCoding>
@property (readonly, copy, nonatomic, nullable) NSData *rawData;
@property (readonly, nonatomic, strong) MEMessageSecurityInformation * _Nonnull securityInformation;
@property (readonly, nonatomic, nullable) NSData *context;
@property (readonly, nonatomic, nullable) MEDecodedMessageBanner *banner;
+ (nonnull instancetype)new __attribute__((unavailable));
- (nonnull instancetype)init __attribute__((unavailable));
- (nonnull instancetype)initWithData:(nullable NSData *)rawData securityInformation:(nonnull MEMessageSecurityInformation *)securityInformation context:(nullable NSData *)context;
- (nonnull instancetype)initWithData:(nullable NSData *)rawData securityInformation:(nonnull MEMessageSecurityInformation *)securityInformation context:(nullable NSData *)context banner:(nullable MEDecodedMessageBanner *)banner;
@end

#ifdef __cplusplus
}
#endif
