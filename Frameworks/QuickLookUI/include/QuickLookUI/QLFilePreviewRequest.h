#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>

#ifdef __cplusplus
extern "C" {
#endif

/// What a preview extension is asked for.
API_AVAILABLE(ios(15.0), macos(12.0)) API_UNAVAILABLE(watchos, tvos) __attribute__((visibility("default")))
@interface QLFilePreviewRequest : NSObject
/// The file to show.
@property (readonly) NSURL * _Nonnull fileURL;
@end

#ifdef __cplusplus
}
#endif
