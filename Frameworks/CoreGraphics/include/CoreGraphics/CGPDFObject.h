#pragma once
#include <CoreGraphics/CGBase.h>
#include <CoreGraphics/CGGeometry.h>

/// The simple values in a PDF file.
typedef unsigned char CGPDFBoolean;
typedef long CGPDFInteger;
typedef CGFloat CGPDFReal;

/// The values in a PDF file that have parts, which live as long as their document.
typedef struct CGPDFArray *CGPDFArrayRef CF_TYPED_ENUM;
typedef struct CGPDFDictionary *CGPDFDictionaryRef CF_TYPED_ENUM;
typedef struct CGPDFStream *CGPDFStreamRef CF_TYPED_ENUM;
typedef struct CGPDFString *CGPDFStringRef CF_TYPED_ENUM;
/// A value of any kind.
typedef struct CGPDFObject *CGPDFObjectRef CF_TYPED_ENUM;

/// The kinds of values.
typedef CF_ENUM(int32_t, CGPDFObjectType) {
    kCGPDFObjectTypeNull = 1,
    kCGPDFObjectTypeBoolean = 2,
    kCGPDFObjectTypeInteger = 3,
    kCGPDFObjectTypeReal = 4,
    kCGPDFObjectTypeName = 5,
    kCGPDFObjectTypeString = 6,
    kCGPDFObjectTypeArray = 7,
    kCGPDFObjectTypeDictionary = 8,
    kCGPDFObjectTypeStream = 9
};

CF_IMPLICIT_BRIDGING_ENABLED

/// A value's kind.
CG_EXTERN CGPDFObjectType CGPDFObjectGetType(CGPDFObjectRef _Nonnull object) API_AVAILABLE(macos(10.3), ios(2.0));
/// Stores a value if it is of a kind (an integer is a real too), and says whether it was.
CG_EXTERN bool CGPDFObjectGetValue(CGPDFObjectRef _Nonnull object, CGPDFObjectType wanted, void * _Nullable result) API_AVAILABLE(macos(10.3), ios(2.0));

CF_IMPLICIT_BRIDGING_DISABLED
