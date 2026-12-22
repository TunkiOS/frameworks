#pragma once
#include <os/availability.h>
#import <Virtualization/VZStorageDeviceAttachment.h>

#ifdef __cplusplus
extern "C" {
#endif

enum __attribute__((enum_extensibility(open))) VZDiskImageCachingMode : NSInteger;
typedef enum VZDiskImageCachingMode VZDiskImageCachingMode;

enum API_AVAILABLE(macos(12.0)) VZDiskImageCachingMode : NSInteger {
    VZDiskImageCachingModeAutomatic = 0,
    VZDiskImageCachingModeUncached = 1,
    VZDiskImageCachingModeCached = 2
};
enum __attribute__((enum_extensibility(open))) VZDiskImageSynchronizationMode : NSInteger;
typedef enum VZDiskImageSynchronizationMode VZDiskImageSynchronizationMode;

enum API_AVAILABLE(macos(12.0)) VZDiskImageSynchronizationMode : NSInteger {
    VZDiskImageSynchronizationModeFull = 1,
    VZDiskImageSynchronizationModeFsync,
    VZDiskImageSynchronizationModeNone
};

__attribute__((visibility("default"))) API_AVAILABLE(macos(11.0))
@interface VZDiskImageStorageDeviceAttachment : VZStorageDeviceAttachment
- (nullable instancetype)initWithURL:(nonnull NSURL *)url readOnly:(BOOL)readOnly error:(NSError * _Nullable * _Nullable)error __attribute__((objc_designated_initializer));
- (nullable instancetype)initWithURL:(nonnull NSURL *)url readOnly:(BOOL)readOnly cachingMode:(VZDiskImageCachingMode)cachingMode synchronizationMode:(VZDiskImageSynchronizationMode)synchronizationMode error:(NSError * _Nullable * _Nullable)error __attribute__((objc_designated_initializer)) API_AVAILABLE(macos(12.0));
@property (readonly, copy) NSURL * _Nonnull URL;
@property (readonly, getter=isReadOnly) BOOL readOnly;
@property (readonly) VZDiskImageCachingMode cachingMode API_AVAILABLE(macos(12.0));
@property (readonly) VZDiskImageSynchronizationMode synchronizationMode API_AVAILABLE(macos(12.0));
@end

#ifdef __cplusplus
}
#endif
