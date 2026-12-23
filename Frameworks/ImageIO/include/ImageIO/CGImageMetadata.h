#pragma once
#include <os/availability.h>
#include <ImageIO/ImageIOBase.h>

#ifdef __cplusplus
extern "C" {
#endif

struct __attribute__((objc_bridge(id))) CGImageMetadata;
/// The metadata of an image: a tree of tags, as XMP has it.
typedef const struct CGImageMetadata *CGImageMetadataRef;
/// Core Foundation's number for the type of metadata.
__attribute__((visibility("default"))) extern CFTypeID CGImageMetadataGetTypeID(void);
struct __attribute__((objc_bridge(id))) CGImageMetadata;
/// Metadata that can be changed.
typedef struct CGImageMetadata *CGMutableImageMetadataRef;
/// Metadata without tags.
__attribute__((visibility("default"))) extern CGMutableImageMetadataRef _Nonnull CGImageMetadataCreateMutable(void) API_AVAILABLE(macos(10.8), ios(7.0));
/// A copy that can be changed.
__attribute__((visibility("default"))) extern CGMutableImageMetadataRef _Nullable CGImageMetadataCreateMutableCopy(CGImageMetadataRef _Nonnull metadata) API_AVAILABLE(macos(10.8), ios(7.0));
struct __attribute__((objc_bridge(id))) CGImageMetadataTag;
/// A piece of metadata: a name in a namespace, and a value.
typedef struct CGImageMetadataTag *CGImageMetadataTagRef;
/// Core Foundation's number for the type of tags.
__attribute__((visibility("default"))) extern CFTypeID CGImageMetadataTagGetTypeID(void) API_AVAILABLE(macos(10.8), ios(7.0));
/// The namespace of Exif.
__attribute__((visibility("default"))) extern const CFStringRef _Nonnull kCGImageMetadataNamespaceExif API_AVAILABLE(macos(10.8), ios(7.0));
/// The namespace of Exif's additions for lenses.
__attribute__((visibility("default"))) extern const CFStringRef _Nonnull kCGImageMetadataNamespaceExifAux API_AVAILABLE(macos(10.8), ios(7.0));
/// The namespace of what Exif 2.3 added.
__attribute__((visibility("default"))) extern const CFStringRef _Nonnull kCGImageMetadataNamespaceExifEX API_AVAILABLE(macos(10.9), ios(7.0));
/// The namespace of Dublin Core.
__attribute__((visibility("default"))) extern const CFStringRef _Nonnull kCGImageMetadataNamespaceDublinCore API_AVAILABLE(macos(10.8), ios(7.0));
/// The namespace of IPTC's core.
__attribute__((visibility("default"))) extern const CFStringRef _Nonnull kCGImageMetadataNamespaceIPTCCore API_AVAILABLE(macos(10.8), ios(7.0));
/// The namespace of IPTC's extension.
__attribute__((visibility("default"))) extern const CFStringRef _Nonnull kCGImageMetadataNamespaceIPTCExtension API_AVAILABLE(macos(10.13.4), ios(11.3));
/// The namespace of Photoshop.
__attribute__((visibility("default"))) extern const CFStringRef _Nonnull kCGImageMetadataNamespacePhotoshop API_AVAILABLE(macos(10.8), ios(7.0));
/// The namespace of TIFF.
__attribute__((visibility("default"))) extern const CFStringRef _Nonnull kCGImageMetadataNamespaceTIFF API_AVAILABLE(macos(10.8), ios(7.0));
/// The namespace of XMP itself.
__attribute__((visibility("default"))) extern const CFStringRef _Nonnull kCGImageMetadataNamespaceXMPBasic API_AVAILABLE(macos(10.8), ios(7.0));
/// The namespace of XMP's rights.
__attribute__((visibility("default"))) extern const CFStringRef _Nonnull kCGImageMetadataNamespaceXMPRights API_AVAILABLE(macos(10.8), ios(7.0));
/// The prefix for the namespace of Exif.
__attribute__((visibility("default"))) extern const CFStringRef _Nonnull kCGImageMetadataPrefixExif API_AVAILABLE(macos(10.8), ios(7.0));
/// The prefix for the namespace of Exif's additions for lenses.
__attribute__((visibility("default"))) extern const CFStringRef _Nonnull kCGImageMetadataPrefixExifAux API_AVAILABLE(macos(10.8), ios(7.0));
/// The prefix for the namespace of what Exif 2.3 added.
__attribute__((visibility("default"))) extern const CFStringRef _Nonnull kCGImageMetadataPrefixExifEX API_AVAILABLE(macos(10.9), ios(7.0));
/// The prefix for the namespace of Dublin Core.
__attribute__((visibility("default"))) extern const CFStringRef _Nonnull kCGImageMetadataPrefixDublinCore API_AVAILABLE(macos(10.8), ios(7.0));
/// The prefix for the namespace of IPTC's core.
__attribute__((visibility("default"))) extern const CFStringRef _Nonnull kCGImageMetadataPrefixIPTCCore API_AVAILABLE(macos(10.8), ios(7.0));
/// The prefix for the namespace of IPTC's extension.
__attribute__((visibility("default"))) extern const CFStringRef _Nonnull kCGImageMetadataPrefixIPTCExtension API_AVAILABLE(macos(10.13.4), ios(11.3));
/// The prefix for the namespace of Photoshop.
__attribute__((visibility("default"))) extern const CFStringRef _Nonnull kCGImageMetadataPrefixPhotoshop API_AVAILABLE(macos(10.8), ios(7.0));
/// The prefix for the namespace of TIFF.
__attribute__((visibility("default"))) extern const CFStringRef _Nonnull kCGImageMetadataPrefixTIFF API_AVAILABLE(macos(10.8), ios(7.0));
/// The prefix for the namespace of XMP itself.
__attribute__((visibility("default"))) extern const CFStringRef _Nonnull kCGImageMetadataPrefixXMPBasic API_AVAILABLE(macos(10.8), ios(7.0));
/// The prefix for the namespace of XMP's rights.
__attribute__((visibility("default"))) extern const CFStringRef _Nonnull kCGImageMetadataPrefixXMPRights API_AVAILABLE(macos(10.8), ios(7.0));
#ifdef __OBJC__
enum __attribute__((enum_extensibility(open))) CGImageMetadataType : int32_t;
/// What the value of a tag is.
typedef enum CGImageMetadataType CGImageMetadataType;

enum CGImageMetadataType : int32_t {
    /// No type.
    kCGImageMetadataTypeInvalid = -1,
    /// The type that suits the value.
    kCGImageMetadataTypeDefault = 0,
    /// Text. Numbers are text too.
    kCGImageMetadataTypeString = 1,
    /// A list whose order means nothing.
    kCGImageMetadataTypeArrayUnordered = 2,
    /// A list in its order.
    kCGImageMetadataTypeArrayOrdered = 3,
    /// A list of which one is to be chosen.
    kCGImageMetadataTypeAlternateArray = 4,
    /// The same text in several languages.
    kCGImageMetadataTypeAlternateText = 5,
    /// Fields with names.
    kCGImageMetadataTypeStructure = 6
};
#else
/// What the value of a tag is.
typedef int32_t CGImageMetadataType;

enum {
    /// No type.
    kCGImageMetadataTypeInvalid = -1,
    /// The type that suits the value.
    kCGImageMetadataTypeDefault = 0,
    /// Text. Numbers are text too.
    kCGImageMetadataTypeString = 1,
    /// A list whose order means nothing.
    kCGImageMetadataTypeArrayUnordered = 2,
    /// A list in its order.
    kCGImageMetadataTypeArrayOrdered = 3,
    /// A list of which one is to be chosen.
    kCGImageMetadataTypeAlternateArray = 4,
    /// The same text in several languages.
    kCGImageMetadataTypeAlternateText = 5,
    /// Fields with names.
    kCGImageMetadataTypeStructure = 6
};
#endif
/// Makes a tag. The prefix can be left out for a namespace that is known. NULL when the value doesn't suit the type.
__attribute__((visibility("default"))) extern CGImageMetadataTagRef _Nullable CGImageMetadataTagCreate(CFStringRef _Nonnull xmlns, CFStringRef _Nullable prefix, CFStringRef _Nonnull name, CGImageMetadataType type, CFTypeRef _Nonnull value) API_AVAILABLE(macos(10.8), ios(7.0));
/// The namespace of a tag.
__attribute__((visibility("default"))) extern CFStringRef _Nullable CGImageMetadataTagCopyNamespace(CGImageMetadataTagRef _Nonnull tag) API_AVAILABLE(macos(10.8), ios(7.0));
/// The prefix for the namespace of a tag.
__attribute__((visibility("default"))) extern CFStringRef _Nullable CGImageMetadataTagCopyPrefix(CGImageMetadataTagRef _Nonnull tag) API_AVAILABLE(macos(10.8), ios(7.0));
/// The name of a tag.
__attribute__((visibility("default"))) extern CFStringRef _Nullable CGImageMetadataTagCopyName(CGImageMetadataTagRef _Nonnull tag) API_AVAILABLE(macos(10.8), ios(7.0));
/// The value of a tag: text, an array of tags, or a dictionary of tags by their names.
__attribute__((visibility("default"))) extern CFTypeRef _Nullable CGImageMetadataTagCopyValue(CGImageMetadataTagRef _Nonnull tag) API_AVAILABLE(macos(10.8), ios(7.0));
/// What the value of a tag is.
__attribute__((visibility("default"))) extern CGImageMetadataType CGImageMetadataTagGetType(CGImageMetadataTagRef _Nonnull tag) API_AVAILABLE(macos(10.8), ios(7.0));
/// The tags that say more of a tag, such as its language; NULL when there are none.
__attribute__((visibility("default"))) extern CFArrayRef _Nullable CGImageMetadataTagCopyQualifiers(CGImageMetadataTagRef _Nonnull tag) API_AVAILABLE(macos(10.8), ios(7.0));
/// The tags that aren't inside others.
__attribute__((visibility("default"))) extern CFArrayRef _Nullable CGImageMetadataCopyTags(CGImageMetadataRef _Nonnull metadata) API_AVAILABLE(macos(10.8), ios(7.0));
/// The tag at a path such as "dc:subject[0]", from the top or from a parent.
__attribute__((visibility("default"))) extern CGImageMetadataTagRef _Nullable CGImageMetadataCopyTagWithPath(CGImageMetadataRef _Nonnull metadata, CGImageMetadataTagRef _Nullable parent, CFStringRef _Nonnull path) API_AVAILABLE(macos(10.8), ios(7.0));
/// The text of the tag at a path. A list gives its first, a structure nothing.
__attribute__((visibility("default"))) extern CFStringRef _Nullable CGImageMetadataCopyStringValueWithPath(CGImageMetadataRef _Nonnull metadata, CGImageMetadataTagRef _Nullable parent, CFStringRef _Nonnull path) API_AVAILABLE(macos(10.8), ios(7.0));
/// Lets a prefix stand for a namespace in paths; false when the namespace has another one.
__attribute__((visibility("default"))) extern bool CGImageMetadataRegisterNamespaceForPrefix(CGMutableImageMetadataRef _Nonnull metadata, CFStringRef _Nonnull xmlns, CFStringRef _Nonnull prefix, CFErrorRef _Nullable * _Nullable err) API_AVAILABLE(macos(10.8), ios(7.0));
/// Puts a tag at a path; false when the path leads nowhere.
__attribute__((visibility("default"))) extern bool CGImageMetadataSetTagWithPath(CGMutableImageMetadataRef _Nonnull metadata, CGImageMetadataTagRef _Nullable parent, CFStringRef _Nonnull path, CGImageMetadataTagRef _Nonnull tag) API_AVAILABLE(macos(10.8), ios(7.0));
/// Puts a value at a path, and makes the structures on the way.
__attribute__((visibility("default"))) extern bool CGImageMetadataSetValueWithPath(CGMutableImageMetadataRef _Nonnull metadata, CGImageMetadataTagRef _Nullable parent, CFStringRef _Nonnull path, CFTypeRef _Nonnull value) API_AVAILABLE(macos(10.8), ios(7.0));
/// Takes a tag away; false when there is none.
__attribute__((visibility("default"))) extern bool CGImageMetadataRemoveTagWithPath(CGMutableImageMetadataRef _Nonnull metadata, CGImageMetadataTagRef _Nullable parent, CFStringRef _Nonnull path) API_AVAILABLE(macos(10.8), ios(7.0));
/// Gets a path and its tag; false ends the enumeration.
typedef bool (^CGImageMetadataTagBlock)(CFStringRef _Nonnull, CGImageMetadataTagRef _Nonnull);
/// Calls a block for each tag below a path, or for all.
__attribute__((visibility("default"))) extern void CGImageMetadataEnumerateTagsUsingBlock(CGImageMetadataRef _Nonnull metadata, CFStringRef _Nullable rootPath, CFDictionaryRef _Nullable options, CGImageMetadataTagBlock _Nonnull block) API_AVAILABLE(macos(10.8), ios(7.0));
/// An option: whether tags inside others are enumerated too.
__attribute__((visibility("default"))) extern CFStringRef _Nonnull const kCGImageMetadataEnumerateRecursively API_AVAILABLE(macos(10.8), ios(7.0));
/// The tag that says the same as a property of an image.
__attribute__((visibility("default"))) extern CGImageMetadataTagRef _Nullable CGImageMetadataCopyTagMatchingImageProperty(CGImageMetadataRef _Nonnull metadata, CFStringRef _Nonnull dictionaryName, CFStringRef _Nonnull propertyName) API_AVAILABLE(macos(10.8), ios(7.0));
/// Sets the tag that says the same as a property; false when no tag does.
__attribute__((visibility("default"))) extern bool CGImageMetadataSetValueMatchingImageProperty(CGMutableImageMetadataRef _Nonnull metadata, CFStringRef _Nonnull dictionaryName, CFStringRef _Nonnull propertyName, CFTypeRef _Nonnull value) API_AVAILABLE(macos(10.8), ios(7.0));
/// The metadata as a packet of XMP; empty when there are no tags.
__attribute__((visibility("default"))) extern CFDataRef _Nullable CGImageMetadataCreateXMPData(CGImageMetadataRef _Nonnull metadata, CFDictionaryRef _Nullable options) API_AVAILABLE(macos(10.8), ios(7.0));
/// The metadata of a packet of XMP; NULL when it can't be read.
__attribute__((visibility("default"))) extern CGImageMetadataRef _Nullable CGImageMetadataCreateFromXMPData(CFDataRef _Nonnull data) API_AVAILABLE(macos(10.8), ios(7.0));
/// The domain of errors about metadata.
__attribute__((visibility("default"))) extern CFStringRef _Nonnull const kCFErrorDomainCGImageMetadata;
#ifdef __OBJC__
enum __attribute__((enum_extensibility(open))) CGImageMetadataErrors : int32_t;
/// What went wrong with metadata.
typedef enum CGImageMetadataErrors CGImageMetadataErrors;

enum CGImageMetadataErrors : int32_t {
    /// Something else.
    kCGImageMetadataErrorUnknown = 0,
    /// The format can't have it.
    kCGImageMetadataErrorUnsupportedFormat = 1,
    /// An argument has no sense.
    kCGImageMetadataErrorBadArgument = 2,
    /// Two of the options don't go together.
    kCGImageMetadataErrorConflictingArguments = 3,
    /// The namespace already has another prefix.
    kCGImageMetadataErrorPrefixConflict = 4
};
#else
/// What went wrong with metadata.
typedef int32_t CGImageMetadataErrors;

enum {
    /// Something else.
    kCGImageMetadataErrorUnknown = 0,
    /// The format can't have it.
    kCGImageMetadataErrorUnsupportedFormat = 1,
    /// An argument has no sense.
    kCGImageMetadataErrorBadArgument = 2,
    /// Two of the options don't go together.
    kCGImageMetadataErrorConflictingArguments = 3,
    /// The namespace already has another prefix.
    kCGImageMetadataErrorPrefixConflict = 4
};
#endif

#ifdef __cplusplus
}
#endif
