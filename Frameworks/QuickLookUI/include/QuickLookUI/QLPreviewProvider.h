#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>

#ifdef __cplusplus
extern "C" {
#endif

/// The main object of a preview extension that answers with data instead of a view.
API_AVAILABLE(ios(15.0), macos(12.0)) API_UNAVAILABLE(watchos, tvos) __attribute__((visibility("default")))
@interface QLPreviewProvider : NSObject <NSExtensionRequestHandling>
@end

#ifdef __cplusplus
}
#endif
