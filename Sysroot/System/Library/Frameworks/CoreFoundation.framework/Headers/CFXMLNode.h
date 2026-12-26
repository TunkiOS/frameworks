/* The nodes of an XML document: a kind, a string (a name or a text), and
 * what else that kind has. Deprecated in favor of Foundation's. See
 * "CFXMLNode" in Apple's Core Foundation documentation, and XML 1.0. */
#ifndef _SYSROOT_CF_XMLNODE_H
#define _SYSROOT_CF_XMLNODE_H

#include <CoreFoundation/CFArray.h>
#include <CoreFoundation/CFBase.h>
#include <CoreFoundation/CFDictionary.h>
#include <CoreFoundation/CFString.h>
#include <CoreFoundation/CFTree.h>
#include <CoreFoundation/CFURL.h>

CF_EXTERN_C_BEGIN
CF_IMPLICIT_BRIDGING_ENABLED

typedef const struct __CFXMLNode *CFXMLNodeRef;
/* A document is a tree whose nodes have these for values. */
typedef CFTreeRef CFXMLTreeRef;

/* The layout of the structures below. */
CF_ENUM(CFIndex) {
    kCFXMLNodeCurrentVersion = 1
};

/* The kinds, with the structure of each in a comment. The string is a name,
 * the text itself, or for a document nothing. */
typedef CF_ENUM(CFIndex, CFXMLNodeTypeCode) {
    kCFXMLNodeTypeDocument = 1,                 /* CFXMLDocumentInfo */
    kCFXMLNodeTypeElement = 2,                  /* CFXMLElementInfo */
    kCFXMLNodeTypeAttribute = 3,                /* not used */
    kCFXMLNodeTypeProcessingInstruction = 4,    /* CFXMLProcessingInstructionInfo */
    kCFXMLNodeTypeComment = 5,
    kCFXMLNodeTypeText = 6,
    kCFXMLNodeTypeCDATASection = 7,
    kCFXMLNodeTypeDocumentFragment = 8,
    kCFXMLNodeTypeEntity = 9,                   /* CFXMLEntityInfo */
    kCFXMLNodeTypeEntityReference = 10,         /* CFXMLEntityReferenceInfo */
    kCFXMLNodeTypeDocumentType = 11,            /* CFXMLDocumentTypeInfo */
    kCFXMLNodeTypeWhitespace = 12,
    kCFXMLNodeTypeNotation = 13,                /* CFXMLNotationInfo */
    kCFXMLNodeTypeElementTypeDeclaration = 14,  /* CFXMLElementTypeDeclarationInfo */
    kCFXMLNodeTypeAttributeListDeclaration = 15 /* CFXMLAttributeListDeclarationInfo */
};

/* Of the document, its elements and instructions. */
typedef struct {
    CFURLRef sourceURL;
    CFStringEncoding encoding;
} CFXMLDocumentInfo;
typedef struct {
    CFDictionaryRef attributes;
    CFArrayRef attributeOrder;
    Boolean isEmpty;
    char _reserved[3];
} CFXMLElementInfo;
typedef struct {
    CFStringRef dataString;
} CFXMLProcessingInstructionInfo;

/* Of the document type definition. An external identifier is a system's, a
 * public one, or both. */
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

/* Of entities: replaced by a text here or elsewhere, a character, or
 * something that is not XML. */
typedef CF_ENUM(CFIndex, CFXMLEntityTypeCode) {
    kCFXMLEntityTypeParameter = 0,
    kCFXMLEntityTypeParsedInternal = 1,
    kCFXMLEntityTypeParsedExternal = 2,
    kCFXMLEntityTypeUnparsed = 3,
    kCFXMLEntityTypeCharacter = 4
};
typedef struct {
    CFXMLEntityTypeCode entityType;
    CFStringRef replacementText;
    CFXMLExternalID entityID;
    CFStringRef notationName;
} CFXMLEntityInfo;
typedef struct {
    CFXMLEntityTypeCode entityType;
} CFXMLEntityReferenceInfo;

/* Nodes, and a tree with one for its value. */
CF_EXPORT CFTypeID CFXMLNodeGetTypeID(void);
CF_EXPORT CFXMLNodeRef CFXMLNodeCreate(CFAllocatorRef allocator, CFXMLNodeTypeCode kind, CFStringRef string,
                                       const void *information, CFIndex version);
CF_EXPORT CFXMLNodeRef CFXMLNodeCreateCopy(CFAllocatorRef allocator, CFXMLNodeRef node);
CF_EXPORT CFXMLNodeTypeCode CFXMLNodeGetTypeCode(CFXMLNodeRef node);
CF_EXPORT CFStringRef CFXMLNodeGetString(CFXMLNodeRef node);
CF_EXPORT const void *CFXMLNodeGetInfoPtr(CFXMLNodeRef node);
CF_EXPORT CFIndex CFXMLNodeGetVersion(CFXMLNodeRef node);
CF_EXPORT CFXMLTreeRef CFXMLTreeCreateWithNode(CFAllocatorRef allocator, CFXMLNodeRef node);
CF_EXPORT CFXMLNodeRef CFXMLTreeGetNode(CFXMLTreeRef tree);

CF_IMPLICIT_BRIDGING_DISABLED
CF_EXTERN_C_END

#endif
