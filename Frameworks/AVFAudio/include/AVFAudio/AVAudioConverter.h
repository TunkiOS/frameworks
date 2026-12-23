#pragma once
#include <os/availability.h>
#import <AVFAudio/AVAudioFormat.h>
#import <AVFAudio/AVAudioBuffer.h>
#import <AVFAudio/AVAudioSettings.h>

#ifdef __cplusplus
extern "C" {
#endif

enum __attribute__((enum_extensibility(open))) AVAudioConverterPrimeMethod : NSInteger;
typedef enum AVAudioConverterPrimeMethod AVAudioConverterPrimeMethod;

/// How a converter of rates treats the ends of the sound.
enum AVAudioConverterPrimeMethod : NSInteger {
    /// Needs input from before the start and from after the end.
    AVAudioConverterPrimeMethod_Pre = 0,
    /// Needs input from after the end only.
    AVAudioConverterPrimeMethod_Normal = 1,
    /// Needs neither, and takes both for silence.
    AVAudioConverterPrimeMethod_None = 2
};

/// The input frames that a converter needs besides those it converts.
struct AVAudioConverterPrimeInfo {
    /// Those before the start.
    AVAudioFrameCount leadingFrames;
    /// Those after the end.
    AVAudioFrameCount trailingFrames;
};
typedef struct AVAudioConverterPrimeInfo AVAudioConverterPrimeInfo;
enum __attribute__((enum_extensibility(open))) AVAudioConverterInputStatus : NSInteger;
typedef enum AVAudioConverterInputStatus AVAudioConverterInputStatus;

/// What a block that gives input has.
enum API_AVAILABLE(macos(10.11)) AVAudioConverterInputStatus : NSInteger {
    /// It gives a buffer.
    AVAudioConverterInputStatus_HaveData = 0,
    /// It has nothing yet; ask again later.
    AVAudioConverterInputStatus_NoDataNow = 1,
    /// It has nothing more.
    AVAudioConverterInputStatus_EndOfStream = 2
};
enum __attribute__((enum_extensibility(open))) AVAudioConverterOutputStatus : NSInteger;
typedef enum AVAudioConverterOutputStatus AVAudioConverterOutputStatus;

/// How a conversion went.
enum API_AVAILABLE(macos(10.11)) AVAudioConverterOutputStatus : NSInteger {
    /// The buffer has all that was asked for.
    AVAudioConverterOutputStatus_HaveData = 0,
    /// The input wasn't enough; the buffer has what there was.
    AVAudioConverterOutputStatus_InputRanDry = 1,
    /// Everything is converted, and nothing is in the buffer.
    AVAudioConverterOutputStatus_EndOfStream = 2,
    /// It failed.
    AVAudioConverterOutputStatus_Error = 3
};
/// Gives a converter about as many packets as it asks for, and says what it has.
typedef AVAudioBuffer * _Nullable (^AVAudioConverterInputBlock)(AVAudioPacketCount, AVAudioConverterInputStatus * _Nonnull);

/// Turns sound of one format into another: samples, rates, channels and codecs.
API_AVAILABLE(macos(10.11), ios(9.0), watchos(2.0), tvos(9.0))
@interface AVAudioConverter : NSObject {
@private
    void *_impl;
}
/// Makes a converter; nil if there is no way from the one format to the other.
- (nullable instancetype)initFromFormat:(nonnull AVAudioFormat *)fromFormat toFormat:(nonnull AVAudioFormat *)toFormat;
/// Forgets what is left of the sound before, to start with another.
- (void)reset;
/// The format of what goes in.
@property (readonly, nonatomic) AVAudioFormat * _Nonnull inputFormat;
/// The format of what comes out.
@property (readonly, nonatomic) AVAudioFormat * _Nonnull outputFormat;
/// For each output channel the number of the input channel it gets, or a negative number for silence.
@property (retain, nonatomic) NSArray<NSNumber *> * _Nonnull channelMap;
/// What a decoder needs to know besides the format.
@property (retain, nonatomic, nullable) NSData *magicCookie;
/// Whether channels are mixed when there are fewer in the output. Otherwise the extra ones are left out.
@property (nonatomic) BOOL downmix;
/// Whether noise hides the loss of bits. It is kept, and changes nothing here.
@property (nonatomic) BOOL dither;
/// How carefully rates are converted, as an AVAudioQuality. It is kept; there is one quality here.
@property (nonatomic) NSInteger sampleRateConverterQuality;
/// How rates are converted; nil if they are the same. It is kept; there is one way here.
@property (retain, nonatomic, nullable) NSString *sampleRateConverterAlgorithm;
/// How the ends of the sound are treated.
@property (nonatomic) AVAudioConverterPrimeMethod primeMethod;
/// How many frames the ends need.
@property (nonatomic) AVAudioConverterPrimeInfo primeInfo;
/// How often a packet can be decoded by itself. It is kept, and changes nothing here.
@property (nonatomic) NSInteger audioSyncPacketFrequency API_AVAILABLE(ios(26.0), macos(26.0), tvos(26.0), watchos(26.0), visionos(26.0));
/// Where the sound comes from. It is kept, and changes nothing here.
@property (nonatomic) AVAudioContentSource contentSource API_AVAILABLE(ios(26.0), macos(26.0), tvos(26.0), watchos(26.0), visionos(26.0));
/// How loud and quiet parts are to be evened out. It is kept, and changes nothing here.
@property (nonatomic) AVAudioDynamicRangeControlConfiguration dynamicRangeControlConfiguration API_AVAILABLE(ios(26.0), macos(26.0), tvos(26.0), watchos(26.0), visionos(26.0));
/// Converts a whole buffer. It can't change the rate or use a codec.
- (BOOL)convertToBuffer:(nonnull AVAudioPCMBuffer *)outputBuffer fromBuffer:(nonnull const AVAudioPCMBuffer *)inputBuffer error:(NSError * _Nullable * _Nullable)outError;
/// Fills a buffer, with input that the block gives as it is needed.
- (AVAudioConverterOutputStatus)convertToBuffer:(nonnull AVAudioBuffer *)outputBuffer error:(NSError * _Nullable * _Nullable)outError withInputFromBlock:(nonnull AVAudioConverterInputBlock)inputBlock;
@end

/// What only encoders have.
@interface AVAudioConverter(Encoding)
/// The bits in a second.
@property (nonatomic) NSInteger bitRate;
/// How strictly the bit rate is kept, as one of the AVAudioBitRateStrategy constants.
@property (retain, nonatomic, nullable) NSString *bitRateStrategy;
/// The bytes that the largest packet may have.
@property (readonly, nonatomic) NSInteger maximumOutputPacketSize;
/// The bit rates the codec has.
@property (readonly, nonatomic, nullable) NSArray<NSNumber *> *availableEncodeBitRates;
/// Those that go with the rate and channels of the output.
@property (readonly, nonatomic, nullable) NSArray<NSNumber *> *applicableEncodeBitRates;
/// The sample rates the codec has.
@property (readonly, nonatomic, nullable) NSArray<NSNumber *> *availableEncodeSampleRates;
/// Those that go with the output.
@property (readonly, nonatomic, nullable) NSArray<NSNumber *> *applicableEncodeSampleRates;
/// The tags of the layouts the codec has.
@property (readonly, nonatomic, nullable) NSArray<NSNumber *> *availableEncodeChannelLayoutTags;
@end

#ifdef __cplusplus
}
#endif
