#pragma once
#include <os/availability.h>
#import <AVFAudio/AVAudioFormat.h>

@class NSURL;
@class AVAudioPCMBuffer;

#ifdef __cplusplus
extern "C" {
#endif

API_AVAILABLE(macos(10.10), ios(8.0), watchos(2.0), tvos(9.0))
@interface AVAudioFile : NSObject
- (nonnull instancetype)init API_DEPRECATED("No longer supported.", macos(10.10, 26.0), ios(8.0, 26.0), watchos(2.0, 26.0), tvos(9.0, 26.0), macCatalyst(10.10, 26.0));
- (nullable instancetype)initForReading:(nonnull NSURL *)fileURL error:(NSError * _Nullable * _Nullable)outError;
- (nullable instancetype)initForReading:(nonnull NSURL *)fileURL commonFormat:(AVAudioCommonFormat)format interleaved:(BOOL)interleaved error:(NSError * _Nullable * _Nullable)outError;
- (nullable instancetype)initForWriting:(nonnull NSURL *)fileURL settings:(nonnull NSDictionary<NSString *,id> *)settings error:(NSError * _Nullable * _Nullable)outError;
- (nullable instancetype)initForWriting:(nonnull NSURL *)fileURL settings:(nonnull NSDictionary<NSString *,id> *)settings commonFormat:(AVAudioCommonFormat)format interleaved:(BOOL)interleaved error:(NSError * _Nullable * _Nullable)outError;
- (void)close API_AVAILABLE(macos(15.0), ios(18.0), watchos(11.0), tvos(18.0), macCatalyst(18.0));
- (BOOL)readIntoBuffer:(nonnull AVAudioPCMBuffer *)buffer error:(NSError * _Nullable * _Nullable)outError;
- (BOOL)readIntoBuffer:(nonnull AVAudioPCMBuffer *)buffer frameCount:(AVAudioFrameCount)frames error:(NSError * _Nullable * _Nullable)outError;
- (BOOL)writeFromBuffer:(nonnull const AVAudioPCMBuffer *)buffer error:(NSError * _Nullable * _Nullable)outError;
@property (readonly, nonatomic) BOOL isOpen API_AVAILABLE(ios(18.0), macCatalyst(18.0), macos(15.0), tvos(18.0), watchos(11.0));
@property (readonly, nonatomic) NSURL * _Nonnull url;
@property (readonly, nonatomic) AVAudioFormat * _Nonnull fileFormat;
@property (readonly, nonatomic) AVAudioFormat * _Nonnull processingFormat;
@property (readonly, nonatomic) AVAudioFramePosition length;
@property (nonatomic) AVAudioFramePosition framePosition;
@end

#ifdef __cplusplus
}
#endif
