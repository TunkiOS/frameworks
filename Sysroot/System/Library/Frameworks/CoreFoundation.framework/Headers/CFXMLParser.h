/* Reading XML, through functions that it calls or into a tree, and writing a
 * tree out. Deprecated in favor of Foundation's. See "CFXMLParser" in
 * Apple's Core Foundation documentation. */
#ifndef _SYSROOT_CF_XMLPARSER_H
#define _SYSROOT_CF_XMLPARSER_H

#include <CoreFoundation/CFBase.h>
#include <CoreFoundation/CFData.h>
#include <CoreFoundation/CFDictionary.h>
#include <CoreFoundation/CFString.h>
#include <CoreFoundation/CFTree.h>
#include <CoreFoundation/CFURL.h>
#include <CoreFoundation/CFXMLNode.h>

CF_EXTERN_C_BEGIN
CF_IMPLICIT_BRIDGING_ENABLED

typedef struct __CFXMLParser *CFXMLParserRef;

/* What to check, leave out, and put in. */
typedef CF_OPTIONS(CFOptionFlags, CFXMLParserOptions) {
    kCFXMLParserValidateDocument = 1UL << 0,
    kCFXMLParserSkipMetaData = 1UL << 1,
    kCFXMLParserReplacePhysicalEntities = 1UL << 2,
    kCFXMLParserSkipWhitespace = 1UL << 3,
    kCFXMLParserResolveExternalEntities = 1UL << 4,
    kCFXMLParserAddImpliedAttributes = 1UL << 5,
    kCFXMLParserAllOptions = 0x00FFFFFF,
    kCFXMLParserNoOptions = 0
};

/* How far it is, or what is wrong with the document. Numbers, though macOS
 * declares them as options. */
typedef CF_OPTIONS(CFIndex, CFXMLParserStatusCode) {
    kCFXMLStatusParseNotBegun = -2,
    kCFXMLStatusParseInProgress = -1,
    kCFXMLStatusParseSuccessful = 0,
    kCFXMLErrorUnexpectedEOF = 1,
    kCFXMLErrorUnknownEncoding = 2,
    kCFXMLErrorEncodingConversionFailure = 3,
    kCFXMLErrorMalformedProcessingInstruction = 4,
    kCFXMLErrorMalformedDTD = 5,
    kCFXMLErrorMalformedName = 6,
    kCFXMLErrorMalformedCDSect = 7,
    kCFXMLErrorMalformedCloseTag = 8,
    kCFXMLErrorMalformedStartTag = 9,
    kCFXMLErrorMalformedDocument = 10,
    kCFXMLErrorElementlessDocument = 11,
    kCFXMLErrorMalformedComment = 12,
    kCFXMLErrorMalformedCharacterReference = 13,
    kCFXMLErrorMalformedParsedCharacterData = 14,
    kCFXMLErrorNoData = 15
};

/* What it calls: to make something of a node, put it under its parent, and
 * finish it; for an external entity's data; and to ask whether to go on
 * after an error. */
typedef void *(*CFXMLParserCreateXMLStructureCallBack)(CFXMLParserRef parser, CFXMLNodeRef node, void *info);
typedef void (*CFXMLParserAddChildCallBack)(CFXMLParserRef parser, void *parent, void *child, void *info);
typedef void (*CFXMLParserEndXMLStructureCallBack)(CFXMLParserRef parser, void *made, void *info);
typedef CFDataRef (*CFXMLParserResolveExternalEntityCallBack)(CFXMLParserRef parser, CFXMLExternalID *identifier,
                                                              void *info);
typedef Boolean (*CFXMLParserHandleErrorCallBack)(CFXMLParserRef parser, CFXMLParserStatusCode error, void *info);
typedef struct {
    CFIndex version;
    CFXMLParserCreateXMLStructureCallBack createXMLStructure;
    CFXMLParserAddChildCallBack addChild;
    CFXMLParserEndXMLStructureCallBack endXMLStructure;
    CFXMLParserResolveExternalEntityCallBack resolveExternalEntity;
    CFXMLParserHandleErrorCallBack handleError;
} CFXMLParserCallBacks;

/* The info that they get, and how it is kept. */
typedef const void *(*CFXMLParserRetainCallBack)(const void *info);
typedef void (*CFXMLParserReleaseCallBack)(const void *info);
typedef CFStringRef (*CFXMLParserCopyDescriptionCallBack)(const void *info);
typedef struct {
    CFIndex version;
    void *info;
    CFXMLParserRetainCallBack retain;
    CFXMLParserReleaseCallBack release;
    CFXMLParserCopyDescriptionCallBack copyDescription;
} CFXMLParserContext;

/* Parsers of data, or of what a URL names. */
CF_EXPORT CFTypeID CFXMLParserGetTypeID(void);
CF_EXPORT CFXMLParserRef CFXMLParserCreate(CFAllocatorRef allocator, CFDataRef data, CFURLRef source,
                                           CFOptionFlags options, CFIndex nodeVersion,
                                           CFXMLParserCallBacks *callbacks, CFXMLParserContext *context);
CF_EXPORT CFXMLParserRef CFXMLParserCreateWithDataFromURL(CFAllocatorRef allocator, CFURLRef source,
                                                          CFOptionFlags options, CFIndex nodeVersion,
                                                          CFXMLParserCallBacks *callbacks,
                                                          CFXMLParserContext *context);
CF_EXPORT Boolean CFXMLParserParse(CFXMLParserRef parser);
CF_EXPORT void CFXMLParserAbort(CFXMLParserRef parser, CFXMLParserStatusCode error, CFStringRef description);

/* What it was made with, where it is, and how it went. */
CF_EXPORT void CFXMLParserGetContext(CFXMLParserRef parser, CFXMLParserContext *context);
CF_EXPORT void CFXMLParserGetCallBacks(CFXMLParserRef parser, CFXMLParserCallBacks *callbacks);
CF_EXPORT CFURLRef CFXMLParserGetSourceURL(CFXMLParserRef parser);
CF_EXPORT CFIndex CFXMLParserGetLocation(CFXMLParserRef parser);
CF_EXPORT CFIndex CFXMLParserGetLineNumber(CFXMLParserRef parser);
CF_EXPORT void *CFXMLParserGetDocument(CFXMLParserRef parser);
CF_EXPORT CFXMLParserStatusCode CFXMLParserGetStatusCode(CFXMLParserRef parser);
CF_EXPORT CFStringRef CFXMLParserCopyErrorDescription(CFXMLParserRef parser);

/* A whole document as a tree, and as data again. An error is a dictionary
 * with these keys. */
CF_EXPORT CFXMLTreeRef CFXMLTreeCreateFromData(CFAllocatorRef allocator, CFDataRef data, CFURLRef source,
                                               CFOptionFlags options, CFIndex nodeVersion);
CF_EXPORT CFXMLTreeRef CFXMLTreeCreateFromDataWithError(CFAllocatorRef allocator, CFDataRef data, CFURLRef source,
                                                        CFOptionFlags options, CFIndex nodeVersion,
                                                        CFDictionaryRef *error);
CF_EXPORT CFXMLTreeRef CFXMLTreeCreateWithDataFromURL(CFAllocatorRef allocator, CFURLRef source,
                                                      CFOptionFlags options, CFIndex nodeVersion);
CF_EXPORT CFDataRef CFXMLTreeCreateXMLData(CFAllocatorRef allocator, CFXMLTreeRef tree);
CF_EXPORT const CFStringRef kCFXMLTreeErrorDescription;
CF_EXPORT const CFStringRef kCFXMLTreeErrorLineNumber;
CF_EXPORT const CFStringRef kCFXMLTreeErrorLocation;
CF_EXPORT const CFStringRef kCFXMLTreeErrorStatusCode;

/* A text with its special characters as entities, and back. The dictionary
 * has more entities, or is NULL. */
CF_EXPORT CFStringRef CFXMLCreateStringByEscapingEntities(CFAllocatorRef allocator, CFStringRef string,
                                                          CFDictionaryRef entities);
CF_EXPORT CFStringRef CFXMLCreateStringByUnescapingEntities(CFAllocatorRef allocator, CFStringRef string,
                                                            CFDictionaryRef entities);

CF_IMPLICIT_BRIDGING_DISABLED
CF_EXTERN_C_END

#endif
