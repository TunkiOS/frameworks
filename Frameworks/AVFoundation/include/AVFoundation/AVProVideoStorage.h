#pragma once
#include <os/availability.h>
#import <AVFoundation/AVFCapture.h>

/// Why storage for recording can't be changed.
typedef NSString *AVProVideoStorageBusyReason __attribute__((swift_wrapper(enum))) __attribute__((swift_name("AVProVideoStorage.BusyReason"))) API_AVAILABLE(macos(27.0), ios(27.0), macCatalyst(27.0), tvos(27.0)) API_UNAVAILABLE(visionos, watchos);

#ifdef __cplusplus
extern "C" {
#endif

/// Busy with this: adjusting capacity.
extern const AVProVideoStorageBusyReason _Nonnull AVProVideoStorageBusyReasonAdjustingCapacity API_AVAILABLE(macos(27.0), ios(27.0), macCatalyst(27.0), tvos(27.0)) API_UNAVAILABLE(visionos, watchos);
/// Busy with this: replenishing.
extern const AVProVideoStorageBusyReason _Nonnull AVProVideoStorageBusyReasonReplenishing API_AVAILABLE(macos(27.0), ios(27.0), macCatalyst(27.0), tvos(27.0)) API_UNAVAILABLE(visionos, watchos);
/// Busy with this: capturing.
extern const AVProVideoStorageBusyReason _Nonnull AVProVideoStorageBusyReasonCapturing API_AVAILABLE(macos(27.0), ios(27.0), macCatalyst(27.0), tvos(27.0)) API_UNAVAILABLE(visionos, watchos);

API_AVAILABLE(macos(27.0), ios(27.0), macCatalyst(27.0), tvos(27.0)) API_UNAVAILABLE(visionos, watchos)
@interface AVProVideoStorage : NSObject
@property (readonly, class, nullable) AVProVideoStorage *sharedStorage;
@property (readonly, getter=isSupported, class) BOOL supported;
- (void)openSettings;
@property (readonly, nonatomic) NSInteger initialCapacity;
@property (readonly, nonatomic) NSInteger remainingCapacity;
- (void)replenishCapacityWithCompletionHandler:(nullable void (^)(NSInteger, NSError * _Nullable))completionHandler;
@property (readonly, nonatomic) NSSet<AVProVideoStorageBusyReason> * _Nonnull busyReasons;
@end

#ifdef __cplusplus
}
#endif
