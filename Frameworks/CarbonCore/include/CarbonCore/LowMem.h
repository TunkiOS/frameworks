#pragma once
#include <os/availability.h>
#include <Availability.h>

#ifdef __cplusplus
extern "C" {
#endif

extern SInt16 LMGetBootDrive(void) API_DEPRECATED("No longer supported.", macos(10.0, 10.8));
extern void LMSetBootDrive(SInt16 value) API_DEPRECATED("No longer supported.", macos(10.0, 10.8));
extern SInt16 LMGetApFontID(void) API_DEPRECATED("No longer supported.", macos(10.0, 10.4));
extern void LMSetApFontID(SInt16 value) API_DEPRECATED("No longer supported.", macos(10.0, 10.4));
extern SInt16 LMGetSysMap(void) API_DEPRECATED("No longer supported.", macos(10.0, 10.8));
extern void LMSetSysMap(SInt16 value) API_DEPRECATED("No longer supported.", macos(10.0, 10.8));
extern UInt8 LMGetResLoad(void) API_DEPRECATED("No longer supported.", macos(10.0, 10.8));
extern void LMSetResLoad(UInt8 value) API_DEPRECATED("No longer supported.", macos(10.0, 10.8));
extern SInt16 LMGetResErr(void) API_DEPRECATED("No longer supported.", macos(10.0, 10.8));
extern void LMSetResErr(SInt16 value) API_DEPRECATED("No longer supported.", macos(10.0, 10.8));
extern UInt8 LMGetTmpResLoad(void) API_DEPRECATED("No longer supported.", macos(10.0, 10.8));
extern void LMSetTmpResLoad(UInt8 value) API_DEPRECATED("No longer supported.", macos(10.0, 10.8));
extern Ptr LMGetIntlSpec(void) API_DEPRECATED("No longer supported.", macos(10.0, 10.8));
extern void LMSetIntlSpec(Ptr value) API_DEPRECATED("No longer supported.", macos(10.0, 10.8));
extern void LMSetSysFontFam(SInt16 value) API_DEPRECATED("No longer supported.", macos(10.0, 10.4));
extern SInt16 LMGetSysFontSize(void) API_DEPRECATED("No longer supported.", macos(10.0, 10.4));
extern void LMSetSysFontSize(SInt16 value) API_DEPRECATED("No longer supported.", macos(10.0, 10.8));

#ifdef __cplusplus
}
#endif
