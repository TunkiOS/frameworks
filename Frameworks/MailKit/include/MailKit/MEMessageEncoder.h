#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>

@class MEComposeContext;
@class MEMessage;
@class MEMessageEncodingResult;
@class MEOutgoingMessageEncodingStatus;

#ifdef __cplusplus
extern "C" {
#endif

API_AVAILABLE(macos(12.0)) API_UNAVAILABLE(ios, macCatalyst, tvos, watchos)
@protocol MEMessageEncoder <NSObject>
- (void)getEncodingStatusForMessage:(nonnull MEMessage *)message composeContext:(nonnull MEComposeContext *)composeContext completionHandler:(nonnull void (^)(MEOutgoingMessageEncodingStatus * _Nonnull))completionHandler;
- (void)encodeMessage:(nonnull MEMessage *)message composeContext:(nonnull MEComposeContext *)composeContext completionHandler:(nonnull void (^)(MEMessageEncodingResult * _Nonnull))completionHandler;
@end

#ifdef __cplusplus
}
#endif
