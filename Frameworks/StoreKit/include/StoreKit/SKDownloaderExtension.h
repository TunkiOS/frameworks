#pragma once
#include <os/availability.h>
#import <BackgroundAssets/BackgroundAssets.h>

#ifdef __cplusplus
extern "C" {
#endif

/// What the main object of an extension that downloads for the store conforms to.
API_AVAILABLE(ios(26.0), macos(26.0), tvos(26.0), visionos(26.0)) API_UNAVAILABLE(watchos)
@protocol SKDownloaderExtension <BAManagedDownloaderExtension>
@end

#ifdef __cplusplus
}
#endif
