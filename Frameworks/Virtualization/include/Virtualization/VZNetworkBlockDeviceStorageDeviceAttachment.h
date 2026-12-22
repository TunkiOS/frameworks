#pragma once
#include <os/availability.h>
#import <Virtualization/VZDiskSynchronizationMode.h>
#import <Virtualization/VZStorageDeviceAttachment.h>

@protocol VZNetworkBlockDeviceStorageDeviceAttachmentDelegate;

#ifdef __cplusplus
extern "C" {
#endif

__attribute__((visibility("default"))) API_AVAILABLE(macos(14.0))
@interface VZNetworkBlockDeviceStorageDeviceAttachment : VZStorageDeviceAttachment
- (nullable instancetype)initWithURL:(nonnull NSURL *)URL timeout:(NSTimeInterval)timeout forcedReadOnly:(BOOL)forcedReadOnly synchronizationMode:(VZDiskSynchronizationMode)synchronizationMode error:(NSError * _Nullable * _Nullable)error __attribute__((objc_designated_initializer)) __attribute__((swift_name("init(url:timeout:isForcedReadOnly:synchronizationMode:)")));
- (nullable instancetype)initWithURL:(nonnull NSURL *)URL error:(NSError * _Nullable * _Nullable)error;
+ (BOOL)validateURL:(nonnull NSURL *)URL error:(NSError * _Nullable * _Nullable)error;
@property (readonly, copy) NSURL * _Nonnull URL;
@property (readonly) NSTimeInterval timeout;
@property (readonly, getter=isForcedReadOnly) BOOL forcedReadOnly __attribute__((swift_name("isForcedReadOnly")));
@property (readonly) VZDiskSynchronizationMode synchronizationMode;
@property (weak, nullable) id<VZNetworkBlockDeviceStorageDeviceAttachmentDelegate> delegate;
@end

__attribute__((visibility("default"))) API_AVAILABLE(macos(14.0))
@protocol VZNetworkBlockDeviceStorageDeviceAttachmentDelegate <NSObject>
@optional
- (void)attachmentWasConnected:(nonnull VZNetworkBlockDeviceStorageDeviceAttachment *)attachment;
- (void)attachment:(nonnull VZNetworkBlockDeviceStorageDeviceAttachment *)attachment didEncounterError:(nonnull NSError *)error;
@end

#ifdef __cplusplus
}
#endif
