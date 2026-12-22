#pragma once
#include <os/availability.h>
#include <Accessibility/AXFoundation.h>
#ifdef __OBJC__

typedef NSString *const AXTechnology __attribute__((swift_wrapper(enum))) __attribute__((swift_name("AccessibilityTechnology")));
#else
typedef int *const AXTechnology __attribute__((swift_wrapper(enum))) __attribute__((swift_name("AccessibilityTechnology")));
#endif

#ifdef __cplusplus
extern "C" {
#endif

#ifdef __OBJC__
__attribute__((visibility("default"))) extern AXTechnology AXTechnologyVoiceOver API_AVAILABLE(ios(18.0), macos(15.0), tvos(18.0), watchos(11.0), visionos(2.0));
#else
__attribute__((visibility("default"))) extern const AXTechnology AXTechnologyVoiceOver API_AVAILABLE(ios(18.0), macos(15.0), tvos(18.0), watchos(11.0), visionos(2.0));
#endif
#ifdef __OBJC__
__attribute__((visibility("default"))) extern AXTechnology AXTechnologySwitchControl API_AVAILABLE(ios(18.0), macos(15.0), tvos(18.0), watchos(11.0), visionos(2.0));
#else
__attribute__((visibility("default"))) extern const AXTechnology AXTechnologySwitchControl API_AVAILABLE(ios(18.0), macos(15.0), tvos(18.0), watchos(11.0), visionos(2.0));
#endif
#ifdef __OBJC__
__attribute__((visibility("default"))) extern AXTechnology AXTechnologyVoiceControl API_AVAILABLE(ios(18.0), macos(15.0), tvos(18.0), watchos(11.0), visionos(2.0));
#else
__attribute__((visibility("default"))) extern const AXTechnology AXTechnologyVoiceControl API_AVAILABLE(ios(18.0), macos(15.0), tvos(18.0), watchos(11.0), visionos(2.0));
#endif
#ifdef __OBJC__
__attribute__((visibility("default"))) extern AXTechnology AXTechnologyFullKeyboardAccess API_AVAILABLE(ios(18.0), macos(15.0), tvos(18.0), watchos(11.0), visionos(2.0));
#else
__attribute__((visibility("default"))) extern const AXTechnology AXTechnologyFullKeyboardAccess API_AVAILABLE(ios(18.0), macos(15.0), tvos(18.0), watchos(11.0), visionos(2.0));
#endif
#ifdef __OBJC__
__attribute__((visibility("default"))) extern AXTechnology AXTechnologySpeakScreen API_AVAILABLE(ios(18.0), macos(15.0), tvos(18.0), watchos(11.0), visionos(2.0));
#else
__attribute__((visibility("default"))) extern const AXTechnology AXTechnologySpeakScreen API_AVAILABLE(ios(18.0), macos(15.0), tvos(18.0), watchos(11.0), visionos(2.0));
#endif
#ifdef __OBJC__
__attribute__((visibility("default"))) extern AXTechnology AXTechnologyAutomation API_AVAILABLE(ios(18.0), macos(15.0), tvos(18.0), watchos(11.0), visionos(2.0));
#else
__attribute__((visibility("default"))) extern const AXTechnology AXTechnologyAutomation API_AVAILABLE(ios(18.0), macos(15.0), tvos(18.0), watchos(11.0), visionos(2.0));
#endif
#ifdef __OBJC__
__attribute__((visibility("default"))) extern AXTechnology AXTechnologyHoverText API_AVAILABLE(ios(18.0), macos(15.0), tvos(18.0), watchos(11.0), visionos(2.0));
#else
__attribute__((visibility("default"))) extern const AXTechnology AXTechnologyHoverText API_AVAILABLE(ios(18.0), macos(15.0), tvos(18.0), watchos(11.0), visionos(2.0));
#endif
#ifdef __OBJC__
__attribute__((visibility("default"))) extern AXTechnology AXTechnologyZoom API_AVAILABLE(ios(18.0), macos(15.0), tvos(18.0), watchos(11.0), visionos(2.0));
#else
__attribute__((visibility("default"))) extern const AXTechnology AXTechnologyZoom API_AVAILABLE(ios(18.0), macos(15.0), tvos(18.0), watchos(11.0), visionos(2.0));
#endif

#ifdef __cplusplus
}
#endif
