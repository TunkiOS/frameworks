#pragma once
#include <os/availability.h>
#include <Accessibility/AXFoundation.h>

#ifdef __cplusplus
extern "C" {
#endif

#ifdef __OBJC__

__attribute__((visibility("default"))) extern const NSAttributedStringKey AXSpeechAttributeSSML API_AVAILABLE(anyappleos(27.0));
#endif

#ifdef __cplusplus
}
#endif
