#pragma once
#include <os/availability.h>
#import <WebKit/WKFoundation.h>
#import <CoreGraphics/CGGeometry.h>
#import <Foundation/Foundation.h>

#ifdef __cplusplus
extern "C" {
#endif

__attribute__((swift_attr("@MainActor"))) __attribute__((visibility("default"))) API_AVAILABLE(macos(10.13), ios(11.0))
@interface WKSnapshotConfiguration : NSObject <NSCopying>
@property (nonatomic) CGRect rect;
@property (copy, nonatomic, nullable) NSNumber *snapshotWidth;
@property (nonatomic) BOOL afterScreenUpdates API_AVAILABLE(ios(13.0), macos(10.15));
@end

#ifdef __cplusplus
}
#endif
