#pragma once
#include <os/availability.h>
#import <BrowserEngineKit/BELayerHierarchyHandle.h>
#import <BrowserEngineKit/BEMacros.h>
#import <Foundation/Foundation.h>

@class CALayer;

#ifdef __cplusplus
extern "C" {
#endif

API_AVAILABLE(ios(17.4)) API_UNAVAILABLE(macos, watchos, tvos, visionos) __attribute__((visibility("default"))) __attribute__((objc_subclassing_restricted)) __attribute__((swift_attr("@MainActor"))) __attribute__((swift_name("LayerHierarchy")))
@interface BELayerHierarchy : NSObject
- (nonnull instancetype)init __attribute__((unavailable));
+ (nonnull instancetype)new __attribute__((unavailable));
+ (nullable BELayerHierarchy *)layerHierarchyWithError:(NSError * _Nullable * _Nullable)error __attribute__((swift_name("init()")));
@property (readonly, nonatomic, strong) BELayerHierarchyHandle *handle NS_SWIFT_NAME(handle) __attribute__((swift_name("handle")));
@property (nonatomic, strong, nullable) CALayer *layer __attribute__((swift_name("layer")));
- (void)invalidate __attribute__((swift_name("invalidate()")));
@end

#ifdef __cplusplus
}
#endif
