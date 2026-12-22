// Placeholder bodies for what ImageIO declares and this repository has not written yet.
// Written by Scripts/scaffold-framework.py.
#import <ImageIO/ImageIO.h>

// The frameworks the headers build on.
__asm__(".linker_option \"-framework\", \"CoreFoundation\"");
__asm__(".linker_option \"-framework\", \"CoreGraphics\"");

#include <stdio.h>
#include <stdlib.h>

__attribute__((noreturn, unused)) static void Stop(const char *name) {
    fprintf(stderr, "ImageIO: %s is not implemented\n", name);
    abort();
}

OSStatus CGAnimateImageAtURLWithBlock(CFURLRef _Nonnull url, CFDictionaryRef _Nullable options, CGImageSourceAnimationBlock _Nonnull block) { Stop(__func__); }
OSStatus CGAnimateImageDataWithBlock(CFDataRef _Nonnull data, CFDictionaryRef _Nullable options, CGImageSourceAnimationBlock _Nonnull block) { Stop(__func__); }
void CGImageDestinationAddAuxiliaryDataInfo(CGImageDestinationRef _Nonnull idst, CFStringRef _Nonnull auxiliaryImageDataType, CFDictionaryRef _Nonnull auxiliaryDataInfoDictionary) { Stop(__func__); }
void CGImageDestinationAddImage(CGImageDestinationRef _Nonnull idst, CGImageRef _Nonnull image, CFDictionaryRef _Nullable properties) { Stop(__func__); }
void CGImageDestinationAddImageAndMetadata(CGImageDestinationRef _Nonnull idst, CGImageRef _Nonnull image, CGImageMetadataRef _Nullable metadata, CFDictionaryRef _Nullable options) { Stop(__func__); }
void CGImageDestinationAddImageFromSource(CGImageDestinationRef _Nonnull idst, CGImageSourceRef _Nonnull isrc, size_t index, CFDictionaryRef _Nullable properties) { Stop(__func__); }
bool CGImageDestinationCopyImageSource(CGImageDestinationRef _Nonnull idst, CGImageSourceRef _Nonnull isrc, CFDictionaryRef _Nullable options, CFErrorRef _Nullable * _Nullable err) { Stop(__func__); }
CFArrayRef _Nonnull CGImageDestinationCopyTypeIdentifiers(void) { Stop(__func__); }
CGImageDestinationRef _Nullable CGImageDestinationCreateWithData(CFMutableDataRef _Nonnull data, CFStringRef _Nonnull type, size_t count, CFDictionaryRef _Nullable options) { Stop(__func__); }
CGImageDestinationRef _Nullable CGImageDestinationCreateWithDataConsumer(CGDataConsumerRef _Nonnull consumer, CFStringRef _Nonnull type, size_t count, CFDictionaryRef _Nullable options) { Stop(__func__); }
CGImageDestinationRef _Nullable CGImageDestinationCreateWithURL(CFURLRef _Nonnull url, CFStringRef _Nonnull type, size_t count, CFDictionaryRef _Nullable options) { Stop(__func__); }
bool CGImageDestinationFinalize(CGImageDestinationRef _Nonnull idst) { Stop(__func__); }
CFTypeID CGImageDestinationGetTypeID(void) { Stop(__func__); }
void CGImageDestinationSetProperties(CGImageDestinationRef _Nonnull idst, CFDictionaryRef _Nullable properties) { Stop(__func__); }
CFStringRef _Nullable CGImageMetadataCopyStringValueWithPath(CGImageMetadataRef _Nonnull metadata, CGImageMetadataTagRef _Nullable parent, CFStringRef _Nonnull path) { Stop(__func__); }
CGImageMetadataTagRef _Nullable CGImageMetadataCopyTagMatchingImageProperty(CGImageMetadataRef _Nonnull metadata, CFStringRef _Nonnull dictionaryName, CFStringRef _Nonnull propertyName) { Stop(__func__); }
CGImageMetadataTagRef _Nullable CGImageMetadataCopyTagWithPath(CGImageMetadataRef _Nonnull metadata, CGImageMetadataTagRef _Nullable parent, CFStringRef _Nonnull path) { Stop(__func__); }
CFArrayRef _Nullable CGImageMetadataCopyTags(CGImageMetadataRef _Nonnull metadata) { Stop(__func__); }
CGImageMetadataRef _Nullable CGImageMetadataCreateFromXMPData(CFDataRef _Nonnull data) { Stop(__func__); }
CGMutableImageMetadataRef _Nonnull CGImageMetadataCreateMutable(void) { Stop(__func__); }
CGMutableImageMetadataRef _Nullable CGImageMetadataCreateMutableCopy(CGImageMetadataRef _Nonnull metadata) { Stop(__func__); }
CFDataRef _Nullable CGImageMetadataCreateXMPData(CGImageMetadataRef _Nonnull metadata, CFDictionaryRef _Nullable options) { Stop(__func__); }
void CGImageMetadataEnumerateTagsUsingBlock(CGImageMetadataRef _Nonnull metadata, CFStringRef _Nullable rootPath, CFDictionaryRef _Nullable options, CGImageMetadataTagBlock _Nonnull block) { Stop(__func__); }
CFTypeID CGImageMetadataGetTypeID(void) { Stop(__func__); }
bool CGImageMetadataRegisterNamespaceForPrefix(CGMutableImageMetadataRef _Nonnull metadata, CFStringRef _Nonnull xmlns, CFStringRef _Nonnull prefix, CFErrorRef _Nullable * _Nullable err) { Stop(__func__); }
bool CGImageMetadataRemoveTagWithPath(CGMutableImageMetadataRef _Nonnull metadata, CGImageMetadataTagRef _Nullable parent, CFStringRef _Nonnull path) { Stop(__func__); }
bool CGImageMetadataSetTagWithPath(CGMutableImageMetadataRef _Nonnull metadata, CGImageMetadataTagRef _Nullable parent, CFStringRef _Nonnull path, CGImageMetadataTagRef _Nonnull tag) { Stop(__func__); }
bool CGImageMetadataSetValueMatchingImageProperty(CGMutableImageMetadataRef _Nonnull metadata, CFStringRef _Nonnull dictionaryName, CFStringRef _Nonnull propertyName, CFTypeRef _Nonnull value) { Stop(__func__); }
bool CGImageMetadataSetValueWithPath(CGMutableImageMetadataRef _Nonnull metadata, CGImageMetadataTagRef _Nullable parent, CFStringRef _Nonnull path, CFTypeRef _Nonnull value) { Stop(__func__); }
CFStringRef _Nullable CGImageMetadataTagCopyName(CGImageMetadataTagRef _Nonnull tag) { Stop(__func__); }
CFStringRef _Nullable CGImageMetadataTagCopyNamespace(CGImageMetadataTagRef _Nonnull tag) { Stop(__func__); }
CFStringRef _Nullable CGImageMetadataTagCopyPrefix(CGImageMetadataTagRef _Nonnull tag) { Stop(__func__); }
CFArrayRef _Nullable CGImageMetadataTagCopyQualifiers(CGImageMetadataTagRef _Nonnull tag) { Stop(__func__); }
CFTypeRef _Nullable CGImageMetadataTagCopyValue(CGImageMetadataTagRef _Nonnull tag) { Stop(__func__); }
CGImageMetadataTagRef _Nullable CGImageMetadataTagCreate(CFStringRef _Nonnull xmlns, CFStringRef _Nullable prefix, CFStringRef _Nonnull name, CGImageMetadataType type, CFTypeRef _Nonnull value) { Stop(__func__); }
CGImageMetadataType CGImageMetadataTagGetType(CGImageMetadataTagRef _Nonnull tag) { Stop(__func__); }
CFTypeID CGImageMetadataTagGetTypeID(void) { Stop(__func__); }
CFDictionaryRef _Nullable CGImageSourceCopyAuxiliaryDataInfoAtIndex(CGImageSourceRef _Nonnull isrc, size_t index, CFStringRef _Nonnull auxiliaryImageDataType) { Stop(__func__); }
CGImageMetadataRef _Nullable CGImageSourceCopyMetadataAtIndex(CGImageSourceRef _Nonnull isrc, size_t index, CFDictionaryRef _Nullable options) { Stop(__func__); }
CFDictionaryRef _Nullable CGImageSourceCopyProperties(CGImageSourceRef _Nonnull isrc, CFDictionaryRef _Nullable options) { Stop(__func__); }
CFDictionaryRef _Nullable CGImageSourceCopyPropertiesAtIndex(CGImageSourceRef _Nonnull isrc, size_t index, CFDictionaryRef _Nullable options) { Stop(__func__); }
CFArrayRef _Nonnull CGImageSourceCopyTypeIdentifiers(void) { Stop(__func__); }
CGImageRef _Nullable CGImageSourceCreateImageAtIndex(CGImageSourceRef _Nonnull isrc, size_t index, CFDictionaryRef _Nullable options) { Stop(__func__); }
CGImageSourceRef _Nonnull CGImageSourceCreateIncremental(CFDictionaryRef _Nullable options) { Stop(__func__); }
CGImageRef _Nullable CGImageSourceCreateThumbnailAtIndex(CGImageSourceRef _Nonnull isrc, size_t index, CFDictionaryRef _Nullable options) { Stop(__func__); }
CGImageSourceRef _Nullable CGImageSourceCreateWithData(CFDataRef _Nonnull data, CFDictionaryRef _Nullable options) { Stop(__func__); }
CGImageSourceRef _Nullable CGImageSourceCreateWithDataProvider(CGDataProviderRef _Nonnull provider, CFDictionaryRef _Nullable options) { Stop(__func__); }
CGImageSourceRef _Nullable CGImageSourceCreateWithURL(CFURLRef _Nonnull url, CFDictionaryRef _Nullable options) { Stop(__func__); }
size_t CGImageSourceGetCount(CGImageSourceRef _Nonnull isrc) { Stop(__func__); }
size_t CGImageSourceGetPrimaryImageIndex(CGImageSourceRef _Nonnull isrc) { Stop(__func__); }
CGImageSourceStatus CGImageSourceGetStatus(CGImageSourceRef _Nonnull isrc) { Stop(__func__); }
CGImageSourceStatus CGImageSourceGetStatusAtIndex(CGImageSourceRef _Nonnull isrc, size_t index) { Stop(__func__); }
CFStringRef _Nullable CGImageSourceGetType(CGImageSourceRef _Nonnull isrc) { Stop(__func__); }
CFTypeID CGImageSourceGetTypeID(void) { Stop(__func__); }
void CGImageSourceRemoveCacheAtIndex(CGImageSourceRef _Nonnull isrc, size_t index) { Stop(__func__); }
OSStatus CGImageSourceSetAllowableTypes(CFArrayRef _Nonnull allowableTypes) { Stop(__func__); }
void CGImageSourceUpdateData(CGImageSourceRef _Nonnull isrc, CFDataRef _Nonnull data, bool final) { Stop(__func__); }
void CGImageSourceUpdateDataProvider(CGImageSourceRef _Nonnull isrc, CGDataProviderRef _Nonnull provider, bool final) { Stop(__func__); }
