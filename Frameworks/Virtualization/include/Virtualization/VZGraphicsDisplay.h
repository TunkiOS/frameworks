#pragma once
#include <os/availability.h>
#import <Virtualization/VZDefines.h>

@class VZGraphicsDisplayConfiguration;
@protocol VZGraphicsDisplayObserver;

#ifdef __cplusplus
extern "C" {
#endif

__attribute__((visibility("default"))) API_AVAILABLE(macos(14.0))
@interface VZGraphicsDisplay : NSObject
+ (nonnull instancetype)new __attribute__((unavailable));
- (nonnull instancetype)init __attribute__((unavailable));
@property (readonly) CGSize sizeInPixels;
- (BOOL)reconfigureWithSizeInPixels:(CGSize)sizeInPixels error:(NSError * _Nullable * _Nullable)error __attribute__((swift_name("reconfigure(sizeInPixels:)")));
- (BOOL)reconfigureWithConfiguration:(nonnull VZGraphicsDisplayConfiguration *)configuration error:(NSError * _Nullable * _Nullable)error __attribute__((swift_name("reconfigure(configuration:)")));
- (void)addObserver:(nonnull id<VZGraphicsDisplayObserver>)observer __attribute__((swift_name("addObserver(_:)")));
- (void)removeObserver:(nonnull id<VZGraphicsDisplayObserver>)observer __attribute__((swift_name("removeObserver(_:)")));
@end

__attribute__((visibility("default"))) API_AVAILABLE(macos(14.0))
@protocol VZGraphicsDisplayObserver <NSObject>
@optional
- (void)displayDidBeginReconfiguration:(nonnull VZGraphicsDisplay *)display;
- (void)displayDidEndReconfiguration:(nonnull VZGraphicsDisplay *)display;
@end

#ifdef __cplusplus
}
#endif
