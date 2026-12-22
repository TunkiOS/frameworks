#pragma once
#include <os/availability.h>
#import <Virtualization/VZDefines.h>

@class VZCustomVirtioDevice;
@class VZCustomVirtioDeviceProvider;
@class VZVirtioDeviceSpecificConfiguration;
@class VZVirtioFeatureSet;
@class VZVirtioSharedMemoryRegionConfiguration;
@protocol VZCustomVirtioDeviceConfigurationDelegate;

#ifdef __cplusplus
extern "C" {
#endif

__attribute__((visibility("default"))) API_AVAILABLE(macos(27.0))
@interface VZCustomVirtioDeviceConfiguration : NSObject <NSCopying>
@property (readwrite) uint16_t deviceID;
@property (readwrite) uint8_t PCIClassID;
@property (readwrite) uint8_t PCISubclassID;
@property (readwrite) uint16_t virtioQueueCount;
@property (readonly, strong) VZVirtioFeatureSet * _Nonnull mandatoryFeatures;
@property (readonly, strong) VZVirtioFeatureSet * _Nonnull optionalFeatures;
@property (strong, nullable) VZVirtioDeviceSpecificConfiguration *deviceSpecificConfiguration;
@property (readwrite, strong, nullable) VZCustomVirtioDeviceProvider *provider;
@property (readonly, class) NSUInteger maximumAllowedSharedMemoryRegionCount;
@property (readwrite, copy) NSArray<VZVirtioSharedMemoryRegionConfiguration *> * _Nonnull sharedMemoryRegions;
@property (readwrite) BOOL supportsSaveRestore;
@end

#ifdef __cplusplus
}
#endif
