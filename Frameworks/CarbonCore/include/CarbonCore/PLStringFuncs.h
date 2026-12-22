#pragma once
#include <os/availability.h>
#include <Availability.h>

#ifdef __cplusplus
extern "C" {
#endif

extern short PLstrcmp(ConstStr255Param str1, ConstStr255Param str2) API_DEPRECATED("No longer supported.", macos(10.0, 10.4));
extern short PLstrncmp(ConstStr255Param str1, ConstStr255Param str2, short num) API_DEPRECATED("No longer supported.", macos(10.0, 10.4));
extern StringPtr PLstrcpy(StringPtr dest, ConstStr255Param source) API_DEPRECATED("No longer supported.", macos(10.0, 10.4));
extern StringPtr PLstrncpy(StringPtr dest, ConstStr255Param source, short num) API_DEPRECATED("No longer supported.", macos(10.0, 10.4));
extern StringPtr PLstrcat(StringPtr str, ConstStr255Param append) API_DEPRECATED("No longer supported.", macos(10.0, 10.4));
extern StringPtr PLstrncat(StringPtr str1, ConstStr255Param append, short num) API_DEPRECATED("No longer supported.", macos(10.0, 10.4));
extern Ptr PLstrchr(ConstStr255Param str1, short ch1) API_DEPRECATED("No longer supported.", macos(10.0, 10.4));
extern Ptr PLstrrchr(ConstStr255Param str1, short ch1) API_DEPRECATED("No longer supported.", macos(10.0, 10.4));
extern Ptr PLstrpbrk(ConstStr255Param str1, ConstStr255Param charSet) API_DEPRECATED("No longer supported.", macos(10.0, 10.4));
extern short PLstrspn(ConstStr255Param str1, ConstStr255Param charSet) API_DEPRECATED("No longer supported.", macos(10.0, 10.4));
extern Ptr PLstrstr(ConstStr255Param str1, ConstStr255Param searchStr) API_DEPRECATED("No longer supported.", macos(10.0, 10.4));
extern short PLstrlen(ConstStr255Param str) API_DEPRECATED("No longer supported.", macos(10.0, 10.4));
extern short PLpos(ConstStr255Param str1, ConstStr255Param searchStr) API_DEPRECATED("No longer supported.", macos(10.0, 10.4));

#ifdef __cplusplus
}
#endif
