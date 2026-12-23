#pragma once
#include <os/availability.h>
#include <JavaScriptCore/JSValueRef.h>
#include <stdbool.h>
#include <stddef.h>

/// A UTF-16 code unit.
typedef unsigned short JSChar;

#ifdef __cplusplus
extern "C" {
#endif

/// Makes a string of code units, which are copied.
__attribute__((visibility("default"))) JSStringRef JSStringCreateWithCharacters(const JSChar *chars, size_t numChars);
/// Makes a string from UTF-8 that ends in a zero.
__attribute__((visibility("default"))) JSStringRef JSStringCreateWithUTF8CString(const char *string);
/// Keeps a string.
__attribute__((visibility("default"))) JSStringRef JSStringRetain(JSStringRef string);
/// Lets go of a string.
__attribute__((visibility("default"))) void JSStringRelease(JSStringRef string);
/// How many code units there are.
__attribute__((visibility("default"))) size_t JSStringGetLength(JSStringRef string);
/// The code units, for as long as the string is there.
__attribute__((visibility("default"))) const JSChar *JSStringGetCharactersPtr(JSStringRef string);
/// How many bytes the string takes up in UTF-8 at most, with the zero.
__attribute__((visibility("default"))) size_t JSStringGetMaximumUTF8CStringSize(JSStringRef string);
/// Writes the string as UTF-8 with a zero, as far as it fits, and returns how many bytes that were.
__attribute__((visibility("default"))) size_t JSStringGetUTF8CString(JSStringRef string, char *buffer, size_t bufferSize);
/// Whether two strings are the same.
__attribute__((visibility("default"))) bool JSStringIsEqual(JSStringRef a, JSStringRef b);
/// Whether a string is the same as one in UTF-8.
__attribute__((visibility("default"))) bool JSStringIsEqualToUTF8CString(JSStringRef a, const char *b);

#ifdef __cplusplus
}
#endif
