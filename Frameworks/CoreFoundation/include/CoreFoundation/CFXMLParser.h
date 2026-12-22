#pragma once
#include <os/availability.h>
#include <TargetConditionals.h>

#define __COREFOUNDATION_CFXMLPARSER__ 1

#include <CoreFoundation/CFBase.h>
#include <CoreFoundation/CFArray.h>
#include <CoreFoundation/CFData.h>
#include <CoreFoundation/CFDictionary.h>
#include <CoreFoundation/CFTree.h>
#include <CoreFoundation/CFURL.h>
#include <CoreFoundation/CFXMLNode.h>

#define __CFXMLParser_DEPRECATION_MSG "CFXMLParser is deprecated, use NSXMLParser, NSXMLDocument or libxml2 library instead"

#ifdef __cplusplus
extern "C" {
#endif

struct __CFXMLParser;
typedef struct __CFXMLParser *CFXMLParserRef;
#ifdef __OBJC__
enum __attribute__((flag_enum)) __attribute__((enum_extensibility(open))) CFXMLParserOptions : CFOptionFlags;
typedef enum CFXMLParserOptions CFXMLParserOptions;

enum CFXMLParserOptions : CFOptionFlags {
    kCFXMLParserValidateDocument = (1UL << 0),
    kCFXMLParserSkipMetaData = (1UL << 1),
    kCFXMLParserReplacePhysicalEntities = (1UL << 2),
    kCFXMLParserSkipWhitespace = (1UL << 3),
    kCFXMLParserResolveExternalEntities = (1UL << 4),
    kCFXMLParserAddImpliedAttributes = (1UL << 5),
    kCFXMLParserAllOptions = 16777215,
    kCFXMLParserNoOptions = 0
};
#else
typedef CFOptionFlags CFXMLParserOptions;

enum {
    kCFXMLParserValidateDocument = (1UL << 0),
    kCFXMLParserSkipMetaData = (1UL << 1),
    kCFXMLParserReplacePhysicalEntities = (1UL << 2),
    kCFXMLParserSkipWhitespace = (1UL << 3),
    kCFXMLParserResolveExternalEntities = (1UL << 4),
    kCFXMLParserAddImpliedAttributes = (1UL << 5),
    kCFXMLParserAllOptions = 16777215,
    kCFXMLParserNoOptions = 0
};
#endif
#ifdef __OBJC__
enum __attribute__((flag_enum)) __attribute__((enum_extensibility(open))) CFXMLParserStatusCode : CFIndex;
typedef enum CFXMLParserStatusCode CFXMLParserStatusCode;

enum CFXMLParserStatusCode : CFIndex {
    kCFXMLStatusParseNotBegun = -2,
    kCFXMLStatusParseInProgress = -1,
    kCFXMLStatusParseSuccessful = 0,
    kCFXMLErrorUnexpectedEOF = 1,
    kCFXMLErrorUnknownEncoding,
    kCFXMLErrorEncodingConversionFailure,
    kCFXMLErrorMalformedProcessingInstruction,
    kCFXMLErrorMalformedDTD,
    kCFXMLErrorMalformedName,
    kCFXMLErrorMalformedCDSect,
    kCFXMLErrorMalformedCloseTag,
    kCFXMLErrorMalformedStartTag,
    kCFXMLErrorMalformedDocument,
    kCFXMLErrorElementlessDocument,
    kCFXMLErrorMalformedComment,
    kCFXMLErrorMalformedCharacterReference,
    kCFXMLErrorMalformedParsedCharacterData,
    kCFXMLErrorNoData
};
#else
typedef CFIndex CFXMLParserStatusCode;

enum {
    kCFXMLStatusParseNotBegun = -2,
    kCFXMLStatusParseInProgress = -1,
    kCFXMLStatusParseSuccessful = 0,
    kCFXMLErrorUnexpectedEOF = 1,
    kCFXMLErrorUnknownEncoding,
    kCFXMLErrorEncodingConversionFailure,
    kCFXMLErrorMalformedProcessingInstruction,
    kCFXMLErrorMalformedDTD,
    kCFXMLErrorMalformedName,
    kCFXMLErrorMalformedCDSect,
    kCFXMLErrorMalformedCloseTag,
    kCFXMLErrorMalformedStartTag,
    kCFXMLErrorMalformedDocument,
    kCFXMLErrorElementlessDocument,
    kCFXMLErrorMalformedComment,
    kCFXMLErrorMalformedCharacterReference,
    kCFXMLErrorMalformedParsedCharacterData,
    kCFXMLErrorNoData
};
#endif
typedef void *(*CFXMLParserCreateXMLStructureCallBack)(CFXMLParserRef, CFXMLNodeRef, void *);
typedef void (*CFXMLParserAddChildCallBack)(CFXMLParserRef, void *, void *, void *);
typedef void (*CFXMLParserEndXMLStructureCallBack)(CFXMLParserRef, void *, void *);
typedef CFDataRef (*CFXMLParserResolveExternalEntityCallBack)(CFXMLParserRef, CFXMLExternalID *, void *);
typedef Boolean (*CFXMLParserHandleErrorCallBack)(CFXMLParserRef, CFXMLParserStatusCode, void *);

typedef struct {
    CFIndex version;
    CFXMLParserCreateXMLStructureCallBack createXMLStructure;
    CFXMLParserAddChildCallBack addChild;
    CFXMLParserEndXMLStructureCallBack endXMLStructure;
    CFXMLParserResolveExternalEntityCallBack resolveExternalEntity;
    CFXMLParserHandleErrorCallBack handleError;
} CFXMLParserCallBacks;
typedef const void *(*CFXMLParserRetainCallBack)(const void *);
typedef void (*CFXMLParserReleaseCallBack)(const void *);
typedef CFStringRef (*CFXMLParserCopyDescriptionCallBack)(const void *);

typedef struct {
    CFIndex version;
    void *info;
    CFXMLParserRetainCallBack retain;
    CFXMLParserReleaseCallBack release;
    CFXMLParserCopyDescriptionCallBack copyDescription;
} CFXMLParserContext;
extern CFTypeID CFXMLParserGetTypeID(void) API_DEPRECATED("No longer supported.", macos(10.0, 10.8), ios(2.0, 6.0), watchos(2.0, 2.0), tvos(9.0, 9.0));
extern CFXMLParserRef CFXMLParserCreate(CFAllocatorRef allocator, CFDataRef xmlData, CFURLRef dataSource, CFOptionFlags parseOptions, CFIndex versionOfNodes, CFXMLParserCallBacks *callBacks, CFXMLParserContext *context) API_DEPRECATED("No longer supported.", macos(10.0, 10.8), ios(2.0, 6.0), watchos(2.0, 2.0), tvos(9.0, 9.0));
extern CFXMLParserRef CFXMLParserCreateWithDataFromURL(CFAllocatorRef allocator, CFURLRef dataSource, CFOptionFlags parseOptions, CFIndex versionOfNodes, CFXMLParserCallBacks *callBacks, CFXMLParserContext *context) API_DEPRECATED("No longer supported.", macos(10.0, 10.8), ios(2.0, 6.0), watchos(2.0, 2.0), tvos(9.0, 9.0));
extern void CFXMLParserGetContext(CFXMLParserRef parser, CFXMLParserContext *context) API_DEPRECATED("No longer supported.", macos(10.0, 10.8), ios(2.0, 6.0), watchos(2.0, 2.0), tvos(9.0, 9.0));
extern void CFXMLParserGetCallBacks(CFXMLParserRef parser, CFXMLParserCallBacks *callBacks) API_DEPRECATED("No longer supported.", macos(10.0, 10.8), ios(2.0, 6.0), watchos(2.0, 2.0), tvos(9.0, 9.0));
extern CFURLRef CFXMLParserGetSourceURL(CFXMLParserRef parser) API_DEPRECATED("No longer supported.", macos(10.0, 10.8), ios(2.0, 6.0), watchos(2.0, 2.0), tvos(9.0, 9.0));
extern CFIndex CFXMLParserGetLocation(CFXMLParserRef parser) API_DEPRECATED("No longer supported.", macos(10.0, 10.8), ios(2.0, 6.0), watchos(2.0, 2.0), tvos(9.0, 9.0));
extern CFIndex CFXMLParserGetLineNumber(CFXMLParserRef parser) API_DEPRECATED("No longer supported.", macos(10.0, 10.8), ios(2.0, 6.0), watchos(2.0, 2.0), tvos(9.0, 9.0));
extern void *CFXMLParserGetDocument(CFXMLParserRef parser) API_DEPRECATED("No longer supported.", macos(10.0, 10.8), ios(2.0, 6.0), watchos(2.0, 2.0), tvos(9.0, 9.0));
extern CFXMLParserStatusCode CFXMLParserGetStatusCode(CFXMLParserRef parser) API_DEPRECATED("No longer supported.", macos(10.0, 10.8), ios(2.0, 6.0), watchos(2.0, 2.0), tvos(9.0, 9.0));
extern CFStringRef CFXMLParserCopyErrorDescription(CFXMLParserRef parser) API_DEPRECATED("No longer supported.", macos(10.0, 10.8), ios(2.0, 6.0), watchos(2.0, 2.0), tvos(9.0, 9.0));
extern void CFXMLParserAbort(CFXMLParserRef parser, CFXMLParserStatusCode errorCode, CFStringRef errorDescription) API_DEPRECATED("No longer supported.", macos(10.0, 10.8), ios(2.0, 6.0), watchos(2.0, 2.0), tvos(9.0, 9.0));
extern Boolean CFXMLParserParse(CFXMLParserRef parser) API_DEPRECATED("No longer supported.", macos(10.0, 10.8), ios(2.0, 6.0), watchos(2.0, 2.0), tvos(9.0, 9.0));
extern CFXMLTreeRef CFXMLTreeCreateFromData(CFAllocatorRef allocator, CFDataRef xmlData, CFURLRef dataSource, CFOptionFlags parseOptions, CFIndex versionOfNodes) API_DEPRECATED("No longer supported.", macos(10.0, 10.8), ios(2.0, 6.0), watchos(2.0, 2.0), tvos(9.0, 9.0));
extern CFXMLTreeRef CFXMLTreeCreateFromDataWithError(CFAllocatorRef allocator, CFDataRef xmlData, CFURLRef dataSource, CFOptionFlags parseOptions, CFIndex versionOfNodes, CFDictionaryRef *errorDict) API_DEPRECATED("No longer supported.", macos(10.0, 10.8), ios(2.0, 6.0), watchos(2.0, 2.0), tvos(9.0, 9.0));
extern CFXMLTreeRef CFXMLTreeCreateWithDataFromURL(CFAllocatorRef allocator, CFURLRef dataSource, CFOptionFlags parseOptions, CFIndex versionOfNodes) API_DEPRECATED("No longer supported.", macos(10.0, 10.8), ios(2.0, 6.0), watchos(2.0, 2.0), tvos(9.0, 9.0));
extern CFDataRef CFXMLTreeCreateXMLData(CFAllocatorRef allocator, CFXMLTreeRef xmlTree) API_DEPRECATED("No longer supported.", macos(10.0, 10.8), ios(2.0, 6.0), watchos(2.0, 2.0), tvos(9.0, 9.0));
extern CFStringRef CFXMLCreateStringByEscapingEntities(CFAllocatorRef allocator, CFStringRef string, CFDictionaryRef entitiesDictionary);
extern CFStringRef CFXMLCreateStringByUnescapingEntities(CFAllocatorRef allocator, CFStringRef string, CFDictionaryRef entitiesDictionary);
extern const CFStringRef kCFXMLTreeErrorDescription;
extern const CFStringRef kCFXMLTreeErrorLineNumber;
extern const CFStringRef kCFXMLTreeErrorLocation;
extern const CFStringRef kCFXMLTreeErrorStatusCode;

#ifdef __cplusplus
}
#endif
