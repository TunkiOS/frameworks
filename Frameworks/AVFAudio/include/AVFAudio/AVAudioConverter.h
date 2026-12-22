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

enum AVAudioConverterPrimeMethod : NSInteger {
    AVAudioConverterPrimeMethod_Pre = 0,
    AVAudioConverterPrimeMethod_Normal = 1,
    AVAudioConverterPrimeMethod_None = 2
};

struct AVAudioConverterPrimeInfo {
    AVAudioFrameCount leadingFrames;
    AVAudioFrameCount trailingFrames;
};
typedef struct AVAudioConverterPrimeInfo AVAudioConverterPrimeInfo;
enum __attribute__((enum_extensibility(open))) AVAudioConverterInputStatus : NSInteger;
typedef enum AVAudioConverterInputStatus AVAudioConverterInputStatus;

enum API_AVAILABLE(macos(10.11)) AVAudioConverterInputStatus : NSInteger {
    AVAudioConverterInputStatus_HaveData = 0,
    AVAudioConverterInputStatus_NoDataNow = 1,
    AVAudioConverterInputStatus_EndOfStream = 2
};
enum __attribute__((enum_extensibility(open))) AVAudioConverterOutputStatus : NSInteger;
typedef enum AVAudioConverterOutputStatus AVAudioConverterOutputStatus;

enum API_AVAILABLE(macos(10.11)) AVAudioConverterOutputStatus : NSInteger {
    AVAudioConverterOutputStatus_HaveData = 0,
    AVAudioConverterOutputStatus_InputRanDry = 1,
    AVAudioConverterOutputStatus_EndOfStream = 2,
    AVAudioConverterOutputStatus_Error = 3
};
typedef AVAudioBuffer * _Nullable (^AVAudioConverterInputBlock)(AVAudioPacketCount, AVAudioConverterInputStatus * _Nonnull);

API_AVAILABLE(macos(10.11), ios(9.0), watchos(2.0), tvos(9.0))
@interface AVAudioConverter : NSObject {
@private
    void *_impl;
}
- (nullable instancetype)initFromFormat:(nonnull AVAudioFormat *)fromFormat toFormat:(nonnull AVAudioFormat *)toFormat;
- (void)reset;
@property (readonly, nonatomic) AVAudioFormat * _Nonnull inputFormat;
@property (readonly, nonatomic) AVAudioFormat * _Nonnull outputFormat;
@property (retain, nonatomic) NSArray<NSNumber *> * _Nonnull channelMap;
@property (retain, nonatomic, nullable) NSData *magicCookie;
@property (nonatomic) BOOL downmix;
@property (nonatomic) BOOL dither;
@property (nonatomic) NSInteger sampleRateConverterQuality;
@property (retain, nonatomic, nullable) NSString *sampleRateConverterAlgorithm;
@property (nonatomic) AVAudioConverterPrimeMethod primeMethod;
@property (nonatomic) AVAudioConverterPrimeInfo primeInfo;
@property (nonatomic) NSInteger audioSyncPacketFrequency API_AVAILABLE(ios(26.0), macos(26.0), tvos(26.0), watchos(26.0), visionos(26.0));
@property (nonatomic) AVAudioContentSource contentSource API_AVAILABLE(ios(26.0), macos(26.0), tvos(26.0), watchos(26.0), visionos(26.0));
@property (nonatomic) AVAudioDynamicRangeControlConfiguration dynamicRangeControlConfiguration API_AVAILABLE(ios(26.0), macos(26.0), tvos(26.0), watchos(26.0), visionos(26.0));
- (BOOL)convertToBuffer:(nonnull AVAudioPCMBuffer *)outputBuffer fromBuffer:(nonnull const AVAudioPCMBuffer *)inputBuffer error:(NSError * _Nullable * _Nullable)outError;
- (AVAudioConverterOutputStatus)convertToBuffer:(nonnull AVAudioBuffer *)outputBuffer error:(NSError * _Nullable * _Nullable)outError withInputFromBlock:(nonnull AVAudioConverterInputBlock)inputBlock;
@end

@interface AVAudioConverter(Encoding)
@property (nonatomic) NSInteger bitRate;
@property (retain, nonatomic, nullable) NSString *bitRateStrategy;
@property (readonly, nonatomic) NSInteger maximumOutputPacketSize;
@property (readonly, nonatomic, nullable) NSArray<NSNumber *> *availableEncodeBitRates;
@property (readonly, nonatomic, nullable) NSArray<NSNumber *> *applicableEncodeBitRates;
@property (readonly, nonatomic, nullable) NSArray<NSNumber *> *availableEncodeSampleRates;
@property (readonly, nonatomic, nullable) NSArray<NSNumber *> *applicableEncodeSampleRates;
@property (readonly, nonatomic, nullable) NSArray<NSNumber *> *availableEncodeChannelLayoutTags;
@end

#ifdef __cplusplus
}
#endif
