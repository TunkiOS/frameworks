#pragma once
#include <os/availability.h>
#import <Virtualization/VZDefines.h>

@class VZAudioDeviceConfiguration;
@class VZBootLoader;
@class VZConsoleDeviceConfiguration;
@class VZCustomVirtioDeviceConfiguration;
@class VZDirectorySharingDeviceConfiguration;
@class VZEntropyDeviceConfiguration;
@class VZGraphicsDeviceConfiguration;
@class VZKeyboardConfiguration;
@class VZMemoryBalloonDeviceConfiguration;
@class VZNetworkDeviceConfiguration;
@class VZPlatformConfiguration;
@class VZPointingDeviceConfiguration;
@class VZSerialPortConfiguration;
@class VZSocketDeviceConfiguration;
@class VZStorageDeviceConfiguration;
@class VZUSBControllerConfiguration;

#ifdef __cplusplus
extern "C" {
#endif

__attribute__((visibility("default"))) API_AVAILABLE(macos(11.0))
@interface VZVirtualMachineConfiguration : NSObject <NSCopying>
@property (strong, nullable) VZBootLoader *bootLoader;
@property (readwrite) uint64_t memorySize;
@property (readwrite) NSUInteger CPUCount;
@property (strong) VZPlatformConfiguration *platform API_AVAILABLE(macos(12.0));
@property (readwrite, copy) NSArray<VZAudioDeviceConfiguration *> *audioDevices API_AVAILABLE(macos(12.0));
@property (readwrite, copy) NSArray<VZConsoleDeviceConfiguration *> *consoleDevices API_AVAILABLE(macos(13.0));
@property (readwrite, copy) NSArray<VZCustomVirtioDeviceConfiguration *> *customVirtioDevices API_AVAILABLE(macos(27.0));
@property (readwrite, copy) NSArray<VZDirectorySharingDeviceConfiguration *> *directorySharingDevices API_AVAILABLE(macos(12.0));
@property (readwrite, copy) NSArray<VZEntropyDeviceConfiguration *> * _Nonnull entropyDevices;
@property (readwrite, copy) NSArray<VZMemoryBalloonDeviceConfiguration *> * _Nonnull memoryBalloonDevices;
@property (readwrite, copy) NSArray<VZNetworkDeviceConfiguration *> * _Nonnull networkDevices;
@property (readwrite, copy) NSArray<VZSerialPortConfiguration *> * _Nonnull serialPorts;
@property (readwrite, copy) NSArray<VZSocketDeviceConfiguration *> * _Nonnull socketDevices;
@property (readwrite, copy) NSArray<VZStorageDeviceConfiguration *> * _Nonnull storageDevices;
@property (copy) NSArray<VZKeyboardConfiguration *> *keyboards API_AVAILABLE(macos(12.0));
@property (copy) NSArray<VZPointingDeviceConfiguration *> *pointingDevices API_AVAILABLE(macos(12.0));
@property (copy) NSArray<VZGraphicsDeviceConfiguration *> *graphicsDevices API_AVAILABLE(macos(12.0));
@property (readwrite, copy) NSArray<VZUSBControllerConfiguration *> *usbControllers API_AVAILABLE(macos(15.0));
@property (copy, nullable) NSString *label API_AVAILABLE(macos(27.0));
@end

#ifndef __x86_64__

@interface VZVirtualMachineConfiguration(VZVirtualMachineConfigurationValidation)
- (BOOL)validateWithError:(NSError * _Nullable * _Nullable)error;
- (BOOL)validateSaveRestoreSupportWithError:(NSError * _Nullable * _Nullable)error API_AVAILABLE(macos(14.0));
@property (readonly, class) uint64_t minimumAllowedMemorySize;
@property (readonly, class) uint64_t maximumAllowedMemorySize;
@property (readonly, class) NSUInteger minimumAllowedCPUCount;
@property (readonly, class) NSUInteger maximumAllowedCPUCount;
@end

#else

@interface VZVirtualMachineConfiguration(VZVirtualMachineConfigurationValidation)
- (BOOL)validateWithError:(NSError * _Nullable * _Nullable)error;
@property (readonly, class) uint64_t minimumAllowedMemorySize;
@property (readonly, class) uint64_t maximumAllowedMemorySize;
@property (readonly, class) NSUInteger minimumAllowedCPUCount;
@property (readonly, class) NSUInteger maximumAllowedCPUCount;
@end

#endif

#ifdef __cplusplus
}
#endif
