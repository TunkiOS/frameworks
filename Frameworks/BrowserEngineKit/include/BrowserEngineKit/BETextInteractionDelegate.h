#pragma once
#include <os/availability.h>
#include <BrowserEngineKit/BEMacros.h>
#ifdef __OBJC__

@class BETextInteraction;
#endif

#ifdef __cplusplus
extern "C" {
#endif

#ifdef __OBJC__

__attribute__((visibility("default"))) API_AVAILABLE(ios(17.4)) API_UNAVAILABLE(watchos)
@protocol BETextInteractionDelegate
- (void)systemWillChangeSelectionForInteraction:(nonnull BETextInteraction *)textInteraction;
- (void)systemDidChangeSelectionForInteraction:(nonnull BETextInteraction *)textInteraction;
@end

#endif

#ifdef __cplusplus
}
#endif
