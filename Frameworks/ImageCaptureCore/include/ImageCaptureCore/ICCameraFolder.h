#pragma once
#include <os/availability.h>
#import <ImageCaptureCore/ICCameraItem.h>

#ifdef __cplusplus
extern "C" {
#endif

/// A folder on a camera.
API_AVAILABLE(macos(10.4), ios(13.0))
@interface ICCameraFolder : ICCameraItem
/// What is in it.
@property (readonly, nonatomic, nullable) NSArray<ICCameraItem *> *contents API_AVAILABLE(ios(13.0), macos(10.4));
@end

#ifdef __cplusplus
}
#endif
