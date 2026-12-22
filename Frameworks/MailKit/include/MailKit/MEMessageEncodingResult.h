#pragma once
#include <os/availability.h>
#import <MailKit/MEEncodedOutgoingMessage.h>

#ifdef __cplusplus
extern "C" {
#endif

API_AVAILABLE(macos(12.0)) API_UNAVAILABLE(ios, watchos, macCatalyst, tvos)
@interface MEMessageEncodingResult : NSObject <NSSecureCoding>
@property (readonly, copy, atomic, nullable) MEEncodedOutgoingMessage *encodedMessage;
@property (readonly, copy, atomic, nullable) NSError *signingError;
@property (readonly, copy, atomic, nullable) NSError *encryptionError;
+ (nonnull instancetype)new __attribute__((unavailable));
- (nonnull instancetype)init __attribute__((unavailable));
- (nonnull instancetype)initWithEncodedMessage:(nullable MEEncodedOutgoingMessage *)encodedMessage signingError:(nullable NSError *)signingError encryptionError:(nullable NSError *)encryptionError __attribute__((objc_designated_initializer));
@end

#ifdef __cplusplus
}
#endif
