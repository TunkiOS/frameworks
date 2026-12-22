#pragma once
#include <os/availability.h>
#include <CoreAudioTypes/CoreAudioTypes.h>

#ifdef __cplusplus
extern "C" {
#endif

#ifdef __OBJC__

enum __attribute__((enum_extensibility(open))) : UInt32 {
    kCAF_FileType = 'caff',
    kCAF_FileVersion_Initial = 1
};
#else

enum {
    kCAF_FileType = 'caff',
    kCAF_FileVersion_Initial = 1
};
#endif
#ifdef __OBJC__

enum __attribute__((enum_extensibility(open))) : UInt32 {
    kCAF_StreamDescriptionChunkID = 'desc',
    kCAF_AudioDataChunkID = 'data',
    kCAF_ChannelLayoutChunkID = 'chan',
    kCAF_FillerChunkID = 'free',
    kCAF_MarkerChunkID = 'mark',
    kCAF_RegionChunkID = 'regn',
    kCAF_InstrumentChunkID = 'inst',
    kCAF_MagicCookieID = 'kuki',
    kCAF_InfoStringsChunkID = 'info',
    kCAF_EditCommentsChunkID = 'edct',
    kCAF_PacketTableChunkID = 'pakt',
    kCAF_StringsChunkID = 'strg',
    kCAF_UUIDChunkID = 'uuid',
    kCAF_PeakChunkID = 'peak',
    kCAF_OverviewChunkID = 'ovvw',
    kCAF_MIDIChunkID = 'midi',
    kCAF_UMIDChunkID = 'umid',
    kCAF_FormatListID = 'ldsc',
    kCAF_iXMLChunkID = 'iXML'
};
#else

enum {
    kCAF_StreamDescriptionChunkID = 'desc',
    kCAF_AudioDataChunkID = 'data',
    kCAF_ChannelLayoutChunkID = 'chan',
    kCAF_FillerChunkID = 'free',
    kCAF_MarkerChunkID = 'mark',
    kCAF_RegionChunkID = 'regn',
    kCAF_InstrumentChunkID = 'inst',
    kCAF_MagicCookieID = 'kuki',
    kCAF_InfoStringsChunkID = 'info',
    kCAF_EditCommentsChunkID = 'edct',
    kCAF_PacketTableChunkID = 'pakt',
    kCAF_StringsChunkID = 'strg',
    kCAF_UUIDChunkID = 'uuid',
    kCAF_PeakChunkID = 'peak',
    kCAF_OverviewChunkID = 'ovvw',
    kCAF_MIDIChunkID = 'midi',
    kCAF_UMIDChunkID = 'umid',
    kCAF_FormatListID = 'ldsc',
    kCAF_iXMLChunkID = 'iXML'
};
#endif

struct __attribute__((packed)) CAFFileHeader {
    UInt32 mFileType;
    UInt16 mFileVersion;
    UInt16 mFileFlags;
};
typedef struct CAFFileHeader CAFFileHeader;

struct __attribute__((packed)) CAFChunkHeader {
    UInt32 mChunkType;
    SInt64 mChunkSize;
};
typedef struct CAFChunkHeader CAFChunkHeader;

struct __attribute__((packed)) CAF_UUID_ChunkHeader {
    CAFChunkHeader mHeader;
    UInt8 mUUID[16];
};
typedef struct CAF_UUID_ChunkHeader CAF_UUID_ChunkHeader;
#ifdef __OBJC__
enum __attribute__((flag_enum)) __attribute__((enum_extensibility(open))) CAFFormatFlags : UInt32;
typedef enum CAFFormatFlags CAFFormatFlags;

enum CAFFormatFlags : UInt32 {
    kCAFLinearPCMFormatFlagIsFloat = (1L << 0),
    kCAFLinearPCMFormatFlagIsLittleEndian = (1L << 1)
};
#else
typedef UInt32 CAFFormatFlags;

enum {
    kCAFLinearPCMFormatFlagIsFloat = (1L << 0),
    kCAFLinearPCMFormatFlagIsLittleEndian = (1L << 1)
};
#endif

struct __attribute__((packed)) CAFAudioDescription {
    Float64 mSampleRate;
    UInt32 mFormatID;
    CAFFormatFlags mFormatFlags;
    UInt32 mBytesPerPacket;
    UInt32 mFramesPerPacket;
    UInt32 mChannelsPerFrame;
    UInt32 mBitsPerChannel;
};
typedef struct CAFAudioDescription CAFAudioDescription;

struct __attribute__((packed)) CAFAudioFormatListItem {
    CAFAudioDescription mFormat;
    UInt32 mChannelLayoutTag;
};

struct __attribute__((packed)) CAFPacketTableHeader {
    SInt64 mNumberPackets;
    SInt64 mNumberValidFrames;
    SInt32 mPrimingFrames;
    SInt32 mRemainderFrames;
    UInt8 mPacketDescriptions[1];
};
typedef struct CAFPacketTableHeader CAFPacketTableHeader;

struct __attribute__((packed)) CAFDataChunk {
    UInt32 mEditCount;
    UInt8 mData[1];
};
typedef struct CAFDataChunk CAFDataChunk;
#ifdef __OBJC__

enum __attribute__((enum_extensibility(open))) : UInt32 {
    kCAFMarkerType_Generic = 0,
    kCAFMarkerType_ProgramStart = 'pbeg',
    kCAFMarkerType_ProgramEnd = 'pend',
    kCAFMarkerType_TrackStart = 'tbeg',
    kCAFMarkerType_TrackEnd = 'tend',
    kCAFMarkerType_Index = 'indx',
    kCAFMarkerType_RegionStart = 'rbeg',
    kCAFMarkerType_RegionEnd = 'rend',
    kCAFMarkerType_RegionSyncPoint = 'rsyc',
    kCAFMarkerType_SelectionStart = 'sbeg',
    kCAFMarkerType_SelectionEnd = 'send',
    kCAFMarkerType_EditSourceBegin = 'cbeg',
    kCAFMarkerType_EditSourceEnd = 'cend',
    kCAFMarkerType_EditDestinationBegin = 'dbeg',
    kCAFMarkerType_EditDestinationEnd = 'dend',
    kCAFMarkerType_SustainLoopStart = 'slbg',
    kCAFMarkerType_SustainLoopEnd = 'slen',
    kCAFMarkerType_ReleaseLoopStart = 'rlbg',
    kCAFMarkerType_ReleaseLoopEnd = 'rlen',
    kCAFMarkerType_SavedPlayPosition = 'sply',
    kCAFMarkerType_Tempo = 'tmpo',
    kCAFMarkerType_TimeSignature = 'tsig',
    kCAFMarkerType_KeySignature = 'ksig'
};
#else

enum {
    kCAFMarkerType_Generic = 0,
    kCAFMarkerType_ProgramStart = 'pbeg',
    kCAFMarkerType_ProgramEnd = 'pend',
    kCAFMarkerType_TrackStart = 'tbeg',
    kCAFMarkerType_TrackEnd = 'tend',
    kCAFMarkerType_Index = 'indx',
    kCAFMarkerType_RegionStart = 'rbeg',
    kCAFMarkerType_RegionEnd = 'rend',
    kCAFMarkerType_RegionSyncPoint = 'rsyc',
    kCAFMarkerType_SelectionStart = 'sbeg',
    kCAFMarkerType_SelectionEnd = 'send',
    kCAFMarkerType_EditSourceBegin = 'cbeg',
    kCAFMarkerType_EditSourceEnd = 'cend',
    kCAFMarkerType_EditDestinationBegin = 'dbeg',
    kCAFMarkerType_EditDestinationEnd = 'dend',
    kCAFMarkerType_SustainLoopStart = 'slbg',
    kCAFMarkerType_SustainLoopEnd = 'slen',
    kCAFMarkerType_ReleaseLoopStart = 'rlbg',
    kCAFMarkerType_ReleaseLoopEnd = 'rlen',
    kCAFMarkerType_SavedPlayPosition = 'sply',
    kCAFMarkerType_Tempo = 'tmpo',
    kCAFMarkerType_TimeSignature = 'tsig',
    kCAFMarkerType_KeySignature = 'ksig'
};
#endif
#ifdef __OBJC__

enum __attribute__((enum_extensibility(open))) : UInt32 {
    kCAF_SMPTE_TimeTypeNone = 0,
    kCAF_SMPTE_TimeType24 = 1,
    kCAF_SMPTE_TimeType25 = 2,
    kCAF_SMPTE_TimeType30Drop = 3,
    kCAF_SMPTE_TimeType30 = 4,
    kCAF_SMPTE_TimeType2997 = 5,
    kCAF_SMPTE_TimeType2997Drop = 6,
    kCAF_SMPTE_TimeType60 = 7,
    kCAF_SMPTE_TimeType5994 = 8,
    kCAF_SMPTE_TimeType60Drop = 9,
    kCAF_SMPTE_TimeType5994Drop = 10,
    kCAF_SMPTE_TimeType50 = 11,
    kCAF_SMPTE_TimeType2398 = 12
};
#else

enum {
    kCAF_SMPTE_TimeTypeNone = 0,
    kCAF_SMPTE_TimeType24 = 1,
    kCAF_SMPTE_TimeType25 = 2,
    kCAF_SMPTE_TimeType30Drop = 3,
    kCAF_SMPTE_TimeType30 = 4,
    kCAF_SMPTE_TimeType2997 = 5,
    kCAF_SMPTE_TimeType2997Drop = 6,
    kCAF_SMPTE_TimeType60 = 7,
    kCAF_SMPTE_TimeType5994 = 8,
    kCAF_SMPTE_TimeType60Drop = 9,
    kCAF_SMPTE_TimeType5994Drop = 10,
    kCAF_SMPTE_TimeType50 = 11,
    kCAF_SMPTE_TimeType2398 = 12
};
#endif

struct __attribute__((packed)) CAF_SMPTE_Time {
    SInt8 mHours;
    SInt8 mMinutes;
    SInt8 mSeconds;
    SInt8 mFrames;
    UInt32 mSubFrameSampleOffset;
};
typedef struct CAF_SMPTE_Time CAF_SMPTE_Time;

struct __attribute__((packed)) CAFMarker {
    UInt32 mType;
    Float64 mFramePosition;
    UInt32 mMarkerID;
    CAF_SMPTE_Time mSMPTETime;
    UInt32 mChannel;
};
typedef struct CAFMarker CAFMarker;

struct __attribute__((packed)) CAFMarkerChunk {
    UInt32 mSMPTE_TimeType;
    UInt32 mNumberMarkers;
    CAFMarker mMarkers[1];
};
typedef struct CAFMarkerChunk CAFMarkerChunk;
#ifdef __OBJC__
enum __attribute__((flag_enum)) __attribute__((enum_extensibility(open))) CAFRegionFlags : UInt32;
typedef enum CAFRegionFlags CAFRegionFlags;

enum CAFRegionFlags : UInt32 {
    kCAFRegionFlag_LoopEnable = 1,
    kCAFRegionFlag_PlayForward = 2,
    kCAFRegionFlag_PlayBackward = 4
};
#else
typedef UInt32 CAFRegionFlags;

enum {
    kCAFRegionFlag_LoopEnable = 1,
    kCAFRegionFlag_PlayForward = 2,
    kCAFRegionFlag_PlayBackward = 4
};
#endif

struct __attribute__((packed)) CAFRegion {
    UInt32 mRegionID;
    CAFRegionFlags mFlags;
    UInt32 mNumberMarkers;
    CAFMarker mMarkers[1];
};
typedef struct CAFRegion CAFRegion;

struct __attribute__((packed)) CAFRegionChunk {
    UInt32 mSMPTE_TimeType;
    UInt32 mNumberRegions;
    CAFRegion mRegions[1];
};
typedef struct CAFRegionChunk CAFRegionChunk;

struct __attribute__((packed)) CAFInstrumentChunk {
    Float32 mBaseNote;
    UInt8 mMIDILowNote;
    UInt8 mMIDIHighNote;
    UInt8 mMIDILowVelocity;
    UInt8 mMIDIHighVelocity;
    Float32 mdBGain;
    UInt32 mStartRegionID;
    UInt32 mSustainRegionID;
    UInt32 mReleaseRegionID;
    UInt32 mInstrumentID;
};
typedef struct CAFInstrumentChunk CAFInstrumentChunk;

struct __attribute__((packed)) CAFStringID {
    UInt32 mStringID;
    SInt64 mStringStartByteOffset;
};
typedef struct CAFStringID CAFStringID;

struct __attribute__((packed)) CAFStrings {
    UInt32 mNumEntries;
    CAFStringID mStringsIDs[1];
};
typedef struct CAFStrings CAFStrings;

struct __attribute__((packed)) CAFInfoStrings {
    UInt32 mNumEntries;
};
typedef struct CAFInfoStrings CAFInfoStrings;

struct __attribute__((packed)) CAFPositionPeak {
    Float32 mValue;
    UInt64 mFrameNumber;
};
typedef struct CAFPositionPeak CAFPositionPeak;

struct __attribute__((packed)) CAFPeakChunk {
    UInt32 mEditCount;
    CAFPositionPeak mPeaks[1];
};
typedef struct CAFPeakChunk CAFPeakChunk;

struct __attribute__((packed)) CAFOverviewSample {
    SInt16 mMinValue;
    SInt16 mMaxValue;
};
typedef struct CAFOverviewSample CAFOverviewSample;

struct __attribute__((packed)) CAFOverviewChunk {
    UInt32 mEditCount;
    UInt32 mNumFramesPerOVWSample;
    CAFOverviewSample mData[1];
};
typedef struct CAFOverviewChunk CAFOverviewChunk;

struct __attribute__((packed)) CAFUMIDChunk {
    UInt8 mBytes[64];
};
typedef struct CAFUMIDChunk CAFUMIDChunk;

#ifdef __cplusplus
}
#endif
