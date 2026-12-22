#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <WebKit/WKFoundation.h>

#ifdef __cplusplus
extern "C" {
#endif

__attribute__((swift_attr("@MainActor"))) __attribute__((visibility("default"))) API_AVAILABLE(macos(10.12), ios(18.4), visionos(2.4))
@interface WKOpenPanelParameters : NSObject
@property (readonly, nonatomic) BOOL allowsMultipleSelection;
@property (readonly, nonatomic) BOOL allowsDirectories API_AVAILABLE(ios(18.4), macos(10.13.4), visionos(2.4));
@end

#ifdef __cplusplus
}
#endif
