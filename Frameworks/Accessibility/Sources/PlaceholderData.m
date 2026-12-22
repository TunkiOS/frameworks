// The constants Accessibility exports, with the values the installed library holds.
// Written by Scripts/scaffold-framework.py.
#import <Accessibility/Accessibility.h>

// The frameworks the headers build on.
__asm__(".linker_option \"-framework\", \"CoreGraphics\"");
__asm__(".linker_option \"-framework\", \"Foundation\"");

const NSNotificationName AXAnimatedImagesEnabledDidChangeNotification = @"com.apple.accessibility.reduce.motion.autoplay.animated.images.status";
const NSNotificationName AXApplicationAccessibilityEnabledDidChangeNotification = @"com.apple.accessibility.application.status";
const NSNotificationName AXPrefersActionSliderAlternativeDidChangeNotification = @"com.apple.accessibility.prefer.action.slider.alternative.status";
const NSNotificationName AXPrefersHorizontalTextLayoutDidChangeNotification = @"com.apple.accessibility.prefers.horizontal.text";
const NSNotificationName AXPrefersNonBlinkingTextInsertionIndicatorDidChangeNotification = @"com.apple.accessibility.non.blinking.cursor.status";
const NSNotificationName AXReduceHighlightingEffectsEnabledDidChangeNotification = @"com.apple.accessibility.reduce.highlighting.effects.status";
const NSNotificationName AXShowBordersEnabledStatusDidChangeNotification = @"NSWorkspaceAccessibilityDisplayOptionsDidChangeNotification";
const NSAttributedStringKey AXSpeechAttributeSSML = @"AXSpeechAttributeSSML";
AXTechnology AXTechnologyAutomation = @"Automation";
AXTechnology AXTechnologyFullKeyboardAccess = @"FullKeyboardAccess";
AXTechnology AXTechnologyHoverText = @"HoverText";
AXTechnology AXTechnologySpeakScreen = @"SpeakScreen";
AXTechnology AXTechnologySwitchControl = @"SwitchControl";
AXTechnology AXTechnologyVoiceControl = @"VoiceControl";
AXTechnology AXTechnologyVoiceOver = @"VoiceOver";
AXTechnology AXTechnologyZoom = @"Zoom";
