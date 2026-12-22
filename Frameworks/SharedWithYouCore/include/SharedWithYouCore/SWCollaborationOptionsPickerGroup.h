#pragma once
#include <os/availability.h>
#include <TargetConditionals.h>
#ifdef __OBJC__

@class SWCollaborationOptionsGroup;
#endif

#ifdef __cplusplus
extern "C" {
#endif

#ifdef __OBJC__

API_AVAILABLE(ios(16.0), macos(13.0)) __attribute__((visibility("default")))
@interface SWCollaborationOptionsPickerGroup : SWCollaborationOptionsGroup
@property (readwrite, nonatomic, strong) NSString * _Nonnull selectedOptionIdentifier;
@end

#endif

#ifdef __cplusplus
}
#endif
