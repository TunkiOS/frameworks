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
    /// AIFF: plain samples with the big end first.
    kAudioFileAIFFType = 'AIFF',
    /// AIFC, which is AIFF with a name for how the sound is written.
    kAudioFileAIFCType = 'AIFC',
    /// WAVE.
    kAudioFileWAVEType = 'WAVE',
    /// WAVE for more than four gigabytes. It can be read.
    kAudioFileRF64Type = 'RF64',
    kAudioFileBW64Type = 'BW64',
    kAudioFileWave64Type = 'W64f',
    kAudioFileSoundDesigner2Type = 'Sd2f',
    /// The files of NeXT and Sun, which end in au or snd.
    kAudioFileNextType = 'NeXT',
    /// MPEG audio, layer 3.
    kAudioFileMP3Type = 'MPG3',
    /// MPEG audio, layer 2.
    kAudioFileMP2Type = 'MPG2',
    /// MPEG audio, layer 1.
    kAudioFileMP1Type = 'MPG1',
    kAudioFileAC3Type = 'ac-3',
    /// AAC packets one after the other, each with a header.
    kAudioFileAAC_ADTSType = 'adts',
    /// MPEG-4, with or without pictures.
    kAudioFileMPEG4Type = 'mp4f',
    /// MPEG-4 with nothing but sound.
    kAudioFileM4AType = 'm4af',
    /// MPEG-4 with a spoken book.
    kAudioFileM4BType = 'm4bf',
    /// Core Audio's own kind of file, for any format and any length.
    kAudioFileCAFType = 'caff',
    kAudioFile3GPType = '3gpp',
    kAudioFile3GP2Type = '3gp2',
    kAudioFileAMRType = 'amrf',
    kAudioFileFLACType = 'flac',
    kAudioFileLATMInLOASType = 'loas'
};
#else

enum {
    /// AIFF: plain samples with the big end first.
    kAudioFileAIFFType = 'AIFF',
    /// AIFC, which is AIFF with a name for how the sound is written.
    kAudioFileAIFCType = 'AIFC',
    /// WAVE.
    kAudioFileWAVEType = 'WAVE',
    /// WAVE for more than four gigabytes. It can be read.
    kAudioFileRF64Type = 'RF64',
    kAudioFileBW64Type = 'BW64',
    kAudioFileWave64Type = 'W64f',
    kAudioFileSoundDesigner2Type = 'Sd2f',
    /// The files of NeXT and Sun, which end in au or snd.
    kAudioFileNextType = 'NeXT',
    /// MPEG audio, layer 3.
    kAudioFileMP3Type = 'MPG3',
    /// MPEG audio, layer 2.
    kAudioFileMP2Type = 'MPG2',
    /// MPEG audio, layer 1.
    kAudioFileMP1Type = 'MPG1',
    kAudioFileAC3Type = 'ac-3',
    /// AAC packets one after the other, each with a header.
    kAudioFileAAC_ADTSType = 'adts',
    /// MPEG-4, with or without pictures.
    kAudioFileMPEG4Type = 'mp4f',
    /// MPEG-4 with nothing but sound.
    kAudioFileM4AType = 'm4af',
    /// MPEG-4 with a spoken book.
    kAudioFileM4BType = 'm4bf',
    /// Core Audio's own kind of file, for any format and any length.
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
    /// Something else went wrong.
    kAudioFileUnspecifiedError = 0x7768743f,
    /// It is no kind of file that is known here.
    kAudioFileUnsupportedFileTypeError = 0x7479703f,
    /// That kind of file can't hold sound written that way.
    kAudioFileUnsupportedDataFormatError = 0x666d743f,
    /// The file has no such property.
    kAudioFileUnsupportedPropertyError = 0x7074793f,
    /// The property takes another number of bytes.
    kAudioFileBadPropertySizeError = '!siz',
    /// The file wasn't opened for that.
    kAudioFilePermissionsError = 0x70726d3f,
    /// More sound can only follow once what comes after it has been moved.
    kAudioFileNotOptimizedError = 'optm',
    /// The file has no such part.
    kAudioFileInvalidChunkError = 0x63686b3f,
    kAudioFileDoesNotAllow64BitDataSizeError = 0x6f66663f,
    /// There is no packet of that number.
    kAudioFileInvalidPacketOffsetError = 0x70636b3f,
    kAudioFileInvalidPacketDependencyError = 0x6465703f,
    /// The file is broken.
    kAudioFileInvalidFileError = 0x6474613f,
    /// Files of this kind can't do that.
    kAudioFileOperationNotSupportedError = 1869627199,
    /// The file is closed.
    kAudioFileNotOpenError = -38,
    /// There is nothing more in the file.
    kAudioFileEndOfFileError = -39,
    /// That place is outside the file.
    kAudioFilePositionError = -40,
    kAudioFileFileNotFoundError = -43
};
#else

enum {
    /// Something else went wrong.
    kAudioFileUnspecifiedError = 0x7768743f,
    /// It is no kind of file that is known here.
    kAudioFileUnsupportedFileTypeError = 0x7479703f,
    /// That kind of file can't hold sound written that way.
    kAudioFileUnsupportedDataFormatError = 0x666d743f,
    /// The file has no such property.
    kAudioFileUnsupportedPropertyError = 0x7074793f,
    /// The property takes another number of bytes.
    kAudioFileBadPropertySizeError = '!siz',
    /// The file wasn't opened for that.
    kAudioFilePermissionsError = 0x70726d3f,
    /// More sound can only follow once what comes after it has been moved.
    kAudioFileNotOptimizedError = 'optm',
    /// The file has no such part.
    kAudioFileInvalidChunkError = 0x63686b3f,
    kAudioFileDoesNotAllow64BitDataSizeError = 0x6f66663f,
    /// There is no packet of that number.
    kAudioFileInvalidPacketOffsetError = 0x70636b3f,
    kAudioFileInvalidPacketDependencyError = 0x6465703f,
    /// The file is broken.
    kAudioFileInvalidFileError = 0x6474613f,
    /// Files of this kind can't do that.
    kAudioFileOperationNotSupportedError = 1869627199,
    /// The file is closed.
    kAudioFileNotOpenError = -38,
    /// There is nothing more in the file.
    kAudioFileEndOfFileError = -39,
    /// That place is outside the file.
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

/// A time as film counts it.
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

/// A place in the sound that has a name.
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

/// The marked places of a file.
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

/// A stretch of the sound that has a name.
struct AudioFileRegion {
    UInt32 mRegionID;
    CFStringRef _Nonnull mName;
    AudioFileRegionFlags mFlags;
    UInt32 mNumberMarkers;
    AudioFileMarker mMarkers[1];
};
typedef struct AudioFileRegion AudioFileRegion;

/// The named stretches of a file.
struct AudioFileRegionList {
    UInt32 mSMPTE_TimeType;
    UInt32 mNumberRegions;
    AudioFileRegion mRegions[1];
};
typedef struct AudioFileRegionList AudioFileRegionList;

/// Which packet a frame is in, and how far into it.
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

/// Which packet a byte is in, and how far into it.
struct AudioBytePacketTranslation {
    SInt64 mByte;
    SInt64 mPacket;
    UInt32 mByteOffsetInPacket;
    AudioBytePacketTranslationFlags mFlags;
};
typedef struct AudioBytePacketTranslation AudioBytePacketTranslation;

/// How many of the frames in a file's packets are meant to be heard, and how many are extra at either end.
struct AudioFilePacketTableInfo {
    SInt64 mNumberValidFrames;
    SInt32 mPrimingFrames;
    SInt32 mRemainderFrames;
};
typedef struct AudioFilePacketTableInfo AudioFilePacketTableInfo;

/// How many bytes a run of packets takes.
struct AudioPacketRangeByteCountTranslation {
    SInt64 mPacket;
    SInt64 mPacketCount;
    SInt64 mByteCountUpperBound;
};
typedef struct AudioPacketRangeByteCountTranslation AudioPacketRangeByteCountTranslation;

/// How many packets before one have to be decoded for it to sound right.
struct AudioPacketRollDistanceTranslation {
    SInt64 mPacket;
    SInt64 mRollDistance;
};
typedef struct AudioPacketRollDistanceTranslation AudioPacketRollDistanceTranslation;

/// The nearest packet that needs no other.
struct AudioIndependentPacketTranslation {
    SInt64 mPacket;
    SInt64 mIndependentlyDecodablePacket;
};
typedef struct AudioIndependentPacketTranslation AudioIndependentPacketTranslation;

/// Whether a packet needs no other, and how many after it have to be decoded.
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

/// Makes a file and opens it to be written.
extern OSStatus AudioFileCreateWithURL(CFURLRef _Nonnull inFileRef, AudioFileTypeID inFileType, const AudioStreamBasicDescription * _Nonnull inFormat, AudioFileFlags inFlags, AudioFileID _Nullable * _Nonnull outAudioFile) API_AVAILABLE(macos(10.5), ios(2.0), watchos(2.0), tvos(9.0));
/// Opens a file that exists.
extern OSStatus AudioFileOpenURL(CFURLRef _Nonnull inFileRef, AudioFilePermissions inPermissions, AudioFileTypeID inFileTypeHint, AudioFileID _Nullable * _Nonnull outAudioFile) API_AVAILABLE(macos(10.5), ios(2.0), watchos(2.0), tvos(9.0));
/// Reads bytes for a file that the program keeps in its own way.
typedef OSStatus (*AudioFile_ReadProc)(void * _Nonnull, SInt64, UInt32, void * _Nonnull, UInt32 * _Nonnull);
/// Writes bytes for a file that the program keeps in its own way.
typedef OSStatus (*AudioFile_WriteProc)(void * _Nonnull, SInt64, UInt32, const void * _Nonnull, UInt32 * _Nonnull);
/// Says how long a file is that the program keeps in its own way.
typedef SInt64 (*AudioFile_GetSizeProc)(void * _Nonnull);
/// Changes the length of a file that the program keeps in its own way.
typedef OSStatus (*AudioFile_SetSizeProc)(void * _Nonnull, SInt64);
/// Starts a new file in whatever place the functions write to.
extern OSStatus AudioFileInitializeWithCallbacks(void * _Nonnull inClientData, AudioFile_ReadProc _Nonnull inReadFunc, AudioFile_WriteProc _Nonnull inWriteFunc, AudioFile_GetSizeProc _Nonnull inGetSizeFunc, AudioFile_SetSizeProc _Nonnull inSetSizeFunc, AudioFileTypeID inFileType, const AudioStreamBasicDescription * _Nonnull inFormat, AudioFileFlags inFlags, AudioFileID _Nullable * _Nonnull outAudioFile) API_AVAILABLE(macos(10.3), ios(2.0), watchos(2.0), tvos(9.0));
/// Opens a file in whatever place the functions read from.
extern OSStatus AudioFileOpenWithCallbacks(void * _Nonnull inClientData, AudioFile_ReadProc _Nonnull inReadFunc, AudioFile_WriteProc _Nullable inWriteFunc, AudioFile_GetSizeProc _Nonnull inGetSizeFunc, AudioFile_SetSizeProc _Nullable inSetSizeFunc, AudioFileTypeID inFileTypeHint, AudioFileID _Nullable * _Nonnull outAudioFile) API_AVAILABLE(macos(10.3), ios(2.0), watchos(2.0), tvos(9.0));
/// Finishes a file and closes it.
extern OSStatus AudioFileClose(AudioFileID _Nonnull inAudioFile) API_AVAILABLE(macos(10.2), ios(2.0), watchos(2.0), tvos(9.0));
/// Moves the parts so that sound can be added at the end.
extern OSStatus AudioFileOptimize(AudioFileID _Nonnull inAudioFile) API_AVAILABLE(macos(10.2), ios(2.0), watchos(2.0), tvos(9.0));
/// Reads bytes of the sound, wherever packets begin.
extern OSStatus AudioFileReadBytes(AudioFileID _Nonnull inAudioFile, Boolean inUseCache, SInt64 inStartingByte, UInt32 * _Nonnull ioNumBytes, void * _Nonnull outBuffer) API_AVAILABLE(macos(10.2), ios(2.0), watchos(2.0), tvos(9.0));
/// Writes bytes of the sound, wherever packets begin.
extern OSStatus AudioFileWriteBytes(AudioFileID _Nonnull inAudioFile, Boolean inUseCache, SInt64 inStartingByte, UInt32 * _Nonnull ioNumBytes, const void * _Nonnull inBuffer) API_AVAILABLE(macos(10.2), ios(2.0), watchos(2.0), tvos(9.0));
/// Reads as many whole packets as there is room for.
extern OSStatus AudioFileReadPacketData(AudioFileID _Nonnull inAudioFile, Boolean inUseCache, UInt32 * _Nonnull ioNumBytes, AudioStreamPacketDescription * _Nullable outPacketDescriptions, SInt64 inStartingPacket, UInt32 * _Nonnull ioNumPackets, void * _Nullable outBuffer) API_AVAILABLE(macos(10.6), ios(2.2), watchos(2.0), tvos(9.0));
/// Reads packets. The buffer has to have room for the largest ones.
extern OSStatus AudioFileReadPackets(AudioFileID _Nonnull inAudioFile, Boolean inUseCache, UInt32 * _Nonnull outNumBytes, AudioStreamPacketDescription * _Nullable outPacketDescriptions, SInt64 inStartingPacket, UInt32 * _Nonnull ioNumPackets, void * _Nullable outBuffer) API_DEPRECATED("No longer supported.", macos(10.2, 10.10), ios(2.0, 8.0)) API_UNAVAILABLE(watchos, tvos);
/// Writes packets at a place in the sound.
extern OSStatus AudioFileWritePackets(AudioFileID _Nonnull inAudioFile, Boolean inUseCache, UInt32 inNumBytes, const AudioStreamPacketDescription * _Nullable inPacketDescriptions, SInt64 inStartingPacket, UInt32 * _Nonnull ioNumPackets, const void * _Nonnull inBuffer) API_AVAILABLE(macos(10.2), ios(2.0), watchos(2.0), tvos(9.0));
/// As AudioFileWritePackets, with a word on which packets need others.
extern OSStatus AudioFileWritePacketsWithDependencies(AudioFileID _Nonnull inAudioFile, Boolean inUseCache, UInt32 inNumBytes, const AudioStreamPacketDescription * _Nullable inPacketDescriptions, const AudioStreamPacketDependencyDescription * _Nonnull inPacketDependencies, SInt64 inStartingPacket, UInt32 * _Nonnull ioNumPackets, const void * _Nonnull inBuffer) API_AVAILABLE(macos(26.0), ios(26.0), watchos(26.0), tvos(26.0), visionos(26.0));
/// How many parts of some name the file has.
extern OSStatus AudioFileCountUserData(AudioFileID _Nonnull inAudioFile, UInt32 inUserDataID, UInt32 * _Nonnull outNumberItems) API_AVAILABLE(macos(10.4), ios(2.0), watchos(2.0), tvos(9.0));
/// How many bytes such a part has.
extern OSStatus AudioFileGetUserDataSize(AudioFileID _Nonnull inAudioFile, UInt32 inUserDataID, UInt32 inIndex, UInt32 * _Nonnull outUserDataSize) API_AVAILABLE(macos(10.4), ios(2.0), watchos(2.0), tvos(9.0));
/// How many bytes such a part has, however large it is.
extern OSStatus AudioFileGetUserDataSize64(AudioFileID _Nonnull inAudioFile, UInt32 inUserDataID, UInt32 inIndex, UInt64 * _Nonnull outUserDataSize) API_AVAILABLE(macos(14.0), ios(17.0), watchos(10.0), tvos(17.0));
/// Copies such a part out.
extern OSStatus AudioFileGetUserData(AudioFileID _Nonnull inAudioFile, UInt32 inUserDataID, UInt32 inIndex, UInt32 * _Nonnull ioUserDataSize, void * _Nonnull outUserData) API_AVAILABLE(macos(10.4), ios(2.0), watchos(2.0), tvos(9.0));
/// Copies some of such a part out.
extern OSStatus AudioFileGetUserDataAtOffset(AudioFileID _Nonnull inAudioFile, UInt32 inUserDataID, UInt32 inIndex, SInt64 inOffset, UInt32 * _Nonnull ioUserDataSize, void * _Nonnull outUserData) API_AVAILABLE(macos(14.0), ios(17.0), watchos(10.0), tvos(17.0));
/// Writes a part with a name of its own.
extern OSStatus AudioFileSetUserData(AudioFileID _Nonnull inAudioFile, UInt32 inUserDataID, UInt32 inIndex, UInt32 inUserDataSize, const void * _Nonnull inUserData) API_AVAILABLE(macos(10.4), ios(2.0), watchos(2.0), tvos(9.0));
/// Takes such a part out of the file.
extern OSStatus AudioFileRemoveUserData(AudioFileID _Nonnull inAudioFile, UInt32 inUserDataID, UInt32 inIndex) API_AVAILABLE(macos(10.5), ios(2.0), watchos(2.0), tvos(9.0));
#ifdef __OBJC__

enum __attribute__((enum_extensibility(open))) : AudioFilePropertyID {
    /// What kind of file it is.
    kAudioFilePropertyFileFormat = 'ffmt',
    /// How the sound is written.
    kAudioFilePropertyDataFormat = 'dfmt',
    /// Whether sound can be added without moving anything.
    kAudioFilePropertyIsOptimized = 'optm',
    /// What a decoder needs to know beyond the format.
    kAudioFilePropertyMagicCookieData = 'mgic',
    /// How many bytes the sound takes.
    kAudioFilePropertyAudioDataByteCount = 'bcnt',
    /// How many packets there are.
    kAudioFilePropertyAudioDataPacketCount = 'pcnt',
    /// The bytes in the largest packet.
    kAudioFilePropertyMaximumPacketSize = 'psze',
    /// Where in the file the sound begins.
    kAudioFilePropertyDataOffset = 'doff',
    /// Which channels there are.
    kAudioFilePropertyChannelLayout = 'cmap',
    /// Whether the lengths in the file wait until it is closed.
    kAudioFilePropertyDeferSizeUpdates = 'dszu',
    /// How the sound is written, in words.
    kAudioFilePropertyDataFormatName = 'fnme',
    /// The places that have names.
    kAudioFilePropertyMarkerList = 'mkls',
    /// The stretches that have names.
    kAudioFilePropertyRegionList = 'rgls',
    /// Turns the number of a packet into that of its first frame.
    kAudioFilePropertyPacketToFrame = 'pkfr',
    /// Finds the packet that a frame is in.
    kAudioFilePropertyFrameToPacket = 'frpk',
    /// Whether some packets can't be decoded without others.
    kAudioFilePropertyRestrictsRandomAccess = 'rrap',
    /// Finds how far ahead of a packet decoding has to begin.
    kAudioFilePropertyPacketToRollDistance = 'pkrl',
    /// Finds the last packet before one that needs no other.
    kAudioFilePropertyPreviousIndependentPacket = 'pind',
    /// Finds the first packet after one that needs no other.
    kAudioFilePropertyNextIndependentPacket = 'nind',
    /// Finds whether a packet needs others.
    kAudioFilePropertyPacketToDependencyInfo = 'pkdp',
    /// Turns the number of a packet into the place of its first byte.
    kAudioFilePropertyPacketToByte = 'pkby',
    /// Finds the packet that a byte is in.
    kAudioFilePropertyByteToPacket = 'bypk',
    /// The names of all parts of the file.
    kAudioFilePropertyChunkIDs = 'chid',
    /// The title, the artist and what else the file says of itself.
    kAudioFilePropertyInfoDictionary = 'info',
    /// How many frames are meant to be heard, and how many are extra.
    kAudioFilePropertyPacketTableInfo = 'pnfo',
    /// All formats that the sound can be played as.
    kAudioFilePropertyFormatList = 'flst',
    /// A size that no packet goes beyond, found without reading them all.
    kAudioFilePropertyPacketSizeUpperBound = 'pkub',
    /// The most bytes that a run of packets can take.
    kAudioFilePropertyPacketRangeByteCountUpperBound = 'prub',
    /// How many seconds of sound to leave room for ahead of what follows it.
    kAudioFilePropertyReserveDuration = 'rsrv',
    /// How many seconds the sound lasts.
    kAudioFilePropertyEstimatedDuration = 'edur',
    /// How many bits a second of the sound takes.
    kAudioFilePropertyBitRate = 'brat',
    kAudioFilePropertyID3Tag = 'id3t',
    kAudioFilePropertyID3TagOffset = 'id3o',
    /// How many bits the samples had before they were encoded.
    kAudioFilePropertySourceBitDepth = 'sbtd',
    kAudioFilePropertyAlbumArtwork = 'aart',
    /// How many tracks have sound.
    kAudioFilePropertyAudioTrackCount = 'atct',
    kAudioFilePropertyUseAudioTrack = 'uatk'
};
#else

enum {
    /// What kind of file it is.
    kAudioFilePropertyFileFormat = 'ffmt',
    /// How the sound is written.
    kAudioFilePropertyDataFormat = 'dfmt',
    /// Whether sound can be added without moving anything.
    kAudioFilePropertyIsOptimized = 'optm',
    /// What a decoder needs to know beyond the format.
    kAudioFilePropertyMagicCookieData = 'mgic',
    /// How many bytes the sound takes.
    kAudioFilePropertyAudioDataByteCount = 'bcnt',
    /// How many packets there are.
    kAudioFilePropertyAudioDataPacketCount = 'pcnt',
    /// The bytes in the largest packet.
    kAudioFilePropertyMaximumPacketSize = 'psze',
    /// Where in the file the sound begins.
    kAudioFilePropertyDataOffset = 'doff',
    /// Which channels there are.
    kAudioFilePropertyChannelLayout = 'cmap',
    /// Whether the lengths in the file wait until it is closed.
    kAudioFilePropertyDeferSizeUpdates = 'dszu',
    /// How the sound is written, in words.
    kAudioFilePropertyDataFormatName = 'fnme',
    /// The places that have names.
    kAudioFilePropertyMarkerList = 'mkls',
    /// The stretches that have names.
    kAudioFilePropertyRegionList = 'rgls',
    /// Turns the number of a packet into that of its first frame.
    kAudioFilePropertyPacketToFrame = 'pkfr',
    /// Finds the packet that a frame is in.
    kAudioFilePropertyFrameToPacket = 'frpk',
    /// Whether some packets can't be decoded without others.
    kAudioFilePropertyRestrictsRandomAccess = 'rrap',
    /// Finds how far ahead of a packet decoding has to begin.
    kAudioFilePropertyPacketToRollDistance = 'pkrl',
    /// Finds the last packet before one that needs no other.
    kAudioFilePropertyPreviousIndependentPacket = 'pind',
    /// Finds the first packet after one that needs no other.
    kAudioFilePropertyNextIndependentPacket = 'nind',
    /// Finds whether a packet needs others.
    kAudioFilePropertyPacketToDependencyInfo = 'pkdp',
    /// Turns the number of a packet into the place of its first byte.
    kAudioFilePropertyPacketToByte = 'pkby',
    /// Finds the packet that a byte is in.
    kAudioFilePropertyByteToPacket = 'bypk',
    /// The names of all parts of the file.
    kAudioFilePropertyChunkIDs = 'chid',
    /// The title, the artist and what else the file says of itself.
    kAudioFilePropertyInfoDictionary = 'info',
    /// How many frames are meant to be heard, and how many are extra.
    kAudioFilePropertyPacketTableInfo = 'pnfo',
    /// All formats that the sound can be played as.
    kAudioFilePropertyFormatList = 'flst',
    /// A size that no packet goes beyond, found without reading them all.
    kAudioFilePropertyPacketSizeUpperBound = 'pkub',
    /// The most bytes that a run of packets can take.
    kAudioFilePropertyPacketRangeByteCountUpperBound = 'prub',
    /// How many seconds of sound to leave room for ahead of what follows it.
    kAudioFilePropertyReserveDuration = 'rsrv',
    /// How many seconds the sound lasts.
    kAudioFilePropertyEstimatedDuration = 'edur',
    /// How many bits a second of the sound takes.
    kAudioFilePropertyBitRate = 'brat',
    kAudioFilePropertyID3Tag = 'id3t',
    kAudioFilePropertyID3TagOffset = 'id3o',
    /// How many bits the samples had before they were encoded.
    kAudioFilePropertySourceBitDepth = 'sbtd',
    kAudioFilePropertyAlbumArtwork = 'aart',
    /// How many tracks have sound.
    kAudioFilePropertyAudioTrackCount = 'atct',
    kAudioFilePropertyUseAudioTrack = 'uatk'
};
#endif
/// How many bytes a property takes, and whether it can be set.
extern OSStatus AudioFileGetPropertyInfo(AudioFileID _Nonnull inAudioFile, AudioFilePropertyID inPropertyID, UInt32 * _Nullable outDataSize, UInt32 * _Nullable isWritable) API_AVAILABLE(macos(10.2), ios(2.0), watchos(2.0), tvos(9.0));
/// Copies the value of a property out.
extern OSStatus AudioFileGetProperty(AudioFileID _Nonnull inAudioFile, AudioFilePropertyID inPropertyID, UInt32 * _Nonnull ioDataSize, void * _Nonnull outPropertyData) API_AVAILABLE(macos(10.2), ios(2.0), watchos(2.0), tvos(9.0));
/// Gives a property a value.
extern OSStatus AudioFileSetProperty(AudioFileID _Nonnull inAudioFile, AudioFilePropertyID inPropertyID, UInt32 inDataSize, const void * _Nonnull inPropertyData) API_AVAILABLE(macos(10.2), ios(2.0), watchos(2.0), tvos(9.0));
#ifdef __OBJC__

enum __attribute__((enum_extensibility(open))) : AudioFilePropertyID {
    /// The kinds of file that can be read.
    kAudioFileGlobalInfo_ReadableTypes = 'afrf',
    /// The kinds of file that can be written.
    kAudioFileGlobalInfo_WritableTypes = 'afwf',
    /// What a kind of file is called.
    kAudioFileGlobalInfo_FileTypeName = 'ftnm',
    /// The ways in which a kind of file can hold a format.
    kAudioFileGlobalInfo_AvailableStreamDescriptionsForFormat = 'sdid',
    /// The formats that a kind of file can hold.
    kAudioFileGlobalInfo_AvailableFormatIDs = 'fmid',
    /// The endings of all file names that are known.
    kAudioFileGlobalInfo_AllExtensions = 'alxt',
    /// All the four-letter types that are known.
    kAudioFileGlobalInfo_AllHFSTypeCodes = 'ahfs',
    /// All the type identifiers that are known.
    kAudioFileGlobalInfo_AllUTIs = 'auti',
    /// All the MIME types that are known.
    kAudioFileGlobalInfo_AllMIMETypes = 'amim',
    /// The endings that go with a kind of file.
    kAudioFileGlobalInfo_ExtensionsForType = 'fext',
    /// The four-letter types that go with a kind of file.
    kAudioFileGlobalInfo_HFSTypeCodesForType = 'fhfs',
    /// The type identifiers that go with a kind of file.
    kAudioFileGlobalInfo_UTIsForType = 'futi',
    /// The MIME types that go with a kind of file.
    kAudioFileGlobalInfo_MIMETypesForType = 'fmim',
    /// The kinds of file that go with a MIME type.
    kAudioFileGlobalInfo_TypesForMIMEType = 'tmim',
    /// The kinds of file that go with a type identifier.
    kAudioFileGlobalInfo_TypesForUTI = 'tuti',
    /// The kinds of file that go with a four-letter type.
    kAudioFileGlobalInfo_TypesForHFSTypeCode = 'thfs',
    /// The kinds of file that go with an ending.
    kAudioFileGlobalInfo_TypesForExtension = 'text'
};
#else

enum {
    /// The kinds of file that can be read.
    kAudioFileGlobalInfo_ReadableTypes = 'afrf',
    /// The kinds of file that can be written.
    kAudioFileGlobalInfo_WritableTypes = 'afwf',
    /// What a kind of file is called.
    kAudioFileGlobalInfo_FileTypeName = 'ftnm',
    /// The ways in which a kind of file can hold a format.
    kAudioFileGlobalInfo_AvailableStreamDescriptionsForFormat = 'sdid',
    /// The formats that a kind of file can hold.
    kAudioFileGlobalInfo_AvailableFormatIDs = 'fmid',
    /// The endings of all file names that are known.
    kAudioFileGlobalInfo_AllExtensions = 'alxt',
    /// All the four-letter types that are known.
    kAudioFileGlobalInfo_AllHFSTypeCodes = 'ahfs',
    /// All the type identifiers that are known.
    kAudioFileGlobalInfo_AllUTIs = 'auti',
    /// All the MIME types that are known.
    kAudioFileGlobalInfo_AllMIMETypes = 'amim',
    /// The endings that go with a kind of file.
    kAudioFileGlobalInfo_ExtensionsForType = 'fext',
    /// The four-letter types that go with a kind of file.
    kAudioFileGlobalInfo_HFSTypeCodesForType = 'fhfs',
    /// The type identifiers that go with a kind of file.
    kAudioFileGlobalInfo_UTIsForType = 'futi',
    /// The MIME types that go with a kind of file.
    kAudioFileGlobalInfo_MIMETypesForType = 'fmim',
    /// The kinds of file that go with a MIME type.
    kAudioFileGlobalInfo_TypesForMIMEType = 'tmim',
    /// The kinds of file that go with a type identifier.
    kAudioFileGlobalInfo_TypesForUTI = 'tuti',
    /// The kinds of file that go with a four-letter type.
    kAudioFileGlobalInfo_TypesForHFSTypeCode = 'thfs',
    /// The kinds of file that go with an ending.
    kAudioFileGlobalInfo_TypesForExtension = 'text'
};
#endif

/// A kind of file and a format in it.
struct AudioFileTypeAndFormatID {
    AudioFileTypeID mFileType;
    UInt32 mFormatID;
};
typedef struct AudioFileTypeAndFormatID AudioFileTypeAndFormatID;
/// How many bytes an answer about files in general takes.
extern OSStatus AudioFileGetGlobalInfoSize(AudioFilePropertyID inPropertyID, UInt32 inSpecifierSize, void * _Nullable inSpecifier, UInt32 * _Nonnull outDataSize) API_AVAILABLE(macos(10.3), ios(2.0), watchos(2.0), tvos(9.0));
/// Answers a question about files in general.
extern OSStatus AudioFileGetGlobalInfo(AudioFilePropertyID inPropertyID, UInt32 inSpecifierSize, void * _Nullable inSpecifier, UInt32 * _Nonnull ioDataSize, void * _Nonnull outPropertyData) API_AVAILABLE(macos(10.3), ios(2.0), watchos(2.0), tvos(9.0));
struct FSRef;
extern OSStatus AudioFileCreate(const struct FSRef * _Nonnull inParentRef, CFStringRef _Nonnull inFileName, AudioFileTypeID inFileType, const AudioStreamBasicDescription * _Nonnull inFormat, AudioFileFlags inFlags, struct FSRef * _Nonnull outNewFileRef, AudioFileID _Nullable * _Nonnull outAudioFile) API_DEPRECATED("No longer supported.", macos(10.2, 10.6)) API_UNAVAILABLE(ios, watchos, tvos);
extern OSStatus AudioFileInitialize(const struct FSRef * _Nonnull inFileRef, AudioFileTypeID inFileType, const AudioStreamBasicDescription * _Nonnull inFormat, AudioFileFlags inFlags, AudioFileID _Nullable * _Nonnull outAudioFile) API_DEPRECATED("No longer supported.", macos(10.2, 10.6)) API_UNAVAILABLE(ios, watchos, tvos);
extern OSStatus AudioFileOpen(const struct FSRef * _Nonnull inFileRef, AudioFilePermissions inPermissions, AudioFileTypeID inFileTypeHint, AudioFileID _Nullable * _Nonnull outAudioFile) API_DEPRECATED("No longer supported.", macos(10.2, 10.6)) API_UNAVAILABLE(ios, watchos, tvos);

#ifdef __cplusplus
}
#endif
