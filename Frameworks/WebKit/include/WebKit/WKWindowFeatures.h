#pragma once
#include <os/availability.h>
#import <WebKit/WKFoundation.h>
#import <Foundation/Foundation.h>

#ifdef __cplusplus
extern "C" {
#endif

__attribute__((swift_attr("@MainActor"))) __attribute__((visibility("default"))) API_AVAILABLE(macos(10.10), ios(8.0))
@interface WKWindowFeatures : NSObject
@property (readonly, nonatomic, nullable) NSNumber *menuBarVisibility;
@property (readonly, nonatomic, nullable) NSNumber *statusBarVisibility;
@property (readonly, nonatomic, nullable) NSNumber *toolbarsVisibility;
@property (readonly, nonatomic, nullable) NSNumber *allowsResizing;
@property (readonly, nonatomic, nullable) NSNumber *x;
@property (readonly, nonatomic, nullable) NSNumber *y;
@property (readonly, nonatomic, nullable) NSNumber *width;
@property (readonly, nonatomic, nullable) NSNumber *height;
@end

#ifdef __cplusplus
}
#endif
