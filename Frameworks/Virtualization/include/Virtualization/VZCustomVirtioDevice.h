#pragma once
#include <os/availability.h>
#import <Virtualization/VZDefines.h>

@class VZGuestMemoryMapping;
@class VZNegotiatedVirtioFeatureSet;
@class VZVirtioDeviceSpecificConfiguration;
@class VZVirtioQueue;
@class VZVirtioSharedMemoryRegion;
@protocol VZCustomVirtioDeviceDelegate;

#ifdef __cplusplus
extern "C" {
#endif

__attribute__((visibility("default"))) API_AVAILABLE(macos(27.0))
@interface VZCustomVirtioDevice : NSObject
+ (nonnull instancetype)new __attribute__((unavailable));
- (nonnull instancetype)init __attribute__((unavailable));
@property (weak, nullable) id<VZCustomVirtioDeviceDelegate> delegate;
@property (readonly) dispatch_queue_t _Nonnull deviceQueue;
@property (readonly, nullable) VZNegotiatedVirtioFeatureSet *negotiatedFeatures;
@property (readonly, copy) NSArray<VZVirtioSharedMemoryRegion *> * _Nonnull sharedMemoryRegions;
- (nullable VZGuestMemoryMapping *)guestMemoryMappingAtPhysicalAddress:(uint64_t)physicalAddress length:(size_t)length;
- (nullable VZVirtioQueue *)queueAtIndex:(uint16_t)index;
- (void)requestDeviceReset;
- (void)updateDeviceSpecificConfiguration:(nonnull VZVirtioDeviceSpecificConfiguration *)newConfiguration completionHandler:(nonnull void (^)(NSError * _Nullable))completionHandler;
@end

#ifdef __cplusplus
}
#endif
