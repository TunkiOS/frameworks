#pragma once
#include <os/availability.h>
#include <AudioToolbox/AudioFile.h>

#ifdef __cplusplus
extern "C" {
#endif

#ifdef __OBJC__

enum __attribute__((flag_enum)) __attribute__((enum_extensibility(open))) AudioFileStreamPropertyFlags : UInt32;
typedef enum AudioFileStreamPropertyFlags AudioFileStreamPropertyFlags;

enum AudioFileStreamPropertyFlags : UInt32 {
    kAudioFileStreamPropertyFlag_PropertyIsCached = 1,
    kAudioFileStreamPropertyFlag_CacheProperty = 2
};
#else
typedef UInt32 AudioFileStreamPropertyFlags;

enum {
    kAudioFileStreamPropertyFlag_PropertyIsCached = 1,
    kAudioFileStreamPropertyFlag_CacheProperty = 2
};
#endif
#ifdef __OBJC__
enum __attribute__((flag_enum)) __attribute__((enum_extensibility(open))) AudioFileStreamParseFlags : UInt32;
typedef enum AudioFileStreamParseFlags AudioFileStreamParseFlags;

enum AudioFileStreamParseFlags : UInt32 {
    kAudioFileStreamParseFlag_Discontinuity = 1
};
#else
typedef UInt32 AudioFileStreamParseFlags;

enum {
    kAudioFileStreamParseFlag_Discontinuity = 1
};
#endif
#ifdef __OBJC__
enum __attribute__((flag_enum)) __attribute__((enum_extensibility(open))) AudioFileStreamSeekFlags : UInt32;
typedef enum AudioFileStreamSeekFlags AudioFileStreamSeekFlags;

enum AudioFileStreamSeekFlags : UInt32 {
    kAudioFileStreamSeekFlag_OffsetIsEstimated = 1
};
#else
typedef UInt32 AudioFileStreamSeekFlags;

enum {
    kAudioFileStreamSeekFlag_OffsetIsEstimated = 1
};
#endif
typedef UInt32 AudioFileStreamPropertyID;
struct OpaqueAudioFileStreamID;
typedef struct OpaqueAudioFileStreamID *AudioFileStreamID;
typedef void (*AudioFileStream_PropertyListenerProc)(void * _Nonnull, AudioFileStreamID _Nonnull, AudioFileStreamPropertyID, AudioFileStreamPropertyFlags * _Nonnull);
typedef void (*AudioFileStream_PacketsProc)(void * _Nonnull, UInt32, UInt32, const void * _Nonnull, AudioStreamPacketDescription * _Nullable);
#ifdef __OBJC__

enum __attribute__((enum_extensibility(open))) : OSStatus {
    kAudioFileStreamError_UnsupportedFileType = 0x7479703f,
    kAudioFileStreamError_UnsupportedDataFormat = 0x666d743f,
    kAudioFileStreamError_UnsupportedProperty = 0x7074793f,
    kAudioFileStreamError_BadPropertySize = '!siz',
    kAudioFileStreamError_NotOptimized = 'optm',
    kAudioFileStreamError_InvalidPacketOffset = 0x70636b3f,
    kAudioFileStreamError_InvalidFile = 0x6474613f,
    kAudioFileStreamError_ValueUnknown = 0x756e6b3f,
    kAudioFileStreamError_DataUnavailable = 'more',
    kAudioFileStreamError_IllegalOperation = 'nope',
    kAudioFileStreamError_UnspecifiedError = 0x7768743f,
    kAudioFileStreamError_DiscontinuityCantRecover = 'dsc!'
};
#else

enum {
    kAudioFileStreamError_UnsupportedFileType = 0x7479703f,
    kAudioFileStreamError_UnsupportedDataFormat = 0x666d743f,
    kAudioFileStreamError_UnsupportedProperty = 0x7074793f,
    kAudioFileStreamError_BadPropertySize = '!siz',
    kAudioFileStreamError_NotOptimized = 'optm',
    kAudioFileStreamError_InvalidPacketOffset = 0x70636b3f,
    kAudioFileStreamError_InvalidFile = 0x6474613f,
    kAudioFileStreamError_ValueUnknown = 0x756e6b3f,
    kAudioFileStreamError_DataUnavailable = 'more',
    kAudioFileStreamError_IllegalOperation = 'nope',
    kAudioFileStreamError_UnspecifiedError = 0x7768743f,
    kAudioFileStreamError_DiscontinuityCantRecover = 'dsc!'
};
#endif
#ifdef __OBJC__

enum __attribute__((enum_extensibility(open))) : AudioFileStreamPropertyID {
    kAudioFileStreamProperty_ReadyToProducePackets = 'redy',
    kAudioFileStreamProperty_FileFormat = 'ffmt',
    kAudioFileStreamProperty_DataFormat = 'dfmt',
    kAudioFileStreamProperty_FormatList = 'flst',
    kAudioFileStreamProperty_MagicCookieData = 'mgic',
    kAudioFileStreamProperty_AudioDataByteCount = 'bcnt',
    kAudioFileStreamProperty_AudioDataPacketCount = 'pcnt',
    kAudioFileStreamProperty_MaximumPacketSize = 'psze',
    kAudioFileStreamProperty_DataOffset = 'doff',
    kAudioFileStreamProperty_ChannelLayout = 'cmap',
    kAudioFileStreamProperty_PacketToFrame = 'pkfr',
    kAudioFileStreamProperty_FrameToPacket = 'frpk',
    kAudioFileStreamProperty_RestrictsRandomAccess = 'rrap',
    kAudioFileStreamProperty_PacketToRollDistance = 'pkrl',
    kAudioFileStreamProperty_PreviousIndependentPacket = 'pind',
    kAudioFileStreamProperty_NextIndependentPacket = 'nind',
    kAudioFileStreamProperty_PacketToDependencyInfo = 'pkdp',
    kAudioFileStreamProperty_PacketToByte = 'pkby',
    kAudioFileStreamProperty_ByteToPacket = 'bypk',
    kAudioFileStreamProperty_PacketTableInfo = 'pnfo',
    kAudioFileStreamProperty_PacketSizeUpperBound = 'pkub',
    kAudioFileStreamProperty_AverageBytesPerPacket = 'abpp',
    kAudioFileStreamProperty_BitRate = 'brat',
    kAudioFileStreamProperty_InfoDictionary = 'info'
};
#else

enum {
    kAudioFileStreamProperty_ReadyToProducePackets = 'redy',
    kAudioFileStreamProperty_FileFormat = 'ffmt',
    kAudioFileStreamProperty_DataFormat = 'dfmt',
    kAudioFileStreamProperty_FormatList = 'flst',
    kAudioFileStreamProperty_MagicCookieData = 'mgic',
    kAudioFileStreamProperty_AudioDataByteCount = 'bcnt',
    kAudioFileStreamProperty_AudioDataPacketCount = 'pcnt',
    kAudioFileStreamProperty_MaximumPacketSize = 'psze',
    kAudioFileStreamProperty_DataOffset = 'doff',
    kAudioFileStreamProperty_ChannelLayout = 'cmap',
    kAudioFileStreamProperty_PacketToFrame = 'pkfr',
    kAudioFileStreamProperty_FrameToPacket = 'frpk',
    kAudioFileStreamProperty_RestrictsRandomAccess = 'rrap',
    kAudioFileStreamProperty_PacketToRollDistance = 'pkrl',
    kAudioFileStreamProperty_PreviousIndependentPacket = 'pind',
    kAudioFileStreamProperty_NextIndependentPacket = 'nind',
    kAudioFileStreamProperty_PacketToDependencyInfo = 'pkdp',
    kAudioFileStreamProperty_PacketToByte = 'pkby',
    kAudioFileStreamProperty_ByteToPacket = 'bypk',
    kAudioFileStreamProperty_PacketTableInfo = 'pnfo',
    kAudioFileStreamProperty_PacketSizeUpperBound = 'pkub',
    kAudioFileStreamProperty_AverageBytesPerPacket = 'abpp',
    kAudioFileStreamProperty_BitRate = 'brat',
    kAudioFileStreamProperty_InfoDictionary = 'info'
};
#endif
extern OSStatus AudioFileStreamOpen(void * _Nullable inClientData, AudioFileStream_PropertyListenerProc _Nonnull inPropertyListenerProc, AudioFileStream_PacketsProc _Nonnull inPacketsProc, AudioFileTypeID inFileTypeHint, AudioFileStreamID _Nullable * _Nonnull outAudioFileStream) API_AVAILABLE(macos(10.5), ios(2.0), watchos(2.0), tvos(9.0));
extern OSStatus AudioFileStreamParseBytes(AudioFileStreamID _Nonnull inAudioFileStream, UInt32 inDataByteSize, const void * _Nullable inData, AudioFileStreamParseFlags inFlags) API_AVAILABLE(macos(10.5), ios(2.0), watchos(2.0), tvos(9.0));
extern OSStatus AudioFileStreamSeek(AudioFileStreamID _Nonnull inAudioFileStream, SInt64 inPacketOffset, SInt64 * _Nonnull outDataByteOffset, AudioFileStreamSeekFlags * _Nonnull ioFlags) API_AVAILABLE(macos(10.5), ios(2.0), watchos(2.0), tvos(9.0));
extern OSStatus AudioFileStreamGetPropertyInfo(AudioFileStreamID _Nonnull inAudioFileStream, AudioFileStreamPropertyID inPropertyID, UInt32 * _Nullable outPropertyDataSize, Boolean * _Nullable outWritable) API_AVAILABLE(macos(10.5), ios(2.0), watchos(2.0), tvos(9.0));
extern OSStatus AudioFileStreamGetProperty(AudioFileStreamID _Nonnull inAudioFileStream, AudioFileStreamPropertyID inPropertyID, UInt32 * _Nonnull ioPropertyDataSize, void * _Nonnull outPropertyData) API_AVAILABLE(macos(10.5), ios(2.0), watchos(2.0), tvos(9.0));
extern OSStatus AudioFileStreamSetProperty(AudioFileStreamID _Nonnull inAudioFileStream, AudioFileStreamPropertyID inPropertyID, UInt32 inPropertyDataSize, const void * _Nonnull inPropertyData) API_AVAILABLE(macos(10.5), ios(2.0), watchos(2.0), tvos(9.0));
extern OSStatus AudioFileStreamClose(AudioFileStreamID _Nonnull inAudioFileStream) API_AVAILABLE(macos(10.5), ios(2.0), watchos(2.0), tvos(9.0));

#ifdef __cplusplus
}
#endif
