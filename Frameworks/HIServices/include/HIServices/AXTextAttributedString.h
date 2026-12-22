#pragma once
#include <os/availability.h>
#include <CoreFoundation/CoreFoundation.h>

#ifdef __cplusplus
extern "C" {
#endif

extern CFStringRef kAXFontTextAttribute API_AVAILABLE(macos(10.4));
extern CFStringRef kAXForegroundColorTextAttribute API_AVAILABLE(macos(10.4));
extern CFStringRef kAXBackgroundColorTextAttribute API_AVAILABLE(macos(10.4));
extern CFStringRef kAXUnderlineColorTextAttribute API_AVAILABLE(macos(10.4));
extern CFStringRef kAXStrikethroughColorTextAttribute API_AVAILABLE(macos(10.4));
extern CFStringRef kAXUnderlineTextAttribute API_AVAILABLE(macos(10.4));
extern CFStringRef kAXSuperscriptTextAttribute API_AVAILABLE(macos(10.4));
extern CFStringRef kAXStrikethroughTextAttribute API_AVAILABLE(macos(10.4));
extern CFStringRef kAXShadowTextAttribute API_AVAILABLE(macos(10.4));
extern CFStringRef kAXAttachmentTextAttribute API_AVAILABLE(macos(10.4));
extern CFStringRef kAXLinkTextAttribute API_AVAILABLE(macos(10.4));
extern CFStringRef kAXNaturalLanguageTextAttribute API_AVAILABLE(macos(10.4));
extern CFStringRef kAXReplacementStringTextAttribute API_AVAILABLE(macos(10.4));
extern CFStringRef kAXMisspelledTextAttribute API_AVAILABLE(macos(10.4));
extern CFStringRef kAXMarkedMisspelledTextAttribute API_AVAILABLE(macos(10.9));
extern CFStringRef kAXAutocorrectedTextAttribute API_AVAILABLE(macos(10.7));
extern CFStringRef kAXListItemPrefixTextAttribute API_AVAILABLE(macos(10.11));
extern CFStringRef kAXListItemIndexTextAttribute API_AVAILABLE(macos(10.11));
extern CFStringRef kAXListItemLevelTextAttribute API_AVAILABLE(macos(10.11));
extern CFStringRef kAXFontNameKey API_AVAILABLE(macos(10.4));
extern CFStringRef kAXFontFamilyKey API_AVAILABLE(macos(10.4));
extern CFStringRef kAXVisibleNameKey API_AVAILABLE(macos(10.4));
extern CFStringRef kAXFontSizeKey API_AVAILABLE(macos(10.4));
#ifdef __OBJC__
enum __attribute__((enum_extensibility(open))) AXUnderlineStyle : UInt32;
typedef enum AXUnderlineStyle AXUnderlineStyle;

enum AXUnderlineStyle : UInt32 {
    kAXUnderlineStyleNone = 0,
    kAXUnderlineStyleSingle = 1,
    kAXUnderlineStyleThick = 2,
    kAXUnderlineStyleDouble = 9
};
#else
typedef UInt32 AXUnderlineStyle;

enum {
    kAXUnderlineStyleNone = 0,
    kAXUnderlineStyleSingle = 1,
    kAXUnderlineStyleThick = 2,
    kAXUnderlineStyleDouble = 9
};
#endif
extern CFStringRef kAXForegoundColorTextAttribute API_AVAILABLE(macos(10.4));

#ifdef __cplusplus
}
#endif
