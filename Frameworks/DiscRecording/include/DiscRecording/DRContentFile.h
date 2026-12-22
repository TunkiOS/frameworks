#pragma once
#include <os/availability.h>

#ifdef __cplusplus
extern "C" {
#endif

extern CFTypeID DRFileGetTypeID(void) API_AVAILABLE(macos(10.2));
typedef UInt32 DRLinkType;

enum {
    kDRLinkTypeHardLink = 1,
    kDRLinkTypeSymbolicLink = 2,
    kDRLinkTypeFinderAlias = 3
};
typedef UInt32 DRFileMessage;

enum {
    kDRFileMessageForkSize = 'fsiz',
    kDRFileMessagePreBurn = 'pre ',
    kDRFileMessageProduceData = 'prod',
    kDRFileMessageVerificationStarting = 'vrfy',
    kDRFileMessagePostBurn = 'post',
    kDRFileMessageRelease = 'bye '
};
typedef UInt32 DRFileForkIndex;

enum {
    kDRFileForkData = 0,
    kDRFileForkResource = 1
};
typedef UInt32 DRFileForkSizeQuery;

enum {
    kDRFileForkSizeActual = 0,
    kDRFileForkSizeEstimate = 1
};

struct DRFileForkSizeInfo {
    DRFileForkIndex fork;
    DRFileForkSizeQuery query;
    UInt64 size;
};
typedef struct DRFileForkSizeInfo DRFileForkSizeInfo;

struct DRFileProductionInfo {
    UInt64 requestedAddress;
    void *buffer;
    UInt32 reqCount;
    UInt32 actCount;
    UInt32 blockSize;
    DRFileForkIndex fork;
};
typedef struct DRFileProductionInfo DRFileProductionInfo;
typedef OSStatus (*DRFileProc)(void *, DRFileRef, DRFileMessage, void *);
extern DRFileRef DRFileCreateReal(const FSRef *fsRef) API_DEPRECATED("No longer supported.", macos(10.2, 10.14));
extern DRFileRef DRFileCreateRealWithURL(const CFURLRef urlRef) API_AVAILABLE(macos(10.2));
extern DRFileRef DRFileCreateVirtualWithData(CFStringRef baseName, void *fileData, UInt32 fileDataLength) API_AVAILABLE(macos(10.2));
extern DRFileRef DRFileCreateVirtualWithCallback(CFStringRef baseName, DRFileProc fileProc, void *fileProcRefCon) API_AVAILABLE(macos(10.2));
extern DRFileRef DRFileCreateVirtualLink(DRFSObjectRef original, DRLinkType linkType, CFStringRef fsKey) API_AVAILABLE(macos(10.2));

#ifdef __cplusplus
}
#endif
