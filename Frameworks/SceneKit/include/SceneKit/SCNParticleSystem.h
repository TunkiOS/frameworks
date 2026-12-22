#pragma once
#include <os/availability.h>
#import <SceneKit/SceneKitTypes.h>
#import <SceneKit/SCNNode.h>
#import <SceneKit/SCNScene.h>

@class NSColor;
@class SCNGeometry;
typedef NSString *SCNParticleProperty __attribute__((swift_wrapper(enum)));

#ifdef __cplusplus
extern "C" {
#endif

__attribute__((visibility("default"))) extern const SCNParticleProperty SCNParticlePropertyPosition API_AVAILABLE(macos(10.10));
__attribute__((visibility("default"))) extern const SCNParticleProperty SCNParticlePropertyAngle API_AVAILABLE(macos(10.10));
__attribute__((visibility("default"))) extern const SCNParticleProperty SCNParticlePropertyRotationAxis API_AVAILABLE(macos(10.10));
__attribute__((visibility("default"))) extern const SCNParticleProperty SCNParticlePropertyVelocity API_AVAILABLE(macos(10.10));
__attribute__((visibility("default"))) extern const SCNParticleProperty SCNParticlePropertyAngularVelocity API_AVAILABLE(macos(10.10));
__attribute__((visibility("default"))) extern const SCNParticleProperty SCNParticlePropertyLife API_AVAILABLE(macos(10.10));
__attribute__((visibility("default"))) extern const SCNParticleProperty SCNParticlePropertyColor API_AVAILABLE(macos(10.10));
__attribute__((visibility("default"))) extern const SCNParticleProperty SCNParticlePropertyOpacity API_AVAILABLE(macos(10.10));
__attribute__((visibility("default"))) extern const SCNParticleProperty SCNParticlePropertySize API_AVAILABLE(macos(10.10));
__attribute__((visibility("default"))) extern const SCNParticleProperty SCNParticlePropertyFrame API_AVAILABLE(macos(10.10));
__attribute__((visibility("default"))) extern const SCNParticleProperty SCNParticlePropertyFrameRate API_AVAILABLE(macos(10.10));
__attribute__((visibility("default"))) extern const SCNParticleProperty SCNParticlePropertyBounce API_AVAILABLE(macos(10.10));
__attribute__((visibility("default"))) extern const SCNParticleProperty SCNParticlePropertyCharge API_AVAILABLE(macos(10.10));
__attribute__((visibility("default"))) extern const SCNParticleProperty SCNParticlePropertyFriction API_AVAILABLE(macos(10.10));
__attribute__((visibility("default"))) extern const SCNParticleProperty SCNParticlePropertyContactPoint API_AVAILABLE(macos(10.10));
__attribute__((visibility("default"))) extern const SCNParticleProperty SCNParticlePropertyContactNormal API_AVAILABLE(macos(10.10));
typedef void (^SCNParticleEventBlock)(void * _Nonnull * _Nonnull, size_t * _Nonnull, uint32_t * _Nullable, NSInteger);
typedef void (^SCNParticleModifierBlock)(void * _Nonnull * _Nonnull, size_t * _Nonnull, NSInteger, NSInteger, float);
enum __attribute__((enum_extensibility(open))) SCNParticleSortingMode : NSInteger;
typedef enum SCNParticleSortingMode SCNParticleSortingMode;

enum API_AVAILABLE(macos(10.10)) SCNParticleSortingMode : NSInteger {
    SCNParticleSortingModeNone,
    SCNParticleSortingModeProjectedDepth,
    SCNParticleSortingModeDistance,
    SCNParticleSortingModeOldestFirst,
    SCNParticleSortingModeYoungestFirst
};
enum __attribute__((enum_extensibility(open))) SCNParticleBlendMode : NSInteger;
typedef enum SCNParticleBlendMode SCNParticleBlendMode;

enum API_AVAILABLE(macos(10.10)) SCNParticleBlendMode : NSInteger {
    SCNParticleBlendModeAdditive,
    SCNParticleBlendModeSubtract,
    SCNParticleBlendModeMultiply,
    SCNParticleBlendModeScreen,
    SCNParticleBlendModeAlpha,
    SCNParticleBlendModeReplace
};
enum __attribute__((enum_extensibility(open))) SCNParticleOrientationMode : NSInteger;
typedef enum SCNParticleOrientationMode SCNParticleOrientationMode;

enum API_AVAILABLE(macos(10.10)) SCNParticleOrientationMode : NSInteger {
    SCNParticleOrientationModeBillboardScreenAligned,
    SCNParticleOrientationModeBillboardViewAligned,
    SCNParticleOrientationModeFree,
    SCNParticleOrientationModeBillboardYAligned
};
enum __attribute__((enum_extensibility(open))) SCNParticleBirthLocation : NSInteger;
typedef enum SCNParticleBirthLocation SCNParticleBirthLocation;

enum API_AVAILABLE(macos(10.10)) SCNParticleBirthLocation : NSInteger {
    SCNParticleBirthLocationSurface,
    SCNParticleBirthLocationVolume,
    SCNParticleBirthLocationVertex
};
enum __attribute__((enum_extensibility(open))) SCNParticleBirthDirection : NSInteger;
typedef enum SCNParticleBirthDirection SCNParticleBirthDirection;

enum API_AVAILABLE(macos(10.10)) SCNParticleBirthDirection : NSInteger {
    SCNParticleBirthDirectionConstant,
    SCNParticleBirthDirectionSurfaceNormal,
    SCNParticleBirthDirectionRandom
};
enum __attribute__((enum_extensibility(open))) SCNParticleImageSequenceAnimationMode : NSInteger;
typedef enum SCNParticleImageSequenceAnimationMode SCNParticleImageSequenceAnimationMode;

enum API_AVAILABLE(macos(10.10)) SCNParticleImageSequenceAnimationMode : NSInteger {
    SCNParticleImageSequenceAnimationModeRepeat,
    SCNParticleImageSequenceAnimationModeClamp,
    SCNParticleImageSequenceAnimationModeAutoReverse
};
enum __attribute__((enum_extensibility(open))) SCNParticleInputMode : NSInteger;
typedef enum SCNParticleInputMode SCNParticleInputMode;

enum API_AVAILABLE(macos(10.10)) SCNParticleInputMode : NSInteger {
    SCNParticleInputModeOverLife,
    SCNParticleInputModeOverDistance,
    SCNParticleInputModeOverOtherProperty
};
enum __attribute__((enum_extensibility(open))) SCNParticleModifierStage : NSInteger;
typedef enum SCNParticleModifierStage SCNParticleModifierStage;

enum API_AVAILABLE(macos(10.10)) SCNParticleModifierStage : NSInteger {
    SCNParticleModifierStagePreDynamics,
    SCNParticleModifierStagePostDynamics,
    SCNParticleModifierStagePreCollision,
    SCNParticleModifierStagePostCollision
};
enum __attribute__((enum_extensibility(open))) SCNParticleEvent : NSInteger;
typedef enum SCNParticleEvent SCNParticleEvent;

enum API_AVAILABLE(macos(10.10)) SCNParticleEvent : NSInteger {
    SCNParticleEventBirth,
    SCNParticleEventDeath,
    SCNParticleEventCollision
};

__attribute__((visibility("default"))) API_AVAILABLE(macos(10.10))
@interface SCNParticlePropertyController : NSObject <NSSecureCoding, NSCopying>
+ (nonnull instancetype)controllerWithAnimation:(nonnull CAAnimation *)animation API_UNAVAILABLE(watchos);
@property (retain, nonatomic) CAAnimation *animation API_UNAVAILABLE(watchos);
@property (nonatomic) SCNParticleInputMode inputMode;
@property (nonatomic) CGFloat inputScale;
@property (nonatomic) CGFloat inputBias;
@property (nonatomic, weak, nullable) SCNNode *inputOrigin;
@property (copy, nonatomic, nullable) SCNParticleProperty inputProperty;
@end

__attribute__((visibility("default"))) API_AVAILABLE(macos(10.10))
@interface SCNParticleSystem : NSObject <NSCopying, NSSecureCoding, SCNAnimatable>
+ (nonnull instancetype)particleSystem;
+ (nullable instancetype)particleSystemNamed:(nonnull NSString *)name inDirectory:(nullable NSString *)directory;
@property (nonatomic) CGFloat emissionDuration;
@property (nonatomic) CGFloat emissionDurationVariation;
@property (nonatomic) CGFloat idleDuration;
@property (nonatomic) CGFloat idleDurationVariation;
@property (nonatomic) BOOL loops;
@property (nonatomic) CGFloat birthRate;
@property (nonatomic) CGFloat birthRateVariation;
@property (nonatomic) CGFloat warmupDuration;
@property (retain, nonatomic, nullable) SCNGeometry *emitterShape;
@property (nonatomic) SCNParticleBirthLocation birthLocation;
@property (nonatomic) SCNParticleBirthDirection birthDirection;
@property (nonatomic) CGFloat spreadingAngle;
@property (nonatomic) SCNVector3 emittingDirection;
@property (nonatomic) SCNVector3 orientationDirection API_AVAILABLE(ios(11.0), macos(10.13), tvos(11.0), watchos(4.0));
@property (nonatomic) SCNVector3 acceleration;
@property (getter=isLocal, nonatomic) BOOL local;
@property (nonatomic) CGFloat particleAngle;
@property (nonatomic) CGFloat particleAngleVariation;
@property (nonatomic) CGFloat particleVelocity;
@property (nonatomic) CGFloat particleVelocityVariation;
@property (nonatomic) CGFloat particleAngularVelocity;
@property (nonatomic) CGFloat particleAngularVelocityVariation;
@property (nonatomic) CGFloat particleLifeSpan;
@property (nonatomic) CGFloat particleLifeSpanVariation;
@property (retain, nonatomic, nullable) SCNParticleSystem *systemSpawnedOnDying;
@property (retain, nonatomic, nullable) SCNParticleSystem *systemSpawnedOnCollision;
@property (retain, nonatomic, nullable) SCNParticleSystem *systemSpawnedOnLiving;
@property (retain, nonatomic, nullable) id particleImage;
@property (nonatomic) NSUInteger imageSequenceColumnCount;
@property (nonatomic) NSUInteger imageSequenceRowCount;
@property (nonatomic) CGFloat imageSequenceInitialFrame;
@property (nonatomic) CGFloat imageSequenceInitialFrameVariation;
@property (nonatomic) CGFloat imageSequenceFrameRate;
@property (nonatomic) CGFloat imageSequenceFrameRateVariation;
@property (nonatomic) SCNParticleImageSequenceAnimationMode imageSequenceAnimationMode;
@property (retain, nonatomic) NSColor * _Nonnull particleColor;
@property (nonatomic) SCNVector4 particleColorVariation;
@property (nonatomic) CGFloat particleSize;
@property (nonatomic) CGFloat particleSizeVariation;
@property (nonatomic) CGFloat particleIntensity API_AVAILABLE(ios(11.0), macos(10.13), tvos(11.0), watchos(4.0));
@property (nonatomic) CGFloat particleIntensityVariation API_AVAILABLE(ios(11.0), macos(10.13), tvos(11.0), watchos(4.0));
@property (nonatomic) SCNParticleBlendMode blendMode;
@property (getter=isBlackPassEnabled, nonatomic) BOOL blackPassEnabled;
@property (nonatomic) SCNParticleOrientationMode orientationMode;
@property (nonatomic) SCNParticleSortingMode sortingMode;
@property (getter=isLightingEnabled, nonatomic) BOOL lightingEnabled;
@property (nonatomic) BOOL affectedByGravity;
@property (nonatomic) BOOL affectedByPhysicsFields;
@property (nonatomic) BOOL particleDiesOnCollision;
@property (copy, nonatomic, nullable) NSArray<SCNNode *> *colliderNodes;
@property (nonatomic) CGFloat particleMass;
@property (nonatomic) CGFloat particleMassVariation;
@property (nonatomic) CGFloat particleBounce;
@property (nonatomic) CGFloat particleBounceVariation;
@property (nonatomic) CGFloat particleFriction;
@property (nonatomic) CGFloat particleFrictionVariation;
@property (nonatomic) CGFloat particleCharge;
@property (nonatomic) CGFloat particleChargeVariation;
@property (nonatomic) CGFloat dampingFactor;
@property (nonatomic) CGFloat speedFactor;
@property (nonatomic) CGFloat stretchFactor;
@property (nonatomic) CGFloat fresnelExponent;
@property (nonatomic) BOOL writesToDepthBuffer API_AVAILABLE(ios(15.0), macos(12.0), tvos(15.0), watchos(8.0));
@property (copy, nonatomic, nullable) NSDictionary<SCNParticleProperty,SCNParticlePropertyController *> *propertyControllers;
- (void)reset;
- (void)handleEvent:(SCNParticleEvent)event forProperties:(nonnull NSArray<SCNParticleProperty> *)properties withBlock:(nonnull SCNParticleEventBlock)block;
- (void)addModifierForProperties:(nonnull NSArray<SCNParticleProperty> *)properties atStage:(SCNParticleModifierStage)stage withBlock:(nonnull SCNParticleModifierBlock)block;
- (void)removeModifiersOfStage:(SCNParticleModifierStage)stage;
- (void)removeAllModifiers;
@end

@interface SCNNode(SCNParticleSystemSupport)
- (void)addParticleSystem:(nonnull SCNParticleSystem *)system API_AVAILABLE(macos(10.10));
- (void)removeAllParticleSystems API_AVAILABLE(macos(10.10));
- (void)removeParticleSystem:(nonnull SCNParticleSystem *)system API_AVAILABLE(macos(10.10));
@property (readonly, nullable) NSArray<SCNParticleSystem *> *particleSystems API_AVAILABLE(macos(10.10));
@end

@interface SCNScene(SCNParticleSystemSupport)
- (void)addParticleSystem:(nonnull SCNParticleSystem *)system withTransform:(SCNMatrix4)transform API_AVAILABLE(macos(10.10));
- (void)removeAllParticleSystems API_AVAILABLE(macos(10.10));
- (void)removeParticleSystem:(nonnull SCNParticleSystem *)system API_AVAILABLE(macos(10.10));
@property (readonly, nullable) NSArray<SCNParticleSystem *> *particleSystems API_AVAILABLE(macos(10.10));
@end

#ifdef __cplusplus
}
#endif
