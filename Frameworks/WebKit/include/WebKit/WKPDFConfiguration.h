#pragma once
#include <os/availability.h>
#import <CoreGraphics/CGGeometry.h>
#import <Foundation/Foundation.h>
#import <WebKit/WKFoundation.h>

#ifdef __cplusplus
extern "C" {
#endif

__attribute__((swift_attr("@MainActor"))) __attribute__((visibility("default"))) API_AVAILABLE(macos(10.15.4), ios(13.4))
@interface WKPDFConfiguration : NSObject <NSCopying>
@property (nonatomic) CGRect rect __attribute__((swift_private));
@property (nonatomic) BOOL allowTransparentBackground API_AVAILABLE(ios(17.0), macos(14.0));
@end

#ifdef __cplusplus
}
#endif
