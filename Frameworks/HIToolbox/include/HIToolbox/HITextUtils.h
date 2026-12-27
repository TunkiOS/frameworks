/// Helpers that classify text by the scripts of its characters.
#ifndef __HITEXTUTILS__
#define __HITEXTUTILS__

#include <HIToolbox/HIToolboxDependencies.h>

#ifdef __cplusplus
extern "C" {
#endif

#if !__LP64__
/// Converts a string's first run of text to the one- or two-byte encoding that holds it, as much as there is room for.
extern OSStatus GetTextAndEncodingFromCFString(CFStringRef inString, BytePtr outText, ByteCount inTextMaxLength, ByteCount *outTextLength, TextEncoding *outEncoding);
#endif

#ifdef __cplusplus
}
#endif

#endif /* __HITEXTUTILS__ */
