#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>

#ifdef __cplusplus
extern "C" {
#endif

API_AVAILABLE(ios(10.0), macos(11.0), watchos(3.2), tvos(14.0))
@interface INIntentResolutionResult : NSObject
- (nonnull instancetype)init __attribute__((unavailable));
+ (nonnull instancetype)needsValue __attribute__((swift_name("needsValue()")));
+ (nonnull instancetype)notRequired __attribute__((swift_name("notRequired()")));
+ (nonnull instancetype)unsupported __attribute__((swift_name("unsupported()")));
@end

#ifdef __cplusplus
}
#endif
