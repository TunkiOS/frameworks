#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <Matter/MTRDefines.h>

@class MTRCommissionableBrowserResult;
@class MTRDeviceController;

#ifdef __cplusplus
extern "C" {
#endif

__attribute__((visibility("default"))) API_AVAILABLE(ios(17.0), macos(14.0), tvos(17.0), watchos(10.0))
@protocol MTRCommissionableBrowserDelegate <NSObject>
- (void)controller:(nonnull MTRDeviceController *)controller didFindCommissionableDevice:(nonnull MTRCommissionableBrowserResult *)device;
- (void)controller:(nonnull MTRDeviceController *)controller didRemoveCommissionableDevice:(nonnull MTRCommissionableBrowserResult *)device;
@end

#ifdef __cplusplus
}
#endif
