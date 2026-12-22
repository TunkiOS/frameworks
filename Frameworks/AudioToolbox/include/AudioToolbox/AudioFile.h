#pragma once
#include <os/availability.h>
#include <Availability.h>
#include <CoreAudioTypes/CoreAudioTypes.h>
#include <CoreFoundation/CoreFoundation.h>

typedef UInt32 AudioFileTypeID;

#ifdef __cplusplus
extern "C" {
#endif

#ifdef __OBJC__

enum __attribute__((enum_extensibility(open))) : AudioFileTypeID {
    kAudioFileAIFFType = 'AIFF',
    kAudioFileAIFCType = 'AIFC',
    kAudioFileWAVEType = 'WAVE',
    kAudioFileRF64Type = 'RF64',
    kAudioFileBW64Type = 'BW64',
    kAudioFileWave64Type = 'W64f',
    kAudioFileSoundDesigner2Type = 'Sd2f',
    kAudioFileNextType = 'NeXT',
    kAudioFileMP3Type = 'MPG3',
    kAudioFileMP2Type = 'MPG2',
    kAudioFileMP1Type = 'MPG1',
    kAudioFileAC3Type = 'ac-3',
    kAudioFileAAC_ADTSType = 'adts',
    kAudioFileMPEG4Type = 'mp4f',
    kAudioFileM4AType = 'm4af',
    kAudioFileM4BType = 'm4bf',
    kAudioFileCAFType = 'caff',
    kAudioFile3GPType = '3gpp',
    kAudioFile3GP2Type = '3gp2',
    kAudioFileAMRType = 'amrf',
    kAudioFileFLACType = 'flac',
    kAudioFileLATMInLOASType = 'loas'
};
#else

enum {
    kAudioFileAIFFType = 'AIFF',
    kAudioFileAIFCType = 'AIFC',
    kAudioFileWAVEType = 'WAVE',
    kAudioFileRF64Type = 'RF64',
    kAudioFileBW64Type = 'BW64',
    kAudioFileWave64Type = 'W64f',
    kAudioFileSoundDesigner2Type = 'Sd2f',
    kAudioFileNextType = 'NeXT',
    kAudioFileMP3Type = 'MPG3',
    kAudioFileMP2Type = 'MPG2',
    kAudioFileMP1Type = 'MPG1',
    kAudioFileAC3Type = 'ac-3',
    kAudioFileAAC_ADTSType = 'adts',
    kAudioFileMPEG4Type = 'mp4f',
    kAudioFileM4AType = 'm4af',
    kAudioFileM4BType = 'm4bf',
    kAudioFileCAFType = 'caff',
    kAudioFile3GPType = '3gpp',
    kAudioFile3GP2Type = '3gp2',
    kAudioFileAMRType = 'amrf',
    kAudioFileFLACType = 'flac',
    kAudioFileLATMInLOASType = 'loas'
};
#endif
#ifdef __OBJC__

enum __attribute__((enum_extensibility(open))) : OSStatus {
    kAudioFileUnspecifiedError = 0x7768743f,
    kAudioFileUnsupportedFileTypeError = 0x7479703f,
    kAudioFileUnsupportedDataFormatError = 0x666d743f,
    kAudioFileUnsupportedPropertyError = 0x7074793f,
    kAudioFileBadPropertySizeError = '!siz',
    kAudioFilePermissionsError = 0x70726d3f,
    kAudioFileNotOptimizedError = 'optm',
    kAudioFileInvalidChunkError = 0x63686b3f,
    kAudioFileDoesNotAllow64BitDataSizeError = 0x6f66663f,
    kAudioFileInvalidPacketOffsetError = 0x70636b3f,
    kAudioFileInvalidPacketDependencyError = 0x6465703f,
    kAudioFileInvalidFileError = 0x6474613f,
    kAudioFileOperationNotSupportedError = 1869627199,
    kAudioFileNotOpenError = -38,
    kAudioFileEndOfFileError = -39,
    kAudioFilePositionError = -40,
    kAudioFileFileNotFoundError = -43
};
#else

enum {
    kAudioFileUnspecifiedError = 0x7768743f,
    kAudioFileUnsupportedFileTypeError = 0x7479703f,
    kAudioFileUnsupportedDataFormatError = 0x666d743f,
    kAudioFileUnsupportedPropertyError = 0x7074793f,
    kAudioFileBadPropertySizeError = '!siz',
    kAudioFilePermissionsError = 0x70726d3f,
    kAudioFileNotOptimizedError = 'optm',
    kAudioFileInvalidChunkError = 0x63686b3f,
    kAudioFileDoesNotAllow64BitDataSizeError = 0x6f66663f,
    kAudioFileInvalidPacketOffsetError = 0x70636b3f,
    kAudioFileInvalidPacketDependencyError = 0x6465703f,
    kAudioFileInvalidFileError = 0x6474613f,
    kAudioFileOperationNotSupportedError = 1869627199,
    kAudioFileNotOpenError = -38,
    kAudioFileEndOfFileError = -39,
    kAudioFilePositionError = -40,
    kAudioFileFileNotFoundError = -43
};
#endif
#ifdef __OBJC__
enum __attribute__((flag_enum)) __attribute__((enum_extensibility(open))) AudioFileFlags : UInt32;
typedef enum AudioFileFlags AudioFileFlags;

enum AudioFileFlags : UInt32 {
    kAudioFileFlags_EraseFile = 1,
    kAudioFileFlags_DontPageAlignAudioData = 2
};
#else
typedef UInt32 AudioFileFlags;

enum {
    kAudioFileFlags_EraseFile = 1,
    kAudioFileFlags_DontPageAlignAudioData = 2
};
#endif
#ifdef __OBJC__
enum __attribute__((enum_extensibility(open))) AudioFilePermissions : SInt8;
typedef enum AudioFilePermissions AudioFilePermissions;

enum AudioFilePermissions : SInt8 {
    kAudioFileReadPermission = 1,
    kAudioFileWritePermission = 2,
    kAudioFileReadWritePermission = 3
};
#else
typedef SInt8 AudioFilePermissions;

enum {
    kAudioFileReadPermission = 1,
    kAudioFileWritePermission = 2,
    kAudioFileReadWritePermission = 3
};
#endif
typedef struct OpaqueAudioFileID *AudioFileID;
typedef UInt32 AudioFilePropertyID;
#ifdef __OBJC__

enum __attribute__((enum_extensibility(open))) : UInt32 {
    kAudioFileLoopDirection_NoLooping = 0,
    kAudioFileLoopDirection_Forward = 1,
    kAudioFileLoopDirection_ForwardAndBackward = 2,
    kAudioFileLoopDirection_Backward = 3
};
#else

enum {
    kAudioFileLoopDirection_NoLooping = 0,
    kAudioFileLoopDirection_Forward = 1,
    kAudioFileLoopDirection_ForwardAndBackward = 2,
    kAudioFileLoopDirection_Backward = 3
};
#endif

struct AudioFile_SMPTE_Time {
    SInt8 mHours;
    UInt8 mMinutes;
    UInt8 mSeconds;
    UInt8 mFrames;
    UInt32 mSubFrameSampleOffset;
};
typedef struct AudioFile_SMPTE_Time AudioFile_SMPTE_Time;
#ifdef __OBJC__

enum __attribute__((enum_extensibility(open))) : UInt32 {
    kAudioFileMarkerType_Generic = 0
};
#else

enum {
    kAudioFileMarkerType_Generic = 0
};
#endif

struct AudioFileMarker {
    Float64 mFramePosition;
    CFStringRef _Nullable mName;
    SInt32 mMarkerID;
    AudioFile_SMPTE_Time mSMPTETime;
    UInt32 mType;
    UInt16 mReserved;
    UInt16 mChannel;
};
typedef struct AudioFileMarker AudioFileMarker;

struct AudioFileMarkerList {
    UInt32 mSMPTE_TimeType;
    UInt32 mNumberMarkers;
    AudioFileMarker mMarkers[1];
};
typedef struct AudioFileMarkerList AudioFileMarkerList;
#ifdef __OBJC__
enum __attribute__((flag_enum)) __attribute__((enum_extensibility(open))) AudioFileRegionFlags : UInt32;
typedef enum AudioFileRegionFlags AudioFileRegionFlags;

enum AudioFileRegionFlags : UInt32 {
    kAudioFileRegionFlag_LoopEnable = 1,
    kAudioFileRegionFlag_PlayForward = 2,
    kAudioFileRegionFlag_PlayBackward = 4
};
#else
typedef UInt32 AudioFileRegionFlags;

enum {
    kAudioFileRegionFlag_LoopEnable = 1,
    kAudioFileRegionFlag_PlayForward = 2,
    kAudioFileRegionFlag_PlayBackward = 4
};
#endif

struct AudioFileRegion {
    UInt32 mRegionID;
    CFStringRef _Nonnull mName;
    AudioFileRegionFlags mFlags;
    UInt32 mNumberMarkers;
    AudioFileMarker mMarkers[1];
};
typedef struct AudioFileRegion AudioFileRegion;

struct AudioFileRegionList {
    UInt32 mSMPTE_TimeType;
    UInt32 mNumberRegions;
    AudioFileRegion mRegions[1];
};
typedef struct AudioFileRegionList AudioFileRegionList;

struct AudioFramePacketTranslation {
    SInt64 mFrame;
    SInt64 mPacket;
    UInt32 mFrameOffsetInPacket;
};
typedef struct AudioFramePacketTranslation AudioFramePacketTranslation;
#ifdef __OBJC__
enum __attribute__((flag_enum)) __attribute__((enum_extensibility(open))) AudioBytePacketTranslationFlags : UInt32;
typedef enum AudioBytePacketTranslationFlags AudioBytePacketTranslationFlags;

enum AudioBytePacketTranslationFlags : UInt32 {
    kBytePacketTranslationFlag_IsEstimate = 1
};
#else
typedef UInt32 AudioBytePacketTranslationFlags;

enum {
    kBytePacketTranslationFlag_IsEstimate = 1
};
#endif

struct AudioBytePacketTranslation {
    SInt64 mByte;
    SInt64 mPacket;
    UInt32 mByteOffsetInPacket;
    AudioBytePacketTranslationFlags mFlags;
};
typedef struct AudioBytePacketTranslation AudioBytePacketTranslation;

struct AudioFilePacketTableInfo {
    SInt64 mNumberValidFrames;
    SInt32 mPrimingFrames;
    SInt32 mRemainderFrames;
};
typedef struct AudioFilePacketTableInfo AudioFilePacketTableInfo;

struct AudioPacketRangeByteCountTranslation {
    SInt64 mPacket;
    SInt64 mPacketCount;
    SInt64 mByteCountUpperBound;
};
typedef struct AudioPacketRangeByteCountTranslation AudioPacketRangeByteCountTranslation;

struct AudioPacketRollDistanceTranslation {
    SInt64 mPacket;
    SInt64 mRollDistance;
};
typedef struct AudioPacketRollDistanceTranslation AudioPacketRollDistanceTranslation;

struct AudioIndependentPacketTranslation {
    SInt64 mPacket;
    SInt64 mIndependentlyDecodablePacket;
};
typedef struct AudioIndependentPacketTranslation AudioIndependentPacketTranslation;

struct AudioPacketDependencyInfoTranslation {
    SInt64 mPacket;
    UInt32 mIsIndependentlyDecodable;
    UInt32 mNumberPrerollPackets;
};
typedef struct AudioPacketDependencyInfoTranslation AudioPacketDependencyInfoTranslation;

#define kAFInfoDictionary_Album "album"
#define kAFInfoDictionary_ApproximateDurationInSeconds "approximate duration in seconds"
#define kAFInfoDictionary_Artist "artist"
#define kAFInfoDictionary_ChannelLayout "channel layout"
#define kAFInfoDictionary_Comments "comments"
#define kAFInfoDictionary_Composer "composer"
#define kAFInfoDictionary_Copyright "copyright"
#define kAFInfoDictionary_EncodingApplication "encoding application"
#define kAFInfoDictionary_Genre "genre"
#define kAFInfoDictionary_ISRC "ISRC"
#define kAFInfoDictionary_KeySignature "key signature"
#define kAFInfoDictionary_Lyricist "lyricist"
#define kAFInfoDictionary_NominalBitRate "nominal bit rate"
#define kAFInfoDictionary_RecordedDate "recorded date"
#define kAFInfoDictionary_SourceBitDepth "source bit depth"
#define kAFInfoDictionary_SourceEncoder "source encoder"
#define kAFInfoDictionary_SubTitle "subtitle"
#define kAFInfoDictionary_Tempo "tempo"
#define kAFInfoDictionary_TimeSignature "time signature"
#define kAFInfoDictionary_Title "title"
#define kAFInfoDictionary_TrackNumber "track number"
#define kAFInfoDictionary_Year "year"

extern OSStatus AudioFileCreateWithURL(CFURLRef _Nonnull inFileRef, AudioFileTypeID inFileType, const AudioStreamBasicDescription * _Nonnull inFormat, AudioFileFlags inFlags, AudioFileID _Nullable * _Nonnull outAudioFile) API_AVAILABLE(macos(10.5), ios(2.0), watchos(2.0), tvos(9.0));
extern OSStatus AudioFileOpenURL(CFURLRef _Nonnull inFileRef, AudioFilePermissions inPermissions, AudioFileTypeID inFileTypeHint, AudioFileID _Nullable * _Nonnull outAudioFile) API_AVAILABLE(macos(10.5), ios(2.0), watchos(2.0), tvos(9.0));
typedef OSStatus (*AudioFile_ReadProc)(void * _Nonnull, SInt64, UInt32, void * _Nonnull, UInt32 * _Nonnull);
typedef OSStatus (*AudioFile_WriteProc)(void * _Nonnull, SInt64, UInt32, const void * _Nonnull, UInt32 * _Nonnull);
typedef SInt64 (*AudioFile_GetSizeProc)(void * _Nonnull);
typedef OSStatus (*AudioFile_SetSizeProc)(void * _Nonnull, SInt64);
extern OSStatus AudioFileInitializeWithCallbacks(void * _Nonnull inClientData, AudioFile_ReadProc _Nonnull inReadFunc, AudioFile_WriteProc _Nonnull inWriteFunc, AudioFile_GetSizeProc _Nonnull inGetSizeFunc, AudioFile_SetSizeProc _Nonnull inSetSizeFunc, AudioFileTypeID inFileType, const AudioStreamBasicDescription * _Nonnull inFormat, AudioFileFlags inFlags, AudioFileID _Nullable * _Nonnull outAudioFile) API_AVAILABLE(macos(10.3), ios(2.0), watchos(2.0), tvos(9.0));
extern OSStatus AudioFileOpenWithCallbacks(void * _Nonnull inClientData, AudioFile_ReadProc _Nonnull inReadFunc, AudioFile_WriteProc _Nullable inWriteFunc, AudioFile_GetSizeProc _Nonnull inGetSizeFunc, AudioFile_SetSizeProc _Nullable inSetSizeFunc, AudioFileTypeID inFileTypeHint, AudioFileID _Nullable * _Nonnull outAudioFile) API_AVAILABLE(macos(10.3), ios(2.0), watchos(2.0), tvos(9.0));
extern OSStatus AudioFileClose(AudioFileID _Nonnull inAudioFile) API_AVAILABLE(macos(10.2), ios(2.0), watchos(2.0), tvos(9.0));
extern OSStatus AudioFileOptimize(AudioFileID _Nonnull inAudioFile) API_AVAILABLE(macos(10.2), ios(2.0), watchos(2.0), tvos(9.0));
extern OSStatus AudioFileReadBytes(AudioFileID _Nonnull inAudioFile, Boolean inUseCache, SInt64 inStartingByte, UInt32 * _Nonnull ioNumBytes, void * _Nonnull outBuffer) API_AVAILABLE(macos(10.2), ios(2.0), watchos(2.0), tvos(9.0));
extern OSStatus AudioFileWriteBytes(AudioFileID _Nonnull inAudioFile, Boolean inUseCache, SInt64 inStartingByte, UInt32 * _Nonnull ioNumBytes, const void * _Nonnull inBuffer) API_AVAILABLE(macos(10.2), ios(2.0), watchos(2.0), tvos(9.0));
extern OSStatus AudioFileReadPacketData(AudioFileID _Nonnull inAudioFile, Boolean inUseCache, UInt32 * _Nonnull ioNumBytes, AudioStreamPacketDescription * _Nullable outPacketDescriptions, SInt64 inStartingPacket, UInt32 * _Nonnull ioNumPackets, void * _Nullable outBuffer) API_AVAILABLE(macos(10.6), ios(2.2), watchos(2.0), tvos(9.0));
extern OSStatus AudioFileReadPackets(AudioFileID _Nonnull inAudioFile, Boolean inUseCache, UInt32 * _Nonnull outNumBytes, AudioStreamPacketDescription * _Nullable outPacketDescriptions, SInt64 inStartingPacket, UInt32 * _Nonnull ioNumPackets, void * _Nullable outBuffer) API_DEPRECATED("No longer supported.", macos(10.2, 10.10), ios(2.0, 8.0)) API_UNAVAILABLE(watchos, tvos);
extern OSStatus AudioFileWritePackets(AudioFileID _Nonnull inAudioFile, Boolean inUseCache, UInt32 inNumBytes, const AudioStreamPacketDescription * _Nullable inPacketDescriptions, SInt64 inStartingPacket, UInt32 * _Nonnull ioNumPackets, const void * _Nonnull inBuffer) API_AVAILABLE(macos(10.2), ios(2.0), watchos(2.0), tvos(9.0));
extern OSStatus AudioFileWritePacketsWithDependencies(AudioFileID _Nonnull inAudioFile, Boolean inUseCache, UInt32 inNumBytes, const AudioStreamPacketDescription * _Nullable inPacketDescriptions, const AudioStreamPacketDependencyDescription * _Nonnull inPacketDependencies, SInt64 inStartingPacket, UInt32 * _Nonnull ioNumPackets, const void * _Nonnull inBuffer) API_AVAILABLE(macos(26.0), ios(26.0), watchos(26.0), tvos(26.0), visionos(26.0));
extern OSStatus AudioFileCountUserData(AudioFileID _Nonnull inAudioFile, UInt32 inUserDataID, UInt32 * _Nonnull outNumberItems) API_AVAILABLE(macos(10.4), ios(2.0), watchos(2.0), tvos(9.0));
extern OSStatus AudioFileGetUserDataSize(AudioFileID _Nonnull inAudioFile, UInt32 inUserDataID, UInt32 inIndex, UInt32 * _Nonnull outUserDataSize) API_AVAILABLE(macos(10.4), ios(2.0), watchos(2.0), tvos(9.0));
extern OSStatus AudioFileGetUserDataSize64(AudioFileID _Nonnull inAudioFile, UInt32 inUserDataID, UInt32 inIndex, UInt64 * _Nonnull outUserDataSize) API_AVAILABLE(macos(14.0), ios(17.0), watchos(10.0), tvos(17.0));
extern OSStatus AudioFileGetUserData(AudioFileID _Nonnull inAudioFile, UInt32 inUserDataID, UInt32 inIndex, UInt32 * _Nonnull ioUserDataSize, void * _Nonnull outUserData) API_AVAILABLE(macos(10.4), ios(2.0), watchos(2.0), tvos(9.0));
extern OSStatus AudioFileGetUserDataAtOffset(AudioFileID _Nonnull inAudioFile, UInt32 inUserDataID, UInt32 inIndex, SInt64 inOffset, UInt32 * _Nonnull ioUserDataSize, void * _Nonnull outUserData) API_AVAILABLE(macos(14.0), ios(17.0), watchos(10.0), tvos(17.0));
extern OSStatus AudioFileSetUserData(AudioFileID _Nonnull inAudioFile, UInt32 inUserDataID, UInt32 inIndex, UInt32 inUserDataSize, const void * _Nonnull inUserData) API_AVAILABLE(macos(10.4), ios(2.0), watchos(2.0), tvos(9.0));
extern OSStatus AudioFileRemoveUserData(AudioFileID _Nonnull inAudioFile, UInt32 inUserDataID, UInt32 inIndex) API_AVAILABLE(macos(10.5), ios(2.0), watchos(2.0), tvos(9.0));
#ifdef __OBJC__

enum __attribute__((enum_extensibility(open))) : AudioFilePropertyID {
    kAudioFilePropertyFileFormat = 'ffmt',
    kAudioFilePropertyDataFormat = 'dfmt',
    kAudioFilePropertyIsOptimized = 'optm',
    kAudioFilePropertyMagicCookieData = 'mgic',
    kAudioFilePropertyAudioDataByteCount = 'bcnt',
    kAudioFilePropertyAudioDataPacketCount = 'pcnt',
    kAudioFilePropertyMaximumPacketSize = 'psze',
    kAudioFilePropertyDataOffset = 'doff',
    kAudioFilePropertyChannelLayout = 'cmap',
    kAudioFilePropertyDeferSizeUpdates = 'dszu',
    kAudioFilePropertyDataFormatName = 'fnme',
    kAudioFilePropertyMarkerList = 'mkls',
    kAudioFilePropertyRegionList = 'rgls',
    kAudioFilePropertyPacketToFrame = 'pkfr',
    kAudioFilePropertyFrameToPacket = 'frpk',
    kAudioFilePropertyRestrictsRandomAccess = 'rrap',
    kAudioFilePropertyPacketToRollDistance = 'pkrl',
    kAudioFilePropertyPreviousIndependentPacket = 'pind',
    kAudioFilePropertyNextIndependentPacket = 'nind',
    kAudioFilePropertyPacketToDependencyInfo = 'pkdp',
    kAudioFilePropertyPacketToByte = 'pkby',
    kAudioFilePropertyByteToPacket = 'bypk',
    kAudioFilePropertyChunkIDs = 'chid',
    kAudioFilePropertyInfoDictionary = 'info',
    kAudioFilePropertyPacketTableInfo = 'pnfo',
    kAudioFilePropertyFormatList = 'flst',
    kAudioFilePropertyPacketSizeUpperBound = 'pkub',
    kAudioFilePropertyPacketRangeByteCountUpperBound = 'prub',
    kAudioFilePropertyReserveDuration = 'rsrv',
    kAudioFilePropertyEstimatedDuration = 'edur',
    kAudioFilePropertyBitRate = 'brat',
    kAudioFilePropertyID3Tag = 'id3t',
    kAudioFilePropertyID3TagOffset = 'id3o',
    kAudioFilePropertySourceBitDepth = 'sbtd',
    kAudioFilePropertyAlbumArtwork = 'aart',
    kAudioFilePropertyAudioTrackCount = 'atct',
    kAudioFilePropertyUseAudioTrack = 'uatk'
};
#else

enum {
    kAudioFilePropertyFileFormat = 'ffmt',
    kAudioFilePropertyDataFormat = 'dfmt',
    kAudioFilePropertyIsOptimized = 'optm',
    kAudioFilePropertyMagicCookieData = 'mgic',
    kAudioFilePropertyAudioDataByteCount = 'bcnt',
    kAudioFilePropertyAudioDataPacketCount = 'pcnt',
    kAudioFilePropertyMaximumPacketSize = 'psze',
    kAudioFilePropertyDataOffset = 'doff',
    kAudioFilePropertyChannelLayout = 'cmap',
    kAudioFilePropertyDeferSizeUpdates = 'dszu',
    kAudioFilePropertyDataFormatName = 'fnme',
    kAudioFilePropertyMarkerList = 'mkls',
    kAudioFilePropertyRegionList = 'rgls',
    kAudioFilePropertyPacketToFrame = 'pkfr',
    kAudioFilePropertyFrameToPacket = 'frpk',
    kAudioFilePropertyRestrictsRandomAccess = 'rrap',
    kAudioFilePropertyPacketToRollDistance = 'pkrl',
    kAudioFilePropertyPreviousIndependentPacket = 'pind',
    kAudioFilePropertyNextIndependentPacket = 'nind',
    kAudioFilePropertyPacketToDependencyInfo = 'pkdp',
    kAudioFilePropertyPacketToByte = 'pkby',
    kAudioFilePropertyByteToPacket = 'bypk',
    kAudioFilePropertyChunkIDs = 'chid',
    kAudioFilePropertyInfoDictionary = 'info',
    kAudioFilePropertyPacketTableInfo = 'pnfo',
    kAudioFilePropertyFormatList = 'flst',
    kAudioFilePropertyPacketSizeUpperBound = 'pkub',
    kAudioFilePropertyPacketRangeByteCountUpperBound = 'prub',
    kAudioFilePropertyReserveDuration = 'rsrv',
    kAudioFilePropertyEstimatedDuration = 'edur',
    kAudioFilePropertyBitRate = 'brat',
    kAudioFilePropertyID3Tag = 'id3t',
    kAudioFilePropertyID3TagOffset = 'id3o',
    kAudioFilePropertySourceBitDepth = 'sbtd',
    kAudioFilePropertyAlbumArtwork = 'aart',
    kAudioFilePropertyAudioTrackCount = 'atct',
    kAudioFilePropertyUseAudioTrack = 'uatk'
};
#endif
extern OSStatus AudioFileGetPropertyInfo(AudioFileID _Nonnull inAudioFile, AudioFilePropertyID inPropertyID, UInt32 * _Nullable outDataSize, UInt32 * _Nullable isWritable) API_AVAILABLE(macos(10.2), ios(2.0), watchos(2.0), tvos(9.0));
extern OSStatus AudioFileGetProperty(AudioFileID _Nonnull inAudioFile, AudioFilePropertyID inPropertyID, UInt32 * _Nonnull ioDataSize, void * _Nonnull outPropertyData) API_AVAILABLE(macos(10.2), ios(2.0), watchos(2.0), tvos(9.0));
extern OSStatus AudioFileSetProperty(AudioFileID _Nonnull inAudioFile, AudioFilePropertyID inPropertyID, UInt32 inDataSize, const void * _Nonnull inPropertyData) API_AVAILABLE(macos(10.2), ios(2.0), watchos(2.0), tvos(9.0));
#ifdef __OBJC__

enum __attribute__((enum_extensibility(open))) : AudioFilePropertyID {
    kAudioFileGlobalInfo_ReadableTypes = 'afrf',
    kAudioFileGlobalInfo_WritableTypes = 'afwf',
    kAudioFileGlobalInfo_FileTypeName = 'ftnm',
    kAudioFileGlobalInfo_AvailableStreamDescriptionsForFormat = 'sdid',
    kAudioFileGlobalInfo_AvailableFormatIDs = 'fmid',
    kAudioFileGlobalInfo_AllExtensions = 'alxt',
    kAudioFileGlobalInfo_AllHFSTypeCodes = 'ahfs',
    kAudioFileGlobalInfo_AllUTIs = 'auti',
    kAudioFileGlobalInfo_AllMIMETypes = 'amim',
    kAudioFileGlobalInfo_ExtensionsForType = 'fext',
    kAudioFileGlobalInfo_HFSTypeCodesForType = 'fhfs',
    kAudioFileGlobalInfo_UTIsForType = 'futi',
    kAudioFileGlobalInfo_MIMETypesForType = 'fmim',
    kAudioFileGlobalInfo_TypesForMIMEType = 'tmim',
    kAudioFileGlobalInfo_TypesForUTI = 'tuti',
    kAudioFileGlobalInfo_TypesForHFSTypeCode = 'thfs',
    kAudioFileGlobalInfo_TypesForExtension = 'text'
};
#else

enum {
    kAudioFileGlobalInfo_ReadableTypes = 'afrf',
    kAudioFileGlobalInfo_WritableTypes = 'afwf',
    kAudioFileGlobalInfo_FileTypeName = 'ftnm',
    kAudioFileGlobalInfo_AvailableStreamDescriptionsForFormat = 'sdid',
    kAudioFileGlobalInfo_AvailableFormatIDs = 'fmid',
    kAudioFileGlobalInfo_AllExtensions = 'alxt',
    kAudioFileGlobalInfo_AllHFSTypeCodes = 'ahfs',
    kAudioFileGlobalInfo_AllUTIs = 'auti',
    kAudioFileGlobalInfo_AllMIMETypes = 'amim',
    kAudioFileGlobalInfo_ExtensionsForType = 'fext',
    kAudioFileGlobalInfo_HFSTypeCodesForType = 'fhfs',
    kAudioFileGlobalInfo_UTIsForType = 'futi',
    kAudioFileGlobalInfo_MIMETypesForType = 'fmim',
    kAudioFileGlobalInfo_TypesForMIMEType = 'tmim',
    kAudioFileGlobalInfo_TypesForUTI = 'tuti',
    kAudioFileGlobalInfo_TypesForHFSTypeCode = 'thfs',
    kAudioFileGlobalInfo_TypesForExtension = 'text'
};
#endif

struct AudioFileTypeAndFormatID {
    AudioFileTypeID mFileType;
    UInt32 mFormatID;
};
typedef struct AudioFileTypeAndFormatID AudioFileTypeAndFormatID;
extern OSStatus AudioFileGetGlobalInfoSize(AudioFilePropertyID inPropertyID, UInt32 inSpecifierSize, void * _Nullable inSpecifier, UInt32 * _Nonnull outDataSize) API_AVAILABLE(macos(10.3), ios(2.0), watchos(2.0), tvos(9.0));
extern OSStatus AudioFileGetGlobalInfo(AudioFilePropertyID inPropertyID, UInt32 inSpecifierSize, void * _Nullable inSpecifier, UInt32 * _Nonnull ioDataSize, void * _Nonnull outPropertyData) API_AVAILABLE(macos(10.3), ios(2.0), watchos(2.0), tvos(9.0));
struct FSRef;
extern OSStatus AudioFileCreate(const struct FSRef * _Nonnull inParentRef, CFStringRef _Nonnull inFileName, AudioFileTypeID inFileType, const AudioStreamBasicDescription * _Nonnull inFormat, AudioFileFlags inFlags, struct FSRef * _Nonnull outNewFileRef, AudioFileID _Nullable * _Nonnull outAudioFile) API_DEPRECATED("No longer supported.", macos(10.2, 10.6)) API_UNAVAILABLE(ios, watchos, tvos);
extern OSStatus AudioFileInitialize(const struct FSRef * _Nonnull inFileRef, AudioFileTypeID inFileType, const AudioStreamBasicDescription * _Nonnull inFormat, AudioFileFlags inFlags, AudioFileID _Nullable * _Nonnull outAudioFile) API_DEPRECATED("No longer supported.", macos(10.2, 10.6)) API_UNAVAILABLE(ios, watchos, tvos);
extern OSStatus AudioFileOpen(const struct FSRef * _Nonnull inFileRef, AudioFilePermissions inPermissions, AudioFileTypeID inFileTypeHint, AudioFileID _Nullable * _Nonnull outAudioFile) API_DEPRECATED("No longer supported.", macos(10.2, 10.6)) API_UNAVAILABLE(ios, watchos, tvos);

#ifdef __cplusplus
}
#endif
