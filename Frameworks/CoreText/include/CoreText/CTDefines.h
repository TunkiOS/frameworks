/// CTDefines: the macros the other headers are written with.
#ifndef __CTDEFINES__
#define __CTDEFINES__

#include <TargetConditionals.h>
#include <os/availability.h>

#ifndef __has_feature
#define __has_feature(x) 0
#endif
#ifndef __has_attribute
#define __has_attribute(x) 0
#endif

/// Marks the systems a declaration is on, isn't on, or is deprecated on.
#define CT_AVAILABLE(...) API_AVAILABLE(__VA_ARGS__)
#define CT_UNAVAILABLE(...) API_UNAVAILABLE(__VA_ARGS__)
#define CT_DEPRECATED(...) API_DEPRECATED(__VA_ARGS__)
#define CT_DEPRECATED_WITH_REPLACEMENT(...) API_DEPRECATED_WITH_REPLACEMENT(__VA_ARGS__)

/// The same for an enumerator, where the compiler takes attributes on one.
#if __has_feature(enumerator_attributes) && __has_attribute(availability)
#define CT_ENUM_AVAILABLE(...) CT_AVAILABLE(__VA_ARGS__)
#define CT_ENUM_UNAVAILABLE(...) CT_UNAVAILABLE(__VA_ARGS__)
#define CT_ENUM_DEPRECATED(...) CT_DEPRECATED(__VA_ARGS__)
#else
#define CT_ENUM_AVAILABLE(...)
#define CT_ENUM_UNAVAILABLE(...)
#define CT_ENUM_DEPRECATED(...)
#endif

// The Objective-C classes Core Text's types are bridged to.
#if defined(__OBJC__) && __has_attribute(objc_bridge)
#if TARGET_OS_IPHONE
@class UIFont;
@class UIFontDescriptor;
#else
@class NSFont;
@class NSFontCollection;
@class NSFontDescriptor;
@class NSGlyphInfo;
@class NSMutableFontCollection;
#endif
@class NSParagraphStyle;
@class NSTextTab;
#endif

/// Marks a type Swift may send between threads.
#if __has_attribute(__swift_attr__)
#define CT_SWIFT_SENDABLE __attribute__((__swift_attr__("@Sendable")))
#else
#define CT_SWIFT_SENDABLE
#endif

/// Declares an exported symbol.
#define CT_EXPORT extern __attribute__((visibility("default")))

#endif
