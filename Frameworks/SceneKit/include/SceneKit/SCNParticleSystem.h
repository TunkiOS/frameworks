#pragma once
#include <os/availability.h>
#import <SceneKit/SceneKitTypes.h>
#import <SceneKit/SCNNode.h>
#import <SceneKit/SCNScene.h>

@class NSColor;
@class SCNGeometry;
/// The parts of a particle.
typedef NSString *SCNParticleProperty __attribute__((swift_wrapper(enum)));

#ifdef __cplusplus
extern "C" {
#endif

/// Where it is.
__attribute__((visibility("default"))) extern const SCNParticleProperty SCNParticlePropertyPosition API_AVAILABLE(macos(10.10));
/// How far it is turned.
__attribute__((visibility("default"))) extern const SCNParticleProperty SCNParticlePropertyAngle API_AVAILABLE(macos(10.10));
/// What it is turned around.
__attribute__((visibility("default"))) extern const SCNParticleProperty SCNParticlePropertyRotationAxis API_AVAILABLE(macos(10.10));
/// How fast it moves, and where to.
__attribute__((visibility("default"))) extern const SCNParticleProperty SCNParticlePropertyVelocity API_AVAILABLE(macos(10.10));
/// How fast it turns.
__attribute__((visibility("default"))) extern const SCNParticleProperty SCNParticlePropertyAngularVelocity API_AVAILABLE(macos(10.10));
/// How long it has left.
__attribute__((visibility("default"))) extern const SCNParticleProperty SCNParticlePropertyLife API_AVAILABLE(macos(10.10));
/// Its color.
__attribute__((visibility("default"))) extern const SCNParticleProperty SCNParticlePropertyColor API_AVAILABLE(macos(10.10));
/// How opaque it is.
__attribute__((visibility("default"))) extern const SCNParticleProperty SCNParticlePropertyOpacity API_AVAILABLE(macos(10.10));
/// How big it is.
__attribute__((visibility("default"))) extern const SCNParticleProperty SCNParticlePropertySize API_AVAILABLE(macos(10.10));
/// Which picture of a sequence it shows.
__attribute__((visibility("default"))) extern const SCNParticleProperty SCNParticlePropertyFrame API_AVAILABLE(macos(10.10));
/// How fast the pictures change.
__attribute__((visibility("default"))) extern const SCNParticleProperty SCNParticlePropertyFrameRate API_AVAILABLE(macos(10.10));
/// How much of its speed is left when it hits something.
__attribute__((visibility("default"))) extern const SCNParticleProperty SCNParticlePropertyBounce API_AVAILABLE(macos(10.10));
/// Its electric charge.
__attribute__((visibility("default"))) extern const SCNParticleProperty SCNParticlePropertyCharge API_AVAILABLE(macos(10.10));
/// How much it rubs.
__attribute__((visibility("default"))) extern const SCNParticleProperty SCNParticlePropertyFriction API_AVAILABLE(macos(10.10));
/// Where it hit something.
__attribute__((visibility("default"))) extern const SCNParticleProperty SCNParticlePropertyContactPoint API_AVAILABLE(macos(10.10));
/// The way the surface faced where it hit.
__attribute__((visibility("default"))) extern const SCNParticleProperty SCNParticlePropertyContactNormal API_AVAILABLE(macos(10.10));
/// Changes the particles that something happened to.
typedef void (^SCNParticleEventBlock)(void * _Nonnull * _Nonnull, size_t * _Nonnull, uint32_t * _Nullable, NSInteger);
/// Changes all particles at a stage of each step.
typedef void (^SCNParticleModifierBlock)(void * _Nonnull * _Nonnull, size_t * _Nonnull, NSInteger, NSInteger, float);
enum __attribute__((enum_extensibility(open))) SCNParticleSortingMode : NSInteger;
typedef enum SCNParticleSortingMode SCNParticleSortingMode;

/// The order particles are drawn in.
enum API_AVAILABLE(macos(10.10)) SCNParticleSortingMode : NSInteger {
    /// Any.
    SCNParticleSortingModeNone,
    /// By their depth.
    SCNParticleSortingModeProjectedDepth,
    /// By their distance from the camera.
    SCNParticleSortingModeDistance,
    /// The oldest first.
    SCNParticleSortingModeOldestFirst,
    /// The youngest first.
    SCNParticleSortingModeYoungestFirst
};
enum __attribute__((enum_extensibility(open))) SCNParticleBlendMode : NSInteger;
typedef enum SCNParticleBlendMode SCNParticleBlendMode;

/// How a particle's color goes over what is behind.
enum API_AVAILABLE(macos(10.10)) SCNParticleBlendMode : NSInteger {
    /// Added to it.
    SCNParticleBlendModeAdditive,
    /// Taken from it.
    SCNParticleBlendModeSubtract,
    /// Multiplied by it.
    SCNParticleBlendModeMultiply,
    /// Added, and never past white.
    SCNParticleBlendModeScreen,
    /// Over it, by its alpha.
    SCNParticleBlendModeAlpha,
    /// In its place.
    SCNParticleBlendModeReplace
};
enum __attribute__((enum_extensibility(open))) SCNParticleOrientationMode : NSInteger;
typedef enum SCNParticleOrientationMode SCNParticleOrientationMode;

/// Which way particles face.
enum API_AVAILABLE(macos(10.10)) SCNParticleOrientationMode : NSInteger {
    /// The screen.
    SCNParticleOrientationModeBillboardScreenAligned,
    /// The camera.
    SCNParticleOrientationModeBillboardViewAligned,
    /// Any way.
    SCNParticleOrientationModeFree,
    /// The screen, turning about y only.
    SCNParticleOrientationModeBillboardYAligned
};
enum __attribute__((enum_extensibility(open))) SCNParticleBirthLocation : NSInteger;
typedef enum SCNParticleBirthLocation SCNParticleBirthLocation;

/// Where on the emitter's shape particles start.
enum API_AVAILABLE(macos(10.10)) SCNParticleBirthLocation : NSInteger {
    /// On its surface.
    SCNParticleBirthLocationSurface,
    /// Inside it.
    SCNParticleBirthLocationVolume,
    /// At its vertices.
    SCNParticleBirthLocationVertex
};
enum __attribute__((enum_extensibility(open))) SCNParticleBirthDirection : NSInteger;
typedef enum SCNParticleBirthDirection SCNParticleBirthDirection;

/// Which way particles start.
enum API_AVAILABLE(macos(10.10)) SCNParticleBirthDirection : NSInteger {
    /// The way the system says.
    SCNParticleBirthDirectionConstant,
    /// Away from the surface.
    SCNParticleBirthDirectionSurfaceNormal,
    /// Any way.
    SCNParticleBirthDirectionRandom
};
enum __attribute__((enum_extensibility(open))) SCNParticleImageSequenceAnimationMode : NSInteger;
typedef enum SCNParticleImageSequenceAnimationMode SCNParticleImageSequenceAnimationMode;

/// What a sequence of pictures does at the end.
enum API_AVAILABLE(macos(10.10)) SCNParticleImageSequenceAnimationMode : NSInteger {
    /// It starts again.
    SCNParticleImageSequenceAnimationModeRepeat,
    /// It stays at the last.
    SCNParticleImageSequenceAnimationModeClamp,
    /// It goes backward.
    SCNParticleImageSequenceAnimationModeAutoReverse
};
enum __attribute__((enum_extensibility(open))) SCNParticleInputMode : NSInteger;
typedef enum SCNParticleInputMode SCNParticleInputMode;

/// What a controller goes by.
enum API_AVAILABLE(macos(10.10)) SCNParticleInputMode : NSInteger {
    /// The particle's age.
    SCNParticleInputModeOverLife,
    /// Its distance from a node.
    SCNParticleInputModeOverDistance,
    /// Another of its properties.
    SCNParticleInputModeOverOtherProperty
};
enum __attribute__((enum_extensibility(open))) SCNParticleModifierStage : NSInteger;
typedef enum SCNParticleModifierStage SCNParticleModifierStage;

/// When a modifier runs.
enum API_AVAILABLE(macos(10.10)) SCNParticleModifierStage : NSInteger {
    /// Before the particles move.
    SCNParticleModifierStagePreDynamics,
    /// After the particles move.
    SCNParticleModifierStagePostDynamics,
    /// Before they hit things.
    SCNParticleModifierStagePreCollision,
    /// After they hit things.
    SCNParticleModifierStagePostCollision
};
enum __attribute__((enum_extensibility(open))) SCNParticleEvent : NSInteger;
typedef enum SCNParticleEvent SCNParticleEvent;

/// What happens to a particle.
enum API_AVAILABLE(macos(10.10)) SCNParticleEvent : NSInteger {
    /// It starts.
    SCNParticleEventBirth,
    /// It ends.
    SCNParticleEventDeath,
    /// It hits something.
    SCNParticleEventCollision
};

/// Changes a property of particles by an animation.
__attribute__((visibility("default"))) API_AVAILABLE(macos(10.10))
@interface SCNParticlePropertyController : NSObject <NSSecureCoding, NSCopying>
/// Makes one.
+ (nonnull instancetype)controllerWithAnimation:(nonnull CAAnimation *)animation API_UNAVAILABLE(watchos);
/// The values.
@property (retain, nonatomic) CAAnimation *animation API_UNAVAILABLE(watchos);
/// What it goes by.
@property (nonatomic) SCNParticleInputMode inputMode;
/// What the distance or property is multiplied by.
@property (nonatomic) CGFloat inputScale;
/// What is added to it.
@property (nonatomic) CGFloat inputBias;
/// The node distances are from.
@property (nonatomic, weak, nullable) SCNNode *inputOrigin;
/// The property it goes by.
@property (copy, nonatomic, nullable) SCNParticleProperty inputProperty;
@end

/// Many small pictures that move together: smoke, sparks, rain.
__attribute__((visibility("default"))) API_AVAILABLE(macos(10.10))
@interface SCNParticleSystem : NSObject <NSCopying, NSSecureCoding, SCNAnimatable>
/// Makes one that sends out nothing yet.
+ (nonnull instancetype)particleSystem;
/// Reads one from a file of the main bundle.
+ (nullable instancetype)particleSystemNamed:(nonnull NSString *)name inDirectory:(nullable NSString *)directory;
/// How long it sends particles out at a time.
@property (nonatomic) CGFloat emissionDuration;
/// How much that differs. It is kept, and changes nothing here.
@property (nonatomic) CGFloat emissionDurationVariation;
/// How long it waits in between.
@property (nonatomic) CGFloat idleDuration;
/// How much that differs. It is kept, and changes nothing here.
@property (nonatomic) CGFloat idleDurationVariation;
/// Whether it starts again at the end.
@property (nonatomic) BOOL loops;
/// How many particles it sends out in a second.
@property (nonatomic) CGFloat birthRate;
/// How much that differs from one particle to another.
@property (nonatomic) CGFloat birthRateVariation;
/// How long it has already run when it is first shown.
@property (nonatomic) CGFloat warmupDuration;
/// The shape particles start from; none for a point.
@property (retain, nonatomic, nullable) SCNGeometry *emitterShape;
/// Where on the shape they start.
@property (nonatomic) SCNParticleBirthLocation birthLocation;
/// Which way they start.
@property (nonatomic) SCNParticleBirthDirection birthDirection;
/// How far from that way they may go, in degrees.
@property (nonatomic) CGFloat spreadingAngle;
/// The way they are sent out.
@property (nonatomic) SCNVector3 emittingDirection;
/// The way they face when they are free.
@property (nonatomic) SCNVector3 orientationDirection API_AVAILABLE(ios(11.0), macos(10.13), tvos(11.0), watchos(4.0));
/// What changes their speed, in units per second each second.
@property (nonatomic) SCNVector3 acceleration;
/// Whether they move with the emitter.
@property (getter=isLocal, nonatomic) BOOL local;
/// How far they are turned at the start, in degrees.
@property (nonatomic) CGFloat particleAngle;
/// How much that differs from one particle to another.
@property (nonatomic) CGFloat particleAngleVariation;
/// How fast they are at the start.
@property (nonatomic) CGFloat particleVelocity;
/// How much that differs from one particle to another.
@property (nonatomic) CGFloat particleVelocityVariation;
/// How fast they turn, in degrees per second.
@property (nonatomic) CGFloat particleAngularVelocity;
/// How much that differs from one particle to another.
@property (nonatomic) CGFloat particleAngularVelocityVariation;
/// How long they last, in seconds.
@property (nonatomic) CGFloat particleLifeSpan;
/// How much that differs from one particle to another.
@property (nonatomic) CGFloat particleLifeSpanVariation;
/// A system to start where one ends.
@property (retain, nonatomic, nullable) SCNParticleSystem *systemSpawnedOnDying;
/// A system to start where one hits something.
@property (retain, nonatomic, nullable) SCNParticleSystem *systemSpawnedOnCollision;
/// A system that goes with each one.
@property (retain, nonatomic, nullable) SCNParticleSystem *systemSpawnedOnLiving;
/// The picture each one shows.
@property (retain, nonatomic, nullable) id particleImage;
/// How many pictures are side by side in the image.
@property (nonatomic) NSUInteger imageSequenceColumnCount;
/// How many rows of them there are.
@property (nonatomic) NSUInteger imageSequenceRowCount;
/// The picture they start with.
@property (nonatomic) CGFloat imageSequenceInitialFrame;
/// How much that differs from one particle to another.
@property (nonatomic) CGFloat imageSequenceInitialFrameVariation;
/// How many pictures they show in a second.
@property (nonatomic) CGFloat imageSequenceFrameRate;
/// How much that differs from one particle to another.
@property (nonatomic) CGFloat imageSequenceFrameRateVariation;
/// What the pictures do at the end.
@property (nonatomic) SCNParticleImageSequenceAnimationMode imageSequenceAnimationMode;
/// Their color.
@property (retain, nonatomic) NSColor * _Nonnull particleColor;
/// How much that differs from one particle to another.
@property (nonatomic) SCNVector4 particleColorVariation;
/// How big they are.
@property (nonatomic) CGFloat particleSize;
/// How much that differs from one particle to another.
@property (nonatomic) CGFloat particleSizeVariation;
/// How bright they are.
@property (nonatomic) CGFloat particleIntensity API_AVAILABLE(ios(11.0), macos(10.13), tvos(11.0), watchos(4.0));
/// How much that differs from one particle to another.
@property (nonatomic) CGFloat particleIntensityVariation API_AVAILABLE(ios(11.0), macos(10.13), tvos(11.0), watchos(4.0));
/// How its color goes over what is behind.
@property (nonatomic) SCNParticleBlendMode blendMode;
/// Whether they are drawn in black first.
@property (getter=isBlackPassEnabled, nonatomic) BOOL blackPassEnabled;
/// Which way they face.
@property (nonatomic) SCNParticleOrientationMode orientationMode;
/// The order they are drawn in.
@property (nonatomic) SCNParticleSortingMode sortingMode;
/// Whether lights shine on them.
@property (getter=isLightingEnabled, nonatomic) BOOL lightingEnabled;
/// Whether the scene's gravity pulls them.
@property (nonatomic) BOOL affectedByGravity;
/// Whether force fields move them.
@property (nonatomic) BOOL affectedByPhysicsFields;
/// Whether they end when they hit something.
@property (nonatomic) BOOL particleDiesOnCollision;
/// The nodes they hit.
@property (copy, nonatomic, nullable) NSArray<SCNNode *> *colliderNodes;
/// How heavy they are.
@property (nonatomic) CGFloat particleMass;
/// How much that differs from one particle to another.
@property (nonatomic) CGFloat particleMassVariation;
/// How much of their speed is left when they hit something.
@property (nonatomic) CGFloat particleBounce;
/// How much that differs from one particle to another.
@property (nonatomic) CGFloat particleBounceVariation;
/// How much they rub on what they hit.
@property (nonatomic) CGFloat particleFriction;
/// How much that differs from one particle to another.
@property (nonatomic) CGFloat particleFrictionVariation;
/// Their electric charge.
@property (nonatomic) CGFloat particleCharge;
/// How much that differs from one particle to another.
@property (nonatomic) CGFloat particleChargeVariation;
/// How much of their speed they lose in a second.
@property (nonatomic) CGFloat dampingFactor;
/// How fast their time goes; 1 is as usual.
@property (nonatomic) CGFloat speedFactor;
/// How much longer they get by their speed.
@property (nonatomic) CGFloat stretchFactor;
/// How much more reflective it is seen from the side.
@property (nonatomic) CGFloat fresnelExponent;
/// Whether what is drawn later behind it is hidden.
@property (nonatomic) BOOL writesToDepthBuffer API_AVAILABLE(ios(15.0), macos(12.0), tvos(15.0), watchos(8.0));
/// The controllers of their properties, by property.
@property (copy, nonatomic, nullable) NSDictionary<SCNParticleProperty,SCNParticlePropertyController *> *propertyControllers;
/// Starts again without any particles.
- (void)reset;
/// Keeps a block for when something happens to particles. It isn't run here.
- (void)handleEvent:(SCNParticleEvent)event forProperties:(nonnull NSArray<SCNParticleProperty> *)properties withBlock:(nonnull SCNParticleEventBlock)block;
/// Keeps a block for a stage of each step. It isn't run here.
- (void)addModifierForProperties:(nonnull NSArray<SCNParticleProperty> *)properties atStage:(SCNParticleModifierStage)stage withBlock:(nonnull SCNParticleModifierBlock)block;
/// Lets go of the blocks for a stage.
- (void)removeModifiersOfStage:(SCNParticleModifierStage)stage;
/// Lets go of the blocks for all stages.
- (void)removeAllModifiers;
@end

/// Particles from a node.
@interface SCNNode(SCNParticleSystemSupport)
/// Adds a particle system that goes with the node.
- (void)addParticleSystem:(nonnull SCNParticleSystem *)system API_AVAILABLE(macos(10.10));
/// Takes all particle systems away.
- (void)removeAllParticleSystems API_AVAILABLE(macos(10.10));
/// Takes a particle system away.
- (void)removeParticleSystem:(nonnull SCNParticleSystem *)system API_AVAILABLE(macos(10.10));
/// The particle systems here.
@property (readonly, nullable) NSArray<SCNParticleSystem *> *particleSystems API_AVAILABLE(macos(10.10));
@end

/// Particles without a node.
@interface SCNScene(SCNParticleSystemSupport)
/// Adds a particle system at a place in the world.
- (void)addParticleSystem:(nonnull SCNParticleSystem *)system withTransform:(SCNMatrix4)transform API_AVAILABLE(macos(10.10));
/// Takes all particle systems away.
- (void)removeAllParticleSystems API_AVAILABLE(macos(10.10));
/// Takes a particle system away.
- (void)removeParticleSystem:(nonnull SCNParticleSystem *)system API_AVAILABLE(macos(10.10));
/// The particle systems here.
@property (readonly, nullable) NSArray<SCNParticleSystem *> *particleSystems API_AVAILABLE(macos(10.10));
@end

#ifdef __cplusplus
}
#endif
