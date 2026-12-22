#pragma once
#include <os/availability.h>
#include <ImageIO/ImageIOBase.h>

#ifdef __cplusplus
extern "C" {
#endif

struct __attribute__((objc_bridge(id))) CGImageMetadata;
typedef const struct CGImageMetadata *CGImageMetadataRef;
__attribute__((visibility("default"))) extern CFTypeID CGImageMetadataGetTypeID(void);
struct __attribute__((objc_bridge(id))) CGImageMetadata;
typedef struct CGImageMetadata *CGMutableImageMetadataRef;
__attribute__((visibility("default"))) extern CGMutableImageMetadataRef _Nonnull CGImageMetadataCreateMutable(void) API_AVAILABLE(macos(10.8), ios(7.0));
__attribute__((visibility("default"))) extern CGMutableImageMetadataRef _Nullable CGImageMetadataCreateMutableCopy(CGImageMetadataRef _Nonnull metadata) API_AVAILABLE(macos(10.8), ios(7.0));
struct __attribute__((objc_bridge(id))) CGImageMetadataTag;
typedef struct CGImageMetadataTag *CGImageMetadataTagRef;
__attribute__((visibility("default"))) extern CFTypeID CGImageMetadataTagGetTypeID(void) API_AVAILABLE(macos(10.8), ios(7.0));
__attribute__((visibility("default"))) extern const CFStringRef _Nonnull kCGImageMetadataNamespaceExif API_AVAILABLE(macos(10.8), ios(7.0));
__attribute__((visibility("default"))) extern const CFStringRef _Nonnull kCGImageMetadataNamespaceExifAux API_AVAILABLE(macos(10.8), ios(7.0));
__attribute__((visibility("default"))) extern const CFStringRef _Nonnull kCGImageMetadataNamespaceExifEX API_AVAILABLE(macos(10.9), ios(7.0));
__attribute__((visibility("default"))) extern const CFStringRef _Nonnull kCGImageMetadataNamespaceDublinCore API_AVAILABLE(macos(10.8), ios(7.0));
__attribute__((visibility("default"))) extern const CFStringRef _Nonnull kCGImageMetadataNamespaceIPTCCore API_AVAILABLE(macos(10.8), ios(7.0));
__attribute__((visibility("default"))) extern const CFStringRef _Nonnull kCGImageMetadataNamespaceIPTCExtension API_AVAILABLE(macos(10.13.4), ios(11.3));
__attribute__((visibility("default"))) extern const CFStringRef _Nonnull kCGImageMetadataNamespacePhotoshop API_AVAILABLE(macos(10.8), ios(7.0));
__attribute__((visibility("default"))) extern const CFStringRef _Nonnull kCGImageMetadataNamespaceTIFF API_AVAILABLE(macos(10.8), ios(7.0));
__attribute__((visibility("default"))) extern const CFStringRef _Nonnull kCGImageMetadataNamespaceXMPBasic API_AVAILABLE(macos(10.8), ios(7.0));
__attribute__((visibility("default"))) extern const CFStringRef _Nonnull kCGImageMetadataNamespaceXMPRights API_AVAILABLE(macos(10.8), ios(7.0));
__attribute__((visibility("default"))) extern const CFStringRef _Nonnull kCGImageMetadataPrefixExif API_AVAILABLE(macos(10.8), ios(7.0));
__attribute__((visibility("default"))) extern const CFStringRef _Nonnull kCGImageMetadataPrefixExifAux API_AVAILABLE(macos(10.8), ios(7.0));
__attribute__((visibility("default"))) extern const CFStringRef _Nonnull kCGImageMetadataPrefixExifEX API_AVAILABLE(macos(10.9), ios(7.0));
__attribute__((visibility("default"))) extern const CFStringRef _Nonnull kCGImageMetadataPrefixDublinCore API_AVAILABLE(macos(10.8), ios(7.0));
__attribute__((visibility("default"))) extern const CFStringRef _Nonnull kCGImageMetadataPrefixIPTCCore API_AVAILABLE(macos(10.8), ios(7.0));
__attribute__((visibility("default"))) extern const CFStringRef _Nonnull kCGImageMetadataPrefixIPTCExtension API_AVAILABLE(macos(10.13.4), ios(11.3));
__attribute__((visibility("default"))) extern const CFStringRef _Nonnull kCGImageMetadataPrefixPhotoshop API_AVAILABLE(macos(10.8), ios(7.0));
__attribute__((visibility("default"))) extern const CFStringRef _Nonnull kCGImageMetadataPrefixTIFF API_AVAILABLE(macos(10.8), ios(7.0));
__attribute__((visibility("default"))) extern const CFStringRef _Nonnull kCGImageMetadataPrefixXMPBasic API_AVAILABLE(macos(10.8), ios(7.0));
__attribute__((visibility("default"))) extern const CFStringRef _Nonnull kCGImageMetadataPrefixXMPRights API_AVAILABLE(macos(10.8), ios(7.0));
#ifdef __OBJC__
enum __attribute__((enum_extensibility(open))) CGImageMetadataType : int32_t;
typedef enum CGImageMetadataType CGImageMetadataType;

enum CGImageMetadataType : int32_t {
    kCGImageMetadataTypeInvalid = -1,
    kCGImageMetadataTypeDefault = 0,
    kCGImageMetadataTypeString = 1,
    kCGImageMetadataTypeArrayUnordered = 2,
    kCGImageMetadataTypeArrayOrdered = 3,
    kCGImageMetadataTypeAlternateArray = 4,
    kCGImageMetadataTypeAlternateText = 5,
    kCGImageMetadataTypeStructure = 6
};
#else
typedef int32_t CGImageMetadataType;

enum {
    kCGImageMetadataTypeInvalid = -1,
    kCGImageMetadataTypeDefault = 0,
    kCGImageMetadataTypeString = 1,
    kCGImageMetadataTypeArrayUnordered = 2,
    kCGImageMetadataTypeArrayOrdered = 3,
    kCGImageMetadataTypeAlternateArray = 4,
    kCGImageMetadataTypeAlternateText = 5,
    kCGImageMetadataTypeStructure = 6
};
#endif
__attribute__((visibility("default"))) extern CGImageMetadataTagRef _Nullable CGImageMetadataTagCreate(CFStringRef _Nonnull xmlns, CFStringRef _Nullable prefix, CFStringRef _Nonnull name, CGImageMetadataType type, CFTypeRef _Nonnull value) API_AVAILABLE(macos(10.8), ios(7.0));
__attribute__((visibility("default"))) extern CFStringRef _Nullable CGImageMetadataTagCopyNamespace(CGImageMetadataTagRef _Nonnull tag) API_AVAILABLE(macos(10.8), ios(7.0));
__attribute__((visibility("default"))) extern CFStringRef _Nullable CGImageMetadataTagCopyPrefix(CGImageMetadataTagRef _Nonnull tag) API_AVAILABLE(macos(10.8), ios(7.0));
__attribute__((visibility("default"))) extern CFStringRef _Nullable CGImageMetadataTagCopyName(CGImageMetadataTagRef _Nonnull tag) API_AVAILABLE(macos(10.8), ios(7.0));
__attribute__((visibility("default"))) extern CFTypeRef _Nullable CGImageMetadataTagCopyValue(CGImageMetadataTagRef _Nonnull tag) API_AVAILABLE(macos(10.8), ios(7.0));
__attribute__((visibility("default"))) extern CGImageMetadataType CGImageMetadataTagGetType(CGImageMetadataTagRef _Nonnull tag) API_AVAILABLE(macos(10.8), ios(7.0));
__attribute__((visibility("default"))) extern CFArrayRef _Nullable CGImageMetadataTagCopyQualifiers(CGImageMetadataTagRef _Nonnull tag) API_AVAILABLE(macos(10.8), ios(7.0));
__attribute__((visibility("default"))) extern CFArrayRef _Nullable CGImageMetadataCopyTags(CGImageMetadataRef _Nonnull metadata) API_AVAILABLE(macos(10.8), ios(7.0));
__attribute__((visibility("default"))) extern CGImageMetadataTagRef _Nullable CGImageMetadataCopyTagWithPath(CGImageMetadataRef _Nonnull metadata, CGImageMetadataTagRef _Nullable parent, CFStringRef _Nonnull path) API_AVAILABLE(macos(10.8), ios(7.0));
__attribute__((visibility("default"))) extern CFStringRef _Nullable CGImageMetadataCopyStringValueWithPath(CGImageMetadataRef _Nonnull metadata, CGImageMetadataTagRef _Nullable parent, CFStringRef _Nonnull path) API_AVAILABLE(macos(10.8), ios(7.0));
__attribute__((visibility("default"))) extern bool CGImageMetadataRegisterNamespaceForPrefix(CGMutableImageMetadataRef _Nonnull metadata, CFStringRef _Nonnull xmlns, CFStringRef _Nonnull prefix, CFErrorRef _Nullable * _Nullable err) API_AVAILABLE(macos(10.8), ios(7.0));
__attribute__((visibility("default"))) extern bool CGImageMetadataSetTagWithPath(CGMutableImageMetadataRef _Nonnull metadata, CGImageMetadataTagRef _Nullable parent, CFStringRef _Nonnull path, CGImageMetadataTagRef _Nonnull tag) API_AVAILABLE(macos(10.8), ios(7.0));
__attribute__((visibility("default"))) extern bool CGImageMetadataSetValueWithPath(CGMutableImageMetadataRef _Nonnull metadata, CGImageMetadataTagRef _Nullable parent, CFStringRef _Nonnull path, CFTypeRef _Nonnull value) API_AVAILABLE(macos(10.8), ios(7.0));
__attribute__((visibility("default"))) extern bool CGImageMetadataRemoveTagWithPath(CGMutableImageMetadataRef _Nonnull metadata, CGImageMetadataTagRef _Nullable parent, CFStringRef _Nonnull path) API_AVAILABLE(macos(10.8), ios(7.0));
typedef bool (^CGImageMetadataTagBlock)(CFStringRef _Nonnull, CGImageMetadataTagRef _Nonnull);
__attribute__((visibility("default"))) extern void CGImageMetadataEnumerateTagsUsingBlock(CGImageMetadataRef _Nonnull metadata, CFStringRef _Nullable rootPath, CFDictionaryRef _Nullable options, CGImageMetadataTagBlock _Nonnull block) API_AVAILABLE(macos(10.8), ios(7.0));
__attribute__((visibility("default"))) extern CFStringRef _Nonnull const kCGImageMetadataEnumerateRecursively API_AVAILABLE(macos(10.8), ios(7.0));
__attribute__((visibility("default"))) extern CGImageMetadataTagRef _Nullable CGImageMetadataCopyTagMatchingImageProperty(CGImageMetadataRef _Nonnull metadata, CFStringRef _Nonnull dictionaryName, CFStringRef _Nonnull propertyName) API_AVAILABLE(macos(10.8), ios(7.0));
__attribute__((visibility("default"))) extern bool CGImageMetadataSetValueMatchingImageProperty(CGMutableImageMetadataRef _Nonnull metadata, CFStringRef _Nonnull dictionaryName, CFStringRef _Nonnull propertyName, CFTypeRef _Nonnull value) API_AVAILABLE(macos(10.8), ios(7.0));
__attribute__((visibility("default"))) extern CFDataRef _Nullable CGImageMetadataCreateXMPData(CGImageMetadataRef _Nonnull metadata, CFDictionaryRef _Nullable options) API_AVAILABLE(macos(10.8), ios(7.0));
__attribute__((visibility("default"))) extern CGImageMetadataRef _Nullable CGImageMetadataCreateFromXMPData(CFDataRef _Nonnull data) API_AVAILABLE(macos(10.8), ios(7.0));
__attribute__((visibility("default"))) extern CFStringRef _Nonnull const kCFErrorDomainCGImageMetadata;
#ifdef __OBJC__
enum __attribute__((enum_extensibility(open))) CGImageMetadataErrors : int32_t;
typedef enum CGImageMetadataErrors CGImageMetadataErrors;

enum CGImageMetadataErrors : int32_t {
    kCGImageMetadataErrorUnknown = 0,
    kCGImageMetadataErrorUnsupportedFormat = 1,
    kCGImageMetadataErrorBadArgument = 2,
    kCGImageMetadataErrorConflictingArguments = 3,
    kCGImageMetadataErrorPrefixConflict = 4
};
#else
typedef int32_t CGImageMetadataErrors;

enum {
    kCGImageMetadataErrorUnknown = 0,
    kCGImageMetadataErrorUnsupportedFormat = 1,
    kCGImageMetadataErrorBadArgument = 2,
    kCGImageMetadataErrorConflictingArguments = 3,
    kCGImageMetadataErrorPrefixConflict = 4
};
#endif

#ifdef __cplusplus
}
#endif
