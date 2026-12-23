#pragma once
#include <os/availability.h>
#import <CoreSpotlight/CSSearchableIndex.h>
#import <Foundation/Foundation.h>

#ifdef __cplusplus
extern "C" {
#endif

/// The main object of an extension that gives the index its items again while the program isn't running.
__attribute__((visibility("default"))) API_AVAILABLE(macos(10.11), ios(9.0), visionos(1.0)) API_UNAVAILABLE(tvos, watchos)
@interface CSIndexExtensionRequestHandler : NSObject <NSExtensionRequestHandling, CSSearchableIndexDelegate>
@end

#ifdef __cplusplus
}
#endif
