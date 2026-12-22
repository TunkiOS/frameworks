#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <CoreLocation/CoreLocation.h>

#ifdef __cplusplus
extern "C" {
#endif

API_AVAILABLE(ios(15.0)) API_UNAVAILABLE(macCatalyst, macos, tvos, watchos, visionos)
@protocol CLLocationPushServiceExtension <NSObject>
- (void)didReceiveLocationPushPayload:(nonnull NSDictionary<NSString *,id> *)payload completion:(nonnull void (^)(void))completion;
@optional
- (void)serviceExtensionWillTerminate;
@end

#ifdef __cplusplus
}
#endif
