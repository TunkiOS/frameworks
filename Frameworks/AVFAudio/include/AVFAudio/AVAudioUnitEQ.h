#pragma once
#include <os/availability.h>
#import <AVFAudio/AVAudioUnitEffect.h>

#ifdef __cplusplus
extern "C" {
#endif

enum __attribute__((enum_extensibility(open))) AVAudioUnitEQFilterType : NSInteger;
typedef enum AVAudioUnitEQFilterType AVAudioUnitEQFilterType;

enum API_AVAILABLE(macos(10.10)) AVAudioUnitEQFilterType : NSInteger {
    AVAudioUnitEQFilterTypeParametric = 0,
    AVAudioUnitEQFilterTypeLowPass = 1,
    AVAudioUnitEQFilterTypeHighPass = 2,
    AVAudioUnitEQFilterTypeResonantLowPass = 3,
    AVAudioUnitEQFilterTypeResonantHighPass = 4,
    AVAudioUnitEQFilterTypeBandPass = 5,
    AVAudioUnitEQFilterTypeBandStop = 6,
    AVAudioUnitEQFilterTypeLowShelf = 7,
    AVAudioUnitEQFilterTypeHighShelf = 8,
    AVAudioUnitEQFilterTypeResonantLowShelf = 9,
    AVAudioUnitEQFilterTypeResonantHighShelf = 10
};

API_AVAILABLE(macos(10.10), ios(8.0), watchos(2.0), tvos(9.0))
@interface AVAudioUnitEQFilterParameters : NSObject {
@private
    void *_impl;
}
- (nonnull instancetype)init __attribute__((unavailable));
@property (nonatomic) AVAudioUnitEQFilterType filterType;
@property (nonatomic) float frequency;
@property (nonatomic) float bandwidth;
@property (nonatomic) float gain;
@property (nonatomic) BOOL bypass;
@end

API_AVAILABLE(macos(10.10), ios(8.0), tvos(9.0)) API_UNAVAILABLE(watchos)
@interface AVAudioUnitEQ : AVAudioUnitEffect
- (nonnull instancetype)initWithNumberOfBands:(NSUInteger)numberOfBands;
@property (readonly, nonatomic) NSArray<AVAudioUnitEQFilterParameters *> * _Nonnull bands;
@property (nonatomic) float globalGain;
@end

#ifdef __cplusplus
}
#endif
