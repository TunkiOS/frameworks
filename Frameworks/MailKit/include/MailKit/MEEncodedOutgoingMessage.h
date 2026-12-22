#pragma once
#include <os/availability.h>
#import <MailKit/MEMessageEncoder.h>

#ifdef __cplusplus
extern "C" {
#endif

API_AVAILABLE(macos(12.0)) API_UNAVAILABLE(ios, watchos, macCatalyst, tvos)
@interface MEEncodedOutgoingMessage : NSObject <NSSecureCoding>
- (nonnull instancetype)initWithRawData:(nonnull NSData *)rawData isSigned:(BOOL)isSigned isEncrypted:(BOOL)isEncrypted;
@property (readonly, copy, nonatomic) NSData * _Nonnull rawData;
@property (readonly, assign, nonatomic) BOOL isSigned;
@property (readonly, assign, nonatomic) BOOL isEncrypted;
@end

#ifdef __cplusplus
}
#endif
