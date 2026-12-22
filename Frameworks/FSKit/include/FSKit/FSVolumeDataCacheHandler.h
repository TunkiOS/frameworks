#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <FSKit/FSKitError.h>
#import <FSKit/FSVolume.h>
#import <FSKit/FSVolumeHandlerResult.h>

@class FSItem;
typedef enum FSDataCacheMode FSDataCacheMode API_AVAILABLE(macos(27.0)) API_UNAVAILABLE(ios, visionos, watchos, tvos);

#ifdef __cplusplus
extern "C" {
#endif

enum __attribute__((swift_name("FSVolume.DataCacheMode"))) FSDataCacheMode : NSInteger {
    FSDataCacheModeNone = 0,
    FSDataCacheModeReadWithCache,
    FSDataCacheModeReadWriteWithCache
};
typedef enum FSKernelCacheCoherencyType FSKernelCacheCoherencyType API_AVAILABLE(macos(27.0)) API_UNAVAILABLE(ios, visionos, watchos, tvos);

enum __attribute__((swift_name("FSVolume.KernelCacheCoherencyType"))) FSKernelCacheCoherencyType : NSInteger {
    FSKernelCacheCoherencyTypeNoCache = 0,
    FSKernelCacheCoherencyTypeReadCache,
    FSKernelCacheCoherencyTypeWriteThrough,
    FSKernelCacheCoherencyTypeWriteBack
};
typedef enum FSKernelCacheCoherencyAction FSKernelCacheCoherencyAction API_AVAILABLE(macos(27.0)) API_UNAVAILABLE(ios, visionos, watchos, tvos);

enum __attribute__((swift_name("FSVolume.KernelCacheCoherencyAction"))) FSKernelCacheCoherencyAction : NSInteger {
    FSKernelCacheCoherencyActionPush = 0,
    FSKernelCacheCoherencyActionPushInvalidate,
    FSKernelCacheCoherencyActionInvalidate,
    FSKernelCacheCoherencyActionUpdate,
    FSKernelCacheCoherencyActionRevoke
};

API_AVAILABLE(macos(27.0)) API_UNAVAILABLE(ios, tvos, watchos, visionos)
@protocol FSVolumeDataCacheHandler <NSObject>
@optional
@property (readonly, getter=isDataCacheInhibited) BOOL dataCacheInhibited API_AVAILABLE(macos(27.0)) API_UNAVAILABLE(ios, tvos, watchos, visionos);
@required
- (void)openItem:(nonnull FSItem *)item modes:(FSVolumeOpenModes)modes cacheMode:(FSDataCacheMode)cacheMode context:(nonnull FSContext *)context replyHandler:(nonnull void (^)(FSOpenItemResult * _Nullable __strong, NSError * _Nullable))reply __attribute__((swift_name("open(_:modes:cacheMode:context:replyHandler:)"))) API_AVAILABLE(macos(27.0)) API_UNAVAILABLE(ios, visionos, watchos, tvos);
- (void)closeItem:(nonnull FSItem *)item context:(nonnull FSContext *)context replyHandler:(nonnull void (^)(void))reply __attribute__((swift_name("close(_:context:replyHandler:)"))) API_AVAILABLE(macos(27.0)) API_UNAVAILABLE(ios, visionos, watchos, tvos);
- (void)upgradeItem:(nonnull FSItem *)item cacheMode:(FSDataCacheMode)cacheMode context:(nonnull FSContext *)context replyHandler:(nonnull void (^)(FSUpgradeItemResult * _Nullable __strong, NSError * _Nullable))reply __attribute__((swift_name("upgrade(_:cacheMode:context:replyHandler:)"))) API_AVAILABLE(macos(27.0)) API_UNAVAILABLE(ios, visionos, watchos, tvos);
@end

#ifdef __cplusplus
}
#endif
