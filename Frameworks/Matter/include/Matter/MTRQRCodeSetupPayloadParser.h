#pragma once
#include <os/availability.h>
#import <Matter/MTRDefines.h>

@class MTRSetupPayload;

#ifdef __cplusplus
extern "C" {
#endif

__attribute__((visibility("default"))) __attribute__((swift_attr("@_disfavoredOverload"))) API_DEPRECATED("No longer supported.", ios(16.1, 16.4), macos(13.0, 13.3), watchos(9.1, 9.4), tvos(16.1, 16.4))
@interface MTRQRCodeSetupPayloadParser : NSObject
- (nonnull instancetype)initWithBase38Representation:(nonnull NSString *)base38Representation;
- (MTRSetupPayload * _Nullable)populatePayload:(NSError * _Nullable * _Nullable)error;
@end

#ifdef __cplusplus
}
#endif
