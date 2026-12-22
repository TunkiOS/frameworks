#pragma once
#include <os/availability.h>
#include <JavaScriptCore/JSValueRef.h>
#include <stdbool.h>
#include <stddef.h>

typedef unsigned short JSChar;

#ifdef __cplusplus
extern "C" {
#endif

__attribute__((visibility("default"))) JSStringRef JSStringCreateWithCharacters(const JSChar *chars, size_t numChars);
__attribute__((visibility("default"))) JSStringRef JSStringCreateWithUTF8CString(const char *string);
__attribute__((visibility("default"))) JSStringRef JSStringRetain(JSStringRef string);
__attribute__((visibility("default"))) void JSStringRelease(JSStringRef string);
__attribute__((visibility("default"))) size_t JSStringGetLength(JSStringRef string);
__attribute__((visibility("default"))) const JSChar *JSStringGetCharactersPtr(JSStringRef string);
__attribute__((visibility("default"))) size_t JSStringGetMaximumUTF8CStringSize(JSStringRef string);
__attribute__((visibility("default"))) size_t JSStringGetUTF8CString(JSStringRef string, char *buffer, size_t bufferSize);
__attribute__((visibility("default"))) bool JSStringIsEqual(JSStringRef a, JSStringRef b);
__attribute__((visibility("default"))) bool JSStringIsEqualToUTF8CString(JSStringRef a, const char *b);

#ifdef __cplusplus
}
#endif
