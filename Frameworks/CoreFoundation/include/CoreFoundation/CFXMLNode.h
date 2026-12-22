#pragma once
#include <os/availability.h>
#include <TargetConditionals.h>

#define __COREFOUNDATION_CFXMLNODE__ 1

#include <CoreFoundation/CFArray.h>
#include <CoreFoundation/CFDictionary.h>
#include <CoreFoundation/CFString.h>
#include <CoreFoundation/CFTree.h>
#include <CoreFoundation/CFURL.h>

#define __CFXMLNode_DEPRECATION_MSG "CFXMLNode is deprecated, use NSXMLParser, NSXMLDocument or libxml2 library instead"

#ifdef __cplusplus
extern "C" {
#endif

#ifdef __OBJC__

enum __attribute__((enum_extensibility(open))) : CFIndex {
    kCFXMLNodeCurrentVersion = 1
};
#else

enum {
    kCFXMLNodeCurrentVersion = 1
};
#endif
struct __CFXMLNode;
typedef const struct __CFXMLNode *CFXMLNodeRef;
typedef CFTreeRef CFXMLTreeRef;
#ifdef __OBJC__
enum __attribute__((enum_extensibility(open))) CFXMLNodeTypeCode : CFIndex;
typedef enum CFXMLNodeTypeCode CFXMLNodeTypeCode;

enum CFXMLNodeTypeCode : CFIndex {
    kCFXMLNodeTypeDocument = 1,
    kCFXMLNodeTypeElement = 2,
    kCFXMLNodeTypeAttribute = 3,
    kCFXMLNodeTypeProcessingInstruction = 4,
    kCFXMLNodeTypeComment = 5,
    kCFXMLNodeTypeText = 6,
    kCFXMLNodeTypeCDATASection = 7,
    kCFXMLNodeTypeDocumentFragment = 8,
    kCFXMLNodeTypeEntity = 9,
    kCFXMLNodeTypeEntityReference = 10,
    kCFXMLNodeTypeDocumentType = 11,
    kCFXMLNodeTypeWhitespace = 12,
    kCFXMLNodeTypeNotation = 13,
    kCFXMLNodeTypeElementTypeDeclaration = 14,
    kCFXMLNodeTypeAttributeListDeclaration = 15
};
#else
typedef CFIndex CFXMLNodeTypeCode;

enum {
    kCFXMLNodeTypeDocument = 1,
    kCFXMLNodeTypeElement = 2,
    kCFXMLNodeTypeAttribute = 3,
    kCFXMLNodeTypeProcessingInstruction = 4,
    kCFXMLNodeTypeComment = 5,
    kCFXMLNodeTypeText = 6,
    kCFXMLNodeTypeCDATASection = 7,
    kCFXMLNodeTypeDocumentFragment = 8,
    kCFXMLNodeTypeEntity = 9,
    kCFXMLNodeTypeEntityReference = 10,
    kCFXMLNodeTypeDocumentType = 11,
    kCFXMLNodeTypeWhitespace = 12,
    kCFXMLNodeTypeNotation = 13,
    kCFXMLNodeTypeElementTypeDeclaration = 14,
    kCFXMLNodeTypeAttributeListDeclaration = 15
};
#endif

typedef struct {
    CFDictionaryRef attributes;
    CFArrayRef attributeOrder;
    Boolean isEmpty;
    char _reserved[3];
} CFXMLElementInfo;

typedef struct {
    CFStringRef dataString;
} CFXMLProcessingInstructionInfo;

typedef struct {
    CFURLRef sourceURL;
    CFStringEncoding encoding;
} CFXMLDocumentInfo;

typedef struct {
    CFURLRef systemID;
    CFStringRef publicID;
} CFXMLExternalID;

typedef struct {
    CFXMLExternalID externalID;
} CFXMLDocumentTypeInfo;

typedef struct {
    CFXMLExternalID externalID;
} CFXMLNotationInfo;

typedef struct {
    CFStringRef contentDescription;
} CFXMLElementTypeDeclarationInfo;

typedef struct {
    CFStringRef attributeName;
    CFStringRef typeString;
    CFStringRef defaultString;
} CFXMLAttributeDeclarationInfo;

typedef struct {
    CFIndex numberOfAttributes;
    CFXMLAttributeDeclarationInfo *attributes;
} CFXMLAttributeListDeclarationInfo;
#ifdef __OBJC__
enum __attribute__((enum_extensibility(open))) CFXMLEntityTypeCode : CFIndex;
typedef enum CFXMLEntityTypeCode CFXMLEntityTypeCode;

enum CFXMLEntityTypeCode : CFIndex {
    kCFXMLEntityTypeParameter,
    kCFXMLEntityTypeParsedInternal,
    kCFXMLEntityTypeParsedExternal,
    kCFXMLEntityTypeUnparsed,
    kCFXMLEntityTypeCharacter
};
#else
typedef CFIndex CFXMLEntityTypeCode;

enum {
    kCFXMLEntityTypeParameter,
    kCFXMLEntityTypeParsedInternal,
    kCFXMLEntityTypeParsedExternal,
    kCFXMLEntityTypeUnparsed,
    kCFXMLEntityTypeCharacter
};
#endif

typedef struct {
    CFXMLEntityTypeCode entityType;
    CFStringRef replacementText;
    CFXMLExternalID entityID;
    CFStringRef notationName;
} CFXMLEntityInfo;

typedef struct {
    CFXMLEntityTypeCode entityType;
} CFXMLEntityReferenceInfo;
extern CFTypeID CFXMLNodeGetTypeID(void) API_DEPRECATED("No longer supported.", macos(10.0, 10.8), ios(2.0, 6.0), watchos(2.0, 2.0), tvos(9.0, 9.0));
extern CFXMLNodeRef CFXMLNodeCreate(CFAllocatorRef alloc, CFXMLNodeTypeCode xmlType, CFStringRef dataString, const void *additionalInfoPtr, CFIndex version) API_DEPRECATED("No longer supported.", macos(10.0, 10.8), ios(2.0, 6.0), watchos(2.0, 2.0), tvos(9.0, 9.0));
extern CFXMLNodeRef CFXMLNodeCreateCopy(CFAllocatorRef alloc, CFXMLNodeRef origNode) API_DEPRECATED("No longer supported.", macos(10.0, 10.8), ios(2.0, 6.0), watchos(2.0, 2.0), tvos(9.0, 9.0));
extern CFXMLNodeTypeCode CFXMLNodeGetTypeCode(CFXMLNodeRef node) API_DEPRECATED("No longer supported.", macos(10.0, 10.8), ios(2.0, 6.0), watchos(2.0, 2.0), tvos(9.0, 9.0));
extern CFStringRef CFXMLNodeGetString(CFXMLNodeRef node) API_DEPRECATED("No longer supported.", macos(10.0, 10.8), ios(2.0, 6.0), watchos(2.0, 2.0), tvos(9.0, 9.0));
extern const void *CFXMLNodeGetInfoPtr(CFXMLNodeRef node) API_DEPRECATED("No longer supported.", macos(10.0, 10.8), ios(2.0, 6.0), watchos(2.0, 2.0), tvos(9.0, 9.0));
extern CFIndex CFXMLNodeGetVersion(CFXMLNodeRef node) API_DEPRECATED("No longer supported.", macos(10.0, 10.8), ios(2.0, 6.0), watchos(2.0, 2.0), tvos(9.0, 9.0));
extern CFXMLTreeRef CFXMLTreeCreateWithNode(CFAllocatorRef allocator, CFXMLNodeRef node) API_DEPRECATED("No longer supported.", macos(10.0, 10.8), ios(2.0, 6.0), watchos(2.0, 2.0), tvos(9.0, 9.0));
extern CFXMLNodeRef CFXMLTreeGetNode(CFXMLTreeRef xmlTree) API_DEPRECATED("No longer supported.", macos(10.0, 10.8), ios(2.0, 6.0), watchos(2.0, 2.0), tvos(9.0, 9.0));

#ifdef __cplusplus
}
#endif
