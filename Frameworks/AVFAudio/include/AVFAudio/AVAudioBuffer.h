#pragma once
#include <os/availability.h>
#import <AVFAudio/AVAudioTypes.h>

@class AVAudioFormat;

#ifdef __cplusplus
extern "C" {
#endif

API_AVAILABLE(macos(10.10), ios(8.0), watchos(2.0), tvos(9.0))
@interface AVAudioBuffer : NSObject <NSCopying, NSMutableCopying> {
@protected
    void *_impl;
}
@property (readonly, nonatomic) AVAudioFormat * _Nonnull format;
@property (readonly, nonatomic) const AudioBufferList * _Nonnull audioBufferList;
@property (readonly, nonatomic) AudioBufferList * _Nonnull mutableAudioBufferList;
@end

API_AVAILABLE(macos(10.10), ios(8.0), watchos(2.0), tvos(9.0))
@interface AVAudioPCMBuffer : AVAudioBuffer
- (nullable instancetype)initWithPCMFormat:(nonnull AVAudioFormat *)format frameCapacity:(AVAudioFrameCount)frameCapacity __attribute__((objc_designated_initializer));
- (nullable instancetype)initWithPCMFormat:(nonnull AVAudioFormat *)format bufferListNoCopy:(nonnull const AudioBufferList *)bufferList deallocator:(nullable void (^)(const AudioBufferList * _Nonnull))deallocator __attribute__((objc_designated_initializer)) API_AVAILABLE(macos(12.0), ios(15.0), watchos(8.0), tvos(15.0));
@property (readonly, nonatomic) AVAudioFrameCount frameCapacity;
@property (nonatomic) AVAudioFrameCount frameLength;
@property (readonly, nonatomic) NSUInteger stride;
@property (readonly, nonatomic) float *const _Nonnull * _Nullable floatChannelData;
@property (readonly, nonatomic) int16_t *const _Nonnull * _Nullable int16ChannelData;
@property (readonly, nonatomic) int32_t *const _Nonnull * _Nullable int32ChannelData;
@end

API_AVAILABLE(macos(10.11), ios(9.0), watchos(2.0), tvos(9.0))
@interface AVAudioCompressedBuffer : AVAudioBuffer
- (nonnull instancetype)initWithFormat:(nonnull AVAudioFormat *)format packetCapacity:(AVAudioPacketCount)packetCapacity maximumPacketSize:(NSInteger)maximumPacketSize;
- (nonnull instancetype)initWithFormat:(nonnull AVAudioFormat *)format packetCapacity:(AVAudioPacketCount)packetCapacity;
@property (readonly, nonatomic) AVAudioPacketCount packetCapacity;
@property (nonatomic) AVAudioPacketCount packetCount;
@property (readonly, nonatomic) NSInteger maximumPacketSize;
@property (readonly, nonatomic) void * _Nonnull data;
@property (readonly, nonatomic) uint32_t byteCapacity API_AVAILABLE(ios(11.0), macos(10.13), tvos(11.0), watchos(4.0));
@property (nonatomic) uint32_t byteLength API_AVAILABLE(ios(11.0), macos(10.13), tvos(11.0), watchos(4.0));
@property (readonly, nonatomic, nullable) AudioStreamPacketDescription *packetDescriptions;
@property (readonly, nonatomic, nullable) AudioStreamPacketDependencyDescription *packetDependencies __attribute__((swift_private)) API_AVAILABLE(ios(26.0), macos(26.0), tvos(26.0), watchos(26.0), visionos(26.0));
@end

#ifdef __cplusplus
}
#endif
