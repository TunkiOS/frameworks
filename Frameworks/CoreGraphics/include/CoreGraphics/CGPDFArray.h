#pragma once
#include <CoreGraphics/CGPDFObject.h>

CF_IMPLICIT_BRIDGING_ENABLED

/// How many values an array has.
CG_EXTERN size_t CGPDFArrayGetCount(CGPDFArrayRef _Nonnull array) API_AVAILABLE(macos(10.3), ios(2.0));

/// Stores the value at an index if it is of the kind that the function names, and says whether it was.
CG_EXTERN bool CGPDFArrayGetObject(CGPDFArrayRef _Nonnull array, size_t at, CGPDFObjectRef _Nullable * _Nullable result) API_AVAILABLE(macos(10.3), ios(2.0));
CG_EXTERN bool CGPDFArrayGetInteger(CGPDFArrayRef _Nonnull array, size_t at, CGPDFInteger * _Nullable result) API_AVAILABLE(macos(10.3), ios(2.0));
CG_EXTERN bool CGPDFArrayGetNumber(CGPDFArrayRef _Nonnull array, size_t at, CGPDFReal * _Nullable result) API_AVAILABLE(macos(10.3), ios(2.0));
CG_EXTERN bool CGPDFArrayGetName(CGPDFArrayRef _Nonnull array, size_t at, const char * _Nullable * _Nullable result) API_AVAILABLE(macos(10.3), ios(2.0));
CG_EXTERN bool CGPDFArrayGetString(CGPDFArrayRef _Nonnull array, size_t at, CGPDFStringRef _Nullable * _Nullable result) API_AVAILABLE(macos(10.3), ios(2.0));
CG_EXTERN bool CGPDFArrayGetDictionary(CGPDFArrayRef _Nonnull array, size_t at, CGPDFDictionaryRef _Nullable * _Nullable result) API_AVAILABLE(macos(10.3), ios(2.0));

CF_IMPLICIT_BRIDGING_DISABLED
