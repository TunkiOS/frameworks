#pragma once
#include <os/availability.h>
#include <os/availability.h>

#ifdef __cplusplus
extern "C" {
#endif

#ifdef __OBJC__

enum __attribute__((enum_extensibility(open))) : OSType {
    kAEUserTerminology = 'aeut',
    kAETerminologyExtension = 'aete',
    kAEScriptingSizeResource = 'scsz',
    kAEOSAXSizeResource = 'osiz'
};
#else

enum {
    kAEUserTerminology = 'aeut',
    kAETerminologyExtension = 'aete',
    kAEScriptingSizeResource = 'scsz',
    kAEOSAXSizeResource = 'osiz'
};
#endif

enum {
    kAEUTHasReturningParam = 31,
    kAEUTOptional = 15,
    kAEUTlistOfItems = 14,
    kAEUTEnumerated = 13,
    kAEUTReadWrite = 12,
    kAEUTChangesState = 12,
    kAEUTTightBindingFunction = 12,
    kAEUTEnumsAreTypes = 11,
    kAEUTEnumListIsExclusive = 10,
    kAEUTReplyIsReference = 9,
    kAEUTDirectParamIsReference = 9,
    kAEUTParamIsReference = 9,
    kAEUTPropertyIsReference = 9,
    kAEUTNotDirectParamIsTarget = 8,
    kAEUTParamIsTarget = 8,
    kAEUTApostrophe = 3,
    kAEUTFeminine = 2,
    kAEUTMasculine = 1,
    kAEUTPlural = 0
};

#pragma pack(push, 2)
struct TScriptingSizeResource {
    SInt16 scriptingSizeFlags;
    UInt32 minStackSize;
    UInt32 preferredStackSize;
    UInt32 maxStackSize;
    UInt32 minHeapSize;
    UInt32 preferredHeapSize;
    UInt32 maxHeapSize;
};
#pragma pack(pop)
typedef struct TScriptingSizeResource TScriptingSizeResource;

enum {
    kLaunchToGetTerminology = (1 << 15),
    kDontFindAppBySignature = (1 << 14),
    kAlwaysSendSubject = (1 << 13)
};

enum {
    kReadExtensionTermsMask = (1 << 15)
};

enum {
    kOSIZDontOpenResourceFile = 15,
    kOSIZdontAcceptRemoteEvents = 14,
    kOSIZOpenWithReadPermission = 13,
    kOSIZCodeInSharedLibraries = 11
};

#ifdef __cplusplus
}
#endif
