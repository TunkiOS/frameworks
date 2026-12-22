#pragma once
#include <os/availability.h>
#import <PHASE/PHASESoundEventNodes.h>
#import <PHASE/PHASEAssetRegistry.h>
#import <PHASE/PHASEDucker.h>
#import <PHASE/PHASEGroupPreset.h>
#import <PHASE/PHASEMedium.h>
#import <PHASE/PHASEObject.h>
#import <PHASE/PHASESoundEvent.h>
#import <PHASE/PHASETypes.h>
#import <AVFAudio/AVAudioFormat.h>

#ifdef __cplusplus
extern "C" {
#endif

__attribute__((visibility("default"))) API_AVAILABLE(macos(12.0), ios(15.0), tvos(17.0)) API_UNAVAILABLE(watchos)
@interface PHASEEngine : NSObject
- (nonnull instancetype)init __attribute__((unavailable));
+ (nonnull instancetype)new __attribute__((unavailable));
- (nonnull instancetype)initWithUpdateMode:(PHASEUpdateMode)updateMode __attribute__((objc_designated_initializer));
- (nonnull instancetype)initWithUpdateMode:(PHASEUpdateMode)updateMode renderingMode:(PHASERenderingMode)renderingMode __attribute__((objc_designated_initializer)) API_AVAILABLE(visionos(26.0)) API_UNAVAILABLE(macos, ios, tvos, watchos);
- (BOOL)startAndReturnError:(NSError * _Nullable * _Nullable)error;
- (void)pause;
- (void)stop;
- (void)update;
@property (assign, nonatomic) PHASESpatializationMode outputSpatializationMode;
@property (readonly, nonatomic) PHASERenderingState renderingState;
@property (readonly, nonatomic, strong) PHASEObject * _Nonnull rootObject;
@property (nonatomic, strong) PHASEMedium * _Nonnull defaultMedium;
@property (assign, nonatomic) PHASEReverbPreset defaultReverbPreset;
@property (assign, nonatomic) double unitsPerSecond;
@property (assign, nonatomic) double unitsPerMeter;
@property (readonly, nonatomic, strong) PHASEAssetRegistry * _Nonnull assetRegistry;
@property (readonly, copy, nonatomic) NSArray<PHASESoundEvent *> * _Nonnull soundEvents;
@property (readonly, copy, nonatomic) NSDictionary<NSString *,PHASEGroup *> * _Nonnull groups;
@property (readonly, copy, nonatomic) NSArray<PHASEDucker *> * _Nonnull duckers;
@property (readonly, nonatomic, strong, nullable) PHASEGroupPreset *activeGroupPreset;
@property (readonly, nonatomic, nullable) AVAudioTime *lastRenderTime API_AVAILABLE(ios(26.0), macos(26.0), tvos(26.0), visionos(26.0)) API_UNAVAILABLE(watchos);
@end

#ifdef __cplusplus
}
#endif
