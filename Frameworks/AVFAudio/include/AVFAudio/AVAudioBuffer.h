#pragma once
#include <os/availability.h>
#import <AVFAudio/AVAudioTypes.h>

@class AVAudioFormat;

#ifdef __cplusplus
extern "C" {
#endif

/// Memory for sound in some format.
API_AVAILABLE(macos(10.10), ios(8.0), watchos(2.0), tvos(9.0))
@interface AVAudioBuffer : NSObject <NSCopying, NSMutableCopying> {
@protected
    void *_impl;
}
/// How the bytes are to be read.
@property (readonly, nonatomic) AVAudioFormat * _Nonnull format;
/// Where the bytes are, one entry for each plane, with the sizes of what is in use.
@property (readonly, nonatomic) const AudioBufferList * _Nonnull audioBufferList;
/// The same list, for changing what it says.
@property (readonly, nonatomic) AudioBufferList * _Nonnull mutableAudioBufferList;
@end

/// Samples as plain numbers.
API_AVAILABLE(macos(10.10), ios(8.0), watchos(2.0), tvos(9.0))
@interface AVAudioPCMBuffer : AVAudioBuffer
/// Makes a buffer with room for some frames. Nil if the format isn't linear PCM or the size too large.
- (nullable instancetype)initWithPCMFormat:(nonnull AVAudioFormat *)format frameCapacity:(AVAudioFrameCount)frameCapacity __attribute__((objc_designated_initializer));
/// Uses memory that is already there. The block is called when the buffer no longer needs it.
- (nullable instancetype)initWithPCMFormat:(nonnull AVAudioFormat *)format bufferListNoCopy:(nonnull const AudioBufferList *)bufferList deallocator:(nullable void (^)(const AudioBufferList * _Nonnull))deallocator __attribute__((objc_designated_initializer)) API_AVAILABLE(macos(12.0), ios(15.0), watchos(8.0), tvos(15.0));
/// How many frames there is room for.
@property (readonly, nonatomic) AVAudioFrameCount frameCapacity;
/// How many frames are in use. It starts at 0, and may not be more than the capacity.
@property (nonatomic) AVAudioFrameCount frameLength;
/// How far a sample of a channel is from the next: 1, or the number of channels if these are interleaved.
@property (readonly, nonatomic) NSUInteger stride;
/// Where each channel starts, if the samples are 32-bit floats.
@property (readonly, nonatomic) float *const _Nonnull * _Nullable floatChannelData;
/// Where each channel starts, if the samples are 16-bit integers.
@property (readonly, nonatomic) int16_t *const _Nonnull * _Nullable int16ChannelData;
/// Where each channel starts, if the samples are 32-bit integers.
@property (readonly, nonatomic) int32_t *const _Nonnull * _Nullable int32ChannelData;
@end

/// Packets of a codec.
API_AVAILABLE(macos(10.11), ios(9.0), watchos(2.0), tvos(9.0))
@interface AVAudioCompressedBuffer : AVAudioBuffer
/// Makes a buffer with room for some packets of at most a size.
- (nonnull instancetype)initWithFormat:(nonnull AVAudioFormat *)format packetCapacity:(AVAudioPacketCount)packetCapacity maximumPacketSize:(NSInteger)maximumPacketSize;
/// Makes a buffer for a format whose packets are all of one size.
- (nonnull instancetype)initWithFormat:(nonnull AVAudioFormat *)format packetCapacity:(AVAudioPacketCount)packetCapacity;
/// How many packets there is room for.
@property (readonly, nonatomic) AVAudioPacketCount packetCapacity;
/// How many packets are in use.
@property (nonatomic) AVAudioPacketCount packetCount;
/// The bytes that the largest packet may have.
@property (readonly, nonatomic) NSInteger maximumPacketSize;
/// Where the bytes start.
@property (readonly, nonatomic) void * _Nonnull data;
/// How many bytes there is room for.
@property (readonly, nonatomic) uint32_t byteCapacity API_AVAILABLE(ios(11.0), macos(10.13), tvos(11.0), watchos(4.0));
/// How many bytes are in use.
@property (nonatomic) uint32_t byteLength API_AVAILABLE(ios(11.0), macos(10.13), tvos(11.0), watchos(4.0));
/// Where each packet starts and how long it is, for formats in which that differs.
@property (readonly, nonatomic, nullable) AudioStreamPacketDescription *packetDescriptions;
/// Which packets need others to be decoded. Nil for the formats known here.
@property (readonly, nonatomic, nullable) AudioStreamPacketDependencyDescription *packetDependencies __attribute__((swift_private)) API_AVAILABLE(ios(26.0), macos(26.0), tvos(26.0), watchos(26.0), visionos(26.0));
@end

#ifdef __cplusplus
}
#endif
