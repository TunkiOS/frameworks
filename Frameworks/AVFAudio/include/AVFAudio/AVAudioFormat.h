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

/// The kinds of samples that most programs use.
enum API_AVAILABLE(macos(10.10)) AVAudioCommonFormat : NSUInteger {
    /// None of these.
    AVAudioOtherFormat = 0,
    /// Floats of 32 bits.
    AVAudioPCMFormatFloat32 = 1,
    /// Floats of 64 bits.
    AVAudioPCMFormatFloat64 = 2,
    /// Integers of 16 bits.
    AVAudioPCMFormatInt16 = 3,
    /// Integers of 32 bits.
    AVAudioPCMFormatInt32 = 4
};

/// How sound is stored: rate, channels, and samples or codec.
API_AVAILABLE(macos(10.10), ios(8.0), watchos(2.0), tvos(9.0))
@interface AVAudioFormat : NSObject <NSSecureCoding> {
@private
    AudioStreamBasicDescription _asbd;
    AVAudioChannelLayout *_layout;
    AVAudioCommonFormat _commonFormat;
    void *_reserved;
}
/// Makes a format from a description; nil if more than two channels have no layout.
- (nullable instancetype)initWithStreamDescription:(nonnull const AudioStreamBasicDescription *)asbd;
/// Makes a format from a description and a layout, which is needed for more than two channels.
- (nullable instancetype)initWithStreamDescription:(nonnull const AudioStreamBasicDescription *)asbd channelLayout:(AVAudioChannelLayout * _Nullable)layout;
/// Makes the standard format, 32-bit floats with each channel by itself, for one or two channels.
- (nullable instancetype)initStandardFormatWithSampleRate:(double)sampleRate channels:(AVAudioChannelCount)channels;
/// The standard format for the channels of a layout.
- (nonnull instancetype)initStandardFormatWithSampleRate:(double)sampleRate channelLayout:(nonnull AVAudioChannelLayout *)layout;
/// Makes a format with samples of a kind.
- (nullable instancetype)initWithCommonFormat:(AVAudioCommonFormat)format sampleRate:(double)sampleRate channels:(AVAudioChannelCount)channels interleaved:(BOOL)interleaved;
/// The same, for the channels of a layout.
- (nonnull instancetype)initWithCommonFormat:(AVAudioCommonFormat)format sampleRate:(double)sampleRate interleaved:(BOOL)interleaved channelLayout:(nonnull AVAudioChannelLayout *)layout;
/// Makes a format from settings like those of a file.
- (nullable instancetype)initWithSettings:(nonnull NSDictionary<NSString *,id> *)settings;
/// Makes a format from a description of Core Media.
- (nonnull instancetype)initWithCMAudioFormatDescription:(nonnull CMAudioFormatDescriptionRef)formatDescription API_DEPRECATED("No longer supported.", macos(10.11, 27.0), ios(9.0, 27.0), watchos(2.0, 27.0), tvos(9.0, 27.0));
/// The same, under its older name.
- (nullable instancetype)initWithFormatDescription:(nonnull CMAudioFormatDescriptionRef)formatDescription API_AVAILABLE(macos(27), ios(27), watchos(27), tvos(27));
/// Whether both describe the same bytes for the same channels.
- (BOOL)isEqual:(nonnull id)object;
/// Whether it is 32-bit floats with each channel by itself.
@property (readonly, getter=isStandard, nonatomic) BOOL standard;
/// The kind of its samples.
@property (readonly, nonatomic) AVAudioCommonFormat commonFormat;
/// How many channels it has.
@property (readonly, nonatomic) AVAudioChannelCount channelCount;
/// How many frames there are in a second.
@property (readonly, nonatomic) double sampleRate;
/// Whether the channels are next to each other in one plane.
@property (readonly, getter=isInterleaved, nonatomic) BOOL interleaved;
/// The same as a structure, which lives as long as this does.
@property (readonly, nonatomic) const AudioStreamBasicDescription * _Nonnull streamDescription;
/// Which loudspeaker each channel is for, if that is known.
@property (readonly, nonatomic, nullable) AVAudioChannelLayout *channelLayout;
/// What a decoder needs to know besides.
@property (retain, nonatomic, nullable) NSData *magicCookie API_AVAILABLE(ios(10.0), macos(10.12), tvos(10.0), watchos(3.0));
/// The same as settings for a file.
@property (readonly, nonatomic) NSDictionary<NSString *,id> * _Nonnull settings;
/// The same as a description of Core Media.
@property (readonly, nonatomic) CMAudioFormatDescriptionRef _Nonnull formatDescription API_AVAILABLE(ios(9.0), macos(10.11), tvos(9.0), watchos(2.0));
@end

#ifdef __cplusplus
}
#endif
