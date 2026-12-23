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
    /// How the sound is written in the file.
    kExtAudioFileProperty_FileDataFormat = 'ffmt',
    /// Which channels the file has.
    kExtAudioFileProperty_FileChannelLayout = 'fclo',
    /// The format in which the program reads or writes.
    kExtAudioFileProperty_ClientDataFormat = 'cfmt',
    /// The channels that the program reads or writes.
    kExtAudioFileProperty_ClientChannelLayout = 'cclo',
    /// Whose codec is used.
    kExtAudioFileProperty_CodecManufacturer = 'cman',
    /// The converter between the file and the program.
    kExtAudioFileProperty_AudioConverter = 'acnv',
    /// The file underneath.
    kExtAudioFileProperty_AudioFile = 'afil',
    /// The bytes in the largest packet of the file.
    kExtAudioFileProperty_FileMaxPacketSize = 'fmps',
    /// The bytes in the largest packet that the program gets.
    kExtAudioFileProperty_ClientMaxPacketSize = 'cmps',
    /// How many frames the file has.
    kExtAudioFileProperty_FileLengthFrames = '#frm',
    /// Settings for the converter. Setting it takes in what was changed about the converter.
    kExtAudioFileProperty_ConverterConfig = 'accf',
    /// How large the buffer between the file and the converter is.
    kExtAudioFileProperty_IOBufferSizeBytes = 'iobs',
    /// Memory for that buffer.
    kExtAudioFileProperty_IOBuffer = 'iobf',
    /// How many frames are meant to be heard, and how many are extra.
    kExtAudioFileProperty_PacketTable = 'xpti'
};
#else

enum {
    /// How the sound is written in the file.
    kExtAudioFileProperty_FileDataFormat = 'ffmt',
    /// Which channels the file has.
    kExtAudioFileProperty_FileChannelLayout = 'fclo',
    /// The format in which the program reads or writes.
    kExtAudioFileProperty_ClientDataFormat = 'cfmt',
    /// The channels that the program reads or writes.
    kExtAudioFileProperty_ClientChannelLayout = 'cclo',
    /// Whose codec is used.
    kExtAudioFileProperty_CodecManufacturer = 'cman',
    /// The converter between the file and the program.
    kExtAudioFileProperty_AudioConverter = 'acnv',
    /// The file underneath.
    kExtAudioFileProperty_AudioFile = 'afil',
    /// The bytes in the largest packet of the file.
    kExtAudioFileProperty_FileMaxPacketSize = 'fmps',
    /// The bytes in the largest packet that the program gets.
    kExtAudioFileProperty_ClientMaxPacketSize = 'cmps',
    /// How many frames the file has.
    kExtAudioFileProperty_FileLengthFrames = '#frm',
    /// Settings for the converter. Setting it takes in what was changed about the converter.
    kExtAudioFileProperty_ConverterConfig = 'accf',
    /// How large the buffer between the file and the converter is.
    kExtAudioFileProperty_IOBufferSizeBytes = 'iobs',
    /// Memory for that buffer.
    kExtAudioFileProperty_IOBuffer = 'iobf',
    /// How many frames are meant to be heard, and how many are extra.
    kExtAudioFileProperty_PacketTable = 'xpti'
};
#endif
#ifdef __OBJC__

enum __attribute__((enum_extensibility(open))) : OSStatus {
    /// The file has no such property.
    kExtAudioFileError_InvalidProperty = -66561,
    /// The property takes another number of bytes.
    kExtAudioFileError_InvalidPropertySize = -66562,
    kExtAudioFileError_NonPCMClientFormat = -66563,
    kExtAudioFileError_InvalidChannelMap = -66564,
    /// That can't be done at this point.
    kExtAudioFileError_InvalidOperationOrder = -66565,
    kExtAudioFileError_InvalidDataFormat = -66566,
    kExtAudioFileError_MaxPacketSizeUnknown = -66567,
    kExtAudioFileError_InvalidSeek = -66568,
    kExtAudioFileError_AsyncWriteTooLarge = -66569,
    kExtAudioFileError_AsyncWriteBufferOverflow = -66570
};
#else

enum {
    /// The file has no such property.
    kExtAudioFileError_InvalidProperty = -66561,
    /// The property takes another number of bytes.
    kExtAudioFileError_InvalidPropertySize = -66562,
    kExtAudioFileError_NonPCMClientFormat = -66563,
    kExtAudioFileError_InvalidChannelMap = -66564,
    /// That can't be done at this point.
    kExtAudioFileError_InvalidOperationOrder = -66565,
    kExtAudioFileError_InvalidDataFormat = -66566,
    kExtAudioFileError_MaxPacketSizeUnknown = -66567,
    kExtAudioFileError_InvalidSeek = -66568,
    kExtAudioFileError_AsyncWriteTooLarge = -66569,
    kExtAudioFileError_AsyncWriteBufferOverflow = -66570
};
#endif
/// Opens a file to be read in any format.
extern OSStatus ExtAudioFileOpenURL(CFURLRef _Nonnull inURL, ExtAudioFileRef _Nullable * _Nonnull outExtAudioFile) API_AVAILABLE(macos(10.5), ios(2.1), watchos(2.0), tvos(9.0));
/// Reads or writes an open audio file in any format.
extern OSStatus ExtAudioFileWrapAudioFileID(AudioFileID _Nonnull inFileID, Boolean inForWriting, ExtAudioFileRef _Nullable * _Nonnull outExtAudioFile) API_AVAILABLE(macos(10.4), ios(2.1), watchos(2.0), tvos(9.0));
/// Makes a file to be written in any format.
extern OSStatus ExtAudioFileCreateWithURL(CFURLRef _Nonnull inURL, AudioFileTypeID inFileType, const AudioStreamBasicDescription * _Nonnull inStreamDesc, const AudioChannelLayout * _Nullable inChannelLayout, UInt32 inFlags, ExtAudioFileRef _Nullable * _Nonnull outExtAudioFile) API_AVAILABLE(macos(10.5), ios(2.1), watchos(2.0), tvos(9.0));
extern OSStatus ExtAudioFileOpen(const struct FSRef * _Nonnull inFSRef, ExtAudioFileRef _Nullable * _Nonnull outExtAudioFile) API_DEPRECATED("No longer supported.", macos(10.4, 10.6)) API_UNAVAILABLE(ios, watchos, tvos);
extern OSStatus ExtAudioFileCreateNew(const struct FSRef * _Nonnull inParentDir, CFStringRef _Nonnull inFileName, AudioFileTypeID inFileType, const AudioStreamBasicDescription * _Nonnull inStreamDesc, const AudioChannelLayout * _Nullable inChannelLayout, ExtAudioFileRef _Nullable * _Nonnull outExtAudioFile) API_DEPRECATED("No longer supported.", macos(10.4, 10.6)) API_UNAVAILABLE(ios, watchos, tvos);
/// Finishes a file and closes it.
extern OSStatus ExtAudioFileDispose(ExtAudioFileRef _Nonnull inExtAudioFile) API_AVAILABLE(macos(10.4), ios(2.1), watchos(2.0), tvos(9.0));
/// Reads the next frames in the format of the program.
extern OSStatus ExtAudioFileRead(ExtAudioFileRef _Nonnull inExtAudioFile, UInt32 * _Nonnull ioNumberFrames, AudioBufferList * _Nonnull ioData) API_AVAILABLE(macos(10.4), ios(2.1), watchos(2.0), tvos(9.0));
/// Writes frames that come in the format of the program.
extern OSStatus ExtAudioFileWrite(ExtAudioFileRef _Nonnull inExtAudioFile, UInt32 inNumberFrames, const AudioBufferList * _Nonnull ioData) API_AVAILABLE(macos(10.4), ios(2.1), watchos(2.0), tvos(9.0));
/// Writes frames without holding the caller up.
extern OSStatus ExtAudioFileWriteAsync(ExtAudioFileRef _Nonnull inExtAudioFile, UInt32 inNumberFrames, const AudioBufferList * _Nullable ioData) API_AVAILABLE(macos(10.4), ios(2.1), watchos(2.0), tvos(9.0));
/// Goes on reading at a frame.
extern OSStatus ExtAudioFileSeek(ExtAudioFileRef _Nonnull inExtAudioFile, SInt64 inFrameOffset) API_AVAILABLE(macos(10.4), ios(2.1), watchos(2.0), tvos(9.0));
/// Which frame is read or written next.
extern OSStatus ExtAudioFileTell(ExtAudioFileRef _Nonnull inExtAudioFile, SInt64 * _Nonnull outFrameOffset) API_AVAILABLE(macos(10.4), ios(2.1), watchos(2.0), tvos(9.0));
/// How many bytes a property takes, and whether it can be set.
extern OSStatus ExtAudioFileGetPropertyInfo(ExtAudioFileRef _Nonnull inExtAudioFile, ExtAudioFilePropertyID inPropertyID, UInt32 * _Nullable outSize, Boolean * _Nullable outWritable) API_AVAILABLE(macos(10.4), ios(2.1), watchos(2.0), tvos(9.0));
/// Copies the value of a property out.
extern OSStatus ExtAudioFileGetProperty(ExtAudioFileRef _Nonnull inExtAudioFile, ExtAudioFilePropertyID inPropertyID, UInt32 * _Nonnull ioPropertyDataSize, void * _Nonnull outPropertyData) API_AVAILABLE(macos(10.4), ios(2.1), watchos(2.0), tvos(9.0));
/// Gives a property a value.
extern OSStatus ExtAudioFileSetProperty(ExtAudioFileRef _Nonnull inExtAudioFile, ExtAudioFilePropertyID inPropertyID, UInt32 inPropertyDataSize, const void * _Nonnull inPropertyData) API_AVAILABLE(macos(10.4), ios(2.1), watchos(2.0), tvos(9.0));

#ifdef __cplusplus
}
#endif
