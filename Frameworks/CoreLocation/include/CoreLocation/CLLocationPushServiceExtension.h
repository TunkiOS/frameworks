#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <CoreLocation/CoreLocation.h>

#ifdef __cplusplus
extern "C" {
#endif

/// An extension that answers a server's question.
API_AVAILABLE(ios(15.0)) API_UNAVAILABLE(macCatalyst, macos, tvos, watchos, visionos)
@protocol CLLocationPushServiceExtension <NSObject>
/// A server asks. The block has to be called at the end.
- (void)didReceiveLocationPushPayload:(nonnull NSDictionary<NSString *,id> *)payload completion:(nonnull void (^)(void))completion;
@optional
/// There is hardly any time left.
- (void)serviceExtensionWillTerminate;
@end

#ifdef __cplusplus
}
#endif
