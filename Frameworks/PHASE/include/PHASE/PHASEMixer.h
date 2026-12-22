#pragma once
#include <os/availability.h>
#import <AVFoundation/AVFAudio.h>
#import <simd/types.h>
#import <PHASE/PHASETypes.h>
#import <PHASE/PHASEDefinition.h>

@class PHASESource;
@class PHASEListener;
@class PHASENumberMetaParameterDefinition;
@class PHASEMetaParameter;
@class PHASEDistanceModelParameters;
@class PHASEDirectivityModelParameters;
@class PHASESpatialPipeline;

#ifdef __cplusplus
extern "C" {
#endif

__attribute__((visibility("default"))) API_AVAILABLE(macos(12.0), ios(15.0), tvos(17.0)) API_UNAVAILABLE(watchos)
@interface PHASEMixerDefinition : PHASEDefinition
- (nonnull instancetype)init __attribute__((unavailable));
+ (nonnull instancetype)new __attribute__((unavailable));
@property (nonatomic) double gain;
@property (nonatomic, strong, nullable) PHASENumberMetaParameterDefinition *gainMetaParameterDefinition;
@end

__attribute__((visibility("default"))) API_AVAILABLE(macos(12.0), ios(15.0), tvos(17.0)) API_UNAVAILABLE(watchos)
@interface PHASESpatialMixerDefinition : PHASEMixerDefinition
- (nonnull instancetype)init __attribute__((unavailable));
+ (nonnull instancetype)new __attribute__((unavailable));
- (nonnull instancetype)initWithSpatialPipeline:(nonnull PHASESpatialPipeline *)spatialPipeline __attribute__((objc_designated_initializer));
- (nonnull instancetype)initWithSpatialPipeline:(nonnull PHASESpatialPipeline *)spatialPipeline identifier:(nonnull NSString *)identifier;
@property (readonly, nonatomic, strong) PHASESpatialPipeline * _Nonnull spatialPipeline;
@property (nonatomic, strong, nullable) PHASEDistanceModelParameters *distanceModelParameters;
@property (nonatomic, strong, nullable) PHASEDirectivityModelParameters *listenerDirectivityModelParameters;
@property (nonatomic, strong, nullable) PHASEDirectivityModelParameters *sourceDirectivityModelParameters;
@end

__attribute__((visibility("default"))) API_AVAILABLE(macos(12.0), ios(15.0), tvos(17.0)) API_UNAVAILABLE(watchos)
@interface PHASEAmbientMixerDefinition : PHASEMixerDefinition
- (nonnull instancetype)init __attribute__((unavailable));
+ (nonnull instancetype)new __attribute__((unavailable));
- (nonnull instancetype)initWithChannelLayout:(nonnull AVAudioChannelLayout *)layout orientation:(simd_quatf)orientation identifier:(nonnull NSString *)identifier __attribute__((swift_name("init(channelLayout:orientation:identifier:)")));
- (nonnull instancetype)initWithChannelLayout:(nonnull AVAudioChannelLayout *)layout orientation:(simd_quatf)orientation __attribute__((objc_designated_initializer)) __attribute__((swift_name("init(channelLayout:orientation:)")));
@property (readonly, nonatomic) simd_quatf orientation;
@property (readonly, nonatomic, strong) AVAudioChannelLayout * _Nonnull inputChannelLayout;
@end

__attribute__((visibility("default"))) API_AVAILABLE(macos(12.0), ios(15.0), tvos(17.0)) API_UNAVAILABLE(watchos)
@interface PHASEChannelMixerDefinition : PHASEMixerDefinition
- (nonnull instancetype)init __attribute__((unavailable));
+ (nonnull instancetype)new __attribute__((unavailable));
- (nonnull instancetype)initWithChannelLayout:(nonnull AVAudioChannelLayout *)layout identifier:(nonnull NSString *)identifier __attribute__((swift_name("init(channelLayout:identifier:)")));
- (nonnull instancetype)initWithChannelLayout:(nonnull AVAudioChannelLayout *)layout __attribute__((objc_designated_initializer)) __attribute__((swift_name("init(channelLayout:)")));
@property (readonly, nonatomic, strong) AVAudioChannelLayout * _Nonnull inputChannelLayout;
@end

__attribute__((visibility("default"))) API_AVAILABLE(macos(12.0), ios(15.0), tvos(17.0)) API_UNAVAILABLE(watchos)
@interface PHASEMixer : NSObject
- (nonnull instancetype)init __attribute__((unavailable));
+ (nonnull instancetype)new __attribute__((unavailable));
@property (readonly, nonatomic, strong) NSString * _Nonnull identifier;
@property (readonly, nonatomic) double gain;
@property (readonly, nonatomic, strong, nullable) PHASEMetaParameter *gainMetaParameter;
@end

__attribute__((visibility("default"))) API_AVAILABLE(macos(12.0), ios(15.0), tvos(17.0)) API_UNAVAILABLE(watchos)
@interface PHASEMixerParameters : NSObject
- (void)addSpatialMixerParametersWithIdentifier:(nonnull NSString *)identifier source:(nonnull PHASESource *)source listener:(nonnull PHASEListener *)listener __attribute__((swift_name("addSpatialMixerParameters(identifier:source:listener:)")));
- (void)addAmbientMixerParametersWithIdentifier:(nonnull NSString *)identifier listener:(nonnull PHASEListener *)listener __attribute__((swift_name("addAmbientMixerParameters(identifier:listener:)")));
@end

#ifdef __cplusplus
}
#endif
