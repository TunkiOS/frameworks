#pragma once
#include <os/availability.h>
#import <AccessoryAccess/AADefines.h>

@class IOUSBHostDevice;

#ifdef __cplusplus
extern "C" {
#endif

__attribute__((visibility("default"))) API_AVAILABLE(macos(27.0))
@interface AAUSBAccessory : NSObject <NSSecureCoding>
+ (nonnull instancetype)new __attribute__((unavailable));
- (nonnull instancetype)init __attribute__((unavailable));
- (nullable instancetype)initWithXPCRepresentation:(nonnull xpc_object_t)xpcRepresentation __attribute__((objc_designated_initializer));
@property (readonly) uint64_t registryID;
@property (readonly) NSData * _Nonnull deviceDescriptorData;
@property (readonly, nullable) NSData *configurationDescriptorData;
- (nonnull xpc_object_t)createXPCRepresentation;
- (void)openWithServiceQueue:(nullable dispatch_queue_t)serviceQueue completionHandler:(nonnull void (^)(IOUSBHostDevice * _Nonnull __strong, NSError * _Nullable))completionHandler __attribute__((swift_name("open(serviceQueue:completionHandler:)")));
- (void)closeWithCompletionHandler:(nonnull void (^)(NSError * _Nullable))completionHandler __attribute__((swift_name("close(completionHandler:)")));
@end

#ifdef __cplusplus
}
#endif
