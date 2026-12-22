#pragma once
#include <os/availability.h>
#import <AVFAudio/AVAudioBuffer.h>
#import <AVFAudio/AVAudioFormat.h>
#import <AVFAudio/AVAudioTime.h>
#import <PHASE/PHASEEnvelope.h>
#import <PHASE/PHASEMetaParameter.h>
#import <PHASE/PHASEMixer.h>
#import <PHASE/PHASETypes.h>
#import <PHASE/PHASEGroup.h>

@class PHASESoundAsset;

#ifdef __cplusplus
extern "C" {
#endif

enum __attribute__((flag_enum)) __attribute__((enum_extensibility(open))) PHASEPushStreamBufferOptions : NSUInteger;
typedef enum PHASEPushStreamBufferOptions PHASEPushStreamBufferOptions;

enum PHASEPushStreamBufferOptions : NSUInteger {
    PHASEPushStreamBufferDefault = 1UL << 0,
    PHASEPushStreamBufferLoops = 1UL << 1,
    PHASEPushStreamBufferInterrupts = 1UL << 2,
    PHASEPushStreamBufferInterruptsAtLoop = 1UL << 3
};
enum __attribute__((enum_extensibility(open))) PHASEPushStreamCompletionCallbackCondition : NSInteger;
typedef enum PHASEPushStreamCompletionCallbackCondition PHASEPushStreamCompletionCallbackCondition;

enum PHASEPushStreamCompletionCallbackCondition : NSInteger {
    PHASEPushStreamCompletionDataRendered = 0
};

__attribute__((visibility("default"))) API_AVAILABLE(macos(12.0), ios(15.0), tvos(17.0)) API_UNAVAILABLE(watchos)
@interface PHASESoundEventNodeDefinition : PHASEDefinition
- (nonnull instancetype)init __attribute__((unavailable));
+ (nonnull instancetype)new __attribute__((unavailable));
@property (readonly, copy) NSArray<PHASESoundEventNodeDefinition *> * _Nonnull children;
@end

__attribute__((visibility("default"))) API_AVAILABLE(macos(12.0), ios(15.0), tvos(17.0)) API_UNAVAILABLE(watchos)
@interface PHASEGeneratorNodeDefinition : PHASESoundEventNodeDefinition
- (nonnull instancetype)init __attribute__((unavailable));
+ (nonnull instancetype)new __attribute__((unavailable));
- (void)setCalibrationMode:(PHASECalibrationMode)calibrationMode level:(double)level __attribute__((swift_name("setCalibrationMode(calibrationMode:level:)")));
@property (readonly) PHASECalibrationMode calibrationMode;
@property (readonly) double level;
@property (assign, nonatomic) double rate;
@property (nonatomic, weak, nullable) PHASEGroup *group;
@property (readwrite, nonatomic, strong, nullable) PHASENumberMetaParameterDefinition *gainMetaParameterDefinition;
@property (readwrite, nonatomic, strong, nullable) PHASENumberMetaParameterDefinition *rateMetaParameterDefinition;
@property (readonly, nonatomic, strong) PHASEMixerDefinition * _Nonnull mixerDefinition;
@end

__attribute__((visibility("default"))) API_AVAILABLE(macos(12.0), ios(15.0), tvos(17.0)) API_UNAVAILABLE(watchos)
@interface PHASESamplerNodeDefinition : PHASEGeneratorNodeDefinition
- (nonnull instancetype)init __attribute__((unavailable));
+ (nonnull instancetype)new __attribute__((unavailable));
- (nonnull instancetype)initWithSoundAssetIdentifier:(nonnull NSString *)soundAssetIdentifier mixerDefinition:(nonnull PHASEMixerDefinition *)mixerDefinition identifier:(nonnull NSString *)identifier;
- (nonnull instancetype)initWithSoundAssetIdentifier:(nonnull NSString *)soundAssetIdentifier mixerDefinition:(nonnull PHASEMixerDefinition *)mixerDefinition __attribute__((objc_designated_initializer));
@property (readonly, nonatomic, strong) NSString * _Nonnull assetIdentifier;
@property (nonatomic) PHASECullOption cullOption;
@property (nonatomic) PHASEPlaybackMode playbackMode;
@end

__attribute__((visibility("default"))) API_AVAILABLE(macos(12.0), ios(15.0), tvos(17.0)) API_UNAVAILABLE(watchos)
@interface PHASEContainerNodeDefinition : PHASESoundEventNodeDefinition
- (nonnull instancetype)init;
+ (nonnull instancetype)new;
- (nonnull instancetype)initWithIdentifier:(nonnull NSString *)identifier;
- (void)addSubtree:(nonnull PHASESoundEventNodeDefinition *)subtree;
@end

__attribute__((visibility("default"))) API_AVAILABLE(macos(12.0), ios(15.0), tvos(17.0)) API_UNAVAILABLE(watchos)
@interface PHASEBlendNodeDefinition : PHASESoundEventNodeDefinition
- (nonnull instancetype)init __attribute__((unavailable));
+ (nonnull instancetype)new __attribute__((unavailable));
- (nonnull instancetype)initWithBlendMetaParameterDefinition:(nonnull PHASENumberMetaParameterDefinition *)blendMetaParameterDefinition identifier:(nonnull NSString *)identifier;
- (nonnull instancetype)initWithBlendMetaParameterDefinition:(nonnull PHASENumberMetaParameterDefinition *)blendMetaParameterDefinition __attribute__((objc_designated_initializer));
- (nonnull instancetype)initDistanceBlendWithSpatialMixerDefinition:(nonnull PHASESpatialMixerDefinition *)spatialMixerDefinition identifier:(nonnull NSString *)identifier __attribute__((swift_name("init(spatialMixerDefinition:identifier:)")));
- (nonnull instancetype)initDistanceBlendWithSpatialMixerDefinition:(nonnull PHASESpatialMixerDefinition *)spatialMixerDefinition __attribute__((objc_designated_initializer)) __attribute__((swift_name("init(spatialMixerDefinition:)")));
@property (readonly, nonatomic, strong, nullable) PHASENumberMetaParameterDefinition *blendParameterDefinition;
@property (readonly, nonatomic, strong, nullable) PHASESpatialMixerDefinition *spatialMixerDefinitionForDistance;
- (void)addRangeForInputValuesBelow:(double)value fullGainAtValue:(double)fullGainAtValue fadeCurveType:(PHASECurveType)fadeCurveType subtree:(nonnull PHASESoundEventNodeDefinition *)subtree __attribute__((swift_name("addRangeForInputValuesBelow(value:fullGainAtValue:fadeCurveType:subtree:)")));
- (void)addRangeForInputValuesBetween:(double)lowValue highValue:(double)highValue fullGainAtLowValue:(double)fullGainAtLowValue fullGainAtHighValue:(double)fullGainAtHighValue lowFadeCurveType:(PHASECurveType)lowFadeCurveType highFadeCurveType:(PHASECurveType)highFadeCurveType subtree:(nonnull PHASESoundEventNodeDefinition *)subtree __attribute__((swift_name("addRangeForInputValuesBetween(lowValue:highValue:fullGainAtLowValue:fullGainAtHighValue:lowFadeCurveType:highFadeCurveType:subtree:)")));
- (void)addRangeForInputValuesAbove:(double)value fullGainAtValue:(double)fullGainAtValue fadeCurveType:(PHASECurveType)fadeCurveType subtree:(nonnull PHASESoundEventNodeDefinition *)subtree __attribute__((swift_name("addRangeForInputValuesAbove(value:fullGainAtValue:fadeCurveType:subtree:)")));
- (void)addRangeWithEnvelope:(nonnull PHASEEnvelope *)envelope subtree:(nonnull PHASESoundEventNodeDefinition *)subtree __attribute__((swift_name("addRange(envelope:subtree:)")));
@end

__attribute__((visibility("default"))) API_AVAILABLE(macos(12.0), ios(15.0), tvos(17.0)) API_UNAVAILABLE(watchos)
@interface PHASESwitchNodeDefinition : PHASESoundEventNodeDefinition
- (nonnull instancetype)init __attribute__((unavailable));
+ (nonnull instancetype)new __attribute__((unavailable));
- (nonnull instancetype)initWithSwitchMetaParameterDefinition:(nonnull PHASEStringMetaParameterDefinition *)switchMetaParameterDefinition identifier:(nonnull NSString *)identifier __attribute__((swift_name("init(switchMetaParameterDefinition:identifier:)")));
- (nonnull instancetype)initWithSwitchMetaParameterDefinition:(nonnull PHASEStringMetaParameterDefinition *)switchMetaParameterDefinition __attribute__((swift_name("init(switchMetaParameterDefinition:)"))) __attribute__((objc_designated_initializer));
- (void)addSubtree:(nonnull PHASESoundEventNodeDefinition *)subtree switchValue:(nonnull NSString *)switchValue;
@property (readonly, nonatomic, strong) PHASEStringMetaParameterDefinition * _Nonnull switchMetaParameterDefinition;
@end

__attribute__((visibility("default"))) API_AVAILABLE(macos(12.0), ios(15.0), tvos(17.0)) API_UNAVAILABLE(watchos)
@interface PHASERandomNodeDefinition : PHASESoundEventNodeDefinition
- (nonnull instancetype)init __attribute__((objc_designated_initializer));
- (nonnull instancetype)initWithIdentifier:(nonnull NSString *)identifier;
- (void)addSubtree:(nonnull PHASESoundEventNodeDefinition *)subtree weight:(nonnull NSNumber *)weight;
@property (nonatomic) NSInteger uniqueSelectionQueueLength;
@end

__attribute__((visibility("default"))) API_AVAILABLE(macos(15.0), ios(18.0), tvos(18.0), visionos(2.0)) API_UNAVAILABLE(watchos)
@interface PHASEStreamNode : NSObject
- (nonnull instancetype)init __attribute__((unavailable));
+ (nonnull instancetype)new __attribute__((unavailable));
@property (readonly, nonatomic, strong, nullable) PHASENumberMetaParameter *gainMetaParameter;
@property (readonly, nonatomic, strong, nullable) PHASENumberMetaParameter *rateMetaParameter;
@property (readonly, nonatomic, strong) PHASEMixer * _Nonnull mixer;
@property (readonly, nonatomic, strong) AVAudioFormat * _Nonnull format;
@end

__attribute__((visibility("default"))) API_AVAILABLE(macos(12.0), ios(15.0), tvos(17.0)) API_UNAVAILABLE(watchos)
@interface PHASEPushStreamNodeDefinition : PHASEGeneratorNodeDefinition
- (nonnull instancetype)init __attribute__((unavailable));
+ (nonnull instancetype)new __attribute__((unavailable));
- (nonnull instancetype)initWithMixerDefinition:(nonnull PHASEMixerDefinition *)mixerDefinition format:(nonnull AVAudioFormat *)format identifier:(nonnull NSString *)identifier;
- (nonnull instancetype)initWithMixerDefinition:(nonnull PHASEMixerDefinition *)mixerDefinition format:(nonnull AVAudioFormat *)format __attribute__((objc_designated_initializer));
@property (readonly, nonatomic, strong) AVAudioFormat * _Nonnull format;
@property (nonatomic) BOOL normalize;
@end

__attribute__((visibility("default"))) API_AVAILABLE(macos(12.0), ios(15.0), tvos(17.0)) API_UNAVAILABLE(watchos)
@interface PHASEPushStreamNode : PHASEStreamNode
- (nonnull instancetype)init __attribute__((unavailable));
+ (nonnull instancetype)new __attribute__((unavailable));
@property (readonly, nonatomic, strong, nullable) PHASENumberMetaParameter *gainMetaParameter;
@property (readonly, nonatomic, strong, nullable) PHASENumberMetaParameter *rateMetaParameter;
@property (readonly, nonatomic, strong) PHASEMixer * _Nonnull mixer;
@property (readonly, nonatomic, strong) AVAudioFormat * _Nonnull format;
- (void)scheduleBuffer:(nonnull AVAudioPCMBuffer *)buffer __attribute__((swift_name("scheduleBuffer(buffer:)")));
- (void)scheduleBuffer:(nonnull AVAudioPCMBuffer *)buffer completionCallbackType:(PHASEPushStreamCompletionCallbackCondition)completionCallbackType completionHandler:(nonnull void (^)(PHASEPushStreamCompletionCallbackCondition))completionHandler __attribute__((swift_name("scheduleBuffer(buffer:completionCallbackType:completionHandler:)")));
- (void)scheduleBuffer:(nonnull AVAudioPCMBuffer *)buffer atTime:(nullable AVAudioTime *)when options:(PHASEPushStreamBufferOptions)options __attribute__((swift_name("scheduleBuffer(buffer:time:options:)")));
- (void)scheduleBuffer:(nonnull AVAudioPCMBuffer *)buffer atTime:(nullable AVAudioTime *)when options:(PHASEPushStreamBufferOptions)options completionCallbackType:(PHASEPushStreamCompletionCallbackCondition)completionCallbackType completionHandler:(nonnull void (^)(PHASEPushStreamCompletionCallbackCondition))completionHandler __attribute__((swift_name("scheduleBuffer(buffer:time:options:completionCallbackType:completionHandler:)")));
@end

typedef OSStatus (^PHASEPullStreamRenderBlock)(BOOL * _Nonnull, const AudioTimeStamp * _Nonnull, AVAudioFrameCount, AudioBufferList * _Nonnull) __attribute__((swift_name("PHASEPullStreamRenderHandler")));

__attribute__((visibility("default"))) API_AVAILABLE(macos(15.0), ios(18.0), tvos(18.0), visionos(2.0)) API_UNAVAILABLE(watchos)
@interface PHASEPullStreamNodeDefinition : PHASEGeneratorNodeDefinition
- (nonnull instancetype)init __attribute__((unavailable));
+ (nonnull instancetype)new __attribute__((unavailable));
- (nonnull instancetype)initWithMixerDefinition:(nonnull PHASEMixerDefinition *)mixerDefinition format:(nonnull AVAudioFormat *)format identifier:(nonnull NSString *)identifier;
- (nonnull instancetype)initWithMixerDefinition:(nonnull PHASEMixerDefinition *)mixerDefinition format:(nonnull AVAudioFormat *)format __attribute__((objc_designated_initializer));
@property (readonly, nonatomic, strong) AVAudioFormat * _Nonnull format;
@property (nonatomic) BOOL normalize;
@end

__attribute__((visibility("default"))) API_AVAILABLE(macos(15.0), ios(18.0), tvos(18.0), visionos(2.0)) API_UNAVAILABLE(watchos)
@interface PHASEPullStreamNode : PHASEStreamNode
- (nonnull instancetype)init __attribute__((unavailable));
+ (nonnull instancetype)new __attribute__((unavailable));
@property (nonatomic, strong) PHASEPullStreamRenderBlock renderBlock NS_SWIFT_NAME(renderHandler) __attribute__((swift_name("renderHandler")));
@end

#ifdef __cplusplus
}
#endif
