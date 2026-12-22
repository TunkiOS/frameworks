#pragma once
#include <os/availability.h>
#import <AVFAudio/AVAudioChannelLayout.h>

#define AVAUDIOFORMAT_HAVE_CMFORMATDESCRIPTION 1

#import <CoreMedia/CMFormatDescription.h>

#ifdef __cplusplus
extern "C" {
#endif

enum __attribute__((enum_extensibility(open))) AVAudioCommonFormat : NSUInteger;
typedef enum AVAudioCommonFormat AVAudioCommonFormat;

enum API_AVAILABLE(macos(10.10)) AVAudioCommonFormat : NSUInteger {
    AVAudioOtherFormat = 0,
    AVAudioPCMFormatFloat32 = 1,
    AVAudioPCMFormatFloat64 = 2,
    AVAudioPCMFormatInt16 = 3,
    AVAudioPCMFormatInt32 = 4
};

API_AVAILABLE(macos(10.10), ios(8.0), watchos(2.0), tvos(9.0))
@interface AVAudioFormat : NSObject <NSSecureCoding> {
@private
    AudioStreamBasicDescription _asbd;
    AVAudioChannelLayout *_layout;
    AVAudioCommonFormat _commonFormat;
    void *_reserved;
}
- (nullable instancetype)initWithStreamDescription:(nonnull const AudioStreamBasicDescription *)asbd;
- (nullable instancetype)initWithStreamDescription:(nonnull const AudioStreamBasicDescription *)asbd channelLayout:(AVAudioChannelLayout * _Nullable)layout;
- (nullable instancetype)initStandardFormatWithSampleRate:(double)sampleRate channels:(AVAudioChannelCount)channels;
- (nonnull instancetype)initStandardFormatWithSampleRate:(double)sampleRate channelLayout:(nonnull AVAudioChannelLayout *)layout;
- (nullable instancetype)initWithCommonFormat:(AVAudioCommonFormat)format sampleRate:(double)sampleRate channels:(AVAudioChannelCount)channels interleaved:(BOOL)interleaved;
- (nonnull instancetype)initWithCommonFormat:(AVAudioCommonFormat)format sampleRate:(double)sampleRate interleaved:(BOOL)interleaved channelLayout:(nonnull AVAudioChannelLayout *)layout;
- (nullable instancetype)initWithSettings:(nonnull NSDictionary<NSString *,id> *)settings;
- (nonnull instancetype)initWithCMAudioFormatDescription:(nonnull CMAudioFormatDescriptionRef)formatDescription API_DEPRECATED("No longer supported.", macos(10.11, 27.0), ios(9.0, 27.0), watchos(2.0, 27.0), tvos(9.0, 27.0));
- (nullable instancetype)initWithFormatDescription:(nonnull CMAudioFormatDescriptionRef)formatDescription API_AVAILABLE(macos(27), ios(27), watchos(27), tvos(27));
- (BOOL)isEqual:(nonnull id)object;
@property (readonly, getter=isStandard, nonatomic) BOOL standard;
@property (readonly, nonatomic) AVAudioCommonFormat commonFormat;
@property (readonly, nonatomic) AVAudioChannelCount channelCount;
@property (readonly, nonatomic) double sampleRate;
@property (readonly, getter=isInterleaved, nonatomic) BOOL interleaved;
@property (readonly, nonatomic) const AudioStreamBasicDescription * _Nonnull streamDescription;
@property (readonly, nonatomic, nullable) AVAudioChannelLayout *channelLayout;
@property (retain, nonatomic, nullable) NSData *magicCookie API_AVAILABLE(ios(10.0), macos(10.12), tvos(10.0), watchos(3.0));
@property (readonly, nonatomic) NSDictionary<NSString *,id> * _Nonnull settings;
@property (readonly, nonatomic) CMAudioFormatDescriptionRef _Nonnull formatDescription API_AVAILABLE(ios(9.0), macos(10.11), tvos(9.0), watchos(2.0));
@end

#ifdef __cplusplus
}
#endif
