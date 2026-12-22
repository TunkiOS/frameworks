#pragma once
#include <os/availability.h>
#include <AudioToolbox/AudioFile.h>

#ifdef __cplusplus
extern "C" {
#endif

struct OpaqueExtAudioFile;
typedef struct OpaqueExtAudioFile *ExtAudioFileRef;
typedef SInt32 ExtAudioFilePacketTableInfoOverride;
#ifdef __OBJC__

enum __attribute__((enum_extensibility(open))) : ExtAudioFilePacketTableInfoOverride {
    kExtAudioFilePacketTableInfoOverride_UseFileValue = -1,
    kExtAudioFilePacketTableInfoOverride_UseFileValueIfValid = -2
};
#else

enum {
    kExtAudioFilePacketTableInfoOverride_UseFileValue = -1,
    kExtAudioFilePacketTableInfoOverride_UseFileValueIfValid = -2
};
#endif
typedef UInt32 ExtAudioFilePropertyID;
#ifdef __OBJC__

enum __attribute__((enum_extensibility(open))) : ExtAudioFilePropertyID {
    kExtAudioFileProperty_FileDataFormat = 'ffmt',
    kExtAudioFileProperty_FileChannelLayout = 'fclo',
    kExtAudioFileProperty_ClientDataFormat = 'cfmt',
    kExtAudioFileProperty_ClientChannelLayout = 'cclo',
    kExtAudioFileProperty_CodecManufacturer = 'cman',
    kExtAudioFileProperty_AudioConverter = 'acnv',
    kExtAudioFileProperty_AudioFile = 'afil',
    kExtAudioFileProperty_FileMaxPacketSize = 'fmps',
    kExtAudioFileProperty_ClientMaxPacketSize = 'cmps',
    kExtAudioFileProperty_FileLengthFrames = '#frm',
    kExtAudioFileProperty_ConverterConfig = 'accf',
    kExtAudioFileProperty_IOBufferSizeBytes = 'iobs',
    kExtAudioFileProperty_IOBuffer = 'iobf',
    kExtAudioFileProperty_PacketTable = 'xpti'
};
#else

enum {
    kExtAudioFileProperty_FileDataFormat = 'ffmt',
    kExtAudioFileProperty_FileChannelLayout = 'fclo',
    kExtAudioFileProperty_ClientDataFormat = 'cfmt',
    kExtAudioFileProperty_ClientChannelLayout = 'cclo',
    kExtAudioFileProperty_CodecManufacturer = 'cman',
    kExtAudioFileProperty_AudioConverter = 'acnv',
    kExtAudioFileProperty_AudioFile = 'afil',
    kExtAudioFileProperty_FileMaxPacketSize = 'fmps',
    kExtAudioFileProperty_ClientMaxPacketSize = 'cmps',
    kExtAudioFileProperty_FileLengthFrames = '#frm',
    kExtAudioFileProperty_ConverterConfig = 'accf',
    kExtAudioFileProperty_IOBufferSizeBytes = 'iobs',
    kExtAudioFileProperty_IOBuffer = 'iobf',
    kExtAudioFileProperty_PacketTable = 'xpti'
};
#endif
#ifdef __OBJC__

enum __attribute__((enum_extensibility(open))) : OSStatus {
    kExtAudioFileError_InvalidProperty = -66561,
    kExtAudioFileError_InvalidPropertySize = -66562,
    kExtAudioFileError_NonPCMClientFormat = -66563,
    kExtAudioFileError_InvalidChannelMap = -66564,
    kExtAudioFileError_InvalidOperationOrder = -66565,
    kExtAudioFileError_InvalidDataFormat = -66566,
    kExtAudioFileError_MaxPacketSizeUnknown = -66567,
    kExtAudioFileError_InvalidSeek = -66568,
    kExtAudioFileError_AsyncWriteTooLarge = -66569,
    kExtAudioFileError_AsyncWriteBufferOverflow = -66570
};
#else

enum {
    kExtAudioFileError_InvalidProperty = -66561,
    kExtAudioFileError_InvalidPropertySize = -66562,
    kExtAudioFileError_NonPCMClientFormat = -66563,
    kExtAudioFileError_InvalidChannelMap = -66564,
    kExtAudioFileError_InvalidOperationOrder = -66565,
    kExtAudioFileError_InvalidDataFormat = -66566,
    kExtAudioFileError_MaxPacketSizeUnknown = -66567,
    kExtAudioFileError_InvalidSeek = -66568,
    kExtAudioFileError_AsyncWriteTooLarge = -66569,
    kExtAudioFileError_AsyncWriteBufferOverflow = -66570
};
#endif
extern OSStatus ExtAudioFileOpenURL(CFURLRef _Nonnull inURL, ExtAudioFileRef _Nullable * _Nonnull outExtAudioFile) API_AVAILABLE(macos(10.5), ios(2.1), watchos(2.0), tvos(9.0));
extern OSStatus ExtAudioFileWrapAudioFileID(AudioFileID _Nonnull inFileID, Boolean inForWriting, ExtAudioFileRef _Nullable * _Nonnull outExtAudioFile) API_AVAILABLE(macos(10.4), ios(2.1), watchos(2.0), tvos(9.0));
extern OSStatus ExtAudioFileCreateWithURL(CFURLRef _Nonnull inURL, AudioFileTypeID inFileType, const AudioStreamBasicDescription * _Nonnull inStreamDesc, const AudioChannelLayout * _Nullable inChannelLayout, UInt32 inFlags, ExtAudioFileRef _Nullable * _Nonnull outExtAudioFile) API_AVAILABLE(macos(10.5), ios(2.1), watchos(2.0), tvos(9.0));
extern OSStatus ExtAudioFileOpen(const struct FSRef * _Nonnull inFSRef, ExtAudioFileRef _Nullable * _Nonnull outExtAudioFile) API_DEPRECATED("No longer supported.", macos(10.4, 10.6)) API_UNAVAILABLE(ios, watchos, tvos);
extern OSStatus ExtAudioFileCreateNew(const struct FSRef * _Nonnull inParentDir, CFStringRef _Nonnull inFileName, AudioFileTypeID inFileType, const AudioStreamBasicDescription * _Nonnull inStreamDesc, const AudioChannelLayout * _Nullable inChannelLayout, ExtAudioFileRef _Nullable * _Nonnull outExtAudioFile) API_DEPRECATED("No longer supported.", macos(10.4, 10.6)) API_UNAVAILABLE(ios, watchos, tvos);
extern OSStatus ExtAudioFileDispose(ExtAudioFileRef _Nonnull inExtAudioFile) API_AVAILABLE(macos(10.4), ios(2.1), watchos(2.0), tvos(9.0));
extern OSStatus ExtAudioFileRead(ExtAudioFileRef _Nonnull inExtAudioFile, UInt32 * _Nonnull ioNumberFrames, AudioBufferList * _Nonnull ioData) API_AVAILABLE(macos(10.4), ios(2.1), watchos(2.0), tvos(9.0));
extern OSStatus ExtAudioFileWrite(ExtAudioFileRef _Nonnull inExtAudioFile, UInt32 inNumberFrames, const AudioBufferList * _Nonnull ioData) API_AVAILABLE(macos(10.4), ios(2.1), watchos(2.0), tvos(9.0));
extern OSStatus ExtAudioFileWriteAsync(ExtAudioFileRef _Nonnull inExtAudioFile, UInt32 inNumberFrames, const AudioBufferList * _Nullable ioData) API_AVAILABLE(macos(10.4), ios(2.1), watchos(2.0), tvos(9.0));
extern OSStatus ExtAudioFileSeek(ExtAudioFileRef _Nonnull inExtAudioFile, SInt64 inFrameOffset) API_AVAILABLE(macos(10.4), ios(2.1), watchos(2.0), tvos(9.0));
extern OSStatus ExtAudioFileTell(ExtAudioFileRef _Nonnull inExtAudioFile, SInt64 * _Nonnull outFrameOffset) API_AVAILABLE(macos(10.4), ios(2.1), watchos(2.0), tvos(9.0));
extern OSStatus ExtAudioFileGetPropertyInfo(ExtAudioFileRef _Nonnull inExtAudioFile, ExtAudioFilePropertyID inPropertyID, UInt32 * _Nullable outSize, Boolean * _Nullable outWritable) API_AVAILABLE(macos(10.4), ios(2.1), watchos(2.0), tvos(9.0));
extern OSStatus ExtAudioFileGetProperty(ExtAudioFileRef _Nonnull inExtAudioFile, ExtAudioFilePropertyID inPropertyID, UInt32 * _Nonnull ioPropertyDataSize, void * _Nonnull outPropertyData) API_AVAILABLE(macos(10.4), ios(2.1), watchos(2.0), tvos(9.0));
extern OSStatus ExtAudioFileSetProperty(ExtAudioFileRef _Nonnull inExtAudioFile, ExtAudioFilePropertyID inPropertyID, UInt32 inPropertyDataSize, const void * _Nonnull inPropertyData) API_AVAILABLE(macos(10.4), ios(2.1), watchos(2.0), tvos(9.0));

#ifdef __cplusplus
}
#endif
