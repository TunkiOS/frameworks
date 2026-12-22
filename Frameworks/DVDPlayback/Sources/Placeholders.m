// Placeholder bodies for what DVDPlayback declares and this repository has not written yet.
// Written by Scripts/scaffold-framework.py.
#import <DVDPlayback/DVDPlayback.h>

// The frameworks the headers build on.
__asm__(".linker_option \"-framework\", \"ApplicationServices\"");
__asm__(".linker_option \"-framework\", \"CoreFoundation\"");
__asm__(".linker_option \"-framework\", \"Security\"");

#include <stdio.h>
#include <stdlib.h>

__attribute__((noreturn, unused)) static void Stop(const char *name) {
    fprintf(stderr, "DVDPlayback: %s is not implemented\n", name);
    abort();
}

OSStatus DVDClearLastPlayBookmark(void) { Stop(__func__); }
OSStatus DVDCloseMediaFile(void) { Stop(__func__); }
OSStatus DVDCloseMediaVolume(void) { Stop(__func__); }
OSStatus DVDDisplaySubPicture(Boolean inDisplay) { Stop(__func__); }
OSStatus DVDDispose(void) { Stop(__func__); }
OSStatus DVDDoButtonActivate(SInt32 inIndex) { Stop(__func__); }
OSStatus DVDDoMenuCGClick(CGPoint * _Nonnull inPt, SInt32 * _Nonnull outIndex) { Stop(__func__); }
OSStatus DVDDoMenuCGMouseOver(CGPoint * _Nonnull inPt, SInt32 * _Nonnull outIndex) { Stop(__func__); }
OSStatus DVDDoUserNavigation(DVDUserNavigation inNavigation) { Stop(__func__); }
OSStatus DVDEnableWebAccess(Boolean inEnable) { Stop(__func__); }
OSStatus DVDGetAngle(UInt16 * _Nonnull outAngleNum) { Stop(__func__); }
OSStatus DVDGetAspectRatio(DVDAspectRatio * _Nonnull outRatio) { Stop(__func__); }
OSStatus DVDGetAudioLanguageCode(DVDLanguageCode * _Nullable outCode, DVDAudioExtensionCode * _Nullable outExtension) { Stop(__func__); }
OSStatus DVDGetAudioLanguageCodeByStream(UInt16 inStreamNum, DVDLanguageCode * _Nullable outCode, DVDAudioExtensionCode * _Nullable outExtension) { Stop(__func__); }
OSStatus DVDGetAudioOutputMode(DVDAudioMode * _Nonnull outMode) { Stop(__func__); }
OSStatus DVDGetAudioOutputModeCapabilities(DVDAudioMode * _Nonnull outModes) { Stop(__func__); }
OSStatus DVDGetAudioStream(UInt16 * _Nonnull outStreamNum) { Stop(__func__); }
OSStatus DVDGetAudioStreamFormat(DVDAudioFormat * _Nullable outFormat, UInt32 * _Nullable outBitsPerSample, UInt32 * _Nullable outSamplesPerSecond, UInt32 * _Nullable outChannels) { Stop(__func__); }
OSStatus DVDGetAudioStreamFormatByStream(UInt32 inStreamNum, DVDAudioFormat * _Nullable outFormat, UInt32 * _Nullable outBitsPerSample, UInt32 * _Nullable outSamplesPerSecond, UInt32 * _Nullable outChannels) { Stop(__func__); }
OSStatus DVDGetAudioVolume(UInt16 * _Nonnull outVolume) { Stop(__func__); }
OSStatus DVDGetAudioVolumeInfo(UInt16 * _Nullable outMinVolume, UInt16 * _Nullable outCurVolume, UInt16 * _Nullable outMaxVolume) { Stop(__func__); }
OSStatus DVDGetBookmark(void * _Nullable outBookMarkData, UInt32 * _Nonnull ioBookMarkDataSize) { Stop(__func__); }
OSStatus DVDGetButtonPosition(UInt32 index, CGRect * _Nonnull outRect, UInt32 * _Nonnull autoAction) { Stop(__func__); }
OSStatus DVDGetButtoninfo(UInt32 * _Nullable numberOfButtons, UInt32 * _Nullable selectedButton, UInt32 * _Nullable forcedActivateButton, UInt32 * _Nullable userButtonOffset, UInt32 * _Nullable numberOfUserButtons) { Stop(__func__); }
OSStatus DVDGetChapter(UInt16 * _Nonnull outChapterNum) { Stop(__func__); }
OSStatus DVDGetDiscRegionCode(DVDRegionCode * _Nonnull outCode) { Stop(__func__); }
OSStatus DVDGetDriveRegionCode(DVDRegionCode * _Nullable outCode, SInt16 * _Nullable outNumberChangesLeft) { Stop(__func__); }
OSStatus DVDGetFormatStandard(DVDFormat * _Nonnull outFormat) { Stop(__func__); }
OSStatus DVDGetGPRMValue(UInt32 index, UInt32 * _Nonnull value) { Stop(__func__); }
OSStatus DVDGetLastPlayBookmark(void * _Nullable outBookMarkData, UInt32 * _Nonnull ioBookMarkDataSize) { Stop(__func__); }
OSStatus DVDGetMediaUniqueID(DVDDiscID outDiscID) { Stop(__func__); }
OSStatus DVDGetMediaVolumeCFName(CFStringRef _Nonnull * _Nonnull outDiscVolumeCFName) { Stop(__func__); }
OSStatus DVDGetMediaVolumeName(char * _Nonnull * _Nonnull outDiscVolumeName) { Stop(__func__); }
OSStatus DVDGetMenuLanguageCode(DVDLanguageCode * _Nonnull outCode) { Stop(__func__); }
OSStatus DVDGetNativeVideoSize(UInt16 * _Nonnull outWidth, UInt16 * _Nonnull outHeight) { Stop(__func__); }
OSStatus DVDGetNumAngles(UInt16 * _Nonnull outNumAngles) { Stop(__func__); }
OSStatus DVDGetNumAudioStreams(UInt16 * _Nonnull outNumStreams) { Stop(__func__); }
OSStatus DVDGetNumChapters(UInt16 inTitleNum, UInt16 * _Nonnull outNumChapters) { Stop(__func__); }
OSStatus DVDGetNumSubPictureStreams(UInt16 * _Nonnull outNumStreams) { Stop(__func__); }
OSStatus DVDGetNumTitles(UInt16 * _Nonnull outNumTitles) { Stop(__func__); }
OSStatus DVDGetSPDIFDataOutDevice(UInt32 * _Nonnull outIndex) { Stop(__func__); }
OSStatus DVDGetSPDIFDataOutDeviceCFName(UInt32 inIndex, CFStringRef _Nonnull * _Nonnull outName) { Stop(__func__); }
OSStatus DVDGetSPDIFDataOutDeviceCount(UInt32 * _Nonnull outCount) { Stop(__func__); }
OSStatus DVDGetScanRate(DVDScanRate * _Nullable outRate, DVDScanDirection * _Nullable outDirection) { Stop(__func__); }
OSStatus DVDGetState(DVDState * _Nonnull outState) { Stop(__func__); }
OSStatus DVDGetSubPictureLanguageCode(DVDLanguageCode * _Nullable outCode, DVDSubpictureExtensionCode * _Nullable outExtension) { Stop(__func__); }
OSStatus DVDGetSubPictureLanguageCodeByStream(UInt16 inStreamNum, DVDLanguageCode * _Nullable outCode, DVDSubpictureExtensionCode * _Nullable outExtension) { Stop(__func__); }
OSStatus DVDGetSubPictureStream(UInt16 * _Nonnull outStreamNum) { Stop(__func__); }
OSStatus DVDGetTime(DVDTimeCode inTimeCode, DVDTimePosition * _Nonnull outTime, UInt16 * _Nonnull outFrames) { Stop(__func__); }
OSStatus DVDGetTimeEventRate(UInt32 * _Nonnull outMilliseconds) { Stop(__func__); }
OSStatus DVDGetTitle(UInt16 * _Nonnull outTitleNum) { Stop(__func__); }
OSStatus DVDGetVideoCGBounds(CGRect * _Nonnull outRect) { Stop(__func__); }
OSStatus DVDGetVideoDisplay(CGDirectDisplayID * _Nonnull outDisplay) { Stop(__func__); }
OSStatus DVDGetVideoWindowID(UInt32 * _Nonnull outVidWindowID) { Stop(__func__); }
OSStatus DVDGetVideoWindowRef(WindowRef _Nonnull * _Nonnull outWindowRef) { Stop(__func__); }
OSStatus DVDGoBackOneLevel(void) { Stop(__func__); }
OSStatus DVDGoToMenu(DVDMenu inMenu) { Stop(__func__); }
OSStatus DVDGotoBookmark(void * _Nonnull inBookMarkData, UInt32 inBookMarkDataSize) { Stop(__func__); }
OSStatus DVDHasMedia(Boolean * _Nonnull outHasMedia) { Stop(__func__); }
OSStatus DVDHasMenu(DVDMenu inMenu, Boolean * _Nonnull outHasMenu) { Stop(__func__); }
OSStatus DVDHasNextChapter(Boolean * _Nonnull outHasChapter) { Stop(__func__); }
OSStatus DVDHasPreviousChapter(Boolean * _Nonnull outHasChapter) { Stop(__func__); }
OSStatus DVDIdle(void) { Stop(__func__); }
OSStatus DVDInitialize(void) { Stop(__func__); }
OSStatus DVDIsDisplayingSubPicture(Boolean * _Nonnull outDisplayingSubPicture) { Stop(__func__); }
OSStatus DVDIsMuted(Boolean * _Nonnull outIsMuted) { Stop(__func__); }
OSStatus DVDIsOnMenu(Boolean * _Nullable outOnMenu, DVDMenu * _Nullable outMenu) { Stop(__func__); }
OSStatus DVDIsPaused(Boolean * _Nonnull outIsPaused) { Stop(__func__); }
OSStatus DVDIsPlaying(Boolean * _Nonnull outIsPlaying) { Stop(__func__); }
Boolean DVDIsRegisteredEventCallBack(DVDEventCallBackRef _Nonnull inCallBackID) { Stop(__func__); }
OSStatus DVDIsSupportedDisplay(CGDirectDisplayID inDisplay, Boolean * _Nonnull outSupported) { Stop(__func__); }
OSStatus DVDIsValidMediaRef(FSRef * _Nonnull inRef, Boolean * _Nonnull outIsValid) { Stop(__func__); }
OSStatus DVDIsValidMediaURL(CFURLRef _Nonnull inRef, Boolean * _Nonnull outIsValid) { Stop(__func__); }
OSStatus DVDMute(Boolean inMute) { Stop(__func__); }
OSStatus DVDNextChapter(void) { Stop(__func__); }
OSStatus DVDOpenMediaFile(FSRef * _Nonnull inFile) { Stop(__func__); }
OSStatus DVDOpenMediaFileWithURL(CFURLRef _Nonnull inFile) { Stop(__func__); }
OSStatus DVDOpenMediaVolume(FSRef * _Nonnull inVolume) { Stop(__func__); }
OSStatus DVDOpenMediaVolumeWithURL(CFURLRef _Nonnull inVolume) { Stop(__func__); }
OSStatus DVDPause(void) { Stop(__func__); }
OSStatus DVDPlay(void) { Stop(__func__); }
OSStatus DVDPreviousChapter(void) { Stop(__func__); }
OSStatus DVDRegisterEventCallBack(DVDEventCallBackFunctionPtr _Nonnull inCallBackProc, DVDEventCode * _Nonnull inCode, UInt32 inCodeCount, void * _Nullable inRefCon, DVDEventCallBackRef _Nonnull * _Nonnull outCallBackID) { Stop(__func__); }
OSStatus DVDResume(void) { Stop(__func__); }
OSStatus DVDReturnToTitle(void) { Stop(__func__); }
OSStatus DVDScan(DVDScanRate inRate, DVDScanDirection inDirection) { Stop(__func__); }
OSStatus DVDSetAngle(UInt16 inAngleNum) { Stop(__func__); }
OSStatus DVDSetAspectRatio(DVDAspectRatio inRatio) { Stop(__func__); }
OSStatus DVDSetAudioOutputMode(DVDAudioMode inMode) { Stop(__func__); }
OSStatus DVDSetAudioStream(UInt16 inStreamNum) { Stop(__func__); }
OSStatus DVDSetAudioVolume(UInt16 inVolume) { Stop(__func__); }
OSStatus DVDSetChapter(UInt16 inChapterNum) { Stop(__func__); }
OSStatus DVDSetDefaultAudioLanguageCode(DVDLanguageCode inCode, DVDAudioExtensionCode inExtension) { Stop(__func__); }
OSStatus DVDSetDefaultMenuLanguageCode(DVDLanguageCode inCode) { Stop(__func__); }
OSStatus DVDSetDefaultSubPictureLanguageCode(DVDLanguageCode inCode, DVDSubpictureExtensionCode inExtension) { Stop(__func__); }
OSStatus DVDSetDriveRegionCode(DVDRegionCode inCode, AuthorizationRef _Nonnull inAuthorization) { Stop(__func__); }
OSStatus DVDSetFatalErrorCallBack(DVDFatalErrCallBackFunctionPtr _Nonnull inCallBackProc, void * _Nullable inRefCon) { Stop(__func__); }
OSStatus DVDSetLastPlayBookmark(void * _Nonnull inBookMarkData, UInt32 inBookMarkDataSize) { Stop(__func__); }
OSStatus DVDSetSPDIFDataOutDevice(UInt32 inIndex) { Stop(__func__); }
OSStatus DVDSetSubPictureStream(UInt16 inStreamNum) { Stop(__func__); }
OSStatus DVDSetTime(DVDTimeCode inTimeCode, DVDTimePosition inTime, UInt16 inFrames) { Stop(__func__); }
OSStatus DVDSetTimeEventRate(UInt32 inMilliseconds) { Stop(__func__); }
OSStatus DVDSetTitle(UInt16 inTitleNum) { Stop(__func__); }
OSStatus DVDSetVideoCGBounds(CGRect * _Nonnull inRect) { Stop(__func__); }
OSStatus DVDSetVideoDisplay(CGDirectDisplayID inDisplay) { Stop(__func__); }
OSStatus DVDSetVideoWindowID(UInt32 inVidWindowID) { Stop(__func__); }
OSStatus DVDSetVideoWindowRef(WindowRef _Nullable inWindowRef) { Stop(__func__); }
OSStatus DVDSleep(void) { Stop(__func__); }
OSStatus DVDStepFrame(DVDScanDirection inDirection) { Stop(__func__); }
OSStatus DVDStop(void) { Stop(__func__); }
OSStatus DVDSwitchToDisplay(CGDirectDisplayID newDisplay, Boolean * _Nonnull outSupported) { Stop(__func__); }
OSStatus DVDUnregisterEventCallBack(DVDEventCallBackRef _Nonnull inCallBackID) { Stop(__func__); }
OSStatus DVDUpdateVideo(void) { Stop(__func__); }
OSStatus DVDWakeUp(void) { Stop(__func__); }
