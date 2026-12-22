#pragma once
#include <os/availability.h>
#import <PencilKit/PKTool.h>

#ifdef __cplusplus
extern "C" {
#endif

API_AVAILABLE(ios(13.0), macos(10.15))
@interface PKLassoTool : PKTool
- (nonnull instancetype)init __attribute__((objc_designated_initializer));
@end

#ifdef __cplusplus
}
#endif
