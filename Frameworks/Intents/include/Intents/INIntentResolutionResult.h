#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>

#ifdef __cplusplus
extern "C" {
#endif

/// What an app makes of the intent in a request.
API_AVAILABLE(ios(10.0), macos(11.0), watchos(3.2), tvos(14.0))
@interface INIntentResolutionResult : NSObject
/// Makes one with nothing in it.
- (nonnull instancetype)init __attribute__((unavailable));
/// The user has to say it.
+ (nonnull instancetype)needsValue __attribute__((swift_name("needsValue()")));
/// It doesn't matter.
+ (nonnull instancetype)notRequired __attribute__((swift_name("notRequired()")));
/// It can't be used.
+ (nonnull instancetype)unsupported __attribute__((swift_name("unsupported()")));
@end

#ifdef __cplusplus
}
#endif
