/* Text with attributes: a string, and a dictionary for each run of it. See
 * "CFAttributedString" and "CFMutableAttributedString" in Apple's Core
 * Foundation documentation. */
#ifndef _SYSROOT_CF_ATTRIBUTEDSTRING_H
#define _SYSROOT_CF_ATTRIBUTEDSTRING_H

#include <CoreFoundation/CFBase.h>
#include <CoreFoundation/CFDictionary.h>
#include <CoreFoundation/CFString.h>

CF_EXTERN_C_BEGIN
CF_IMPLICIT_BRIDGING_ENABLED

struct CF_BRIDGED_TYPE(NSAttributedString) CF_BRIDGED_MUTABLE_TYPE(NSMutableAttributedString) __CFAttributedString;
typedef const struct __CFAttributedString *CFAttributedStringRef;
typedef struct __CFAttributedString *CFMutableAttributedStringRef;

CF_EXPORT CFTypeID CFAttributedStringGetTypeID(void);

CF_EXPORT CFAttributedStringRef CFAttributedStringCreate(CFAllocatorRef allocator, CFStringRef string,
                                                         CFDictionaryRef attributes);
CF_EXPORT CFAttributedStringRef CFAttributedStringCreateCopy(CFAllocatorRef allocator, CFAttributedStringRef text);
CF_EXPORT CFAttributedStringRef CFAttributedStringCreateWithSubstring(CFAllocatorRef allocator,
                                                                      CFAttributedStringRef text, CFRange range);
CF_EXPORT CFMutableAttributedStringRef CFAttributedStringCreateMutable(CFAllocatorRef allocator, CFIndex limit);
CF_EXPORT CFMutableAttributedStringRef CFAttributedStringCreateMutableCopy(CFAllocatorRef allocator, CFIndex limit,
                                                                           CFAttributedStringRef text);

/* Reading. A run is as long as is convenient to find; the longest has all
 * the neighbours, within a range, whose attributes are equal. */
CF_EXPORT CFStringRef CFAttributedStringGetString(CFAttributedStringRef text);
CF_EXPORT CFIndex CFAttributedStringGetLength(CFAttributedStringRef text);
CF_EXPORT CFDictionaryRef CFAttributedStringGetAttributes(CFAttributedStringRef text, CFIndex location, CFRange *run);
CF_EXPORT CFTypeRef CFAttributedStringGetAttribute(CFAttributedStringRef text, CFIndex location, CFStringRef name,
                                                   CFRange *run);
CF_EXPORT CFDictionaryRef CFAttributedStringGetAttributesAndLongestEffectiveRange(CFAttributedStringRef text,
                                                                                  CFIndex location, CFRange within,
                                                                                  CFRange *run);
CF_EXPORT CFTypeRef CFAttributedStringGetAttributeAndLongestEffectiveRange(CFAttributedStringRef text,
                                                                           CFIndex location, CFStringRef name,
                                                                           CFRange within, CFRange *run);

/* Changing. Between Begin and End the runs may be left untidy. */
CF_EXPORT void CFAttributedStringBeginEditing(CFMutableAttributedStringRef text);
CF_EXPORT void CFAttributedStringEndEditing(CFMutableAttributedStringRef text);
CF_EXPORT CFMutableStringRef CFAttributedStringGetMutableString(CFMutableAttributedStringRef text);
CF_EXPORT void CFAttributedStringReplaceString(CFMutableAttributedStringRef text, CFRange range,
                                               CFStringRef replacement);
CF_EXPORT void CFAttributedStringReplaceAttributedString(CFMutableAttributedStringRef text, CFRange range,
                                                         CFAttributedStringRef replacement);
CF_EXPORT void CFAttributedStringSetAttributes(CFMutableAttributedStringRef text, CFRange range,
                                               CFDictionaryRef attributes, Boolean removeOthers);
CF_EXPORT void CFAttributedStringSetAttribute(CFMutableAttributedStringRef text, CFRange range, CFStringRef name,
                                              CFTypeRef value);
CF_EXPORT void CFAttributedStringRemoveAttribute(CFMutableAttributedStringRef text, CFRange range, CFStringRef name);

CF_IMPLICIT_BRIDGING_DISABLED
CF_EXTERN_C_END

#endif
