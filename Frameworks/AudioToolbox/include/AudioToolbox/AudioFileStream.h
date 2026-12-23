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
/// Is told that a stream has found out something about the sound.
typedef void (*AudioFileStream_PropertyListenerProc)(void * _Nonnull, AudioFileStreamID _Nonnull, AudioFileStreamPropertyID, AudioFileStreamPropertyFlags * _Nonnull);
/// Gets the packets that a stream has found.
typedef void (*AudioFileStream_PacketsProc)(void * _Nonnull, UInt32, UInt32, const void * _Nonnull, AudioStreamPacketDescription * _Nullable);
#ifdef __OBJC__

enum __attribute__((enum_extensibility(open))) : OSStatus {
    /// It is no kind of file that is known here.
    kAudioFileStreamError_UnsupportedFileType = 0x7479703f,
    /// The sound is written in a way that isn't known here.
    kAudioFileStreamError_UnsupportedDataFormat = 0x666d743f,
    /// A stream has no such property.
    kAudioFileStreamError_UnsupportedProperty = 0x7074793f,
    /// The property takes another number of bytes.
    kAudioFileStreamError_BadPropertySize = '!siz',
    /// The sound comes before what is needed to understand it.
    kAudioFileStreamError_NotOptimized = 'optm',
    /// There is no packet of that number.
    kAudioFileStreamError_InvalidPacketOffset = 0x70636b3f,
    /// The file is broken.
    kAudioFileStreamError_InvalidFile = 0x6474613f,
    /// The property isn't known yet.
    kAudioFileStreamError_ValueUnknown = 0x756e6b3f,
    /// Too little has come yet to say.
    kAudioFileStreamError_DataUnavailable = 'more',
    kAudioFileStreamError_IllegalOperation = 'nope',
    /// Something else went wrong.
    kAudioFileStreamError_UnspecifiedError = 0x7768743f,
    /// After a gap in this kind of file there is no telling where packets begin.
    kAudioFileStreamError_DiscontinuityCantRecover = 'dsc!'
};
#else

enum {
    /// It is no kind of file that is known here.
    kAudioFileStreamError_UnsupportedFileType = 0x7479703f,
    /// The sound is written in a way that isn't known here.
    kAudioFileStreamError_UnsupportedDataFormat = 0x666d743f,
    /// A stream has no such property.
    kAudioFileStreamError_UnsupportedProperty = 0x7074793f,
    /// The property takes another number of bytes.
    kAudioFileStreamError_BadPropertySize = '!siz',
    /// The sound comes before what is needed to understand it.
    kAudioFileStreamError_NotOptimized = 'optm',
    /// There is no packet of that number.
    kAudioFileStreamError_InvalidPacketOffset = 0x70636b3f,
    /// The file is broken.
    kAudioFileStreamError_InvalidFile = 0x6474613f,
    /// The property isn't known yet.
    kAudioFileStreamError_ValueUnknown = 0x756e6b3f,
    /// Too little has come yet to say.
    kAudioFileStreamError_DataUnavailable = 'more',
    kAudioFileStreamError_IllegalOperation = 'nope',
    /// Something else went wrong.
    kAudioFileStreamError_UnspecifiedError = 0x7768743f,
    /// After a gap in this kind of file there is no telling where packets begin.
    kAudioFileStreamError_DiscontinuityCantRecover = 'dsc!'
};
#endif
#ifdef __OBJC__

enum __attribute__((enum_extensibility(open))) : AudioFileStreamPropertyID {
    /// Whether all is known that a decoder needs, so that packets come next.
    kAudioFileStreamProperty_ReadyToProducePackets = 'redy',
    /// What kind of file it is.
    kAudioFileStreamProperty_FileFormat = 'ffmt',
    /// How the sound is written.
    kAudioFileStreamProperty_DataFormat = 'dfmt',
    /// All formats that the sound can be played as.
    kAudioFileStreamProperty_FormatList = 'flst',
    /// What a decoder needs to know beyond the format.
    kAudioFileStreamProperty_MagicCookieData = 'mgic',
    /// How many bytes the sound takes.
    kAudioFileStreamProperty_AudioDataByteCount = 'bcnt',
    /// How many packets there are.
    kAudioFileStreamProperty_AudioDataPacketCount = 'pcnt',
    /// The bytes in the largest packet.
    kAudioFileStreamProperty_MaximumPacketSize = 'psze',
    /// Where in the file the sound begins.
    kAudioFileStreamProperty_DataOffset = 'doff',
    /// Which channels there are.
    kAudioFileStreamProperty_ChannelLayout = 'cmap',
    /// Turns the number of a packet into that of its first frame.
    kAudioFileStreamProperty_PacketToFrame = 'pkfr',
    /// Finds the packet that a frame is in.
    kAudioFileStreamProperty_FrameToPacket = 'frpk',
    /// Whether some packets can't be decoded without others.
    kAudioFileStreamProperty_RestrictsRandomAccess = 'rrap',
    /// Finds how far ahead of a packet decoding has to begin.
    kAudioFileStreamProperty_PacketToRollDistance = 'pkrl',
    /// Finds the last packet before one that needs no other.
    kAudioFileStreamProperty_PreviousIndependentPacket = 'pind',
    /// Finds the first packet after one that needs no other.
    kAudioFileStreamProperty_NextIndependentPacket = 'nind',
    /// Finds whether a packet needs others.
    kAudioFileStreamProperty_PacketToDependencyInfo = 'pkdp',
    /// Turns the number of a packet into the place of its first byte.
    kAudioFileStreamProperty_PacketToByte = 'pkby',
    /// Finds the packet that a byte is in.
    kAudioFileStreamProperty_ByteToPacket = 'bypk',
    /// How many frames are meant to be heard, and how many are extra.
    kAudioFileStreamProperty_PacketTableInfo = 'pnfo',
    /// A size that no packet goes beyond.
    kAudioFileStreamProperty_PacketSizeUpperBound = 'pkub',
    /// How large packets are on average.
    kAudioFileStreamProperty_AverageBytesPerPacket = 'abpp',
    /// How many bits a second of the sound takes.
    kAudioFileStreamProperty_BitRate = 'brat',
    /// The title, the artist and what else the file says of itself.
    kAudioFileStreamProperty_InfoDictionary = 'info'
};
#else

enum {
    /// Whether all is known that a decoder needs, so that packets come next.
    kAudioFileStreamProperty_ReadyToProducePackets = 'redy',
    /// What kind of file it is.
    kAudioFileStreamProperty_FileFormat = 'ffmt',
    /// How the sound is written.
    kAudioFileStreamProperty_DataFormat = 'dfmt',
    /// All formats that the sound can be played as.
    kAudioFileStreamProperty_FormatList = 'flst',
    /// What a decoder needs to know beyond the format.
    kAudioFileStreamProperty_MagicCookieData = 'mgic',
    /// How many bytes the sound takes.
    kAudioFileStreamProperty_AudioDataByteCount = 'bcnt',
    /// How many packets there are.
    kAudioFileStreamProperty_AudioDataPacketCount = 'pcnt',
    /// The bytes in the largest packet.
    kAudioFileStreamProperty_MaximumPacketSize = 'psze',
    /// Where in the file the sound begins.
    kAudioFileStreamProperty_DataOffset = 'doff',
    /// Which channels there are.
    kAudioFileStreamProperty_ChannelLayout = 'cmap',
    /// Turns the number of a packet into that of its first frame.
    kAudioFileStreamProperty_PacketToFrame = 'pkfr',
    /// Finds the packet that a frame is in.
    kAudioFileStreamProperty_FrameToPacket = 'frpk',
    /// Whether some packets can't be decoded without others.
    kAudioFileStreamProperty_RestrictsRandomAccess = 'rrap',
    /// Finds how far ahead of a packet decoding has to begin.
    kAudioFileStreamProperty_PacketToRollDistance = 'pkrl',
    /// Finds the last packet before one that needs no other.
    kAudioFileStreamProperty_PreviousIndependentPacket = 'pind',
    /// Finds the first packet after one that needs no other.
    kAudioFileStreamProperty_NextIndependentPacket = 'nind',
    /// Finds whether a packet needs others.
    kAudioFileStreamProperty_PacketToDependencyInfo = 'pkdp',
    /// Turns the number of a packet into the place of its first byte.
    kAudioFileStreamProperty_PacketToByte = 'pkby',
    /// Finds the packet that a byte is in.
    kAudioFileStreamProperty_ByteToPacket = 'bypk',
    /// How many frames are meant to be heard, and how many are extra.
    kAudioFileStreamProperty_PacketTableInfo = 'pnfo',
    /// A size that no packet goes beyond.
    kAudioFileStreamProperty_PacketSizeUpperBound = 'pkub',
    /// How large packets are on average.
    kAudioFileStreamProperty_AverageBytesPerPacket = 'abpp',
    /// How many bits a second of the sound takes.
    kAudioFileStreamProperty_BitRate = 'brat',
    /// The title, the artist and what else the file says of itself.
    kAudioFileStreamProperty_InfoDictionary = 'info'
};
#endif
/// Makes a stream that takes a file piece by piece.
extern OSStatus AudioFileStreamOpen(void * _Nullable inClientData, AudioFileStream_PropertyListenerProc _Nonnull inPropertyListenerProc, AudioFileStream_PacketsProc _Nonnull inPacketsProc, AudioFileTypeID inFileTypeHint, AudioFileStreamID _Nullable * _Nonnull outAudioFileStream) API_AVAILABLE(macos(10.5), ios(2.0), watchos(2.0), tvos(9.0));
/// Gives a stream the next piece.
extern OSStatus AudioFileStreamParseBytes(AudioFileStreamID _Nonnull inAudioFileStream, UInt32 inDataByteSize, const void * _Nullable inData, AudioFileStreamParseFlags inFlags) API_AVAILABLE(macos(10.5), ios(2.0), watchos(2.0), tvos(9.0));
/// Where in the file to go on for a packet.
extern OSStatus AudioFileStreamSeek(AudioFileStreamID _Nonnull inAudioFileStream, SInt64 inPacketOffset, SInt64 * _Nonnull outDataByteOffset, AudioFileStreamSeekFlags * _Nonnull ioFlags) API_AVAILABLE(macos(10.5), ios(2.0), watchos(2.0), tvos(9.0));
/// How many bytes a property takes, and whether it can be set.
extern OSStatus AudioFileStreamGetPropertyInfo(AudioFileStreamID _Nonnull inAudioFileStream, AudioFileStreamPropertyID inPropertyID, UInt32 * _Nullable outPropertyDataSize, Boolean * _Nullable outWritable) API_AVAILABLE(macos(10.5), ios(2.0), watchos(2.0), tvos(9.0));
/// Copies the value of a property out.
extern OSStatus AudioFileStreamGetProperty(AudioFileStreamID _Nonnull inAudioFileStream, AudioFileStreamPropertyID inPropertyID, UInt32 * _Nonnull ioPropertyDataSize, void * _Nonnull outPropertyData) API_AVAILABLE(macos(10.5), ios(2.0), watchos(2.0), tvos(9.0));
/// Gives a property a value.
extern OSStatus AudioFileStreamSetProperty(AudioFileStreamID _Nonnull inAudioFileStream, AudioFileStreamPropertyID inPropertyID, UInt32 inPropertyDataSize, const void * _Nonnull inPropertyData) API_AVAILABLE(macos(10.5), ios(2.0), watchos(2.0), tvos(9.0));
/// Gets rid of a stream.
extern OSStatus AudioFileStreamClose(AudioFileStreamID _Nonnull inAudioFileStream) API_AVAILABLE(macos(10.5), ios(2.0), watchos(2.0), tvos(9.0));

#ifdef __cplusplus
}
#endif
