// Placeholder bodies for what LatentSemanticMapping declares and this repository has not written yet.
// Written by Scripts/scaffold-framework.py.
#import <LatentSemanticMapping/LatentSemanticMapping.h>

// The frameworks the headers build on.
__asm__(".linker_option \"-framework\", \"Carbon\"");
__asm__(".linker_option \"-framework\", \"CoreFoundation\"");

#include <stdio.h>
#include <stdlib.h>

__attribute__((noreturn, unused)) static void Stop(const char *name) {
    fprintf(stderr, "LatentSemanticMapping: %s is not implemented\n", name);
    abort();
}

LSMCategory LSMMapAddCategory(LSMMapRef _Nonnull mapref) { Stop(__func__); }
OSStatus LSMMapAddText(LSMMapRef _Nonnull mapref, LSMTextRef _Nonnull textref, LSMCategory category) { Stop(__func__); }
OSStatus LSMMapAddTextWithWeight(LSMMapRef _Nonnull mapref, LSMTextRef _Nonnull textref, LSMCategory category, float weight) { Stop(__func__); }
OSStatus LSMMapApplyClusters(LSMMapRef _Nonnull mapref, CFArrayRef _Nonnull clusters) { Stop(__func__); }
OSStatus LSMMapCompile(LSMMapRef _Nonnull mapref) { Stop(__func__); }
LSMMapRef _Nonnull LSMMapCreate(CFAllocatorRef _Nullable alloc, CFOptionFlags flags) { Stop(__func__); }
CFArrayRef _Nullable LSMMapCreateClusters(CFAllocatorRef _Nullable alloc, LSMMapRef _Nonnull mapref, CFArrayRef _Nullable subset, CFIndex numClusters, CFOptionFlags flags) { Stop(__func__); }
LSMMapRef _Nullable LSMMapCreateFromURL(CFAllocatorRef _Nullable alloc, CFURLRef _Nonnull file, CFOptionFlags flags) { Stop(__func__); }
CFIndex LSMMapGetCategoryCount(LSMMapRef _Nonnull mapref) { Stop(__func__); }
CFDictionaryRef _Nonnull LSMMapGetProperties(LSMMapRef _Nonnull mapref) { Stop(__func__); }
CFTypeID LSMMapGetTypeID(void) { Stop(__func__); }
void LSMMapSetProperties(LSMMapRef _Nonnull mapref, CFDictionaryRef _Nonnull properties) { Stop(__func__); }
OSStatus LSMMapSetStopWords(LSMMapRef _Nonnull mapref, LSMTextRef _Nonnull textref) { Stop(__func__); }
OSStatus LSMMapStartTraining(LSMMapRef _Nonnull mapref) { Stop(__func__); }
OSStatus LSMMapWriteToStream(LSMMapRef _Nonnull mapref, LSMTextRef _Nullable textref, CFWriteStreamRef _Nonnull stream, CFOptionFlags options) { Stop(__func__); }
OSStatus LSMMapWriteToURL(LSMMapRef _Nonnull mapref, CFURLRef _Nonnull file, CFOptionFlags flags) { Stop(__func__); }
CFDataRef _Nullable LSMResultCopyToken(LSMResultRef _Nonnull result, CFIndex n) { Stop(__func__); }
CFArrayRef _Nullable LSMResultCopyTokenCluster(LSMResultRef _Nonnull result, CFIndex n) { Stop(__func__); }
CFStringRef _Nullable LSMResultCopyWord(LSMResultRef _Nonnull result, CFIndex n) { Stop(__func__); }
CFArrayRef _Nullable LSMResultCopyWordCluster(LSMResultRef _Nonnull result, CFIndex n) { Stop(__func__); }
LSMResultRef _Nonnull LSMResultCreate(CFAllocatorRef _Nullable alloc, LSMMapRef _Nonnull mapref, LSMTextRef _Nonnull textref, CFIndex numResults, CFOptionFlags flags) { Stop(__func__); }
LSMCategory LSMResultGetCategory(LSMResultRef _Nonnull result, CFIndex n) { Stop(__func__); }
CFIndex LSMResultGetCount(LSMResultRef _Nonnull result) { Stop(__func__); }
float LSMResultGetScore(LSMResultRef _Nonnull result, CFIndex n) { Stop(__func__); }
CFTypeID LSMResultGetTypeID(void) { Stop(__func__); }
OSStatus LSMTextAddToken(LSMTextRef _Nonnull textref, CFDataRef _Nonnull token) { Stop(__func__); }
OSStatus LSMTextAddWord(LSMTextRef _Nonnull textref, CFStringRef _Nonnull word) { Stop(__func__); }
OSStatus LSMTextAddWords(LSMTextRef _Nonnull textref, CFStringRef _Nonnull words, CFLocaleRef _Nullable locale, CFOptionFlags flags) { Stop(__func__); }
LSMTextRef _Nonnull LSMTextCreate(CFAllocatorRef _Nullable alloc, LSMMapRef _Nonnull mapref) { Stop(__func__); }
CFTypeID LSMTextGetTypeID(void) { Stop(__func__); }
