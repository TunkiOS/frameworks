#pragma once
#include <os/availability.h>
#import <AVFAudio/AVAudioFormat.h>

@class NSURL;
@class AVAudioPCMBuffer;

#ifdef __cplusplus
extern "C" {
#endif

/// A file of sound, for reading or for writing.
API_AVAILABLE(macos(10.10), ios(8.0), watchos(2.0), tvos(9.0))
@interface AVAudioFile : NSObject
/// Makes one without a file, which can't be used.
- (nonnull instancetype)init API_DEPRECATED("No longer supported.", macos(10.10, 26.0), ios(8.0, 26.0), watchos(2.0, 26.0), tvos(9.0, 26.0), macCatalyst(10.10, 26.0));
/// Opens a file, to be read as standard samples.
- (nullable instancetype)initForReading:(nonnull NSURL *)fileURL error:(NSError * _Nullable * _Nullable)outError;
/// Opens a file, to be read as samples of a kind.
- (nullable instancetype)initForReading:(nonnull NSURL *)fileURL commonFormat:(AVAudioCommonFormat)format interleaved:(BOOL)interleaved error:(NSError * _Nullable * _Nullable)outError;
/// Makes a file with some settings, written from standard samples. An old one is replaced.
- (nullable instancetype)initForWriting:(nonnull NSURL *)fileURL settings:(nonnull NSDictionary<NSString *,id> *)settings error:(NSError * _Nullable * _Nullable)outError;
/// The same, written from samples of a kind.
- (nullable instancetype)initForWriting:(nonnull NSURL *)fileURL settings:(nonnull NSDictionary<NSString *,id> *)settings commonFormat:(AVAudioCommonFormat)format interleaved:(BOOL)interleaved error:(NSError * _Nullable * _Nullable)outError;
/// Finishes the file. That also happens when the object goes.
- (void)close API_AVAILABLE(macos(15.0), ios(18.0), watchos(11.0), tvos(18.0), macCatalyst(18.0));
/// Reads as much as there is room for, and moves on.
- (BOOL)readIntoBuffer:(nonnull AVAudioPCMBuffer *)buffer error:(NSError * _Nullable * _Nullable)outError;
/// Reads at most so many frames, and moves on.
- (BOOL)readIntoBuffer:(nonnull AVAudioPCMBuffer *)buffer frameCount:(AVAudioFrameCount)frames error:(NSError * _Nullable * _Nullable)outError;
/// Adds what is in a buffer at the end.
- (BOOL)writeFromBuffer:(nonnull const AVAudioPCMBuffer *)buffer error:(NSError * _Nullable * _Nullable)outError;
/// Whether the file is still open.
@property (readonly, nonatomic) BOOL isOpen API_AVAILABLE(ios(18.0), macCatalyst(18.0), macos(15.0), tvos(18.0), watchos(11.0));
/// Where the file is.
@property (readonly, nonatomic) NSURL * _Nonnull url;
/// The format of the sound in the file.
@property (readonly, nonatomic) AVAudioFormat * _Nonnull fileFormat;
/// The format of the buffers it is read into or written from.
@property (readonly, nonatomic) AVAudioFormat * _Nonnull processingFormat;
/// How many frames the file has.
@property (readonly, nonatomic) AVAudioFramePosition length;
/// The frame to be read next.
@property (nonatomic) AVAudioFramePosition framePosition;
@end

#ifdef __cplusplus
}
#endif
