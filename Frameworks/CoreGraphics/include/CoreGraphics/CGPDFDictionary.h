#pragma once
#include <CoreGraphics/CGPDFObject.h>

CF_IMPLICIT_BRIDGING_ENABLED

/// Stores the value of a key if it is of the kind that the function names, and says whether it was.
CG_EXTERN bool CGPDFDictionaryGetObject(CGPDFDictionaryRef _Nonnull dictionary, const char * _Nonnull name, CGPDFObjectRef _Nullable * _Nullable result) API_AVAILABLE(macos(10.3), ios(2.0));
CG_EXTERN bool CGPDFDictionaryGetString(CGPDFDictionaryRef _Nonnull dictionary, const char * _Nonnull name, CGPDFStringRef _Nullable * _Nullable result) API_AVAILABLE(macos(10.3), ios(2.0));
CG_EXTERN bool CGPDFDictionaryGetArray(CGPDFDictionaryRef _Nonnull dictionary, const char * _Nonnull name, CGPDFArrayRef _Nullable * _Nullable result) API_AVAILABLE(macos(10.3), ios(2.0));
CG_EXTERN bool CGPDFDictionaryGetDictionary(CGPDFDictionaryRef _Nonnull dictionary, const char * _Nonnull name, CGPDFDictionaryRef _Nullable * _Nullable result) API_AVAILABLE(macos(10.3), ios(2.0));

#if defined(__BLOCKS__)
/// Sees a key and its value, and returns whether to go on.
typedef bool (^CGPDFDictionaryApplierBlock)(const char * _Nonnull name, CGPDFObjectRef _Nonnull value, void * _Nullable context);
/// Calls a block with each key and value.
CG_EXTERN void CGPDFDictionaryApplyBlock(CGPDFDictionaryRef _Nonnull dictionary, CF_NOESCAPE CGPDFDictionaryApplierBlock _Nonnull block, void * _Nullable context) API_AVAILABLE(macos(10.14), ios(12.0));
#endif

CF_IMPLICIT_BRIDGING_DISABLED
