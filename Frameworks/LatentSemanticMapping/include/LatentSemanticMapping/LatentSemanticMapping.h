#pragma once
#include <os/availability.h>
#include <CoreFoundation/CoreFoundation.h>
#include <TargetConditionals.h>
#include <Carbon/Carbon.h>
#include <stdio.h>
#include <stdint.h>

#ifdef __cplusplus
extern "C" {
#endif

enum {
    kLSMMapOutOfState = -6640,
    kLSMMapNoSuchCategory = -6641,
    kLSMMapWriteError = -6642,
    kLSMMapBadPath = -6643,
    kLSMMapBadCluster = -6644,
    kLSMMapOverflow = -6645
};
struct __attribute__((objc_bridge(id))) __LSMMap;
typedef struct __LSMMap *LSMMapRef;
CFTypeID LSMMapGetTypeID(void);
struct __attribute__((objc_bridge(id))) __LSMText;
typedef struct __LSMText *LSMTextRef;
CFTypeID LSMTextGetTypeID(void);
struct __attribute__((objc_bridge(id))) __LSMResult;
typedef struct __LSMResult *LSMResultRef;
CFTypeID LSMResultGetTypeID(void);
typedef uint32_t LSMCategory;
LSMMapRef _Nonnull LSMMapCreate(CFAllocatorRef _Nullable alloc, CFOptionFlags flags);

enum {
    kLSMMapPairs = 1,
    kLSMMapTriplets = 2,
    kLSMMapHashText = 256
};
void LSMMapSetProperties(LSMMapRef _Nonnull mapref, CFDictionaryRef _Nonnull properties);
CFDictionaryRef _Nonnull LSMMapGetProperties(LSMMapRef _Nonnull mapref);

#define kLSMAlgorithmKey CFSTR("LSMAlgorithm")
#define kLSMAlgorithmDense CFSTR("LSMAlgorithmDense")
#define kLSMAlgorithmSparse CFSTR("LSMAlgorithmSparse")
#define kLSMPrecisionKey CFSTR("LSMPrecision")
#define kLSMPrecisionFloat CFSTR("LSMPrecisionFloat")
#define kLSMPrecisionDouble CFSTR("LSMPrecisionDouble")
#define kLSMDimensionKey CFSTR("LSMDimension")
#define kLSMIterationsKey CFSTR("LSMIterations")
#define kLSMSweepAgeKey CFSTR("LSMSweepAge")
#define kLSMSweepCutoffKey CFSTR("LSMSweepCutoff")

OSStatus LSMMapStartTraining(LSMMapRef _Nonnull mapref);
LSMCategory LSMMapAddCategory(LSMMapRef _Nonnull mapref);
CFIndex LSMMapGetCategoryCount(LSMMapRef _Nonnull mapref);
OSStatus LSMMapSetStopWords(LSMMapRef _Nonnull mapref, LSMTextRef _Nonnull textref);
OSStatus LSMMapAddText(LSMMapRef _Nonnull mapref, LSMTextRef _Nonnull textref, LSMCategory category);
OSStatus LSMMapAddTextWithWeight(LSMMapRef _Nonnull mapref, LSMTextRef _Nonnull textref, LSMCategory category, float weight);
OSStatus LSMMapCompile(LSMMapRef _Nonnull mapref);
CFArrayRef _Nullable LSMMapCreateClusters(CFAllocatorRef _Nullable alloc, LSMMapRef _Nonnull mapref, CFArrayRef _Nullable subset, CFIndex numClusters, CFOptionFlags flags);

enum {
    kLSMClusterCategories = 0,
    kLSMClusterWords = 1,
    kLSMClusterTokens = 2,
    kLSMClusterKMeans = 0,
    kLSMClusterAgglomerative = 4
};
OSStatus LSMMapApplyClusters(LSMMapRef _Nonnull mapref, CFArrayRef _Nonnull clusters);
LSMResultRef _Nonnull LSMResultCreate(CFAllocatorRef _Nullable alloc, LSMMapRef _Nonnull mapref, LSMTextRef _Nonnull textref, CFIndex numResults, CFOptionFlags flags);

enum {
    kLSMResultBestWords = 1
};
CFIndex LSMResultGetCount(LSMResultRef _Nonnull result);
LSMCategory LSMResultGetCategory(LSMResultRef _Nonnull result, CFIndex n);
float LSMResultGetScore(LSMResultRef _Nonnull result, CFIndex n);
CFStringRef _Nullable LSMResultCopyWord(LSMResultRef _Nonnull result, CFIndex n);
CFDataRef _Nullable LSMResultCopyToken(LSMResultRef _Nonnull result, CFIndex n);
CFArrayRef _Nullable LSMResultCopyWordCluster(LSMResultRef _Nonnull result, CFIndex n);
CFArrayRef _Nullable LSMResultCopyTokenCluster(LSMResultRef _Nonnull result, CFIndex n);
OSStatus LSMMapWriteToURL(LSMMapRef _Nonnull mapref, CFURLRef _Nonnull file, CFOptionFlags flags);
LSMMapRef _Nullable LSMMapCreateFromURL(CFAllocatorRef _Nullable alloc, CFURLRef _Nonnull file, CFOptionFlags flags);

enum {
    kLSMMapDiscardCounts = 1,
    kLSMMapLoadMutable = 2
};
OSStatus LSMMapWriteToStream(LSMMapRef _Nonnull mapref, LSMTextRef _Nullable textref, CFWriteStreamRef _Nonnull stream, CFOptionFlags options);
LSMTextRef _Nonnull LSMTextCreate(CFAllocatorRef _Nullable alloc, LSMMapRef _Nonnull mapref);
OSStatus LSMTextAddWord(LSMTextRef _Nonnull textref, CFStringRef _Nonnull word);
OSStatus LSMTextAddWords(LSMTextRef _Nonnull textref, CFStringRef _Nonnull words, CFLocaleRef _Nullable locale, CFOptionFlags flags);

enum {
    kLSMTextPreserveCase = 1,
    kLSMTextPreserveAcronyms = 2,
    kLSMTextApplySpamHeuristics = 4
};
OSStatus LSMTextAddToken(LSMTextRef _Nonnull textref, CFDataRef _Nonnull token);

#ifdef __cplusplus
}
#endif
