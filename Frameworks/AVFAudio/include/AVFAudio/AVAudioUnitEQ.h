#pragma once
#include <os/availability.h>
#import <AVFAudio/AVAudioUnitEffect.h>

#ifdef __cplusplus
extern "C" {
#endif

enum __attribute__((enum_extensibility(open))) AVAudioUnitEQFilterType : NSInteger;
typedef enum AVAudioUnitEQFilterType AVAudioUnitEQFilterType;

/// What a filter does.
enum API_AVAILABLE(macos(10.10)) AVAudioUnitEQFilterType : NSInteger {
    /// Raises or lowers what is around a frequency.
    AVAudioUnitEQFilterTypeParametric = 0,
    /// Takes away what is above it.
    AVAudioUnitEQFilterTypeLowPass = 1,
    /// Takes away what is below it.
    AVAudioUnitEQFilterTypeHighPass = 2,
    /// Takes away what is above it, and can raise what is near.
    AVAudioUnitEQFilterTypeResonantLowPass = 3,
    /// Takes away what is below it, and can raise what is near.
    AVAudioUnitEQFilterTypeResonantHighPass = 4,
    /// Leaves only what is around it.
    AVAudioUnitEQFilterTypeBandPass = 5,
    /// Takes away what is around it.
    AVAudioUnitEQFilterTypeBandStop = 6,
    /// Raises or lowers all below it.
    AVAudioUnitEQFilterTypeLowShelf = 7,
    /// Raises or lowers all above it.
    AVAudioUnitEQFilterTypeHighShelf = 8,
    /// Raises or lowers all below it, with a bend near it.
    AVAudioUnitEQFilterTypeResonantLowShelf = 9,
    /// Raises or lowers all above it, with a bend near it.
    AVAudioUnitEQFilterTypeResonantHighShelf = 10
};

/// One filter of an equalizer.
API_AVAILABLE(macos(10.10), ios(8.0), watchos(2.0), tvos(9.0))
@interface AVAudioUnitEQFilterParameters : NSObject {
@private
    void *_impl;
}
/// Not for use: an equalizer has them.
- (nonnull instancetype)init __attribute__((unavailable));
/// What it does.
@property (nonatomic) AVAudioUnitEQFilterType filterType;
/// Where it does it, in hertz.
@property (nonatomic) float frequency;
/// How wide it is, in octaves.
@property (nonatomic) float bandwidth;
/// How much it raises or lowers, in decibels.
@property (nonatomic) float gain;
/// Whether the filter does nothing. It starts so.
@property (nonatomic) BOOL bypass;
@end

/// Filters, one after the other.
API_AVAILABLE(macos(10.10), ios(8.0), tvos(9.0)) API_UNAVAILABLE(watchos)
@interface AVAudioUnitEQ : AVAudioUnitEffect
/// Makes an equalizer with some filters.
- (nonnull instancetype)initWithNumberOfBands:(NSUInteger)numberOfBands;
/// The filters.
@property (readonly, nonatomic) NSArray<AVAudioUnitEQFilterParameters *> * _Nonnull bands;
/// How much everything is raised or lowered, in decibels.
@property (nonatomic) float globalGain;
@end

#ifdef __cplusplus
}
#endif
