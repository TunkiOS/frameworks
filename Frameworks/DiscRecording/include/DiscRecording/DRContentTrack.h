#pragma once
#include <os/availability.h>

typedef DRTrackRef DRFilesystemTrackRef;

#ifdef __cplusplus
extern "C" {
#endif

extern DRFilesystemTrackRef DRFilesystemTrackCreate(DRFolderRef rootFolder) API_AVAILABLE(macos(10.2));
extern UInt64 DRFilesystemTrackEstimateOverhead(UInt64 numBlocks, UInt32 blockSize, DRFilesystemMask fsMask) API_AVAILABLE(macos(10.3));
typedef DRTrackRef DRAudioTrackRef;
extern DRAudioTrackRef DRAudioTrackCreate(const FSRef *audioFile) API_DEPRECATED("No longer supported.", macos(10.2, 10.14));
extern DRAudioTrackRef DRAudioTrackCreateWithURL(CFURLRef audioFileURL) API_AVAILABLE(macos(10.3));

#ifdef __cplusplus
}
#endif
