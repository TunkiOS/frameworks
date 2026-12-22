#pragma once
#include <os/availability.h>
#import <MailKit/MEDecodedMessage.h>

@class MEExtensionViewController;
@class MEMessageSigner;

#ifdef __cplusplus
extern "C" {
#endif

API_AVAILABLE(macos(12.0)) API_UNAVAILABLE(ios, macCatalyst, tvos, watchos)
@protocol MEMessageDecoder <NSObject>
- (nullable MEDecodedMessage *)decodedMessageForMessageData:(nonnull NSData *)data;
@end

#ifdef __cplusplus
}
#endif
