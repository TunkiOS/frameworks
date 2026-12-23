// What scripts can use of the framework.
#import "Internal.h"
#import <JavaScriptCore/JavaScriptCore.h>
#import <ModelIO/ModelIO.h>
#import <SceneKit/ModelIO.h>
#pragma clang diagnostic ignored "-Wdeprecated-declarations"
#pragma clang diagnostic ignored "-Wproperty-attribute-mismatch"

NS_ASSUME_NONNULL_BEGIN
@protocol SCNLayerScripting <JSExport>

@end

@protocol SCNMaterialPropertyScripting <JSExport>
+ (nonnull instancetype)materialPropertyWithContents:(nonnull id)contents;
- (void)addAnimation:(nonnull id<SCNAnimation>)animation forKey:(nullable NSString *)key;
- (void)removeAllAnimations;
- (nullable CAAnimation *)animationForKey:(nonnull NSString *)key;
@property (readonly) NSArray<NSString *> * _Nonnull animationKeys;
- (void)removeAnimationForKey:(nonnull NSString *)key;
- (void)pauseAnimationForKey:(nonnull NSString *)key;
- (void)resumeAnimationForKey:(nonnull NSString *)key;
@property (retain, nonatomic, nullable) id contents;
@property (nonatomic) CGFloat intensity;
@property (nonatomic) SCNFilterMode minificationFilter;
@property (nonatomic) SCNFilterMode magnificationFilter;
@property (nonatomic) SCNFilterMode mipFilter;
@property (nonatomic) SCNMatrix4 contentsTransform;
@property (nonatomic) SCNWrapMode wrapS;
@property (nonatomic) SCNWrapMode wrapT;
@property (retain, nonatomic, nullable) id borderColor;
@property (nonatomic) NSInteger mappingChannel;
@property (nonatomic) SCNColorMask textureComponents;
@property (nonatomic) CGFloat maxAnisotropy;
- (nullable id)valueForKey:(NSString *)key;
- (nullable id)valueForKeyPath:(NSString *)path;
- (void)setValue:(nullable id)value forKey:(NSString *)key;
- (void)setValue:(nullable id)value forKeyPath:(NSString *)path;
@end

@protocol SCNTransactionScripting <JSExport>
+ (void)unlock;
+ (void)lock;
+ (void)flush;
@property (nonatomic, class) CFTimeInterval animationDuration;
+ (void)begin;
+ (void)commit;
@property (copy, nonatomic, class, nullable) CAMediaTimingFunction *animationTimingFunction;
@property (nonatomic, class) BOOL disableActions;
@end

@protocol SCNViewScripting <JSExport>
- (void)play:(nullable id)sender;
- (nonnull NSImage *)snapshot;
- (void)pause:(nullable id)sender;
- (void)stop:(nullable id)sender;
@property (retain, nonatomic, nullable) SCNScene *scene;
@property (assign, nonatomic) BOOL rendersContinuously;
@property (copy, nonatomic) NSColor * _Nonnull backgroundColor;
@property (nonatomic) BOOL allowsCameraControl;
@property (readonly, nonatomic) id<SCNCameraControlConfiguration> _Nonnull cameraControlConfiguration;
@property (readonly, nonatomic, nonnull) SCNCameraController *defaultCameraController;
@property (nonatomic) NSInteger preferredFramesPerSecond;
@property (nonatomic) SCNAntialiasingMode antialiasingMode;
@property (nonatomic) NSTimeInterval currentTime;
@property (nonatomic, weak, nullable) id<SCNSceneRendererDelegate> delegate;
@property (getter=isPlaying) BOOL playing;
@property (nonatomic) BOOL loops;
@property (retain, nonatomic, nullable) SCNNode *pointOfView;
@property (nonatomic) BOOL showsStatistics;
@end

@protocol SCNNodeScripting <JSExport>
+ (nonnull instancetype)node;
+ (nonnull SCNNode *)nodeWithGeometry:(nullable SCNGeometry *)geometry;
@property (readonly, nonatomic, class) SCNVector3 localUp;
@property (readonly, nonatomic, class) SCNVector3 localFront;
@property (readonly, nonatomic, class) SCNVector3 localRight;
+ (nonnull instancetype)nodeWithMDLObject:(nonnull MDLObject *)mdlObject;
- (void)removeAllActions;
@property (readonly, nonatomic) BOOL hasActions;
- (nullable SCNAction *)actionForKey:(nonnull NSString *)key;
- (void)addAnimation:(nonnull id<SCNAnimation>)animation forKey:(nullable NSString *)key;
- (nonnull instancetype)clone;
- (void)removeAllAnimations;
- (nullable CAAnimation *)animationForKey:(nonnull NSString *)key;
@property (readonly) NSArray<NSString *> * _Nonnull animationKeys;
- (void)removeAnimationForKey:(nonnull NSString *)key;
- (void)addChildNode:(nonnull SCNNode *)child;
- (void)insertChildNode:(nonnull SCNNode *)child atIndex:(NSUInteger)index;
- (void)removeFromParentNode;
- (void)setWorldTransform:(SCNMatrix4)worldTransform;
- (nullable SCNNode *)childNodeWithName:(nonnull NSString *)name recursively:(BOOL)recursively;
- (void)pauseAnimationForKey:(nonnull NSString *)key;
- (void)replaceChildNode:(nonnull SCNNode *)oldChild with:(nonnull SCNNode *)newChild;
- (void)resumeAnimationForKey:(nonnull NSString *)key;
- (void)addAudioPlayer:(nonnull SCNAudioPlayer *)player;
- (void)lookAt:(SCNVector3)worldTarget;
- (void)addParticleSystem:(nonnull SCNParticleSystem *)system;
- (SCNVector3)convertPosition:(SCNVector3)position fromNode:(nullable SCNNode *)node;
- (SCNVector3)convertPosition:(SCNVector3)position toNode:(nullable SCNNode *)node;
- (SCNMatrix4)convertTransform:(SCNMatrix4)transform fromNode:(nullable SCNNode *)node;
- (SCNMatrix4)convertTransform:(SCNMatrix4)transform toNode:(nullable SCNNode *)node;
- (SCNVector3)convertVector:(SCNVector3)vector fromNode:(nullable SCNNode *)node;
- (SCNVector3)convertVector:(SCNVector3)vector toNode:(nullable SCNNode *)node;
- (nonnull instancetype)flattenedClone;
- (nonnull NSArray<SCNHitTestResult *> *)hitTestWithSegmentFromPoint:(SCNVector3)pointA toPoint:(SCNVector3)pointB options:(nullable NSDictionary<NSString *,id> *)options;
- (void)localRotateBy:(SCNQuaternion)rotation;
- (void)localTranslateBy:(SCNVector3)translation;
- (void)lookAt:(SCNVector3)worldTarget up:(SCNVector3)worldUp localFront:(SCNVector3)localFront;
- (void)removeActionForKey:(nonnull NSString *)key;
- (void)removeAllAudioPlayers;
- (void)removeAllParticleSystems;
- (void)removeAudioPlayer:(nonnull SCNAudioPlayer *)player;
- (void)removeParticleSystem:(nonnull SCNParticleSystem *)system;
- (void)rotateBy:(SCNQuaternion)worldRotation aroundTarget:(SCNVector3)worldTarget;
- (void)runAction:(nonnull SCNAction *)action;
- (void)runAction:(nonnull SCNAction *)action forKey:(nullable NSString *)key;
@property (readonly, nonatomic) NSArray<SCNAudioPlayer *> * _Nonnull audioPlayers;
@property (copy, nonatomic, nullable) NSString *name;
@property (retain, nonatomic, nullable) SCNLight *light;
@property (retain, nonatomic, nullable) SCNCamera *camera;
@property (retain, nonatomic, nullable) SCNGeometry *geometry;
@property (retain, nonatomic, nullable) SCNSkinner *skinner;
@property (retain, nonatomic, nullable) SCNMorpher *morpher;
@property (nonatomic) SCNMatrix4 transform;
@property (nonatomic) SCNVector3 position;
@property (nonatomic) SCNVector4 rotation;
@property (nonatomic) SCNQuaternion orientation;
@property (nonatomic) SCNQuaternion worldOrientation;
@property (nonatomic) SCNVector3 eulerAngles;
@property (nonatomic) SCNVector3 scale;
@property (nonatomic) SCNMatrix4 pivot;
@property (nonatomic) SCNVector3 worldPosition;
@property (readonly, nonatomic) SCNMatrix4 worldTransform;
@property (getter=isHidden, nonatomic) BOOL hidden;
@property (nonatomic) CGFloat opacity;
@property (nonatomic) NSInteger renderingOrder;
@property (nonatomic) BOOL castsShadow;
@property (nonatomic) SCNMovabilityHint movabilityHint;
@property (readonly, nonatomic, nullable) SCNNode *parentNode;
@property (readonly, nonatomic) NSArray<SCNNode *> * _Nonnull childNodes;
@property (retain, nonatomic, nullable) SCNPhysicsBody *physicsBody;
@property (retain, nonatomic, nullable) SCNPhysicsField *physicsField;
@property (copy, nullable) NSArray<SCNConstraint *> *constraints;
@property (copy, nonatomic, nullable) NSArray<CIFilter *> *filters;
@property (readonly, nonatomic) SCNNode * _Nonnull presentationNode;
@property (getter=isPaused, nonatomic) BOOL paused;
@property (assign, nonatomic, nullable) id<SCNNodeRendererDelegate> rendererDelegate;
@property (nonatomic) NSUInteger categoryBitMask;
@property (readonly, nonatomic) SCNVector3 worldUp;
@property (readonly, nonatomic) SCNVector3 worldRight;
@property (readonly, nonatomic) SCNVector3 worldFront;
@property (readonly, nullable) NSArray<SCNParticleSystem *> *particleSystems;
- (nullable id)valueForKey:(NSString *)key;
- (nullable id)valueForKeyPath:(NSString *)path;
- (void)setValue:(nullable id)value forKey:(NSString *)key;
- (void)setValue:(nullable id)value forKeyPath:(NSString *)path;
- (id)copy;
@end

@protocol SCNGeometryScripting <JSExport>
+ (nonnull instancetype)geometry;
+ (nonnull instancetype)geometryWithSources:(nonnull NSArray<SCNGeometrySource *> *)sources elements:(nullable NSArray<SCNGeometryElement *> *)elements;
+ (nonnull instancetype)geometryWithMDLMesh:(nonnull MDLMesh *)mdlMesh;
+ (nonnull instancetype)geometryWithSources:(nonnull NSArray<SCNGeometrySource *> *)sources elements:(nullable NSArray<SCNGeometryElement *> *)elements sourceChannels:(nullable NSArray<NSNumber *> *)sourceChannels;
- (void)addAnimation:(nonnull id<SCNAnimation>)animation forKey:(nullable NSString *)key;
- (void)removeAllAnimations;
- (nullable CAAnimation *)animationForKey:(nonnull NSString *)key;
@property (readonly) NSArray<NSString *> * _Nonnull animationKeys;
- (void)removeAnimationForKey:(nonnull NSString *)key;
- (nonnull SCNGeometryElement *)geometryElementAtIndex:(NSInteger)elementIndex;
- (nonnull NSArray<SCNGeometrySource *> *)geometrySourcesForSemantic:(nonnull SCNGeometrySourceSemantic)semantic;
- (void)insertMaterial:(nonnull SCNMaterial *)material atIndex:(NSUInteger)index;
- (nullable SCNMaterial *)materialWithName:(nonnull NSString *)name;
- (void)pauseAnimationForKey:(nonnull NSString *)key;
- (void)removeMaterialAtIndex:(NSUInteger)index;
- (void)replaceMaterialAtIndex:(NSUInteger)index withMaterial:(nonnull SCNMaterial *)material;
- (void)resumeAnimationForKey:(nonnull NSString *)key;
@property (copy, nonatomic, nullable) NSString *name;
@property (copy, nonatomic) NSArray<SCNMaterial *> * _Nonnull materials;
@property (retain, nonatomic, nullable) SCNMaterial *firstMaterial;
@property (readonly, nonatomic) NSArray<SCNGeometrySource *> *geometrySources;
@property (readonly, nonatomic, nullable) NSArray<NSNumber *> *geometrySourceChannels;
@property (readonly, nonatomic) NSArray<SCNGeometryElement *> *geometryElements;
@property (readonly, nonatomic) NSInteger geometryElementCount;
@property (copy, nonatomic, nullable) NSArray<SCNLevelOfDetail *> *levelsOfDetail;
@property (retain, nonatomic, nullable) SCNGeometryTessellator *tessellator;
@property (nonatomic) NSUInteger subdivisionLevel;
@property (retain, nonatomic, nullable) SCNGeometryElement *edgeCreasesElement;
@property (retain, nonatomic, nullable) SCNGeometrySource *edgeCreasesSource;
- (nullable id)valueForKey:(NSString *)key;
- (nullable id)valueForKeyPath:(NSString *)path;
- (void)setValue:(nullable id)value forKey:(NSString *)key;
- (void)setValue:(nullable id)value forKeyPath:(NSString *)path;
- (id)copy;
@end

@protocol SCNPhysicsWorldScripting <JSExport>
- (void)removeBehavior:(nonnull SCNPhysicsBehavior *)behavior;
- (void)addBehavior:(nonnull SCNPhysicsBehavior *)behavior;
- (nonnull NSArray<SCNPhysicsContact *> *)contactTestBetweenBody:(nonnull SCNPhysicsBody *)bodyA andBody:(nonnull SCNPhysicsBody *)bodyB options:(nullable NSDictionary<SCNPhysicsTestOption,id> *)options;
- (nonnull NSArray<SCNPhysicsContact *> *)contactTestWithBody:(nonnull SCNPhysicsBody *)body options:(nullable NSDictionary<SCNPhysicsTestOption,id> *)options;
- (nonnull NSArray<SCNPhysicsContact *> *)convexSweepTestWithShape:(nonnull SCNPhysicsShape *)shape fromTransform:(SCNMatrix4)from toTransform:(SCNMatrix4)to options:(nullable NSDictionary<SCNPhysicsTestOption,id> *)options;
- (nonnull NSArray<SCNHitTestResult *> *)rayTestWithSegmentFromPoint:(SCNVector3)origin toPoint:(SCNVector3)dest options:(nullable NSDictionary<SCNPhysicsTestOption,id> *)options;
- (void)removeAllBehaviors;
- (void)updateCollisionPairs;
@property (nonatomic) SCNVector3 gravity;
@property (nonatomic) CGFloat speed;
@property (nonatomic) NSTimeInterval timeStep;
@property (atomic, weak, nullable) id<SCNPhysicsContactDelegate> contactDelegate;
@property (readonly, nonatomic) NSArray<SCNPhysicsBehavior *> * _Nonnull allBehaviors;
@end

@protocol SCNPhysicsBodyScripting <JSExport>
+ (nonnull instancetype)bodyWithType:(SCNPhysicsBodyType)type shape:(nullable SCNPhysicsShape *)shape;
+ (nonnull instancetype)dynamicBody;
+ (nonnull instancetype)kinematicBody;
+ (nonnull instancetype)staticBody;
- (void)applyForce:(SCNVector3)direction atPosition:(SCNVector3)position impulse:(BOOL)impulse;
- (void)applyForce:(SCNVector3)direction impulse:(BOOL)impulse;
- (void)applyTorque:(SCNVector4)torque impulse:(BOOL)impulse;
- (void)clearAllForces;
- (void)resetTransform;
@property (nonatomic) SCNPhysicsBodyType type;
@property (nonatomic) CGFloat mass;
@property (nonatomic) SCNVector3 momentOfInertia;
@property (nonatomic) BOOL usesDefaultMomentOfInertia;
@property (nonatomic) CGFloat charge;
@property (nonatomic) CGFloat friction;
@property (nonatomic) CGFloat restitution;
@property (nonatomic) CGFloat rollingFriction;
@property (retain, nonatomic, nullable) SCNPhysicsShape *physicsShape;
@property (readonly, nonatomic) BOOL isResting;
@property (nonatomic) BOOL allowsResting;
@property (nonatomic) SCNVector3 velocity;
@property (nonatomic) SCNVector4 angularVelocity;
@property (nonatomic) CGFloat damping;
@property (nonatomic) CGFloat angularDamping;
@property (nonatomic) SCNVector3 velocityFactor;
@property (nonatomic) SCNVector3 angularVelocityFactor;
@property (nonatomic) NSUInteger categoryBitMask;
@property (nonatomic) NSUInteger collisionBitMask;
@property (nonatomic) NSUInteger contactTestBitMask;
@property (getter=isAffectedByGravity, nonatomic) BOOL affectedByGravity;
- (id)copy;
@end

@protocol SCNConstraintScripting <JSExport>
- (void)addAnimation:(nonnull id<SCNAnimation>)animation forKey:(nullable NSString *)key;
- (void)removeAllAnimations;
- (nullable CAAnimation *)animationForKey:(nonnull NSString *)key;
@property (readonly) NSArray<NSString *> * _Nonnull animationKeys;
- (void)removeAnimationForKey:(nonnull NSString *)key;
- (void)pauseAnimationForKey:(nonnull NSString *)key;
- (void)resumeAnimationForKey:(nonnull NSString *)key;
@property (getter=isEnabled, nonatomic) BOOL enabled;
@property (nonatomic) CGFloat influenceFactor;
@property (getter=isIncremental, nonatomic) BOOL incremental;
- (nullable id)valueForKey:(NSString *)key;
- (nullable id)valueForKeyPath:(NSString *)path;
- (void)setValue:(nullable id)value forKey:(NSString *)key;
- (void)setValue:(nullable id)value forKeyPath:(NSString *)path;
- (id)copy;
@end

@protocol SCNTransformConstraintScripting <JSExport>

@end

@protocol SCNLookAtConstraintScripting <JSExport>
+ (nonnull instancetype)lookAtConstraintWithTarget:(nullable SCNNode *)target;
@property (retain, nonatomic, nullable) SCNNode *target;
@property (assign, nonatomic) SCNVector3 targetOffset;
@property (assign, nonatomic) SCNVector3 localFront;
@property (nonatomic) BOOL gimbalLockEnabled;
@end

@protocol SCNLightScripting <JSExport>
+ (nonnull instancetype)light;
+ (nonnull instancetype)lightWithMDLLight:(nonnull MDLLight *)mdlLight;
- (nullable id)attributeForKey:(nonnull NSString *)key;
- (void)setAttribute:(nullable id)attribute forKey:(nonnull NSString *)key;
- (void)addAnimation:(nonnull id<SCNAnimation>)animation forKey:(nullable NSString *)key;
- (void)removeAllAnimations;
- (nullable CAAnimation *)animationForKey:(nonnull NSString *)key;
@property (readonly) NSArray<NSString *> * _Nonnull animationKeys;
- (void)removeAnimationForKey:(nonnull NSString *)key;
- (void)pauseAnimationForKey:(nonnull NSString *)key;
- (void)resumeAnimationForKey:(nonnull NSString *)key;
@property (copy, nonatomic) SCNLightType _Nonnull type;
@property (retain, nonatomic) id _Nonnull color;
@property (nonatomic) CGFloat temperature;
@property (nonatomic) CGFloat intensity;
@property (copy, nonatomic, nullable) NSString *name;
@property (nonatomic) BOOL castsShadow;
@property (retain, nonatomic) id _Nonnull shadowColor;
@property (nonatomic) CGFloat shadowRadius;
@property (nonatomic) CGSize shadowMapSize;
@property (nonatomic) NSUInteger shadowSampleCount;
@property (nonatomic) SCNShadowMode shadowMode;
@property (nonatomic) CGFloat shadowBias;
@property (nonatomic) BOOL automaticallyAdjustsShadowProjection;
@property (nonatomic) CGFloat maximumShadowDistance;
@property (nonatomic) BOOL forcesBackFaceCasters;
@property (nonatomic) BOOL sampleDistributedShadowMaps;
@property (nonatomic) NSUInteger shadowCascadeCount;
@property (nonatomic) CGFloat shadowCascadeSplittingFactor;
@property (nonatomic) CGFloat orthographicScale;
@property (nonatomic) CGFloat zNear;
@property (nonatomic) CGFloat zFar;
@property (nonatomic) CGFloat attenuationStartDistance;
@property (nonatomic) CGFloat attenuationEndDistance;
@property (nonatomic) CGFloat attenuationFalloffExponent;
@property (nonatomic) CGFloat spotInnerAngle;
@property (nonatomic) CGFloat spotOuterAngle;
@property (readonly, nonatomic, nullable) SCNMaterialProperty *gobo;
@property (retain, nonatomic, nullable) NSURL *IESProfileURL;
@property (nonatomic) NSUInteger categoryBitMask;
- (nullable id)valueForKey:(NSString *)key;
- (nullable id)valueForKeyPath:(NSString *)path;
- (void)setValue:(nullable id)value forKey:(NSString *)key;
- (void)setValue:(nullable id)value forKeyPath:(NSString *)path;
- (id)copy;
@end

@protocol SCNCylinderScripting <JSExport>
+ (nonnull instancetype)cylinderWithRadius:(CGFloat)radius height:(CGFloat)height;
@property (nonatomic) CGFloat radius;
@property (nonatomic) CGFloat height;
@property (nonatomic) NSInteger radialSegmentCount;
@property (nonatomic) NSInteger heightSegmentCount;
@end

@protocol SCNGeometryElementScripting <JSExport>
+ (nonnull instancetype)geometryElementWithData:(nullable NSData *)data primitiveType:(SCNGeometryPrimitiveType)primitiveType primitiveCount:(NSInteger)primitiveCount bytesPerIndex:(NSInteger)bytesPerIndex;
+ (nonnull instancetype)geometryElementWithData:(nullable NSData *)data primitiveType:(SCNGeometryPrimitiveType)primitiveType primitiveCount:(NSInteger)primitiveCount indicesChannelCount:(NSInteger)indicesChannelCount interleavedIndicesChannels:(BOOL)interleavedIndicesChannels bytesPerIndex:(NSInteger)bytesPerIndex;
+ (nonnull instancetype)geometryElementWithMDLSubmesh:(nonnull MDLSubmesh *)mdlSubMesh;
@property (readonly, nonatomic) NSData * _Nonnull data;
@property (readonly, nonatomic) SCNGeometryPrimitiveType primitiveType;
@property (readonly, nonatomic) NSInteger primitiveCount;
@property (nonatomic) NSRange primitiveRange;
@property (readonly, nonatomic) NSInteger indicesChannelCount;
@property (readonly, getter=hasInterleavedIndicesChannels, nonatomic) BOOL interleavedIndicesChannels;
@property (readonly, nonatomic) NSInteger bytesPerIndex;
@property (nonatomic) CGFloat pointSize;
@property (nonatomic) CGFloat minimumPointScreenSpaceRadius;
@property (nonatomic) CGFloat maximumPointScreenSpaceRadius;
@end

@protocol SCNIKConstraintScripting <JSExport>
+ (nonnull instancetype)inverseKinematicsConstraintWithChainRootNode:(nonnull SCNNode *)chainRootNode;
- (CGFloat)maxAllowedRotationAngleForJoint:(nonnull SCNNode *)node;
- (void)setMaxAllowedRotationAngle:(CGFloat)angle forJoint:(nonnull SCNNode *)node;
@property (readonly, nonatomic) SCNNode * _Nonnull chainRootNode;
@property (nonatomic) SCNVector3 targetPosition;
@end

@protocol SCNRendererScripting <JSExport>
+ (nonnull instancetype)rendererWithDevice:(nullable id<MTLDevice>)device options:(nullable NSDictionary *)options;
- (void)render;
- (void)renderAtTime:(CFTimeInterval)time;
- (void)renderAtTime:(CFTimeInterval)time viewport:(CGRect)viewport commandBuffer:(nonnull id<MTLCommandBuffer>)commandBuffer passDescriptor:(nonnull MTLRenderPassDescriptor *)renderPassDescriptor;
- (void)renderWithViewport:(CGRect)viewport commandBuffer:(nonnull id<MTLCommandBuffer>)commandBuffer passDescriptor:(nonnull MTLRenderPassDescriptor *)renderPassDescriptor;
- (nonnull NSImage *)snapshotAtTime:(CFTimeInterval)time withSize:(CGSize)size antialiasingMode:(SCNAntialiasingMode)antialiasingMode;
- (void)updateAtTime:(CFTimeInterval)time;
- (void)updateProbes:(nonnull NSArray<SCNNode *> *)lightProbes atTime:(CFTimeInterval)time;
@property (retain, nonatomic, nullable) SCNScene *scene;
@property (readonly, nonatomic) CFTimeInterval nextFrameTime;
@property (nonatomic) NSTimeInterval currentTime;
@property (getter=isJitteringEnabled, nonatomic) BOOL jitteringEnabled;
@property (getter=isTemporalAntialiasingEnabled, nonatomic) BOOL temporalAntialiasingEnabled;
@property (getter=isPlaying) BOOL playing;
@property (nonatomic) BOOL loops;
@property (retain, nonatomic, nullable) SCNNode *pointOfView;
@property (nonatomic, weak, nullable) id<SCNSceneRendererDelegate> delegate;
@end

@protocol SCNTubeScripting <JSExport>
+ (nonnull instancetype)tubeWithInnerRadius:(CGFloat)innerRadius outerRadius:(CGFloat)outerRadius height:(CGFloat)height;
@property (nonatomic) CGFloat innerRadius;
@property (nonatomic) CGFloat outerRadius;
@property (nonatomic) CGFloat height;
@property (nonatomic) NSInteger radialSegmentCount;
@property (nonatomic) NSInteger heightSegmentCount;
@end

@protocol SCNParticleSystemScripting <JSExport>
+ (nonnull instancetype)particleSystem;
+ (nullable instancetype)particleSystemNamed:(nonnull NSString *)name inDirectory:(nullable NSString *)directory;
- (void)reset;
- (void)addAnimation:(nonnull id<SCNAnimation>)animation forKey:(nullable NSString *)key;
- (void)removeAllAnimations;
- (nullable CAAnimation *)animationForKey:(nonnull NSString *)key;
@property (readonly) NSArray<NSString *> * _Nonnull animationKeys;
- (void)removeAnimationForKey:(nonnull NSString *)key;
- (void)pauseAnimationForKey:(nonnull NSString *)key;
- (void)resumeAnimationForKey:(nonnull NSString *)key;
- (void)removeAllModifiers;
- (void)removeModifiersOfStage:(SCNParticleModifierStage)stage;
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
@property (nonatomic) SCNVector3 orientationDirection;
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
@property (nonatomic) CGFloat particleIntensity;
@property (nonatomic) CGFloat particleIntensityVariation;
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
@property (copy, nonatomic, nullable) NSDictionary<SCNParticleProperty,SCNParticlePropertyController *> *propertyControllers;
- (id)copy;
@end

@protocol SCNMorpherScripting <JSExport>
- (void)addAnimation:(nonnull id<SCNAnimation>)animation forKey:(nullable NSString *)key;
- (void)removeAllAnimations;
- (nullable CAAnimation *)animationForKey:(nonnull NSString *)key;
@property (readonly) NSArray<NSString *> * _Nonnull animationKeys;
- (void)removeAnimationForKey:(nonnull NSString *)key;
- (void)pauseAnimationForKey:(nonnull NSString *)key;
- (void)resumeAnimationForKey:(nonnull NSString *)key;
- (void)setWeight:(CGFloat)weight forTargetAtIndex:(NSUInteger)targetIndex;
- (CGFloat)weightForTargetAtIndex:(NSUInteger)targetIndex;
@property (copy, nonatomic) NSArray<SCNGeometry *> * _Nonnull targets;
@property (nonatomic) SCNMorpherCalculationMode calculationMode;
@property (retain, nonatomic) NSArray<NSNumber *> * _Nonnull weights;
@property BOOL unifiesNormals;
- (nullable id)valueForKey:(NSString *)key;
- (nullable id)valueForKeyPath:(NSString *)path;
- (void)setValue:(nullable id)value forKey:(NSString *)key;
- (void)setValue:(nullable id)value forKeyPath:(NSString *)path;
- (id)copy;
@end

@protocol SCNBoxScripting <JSExport>
+ (nonnull instancetype)boxWithWidth:(CGFloat)width height:(CGFloat)height length:(CGFloat)length chamferRadius:(CGFloat)chamferRadius;
@property (nonatomic) CGFloat width;
@property (nonatomic) CGFloat height;
@property (nonatomic) CGFloat length;
@property (nonatomic) CGFloat chamferRadius;
@property (nonatomic) NSInteger widthSegmentCount;
@property (nonatomic) NSInteger heightSegmentCount;
@property (nonatomic) NSInteger lengthSegmentCount;
@property (nonatomic) NSInteger chamferSegmentCount;
@end

@protocol SCNCameraScripting <JSExport>
+ (nonnull instancetype)camera;
+ (nonnull instancetype)cameraWithMDLCamera:(nonnull MDLCamera *)mdlCamera;
- (void)addAnimation:(nonnull id<SCNAnimation>)animation forKey:(nullable NSString *)key;
- (void)removeAllAnimations;
- (nullable CAAnimation *)animationForKey:(nonnull NSString *)key;
@property (readonly) NSArray<NSString *> * _Nonnull animationKeys;
- (void)removeAnimationForKey:(nonnull NSString *)key;
- (void)pauseAnimationForKey:(nonnull NSString *)key;
- (void)resumeAnimationForKey:(nonnull NSString *)key;
@property (copy, nonatomic, nullable) NSString *name;
@property (nonatomic) CGFloat fieldOfView;
@property (nonatomic) SCNCameraProjectionDirection projectionDirection;
@property (nonatomic) CGFloat focalLength;
@property (nonatomic) CGFloat sensorHeight;
@property (nonatomic) double zNear;
@property (nonatomic) double zFar;
@property (nonatomic) BOOL automaticallyAdjustsZRange;
@property (nonatomic) BOOL usesOrthographicProjection;
@property (nonatomic) double orthographicScale;
@property (nonatomic) SCNMatrix4 projectionTransform;
@property (nonatomic) CGFloat focusDistance;
@property (nonatomic) CGFloat focalBlurRadius;
@property (nonatomic) BOOL wantsDepthOfField;
@property (nonatomic) NSInteger focalBlurSampleCount;
@property (nonatomic) CGFloat fStop;
@property (nonatomic) NSInteger apertureBladeCount;
@property (nonatomic) CGFloat motionBlurIntensity;
@property (nonatomic) CGFloat screenSpaceAmbientOcclusionIntensity;
@property (nonatomic) CGFloat screenSpaceAmbientOcclusionRadius;
@property (nonatomic) CGFloat screenSpaceAmbientOcclusionBias;
@property (nonatomic) CGFloat screenSpaceAmbientOcclusionDepthThreshold;
@property (nonatomic) CGFloat screenSpaceAmbientOcclusionNormalThreshold;
@property (nonatomic) BOOL wantsHDR;
@property (nonatomic) CGFloat exposureOffset;
@property (nonatomic) CGFloat averageGray;
@property (nonatomic) CGFloat whitePoint;
@property (nonatomic) BOOL wantsExposureAdaptation;
@property (nonatomic) CGFloat exposureAdaptationBrighteningSpeedFactor;
@property (nonatomic) CGFloat exposureAdaptationDarkeningSpeedFactor;
@property (nonatomic) CGFloat minimumExposure;
@property (nonatomic) CGFloat maximumExposure;
@property (nonatomic) CGFloat bloomThreshold;
@property (nonatomic) CGFloat bloomIterationSpread;
@property (nonatomic) CGFloat bloomIntensity;
@property (nonatomic) CGFloat bloomBlurRadius;
@property (nonatomic) CGFloat vignettingPower;
@property (nonatomic) CGFloat vignettingIntensity;
@property (nonatomic) CGFloat colorFringeStrength;
@property (nonatomic) CGFloat colorFringeIntensity;
@property (nonatomic) CGFloat saturation;
@property (nonatomic) CGFloat contrast;
@property (nonatomic) CGFloat grainIntensity;
@property (nonatomic) CGFloat grainScale;
@property (nonatomic) BOOL grainIsColored;
@property (nonatomic) CGFloat whiteBalanceTemperature;
@property (nonatomic) CGFloat whiteBalanceTint;
@property (readonly, nonatomic) SCNMaterialProperty * _Nonnull colorGrading;
@property (nonatomic) NSUInteger categoryBitMask;
@property (nonatomic) double xFov;
@property (nonatomic) double yFov;
@property (nonatomic) CGFloat aperture;
@property (nonatomic) CGFloat focalSize;
@property (nonatomic) CGFloat focalDistance;
- (nullable id)valueForKey:(NSString *)key;
- (nullable id)valueForKeyPath:(NSString *)path;
- (void)setValue:(nullable id)value forKey:(NSString *)key;
- (void)setValue:(nullable id)value forKeyPath:(NSString *)path;
- (id)copy;
@end

@protocol SCNLevelOfDetailScripting <JSExport>
+ (nonnull instancetype)levelOfDetailWithGeometry:(nullable SCNGeometry *)geometry screenSpaceRadius:(CGFloat)radius;
+ (nonnull instancetype)levelOfDetailWithGeometry:(nullable SCNGeometry *)geometry worldSpaceDistance:(CGFloat)distance;
@property (readonly, nullable) SCNGeometry *geometry;
@property (readonly) CGFloat screenSpaceRadius;
@property (readonly) CGFloat worldSpaceDistance;
- (nullable id)valueForKey:(NSString *)key;
- (nullable id)valueForKeyPath:(NSString *)path;
- (void)setValue:(nullable id)value forKey:(NSString *)key;
- (void)setValue:(nullable id)value forKeyPath:(NSString *)path;
- (id)copy;
@end

@protocol SCNMaterialScripting <JSExport>
+ (nonnull instancetype)material;
+ (nonnull instancetype)materialWithMDLMaterial:(nonnull MDLMaterial *)mdlMaterial;
- (void)addAnimation:(nonnull id<SCNAnimation>)animation forKey:(nullable NSString *)key;
- (void)removeAllAnimations;
- (nullable CAAnimation *)animationForKey:(nonnull NSString *)key;
@property (readonly) NSArray<NSString *> * _Nonnull animationKeys;
- (void)removeAnimationForKey:(nonnull NSString *)key;
- (void)pauseAnimationForKey:(nonnull NSString *)key;
- (void)resumeAnimationForKey:(nonnull NSString *)key;
@property (copy, nonatomic, nullable) NSString *name;
@property (readonly, nonatomic) SCNMaterialProperty * _Nonnull diffuse;
@property (readonly, nonatomic) SCNMaterialProperty * _Nonnull ambient;
@property (readonly, nonatomic) SCNMaterialProperty * _Nonnull specular;
@property (readonly, nonatomic) SCNMaterialProperty * _Nonnull emission;
@property (readonly, nonatomic) SCNMaterialProperty * _Nonnull transparent;
@property (readonly, nonatomic) SCNMaterialProperty * _Nonnull reflective;
@property (readonly, nonatomic) SCNMaterialProperty * _Nonnull multiply;
@property (readonly, nonatomic) SCNMaterialProperty * _Nonnull normal;
@property (readonly, nonatomic) SCNMaterialProperty * _Nonnull displacement;
@property (readonly, nonatomic) SCNMaterialProperty * _Nonnull clearCoat;
@property (readonly, nonatomic) SCNMaterialProperty * _Nonnull clearCoatRoughness;
@property (readonly, nonatomic) SCNMaterialProperty * _Nonnull clearCoatNormal;
@property (readonly, nonatomic) SCNMaterialProperty * _Nonnull ambientOcclusion;
@property (readonly, nonatomic) SCNMaterialProperty * _Nonnull selfIllumination;
@property (readonly, nonatomic) SCNMaterialProperty * _Nonnull metalness;
@property (readonly, nonatomic) SCNMaterialProperty * _Nonnull roughness;
@property (nonatomic) CGFloat shininess;
@property (nonatomic) CGFloat transparency;
@property (copy, nonatomic) SCNLightingModel _Nonnull lightingModelName;
@property (getter=isLitPerPixel, nonatomic) BOOL litPerPixel;
@property (getter=isDoubleSided, nonatomic) BOOL doubleSided;
@property (nonatomic) SCNFillMode fillMode;
@property (nonatomic) SCNCullMode cullMode;
@property (nonatomic) SCNTransparencyMode transparencyMode;
@property (nonatomic) BOOL locksAmbientWithDiffuse;
@property (nonatomic) BOOL writesToDepthBuffer;
@property (nonatomic) SCNColorMask colorBufferWriteMask;
@property (nonatomic) BOOL readsFromDepthBuffer;
@property (nonatomic) CGFloat fresnelExponent;
@property (nonatomic) SCNBlendMode blendMode;
@property (retain, nonatomic, nullable) SCNProgram *program;
- (nullable id)valueForKey:(NSString *)key;
- (nullable id)valueForKeyPath:(NSString *)path;
- (void)setValue:(nullable id)value forKey:(NSString *)key;
- (void)setValue:(nullable id)value forKeyPath:(NSString *)path;
- (id)copy;
@end

@protocol SCNProgramScripting <JSExport>
+ (nonnull instancetype)program;
- (nullable NSString *)semanticForSymbol:(nonnull NSString *)symbol;
- (void)setSemantic:(nullable NSString *)semantic forSymbol:(nonnull NSString *)symbol options:(nullable NSDictionary<NSString *,id> *)options;
@property (copy, nonatomic, nullable) NSString *vertexShader;
@property (copy, nonatomic, nullable) NSString *fragmentShader;
@property (copy, nonatomic, nullable) NSString *tessellationControlShader;
@property (copy, nonatomic, nullable) NSString *tessellationEvaluationShader;
@property (copy, nonatomic, nullable) NSString *geometryShader;
@property (copy, nonatomic, nullable) NSString *vertexFunctionName;
@property (copy, nonatomic, nullable) NSString *fragmentFunctionName;
@property (getter=isOpaque, nonatomic) BOOL opaque;
@property (assign, nonatomic, nullable) id<SCNProgramDelegate> delegate;
@property (retain, nonatomic, nullable) id<MTLLibrary> library;
- (id)copy;
@end

@protocol SCNParticlePropertyControllerScripting <JSExport>
+ (nonnull instancetype)controllerWithAnimation:(nonnull CAAnimation *)animation;
@property (retain, nonatomic) CAAnimation *animation;
@property (nonatomic) SCNParticleInputMode inputMode;
@property (nonatomic) CGFloat inputScale;
@property (nonatomic) CGFloat inputBias;
@property (nonatomic, weak, nullable) SCNNode *inputOrigin;
@property (copy, nonatomic, nullable) SCNParticleProperty inputProperty;
- (id)copy;
@end

@protocol SCNPlaneScripting <JSExport>
+ (nonnull instancetype)planeWithWidth:(CGFloat)width height:(CGFloat)height;
@property (nonatomic) CGFloat width;
@property (nonatomic) CGFloat height;
@property (nonatomic) NSInteger widthSegmentCount;
@property (nonatomic) NSInteger heightSegmentCount;
@property (nonatomic) CGFloat cornerRadius;
@property (nonatomic) NSInteger cornerSegmentCount;
@end

@protocol SCNConeScripting <JSExport>
+ (nonnull instancetype)coneWithTopRadius:(CGFloat)topRadius bottomRadius:(CGFloat)bottomRadius height:(CGFloat)height;
@property (nonatomic) CGFloat topRadius;
@property (nonatomic) CGFloat bottomRadius;
@property (nonatomic) CGFloat height;
@property (nonatomic) NSInteger radialSegmentCount;
@property (nonatomic) NSInteger heightSegmentCount;
@end

@protocol SCNPhysicsBehaviorScripting <JSExport>

@end

@protocol SCNPhysicsHingeJointScripting <JSExport>
+ (nonnull instancetype)jointWithBody:(nonnull SCNPhysicsBody *)body axis:(SCNVector3)axis anchor:(SCNVector3)anchor;
+ (nonnull instancetype)jointWithBodyA:(nonnull SCNPhysicsBody *)bodyA axisA:(SCNVector3)axisA anchorA:(SCNVector3)anchorA bodyB:(nonnull SCNPhysicsBody *)bodyB axisB:(SCNVector3)axisB anchorB:(SCNVector3)anchorB;
@property (readonly, nonatomic) SCNPhysicsBody * _Nonnull bodyA;
@property (nonatomic) SCNVector3 axisA;
@property (nonatomic) SCNVector3 anchorA;
@property (readonly, nonatomic, nullable) SCNPhysicsBody *bodyB;
@property (nonatomic) SCNVector3 axisB;
@property (nonatomic) SCNVector3 anchorB;
@end

@protocol SCNPhysicsFieldScripting <JSExport>
+ (nonnull SCNPhysicsField *)magneticField;
+ (nonnull SCNPhysicsField *)dragField;
+ (nonnull SCNPhysicsField *)electricField;
+ (nonnull SCNPhysicsField *)linearGravityField;
+ (nonnull SCNPhysicsField *)noiseFieldWithSmoothness:(CGFloat)smoothness animationSpeed:(CGFloat)speed;
+ (nonnull SCNPhysicsField *)radialGravityField;
+ (nonnull SCNPhysicsField *)springField;
+ (nonnull SCNPhysicsField *)turbulenceFieldWithSmoothness:(CGFloat)smoothness animationSpeed:(CGFloat)speed;
+ (nonnull SCNPhysicsField *)vortexField;
@property (nonatomic) CGFloat strength;
@property (nonatomic) CGFloat falloffExponent;
@property (nonatomic) CGFloat minimumDistance;
@property (getter=isActive, nonatomic) BOOL active;
@property (getter=isExclusive, nonatomic) BOOL exclusive;
@property (nonatomic) SCNVector3 halfExtent;
@property (nonatomic) BOOL usesEllipsoidalExtent;
@property (nonatomic) SCNPhysicsFieldScope scope;
@property (nonatomic) SCNVector3 offset;
@property (nonatomic) SCNVector3 direction;
@property (nonatomic) NSUInteger categoryBitMask;
- (id)copy;
@end

@protocol SCNGeometrySourceScripting <JSExport>
+ (nonnull instancetype)geometrySourceWithData:(nonnull NSData *)data semantic:(nonnull SCNGeometrySourceSemantic)semantic vectorCount:(NSInteger)vectorCount floatComponents:(BOOL)floatComponents componentsPerVector:(NSInteger)componentsPerVector bytesPerComponent:(NSInteger)bytesPerComponent dataOffset:(NSInteger)offset dataStride:(NSInteger)stride;
@property (readonly, nonatomic) NSData * _Nonnull data;
@property (readonly, nonatomic) SCNGeometrySourceSemantic _Nonnull semantic;
@property (readonly, nonatomic) NSInteger vectorCount;
@property (readonly, nonatomic) BOOL floatComponents;
@property (readonly, nonatomic) NSInteger componentsPerVector;
@property (readonly, nonatomic) NSInteger bytesPerComponent;
@property (readonly, nonatomic) NSInteger dataOffset;
@property (readonly, nonatomic) NSInteger dataStride;
@end

@protocol SCNTorusScripting <JSExport>
+ (nonnull instancetype)torusWithRingRadius:(CGFloat)ringRadius pipeRadius:(CGFloat)pipeRadius;
@property (nonatomic) CGFloat ringRadius;
@property (nonatomic) CGFloat pipeRadius;
@property (nonatomic) NSInteger ringSegmentCount;
@property (nonatomic) NSInteger pipeSegmentCount;
@end

@protocol SCNSceneScripting <JSExport>
+ (nonnull instancetype)scene;
+ (nullable instancetype)sceneNamed:(nonnull NSString *)name inDirectory:(nullable NSString *)directory options:(nullable NSDictionary<SCNSceneSourceLoadingOption,id> *)options;
+ (nullable instancetype)sceneNamed:(nonnull NSString *)name;
+ (nonnull instancetype)sceneWithMDLAsset:(nonnull MDLAsset *)mdlAsset;
- (nullable id)attributeForKey:(nonnull NSString *)key;
- (void)setAttribute:(nullable id)attribute forKey:(nonnull NSString *)key;
- (void)addParticleSystem:(nonnull SCNParticleSystem *)system withTransform:(SCNMatrix4)transform;
- (void)removeAllParticleSystems;
- (void)removeParticleSystem:(nonnull SCNParticleSystem *)system;
@property (readonly, nullable) NSArray<SCNParticleSystem *> *particleSystems;
@property (readonly, nonatomic) SCNNode * _Nonnull rootNode;
@property (readonly, nonatomic) SCNPhysicsWorld *physicsWorld;
@property (readonly, nonatomic) SCNMaterialProperty *background;
@property (readonly, nonatomic) SCNMaterialProperty * _Nonnull lightingEnvironment;
@property (nonatomic) CGFloat fogStartDistance;
@property (nonatomic) CGFloat fogEndDistance;
@property (nonatomic) CGFloat fogDensityExponent;
@property (retain, nonatomic) id fogColor;
@property (nonatomic) BOOL wantsScreenSpaceReflection;
@property (nonatomic) NSInteger screenSpaceReflectionSampleCount;
@property (nonatomic) CGFloat screenSpaceReflectionMaximumDistance;
@property (nonatomic) CGFloat screenSpaceReflectionStride;
@property (getter=isPaused, nonatomic) BOOL paused;
- (nullable id)valueForKey:(NSString *)key;
- (nullable id)valueForKeyPath:(NSString *)path;
- (void)setValue:(nullable id)value forKey:(NSString *)key;
- (void)setValue:(nullable id)value forKeyPath:(NSString *)path;
@end

@protocol SCNPhysicsShapeScripting <JSExport>
+ (nonnull instancetype)shapeWithGeometry:(nonnull SCNGeometry *)geometry options:(nullable NSDictionary<SCNPhysicsShapeOption,id> *)options;
+ (nonnull instancetype)shapeWithNode:(nonnull SCNNode *)node options:(nullable NSDictionary<SCNPhysicsShapeOption,id> *)options;
+ (nonnull instancetype)shapeWithShapes:(nonnull NSArray<SCNPhysicsShape *> *)shapes transforms:(nullable NSArray<NSValue *> *)transforms;
@property (readonly, nonatomic, nullable) NSDictionary<SCNPhysicsShapeOption,id> *options;
@property (readonly, nonatomic) id _Nonnull sourceObject;
@property (readonly, nonatomic, nullable) NSArray<NSValue *> *transforms;
- (id)copy;
@end

@protocol SCNCapsuleScripting <JSExport>
+ (nonnull instancetype)capsuleWithCapRadius:(CGFloat)capRadius height:(CGFloat)height;
@property (nonatomic) CGFloat capRadius;
@property (nonatomic) CGFloat height;
@property (nonatomic) NSInteger radialSegmentCount;
@property (nonatomic) NSInteger heightSegmentCount;
@property (nonatomic) NSInteger capSegmentCount;
@end

@protocol SCNFloorScripting <JSExport>
+ (nonnull instancetype)floor;
@property (nonatomic) CGFloat reflectivity;
@property (nonatomic) CGFloat reflectionFalloffStart;
@property (nonatomic) CGFloat reflectionFalloffEnd;
@property (nonatomic) NSUInteger reflectionCategoryBitMask;
@property (nonatomic) CGFloat width;
@property (nonatomic) CGFloat length;
@property (nonatomic) CGFloat reflectionResolutionScaleFactor;
@end

@protocol SCNShapeScripting <JSExport>
+ (nonnull instancetype)shapeWithPath:(nullable NSBezierPath *)path extrusionDepth:(CGFloat)extrusionDepth;
@property (copy, nonatomic, nullable) NSBezierPath *path;
@property (nonatomic) CGFloat extrusionDepth;
@property (nonatomic) SCNChamferMode chamferMode;
@property (nonatomic) CGFloat chamferRadius;
@property (copy, nonatomic, nullable) NSBezierPath *chamferProfile;
@end

@protocol SCNTextScripting <JSExport>
+ (nonnull instancetype)textWithString:(nullable id)string extrusionDepth:(CGFloat)extrusionDepth;
@property (nonatomic) CGFloat extrusionDepth;
@property (copy, nonatomic, nullable) id string;
@property (retain, nonatomic, null_resettable) NSFont *font;
@property (getter=isWrapped, nonatomic) BOOL wrapped;
@property (nonatomic) CGRect containerFrame;
@property (readonly, nonatomic) CGSize textSize;
@property (copy, nonatomic) NSString * _Nonnull truncationMode;
@property (copy, nonatomic) NSString * _Nonnull alignmentMode;
@property (nonatomic) CGFloat chamferRadius;
@property (nonatomic) NSInteger chamferSegmentCount;
@property (copy, nonatomic, nullable) NSBezierPath *chamferProfile;
@property (nonatomic) CGFloat flatness;
@end

@protocol SCNTechniqueScripting <JSExport>
+ (nullable SCNTechnique *)techniqueBySequencingTechniques:(nonnull NSArray<SCNTechnique *> *)techniques;
+ (nullable SCNTechnique *)techniqueWithDictionary:(nonnull NSDictionary<NSString *,id> *)dictionary;
- (void)setObject:(nullable id)obj forKeyedSubscript:(nonnull id<NSCopying>)key;
- (nullable id)objectForKeyedSubscript:(nonnull id)key;
- (void)addAnimation:(nonnull id<SCNAnimation>)animation forKey:(nullable NSString *)key;
- (void)removeAllAnimations;
- (nullable CAAnimation *)animationForKey:(nonnull NSString *)key;
@property (readonly) NSArray<NSString *> * _Nonnull animationKeys;
- (void)removeAnimationForKey:(nonnull NSString *)key;
- (void)pauseAnimationForKey:(nonnull NSString *)key;
- (void)resumeAnimationForKey:(nonnull NSString *)key;
@property (readonly) NSDictionary<NSString *,id> * _Nonnull dictionaryRepresentation;
- (id)copy;
@end

@protocol SCNPyramidScripting <JSExport>
+ (nonnull instancetype)pyramidWithWidth:(CGFloat)width height:(CGFloat)height length:(CGFloat)length;
@property (nonatomic) CGFloat width;
@property (nonatomic) CGFloat height;
@property (nonatomic) CGFloat length;
@property (nonatomic) NSInteger widthSegmentCount;
@property (nonatomic) NSInteger heightSegmentCount;
@property (nonatomic) NSInteger lengthSegmentCount;
@end

@protocol SCNSceneSourceScripting <JSExport>
+ (nullable instancetype)sceneSourceWithData:(nonnull NSData *)data options:(nullable NSDictionary<SCNSceneSourceLoadingOption,id> *)options;
+ (nullable instancetype)sceneSourceWithURL:(nonnull NSURL *)url options:(nullable NSDictionary<SCNSceneSourceLoadingOption,id> *)options;
- (nullable id)propertyForKey:(nonnull NSString *)key;
@property (readonly, nullable) NSURL *url;
@property (readonly, nullable) NSData *data;
@end

@protocol SCNSphereScripting <JSExport>
+ (nonnull instancetype)sphereWithRadius:(CGFloat)radius;
@property (nonatomic) CGFloat radius;
@property (getter=isGeodesic, nonatomic) BOOL geodesic;
@property (nonatomic) NSInteger segmentCount;
@end

@protocol SCNPhysicsBallSocketJointScripting <JSExport>
+ (nonnull instancetype)jointWithBody:(nonnull SCNPhysicsBody *)body anchor:(SCNVector3)anchor;
+ (nonnull instancetype)jointWithBodyA:(nonnull SCNPhysicsBody *)bodyA anchorA:(SCNVector3)anchorA bodyB:(nonnull SCNPhysicsBody *)bodyB anchorB:(SCNVector3)anchorB;
@property (readonly, nonatomic) SCNPhysicsBody * _Nonnull bodyA;
@property (nonatomic) SCNVector3 anchorA;
@property (readonly, nonatomic, nullable) SCNPhysicsBody *bodyB;
@property (nonatomic) SCNVector3 anchorB;
@end

@protocol SCNPhysicsSliderJointScripting <JSExport>
+ (nonnull instancetype)jointWithBody:(nonnull SCNPhysicsBody *)body axis:(SCNVector3)axis anchor:(SCNVector3)anchor;
+ (nonnull instancetype)jointWithBodyA:(nonnull SCNPhysicsBody *)bodyA axisA:(SCNVector3)axisA anchorA:(SCNVector3)anchorA bodyB:(nonnull SCNPhysicsBody *)bodyB axisB:(SCNVector3)axisB anchorB:(SCNVector3)anchorB;
@property (readonly, nonatomic) SCNPhysicsBody * _Nonnull bodyA;
@property (nonatomic) SCNVector3 axisA;
@property (nonatomic) SCNVector3 anchorA;
@property (readonly, nonatomic, nullable) SCNPhysicsBody *bodyB;
@property (nonatomic) SCNVector3 axisB;
@property (nonatomic) SCNVector3 anchorB;
@property (nonatomic) CGFloat minimumLinearLimit;
@property (nonatomic) CGFloat maximumLinearLimit;
@property (nonatomic) CGFloat minimumAngularLimit;
@property (nonatomic) CGFloat maximumAngularLimit;
@property (nonatomic) CGFloat motorTargetLinearVelocity;
@property (nonatomic) CGFloat motorMaximumForce;
@property (nonatomic) CGFloat motorTargetAngularVelocity;
@property (nonatomic) CGFloat motorMaximumTorque;
@end

@protocol SCNPhysicsContactScripting <JSExport>
@property (readonly, nonatomic) SCNNode * _Nonnull nodeA;
@property (readonly, nonatomic) SCNNode * _Nonnull nodeB;
@property (readonly, nonatomic) SCNVector3 contactPoint;
@property (readonly, nonatomic) SCNVector3 contactNormal;
@property (readonly, nonatomic) CGFloat collisionImpulse;
@property (readonly, nonatomic) CGFloat penetrationDistance;
@end

@protocol SCNHitTestResultScripting <JSExport>
- (CGPoint)textureCoordinatesWithMappingChannel:(NSInteger)channel;
@end

@protocol SCNAnimationEventScripting <JSExport>

@end

@protocol SCNPhysicsVehicleScripting <JSExport>
+ (nonnull instancetype)vehicleWithChassisBody:(nonnull SCNPhysicsBody *)chassisBody wheels:(nonnull NSArray<SCNPhysicsVehicleWheel *> *)wheels;
- (void)applyBrakingForce:(CGFloat)value forWheelAtIndex:(NSInteger)index;
- (void)applyEngineForce:(CGFloat)value forWheelAtIndex:(NSInteger)index;
- (void)setSteeringAngle:(CGFloat)value forWheelAtIndex:(NSInteger)index;
@property (readonly, nonatomic) CGFloat speedInKilometersPerHour;
@property (readonly, nonatomic) NSArray<SCNPhysicsVehicleWheel *> * _Nonnull wheels;
@property (readonly, nonatomic) SCNPhysicsBody * _Nonnull chassisBody;
@end

@protocol SCNPhysicsVehicleWheelScripting <JSExport>
+ (nonnull instancetype)wheelWithNode:(nonnull SCNNode *)node;
@property (readonly) SCNNode * _Nonnull node;
@property CGFloat suspensionStiffness;
@property CGFloat suspensionCompression;
@property CGFloat suspensionDamping;
@property CGFloat maximumSuspensionTravel;
@property CGFloat frictionSlip;
@property CGFloat maximumSuspensionForce;
@property SCNVector3 connectionPosition;
@property SCNVector3 steeringAxis;
@property SCNVector3 axle;
@property CGFloat radius;
@property CGFloat suspensionRestLength;
- (id)copy;
@end

@protocol SCNActionScripting <JSExport>
+ (nonnull SCNAction *)sequence:(nonnull NSArray<SCNAction *> *)actions;
+ (nonnull SCNAction *)fadeInWithDuration:(NSTimeInterval)sec;
+ (nonnull SCNAction *)fadeOutWithDuration:(NSTimeInterval)sec;
+ (nonnull SCNAction *)removeFromParentNode;
+ (nonnull SCNAction *)fadeOpacityBy:(CGFloat)factor duration:(NSTimeInterval)sec;
+ (nonnull SCNAction *)fadeOpacityTo:(CGFloat)opacity duration:(NSTimeInterval)sec;
+ (nonnull SCNAction *)group:(nonnull NSArray<SCNAction *> *)actions;
+ (nonnull SCNAction *)javaScriptActionWithScript:(nonnull NSString *)script duration:(NSTimeInterval)seconds;
+ (nonnull SCNAction *)moveBy:(SCNVector3)delta duration:(NSTimeInterval)duration;
+ (nonnull SCNAction *)moveByX:(CGFloat)deltaX y:(CGFloat)deltaY z:(CGFloat)deltaZ duration:(NSTimeInterval)duration;
+ (nonnull SCNAction *)moveTo:(SCNVector3)location duration:(NSTimeInterval)duration;
+ (nonnull SCNAction *)repeatAction:(nonnull SCNAction *)action count:(NSUInteger)count;
+ (nonnull SCNAction *)repeatActionForever:(nonnull SCNAction *)action;
+ (nonnull SCNAction *)rotateByAngle:(CGFloat)angle aroundAxis:(SCNVector3)axis duration:(NSTimeInterval)duration;
+ (nonnull SCNAction *)rotateByX:(CGFloat)xAngle y:(CGFloat)yAngle z:(CGFloat)zAngle duration:(NSTimeInterval)duration;
+ (nonnull SCNAction *)rotateToAxisAngle:(SCNVector4)axisAngle duration:(NSTimeInterval)duration;
+ (nonnull SCNAction *)rotateToX:(CGFloat)xAngle y:(CGFloat)yAngle z:(CGFloat)zAngle duration:(NSTimeInterval)duration;
+ (nonnull SCNAction *)rotateToX:(CGFloat)xAngle y:(CGFloat)yAngle z:(CGFloat)zAngle duration:(NSTimeInterval)duration shortestUnitArc:(BOOL)shortestUnitArc;
+ (nonnull SCNAction *)scaleBy:(CGFloat)scale duration:(NSTimeInterval)sec;
+ (nonnull SCNAction *)scaleTo:(CGFloat)scale duration:(NSTimeInterval)sec;
+ (nonnull SCNAction *)waitForDuration:(NSTimeInterval)sec;
+ (nonnull SCNAction *)waitForDuration:(NSTimeInterval)sec withRange:(NSTimeInterval)durationRange;
- (nonnull SCNAction *)reversedAction;
@property (nonatomic) NSTimeInterval duration;
@property (nonatomic) SCNActionTimingMode timingMode;
@property (nonatomic, nullable) SCNActionTimingFunction timingFunction;
@property (nonatomic) CGFloat speed;
- (id)copy;
@end
NS_ASSUME_NONNULL_END

// JavaScriptCore turns a struct into a value, and back, with a pair of methods named for it.
@interface JSValue (SceneKitStructs)
@end
@implementation JSValue (SceneKitStructs)
#define NUMBER(name) [self valueForProperty:@#name].toDouble
+ (JSValue *)valueWithSCNVector3:(SCNVector3)v inContext:(JSContext *)context { return [self valueWithObject:@{@"x": @(v.x), @"y": @(v.y), @"z": @(v.z)} inContext:context]; }
- (SCNVector3)toSCNVector3 { return (SCNVector3){NUMBER(x), NUMBER(y), NUMBER(z)}; }
+ (JSValue *)valueWithSCNVector4:(SCNVector4)v inContext:(JSContext *)context {
    return [self valueWithObject:@{@"x": @(v.x), @"y": @(v.y), @"z": @(v.z), @"w": @(v.w)} inContext:context];
}
- (SCNVector4)toSCNVector4 { return (SCNVector4){NUMBER(x), NUMBER(y), NUMBER(z), NUMBER(w)}; }
#define ENTRIES(X) X(m11) X(m12) X(m13) X(m14) X(m21) X(m22) X(m23) X(m24) X(m31) X(m32) X(m33) X(m34) X(m41) X(m42) X(m43) X(m44)
+ (JSValue *)valueWithCATransform3D:(CATransform3D)m inContext:(JSContext *)context {
    NSMutableDictionary *entries = [NSMutableDictionary dictionary];
#define PUT(e) entries[@#e] = @(m.e);
    ENTRIES(PUT)
    return [self valueWithObject:entries inContext:context];
}
- (CATransform3D)toCATransform3D {
    CATransform3D m;
#define TAKE(e) m.e = NUMBER(e);
    ENTRIES(TAKE)
    return m;
}
@end

void SCNExportJavaScriptModule(JSContext *context) {
#define CLASS(name) class_addProtocol([name class], @protocol(name##Scripting)); context[@#name] = [name class];
    CLASS(SCNLayer)
    CLASS(SCNMaterialProperty)
    CLASS(SCNTransaction)
    CLASS(SCNView)
    CLASS(SCNNode)
    CLASS(SCNGeometry)
    CLASS(SCNPhysicsWorld)
    CLASS(SCNPhysicsBody)
    CLASS(SCNConstraint)
    CLASS(SCNTransformConstraint)
    CLASS(SCNLookAtConstraint)
    CLASS(SCNLight)
    CLASS(SCNCylinder)
    CLASS(SCNGeometryElement)
    CLASS(SCNIKConstraint)
    CLASS(SCNRenderer)
    CLASS(SCNTube)
    CLASS(SCNParticleSystem)
    CLASS(SCNMorpher)
    CLASS(SCNBox)
    CLASS(SCNCamera)
    CLASS(SCNLevelOfDetail)
    CLASS(SCNMaterial)
    CLASS(SCNProgram)
    CLASS(SCNParticlePropertyController)
    CLASS(SCNPlane)
    CLASS(SCNCone)
    CLASS(SCNPhysicsBehavior)
    CLASS(SCNPhysicsHingeJoint)
    CLASS(SCNPhysicsField)
    CLASS(SCNGeometrySource)
    CLASS(SCNTorus)
    CLASS(SCNScene)
    CLASS(SCNPhysicsShape)
    CLASS(SCNCapsule)
    CLASS(SCNFloor)
    CLASS(SCNShape)
    CLASS(SCNText)
    CLASS(SCNTechnique)
    CLASS(SCNPyramid)
    CLASS(SCNSceneSource)
    CLASS(SCNSphere)
    CLASS(SCNPhysicsBallSocketJoint)
    CLASS(SCNPhysicsSliderJoint)
    CLASS(SCNPhysicsContact)
    CLASS(SCNHitTestResult)
    CLASS(SCNAnimationEvent)
    CLASS(SCNPhysicsVehicle)
    CLASS(SCNPhysicsVehicleWheel)
    CLASS(SCNAction)
#define CONSTANT(name) context[@#name] = @(name);
    CONSTANT(SCNAntialiasingModeMultisampling8X)
    CONSTANT(SCNAntialiasingModeMultisampling16X)
    CONSTANT(SCNActionTimingModeLinear)
    CONSTANT(SCNActionTimingModeEaseIn)
    CONSTANT(SCNActionTimingModeEaseOut)
    CONSTANT(SCNActionTimingModeEaseInEaseOut)
    CONSTANT(SCNCameraProjectionDirectionVertical)
    CONSTANT(SCNCameraProjectionDirectionHorizontal)
    CONSTANT(SCNInteractionModeFly)
    CONSTANT(SCNInteractionModeOrbitTurntable)
    CONSTANT(SCNInteractionModeOrbitAngleMapping)
    CONSTANT(SCNInteractionModeOrbitCenteredArcball)
    CONSTANT(SCNInteractionModeOrbitArcball)
    CONSTANT(SCNInteractionModePan)
    CONSTANT(SCNInteractionModeTruck)
    CONSTANT(SCNGeometryPrimitiveTypeTriangles)
    CONSTANT(SCNGeometryPrimitiveTypeTriangleStrip)
    CONSTANT(SCNGeometryPrimitiveTypeLine)
    CONSTANT(SCNGeometryPrimitiveTypePoint)
    CONSTANT(SCNGeometryPrimitiveTypePolygon)
    CONSTANT(SCNTessellationSmoothingModeNone)
    CONSTANT(SCNTessellationSmoothingModePNTriangles)
    CONSTANT(SCNTessellationSmoothingModePhong)
    CONSTANT(SCNHitTestSearchModeClosest)
    CONSTANT(SCNHitTestSearchModeAll)
    CONSTANT(SCNHitTestSearchModeAny)
    CONSTANT(SCNShadowModeForward)
    CONSTANT(SCNShadowModeDeferred)
    CONSTANT(SCNShadowModeModulated)
    CONSTANT(SCNMorpherCalculationModeNormalized)
    CONSTANT(SCNMorpherCalculationModeAdditive)
    CONSTANT(SCNMovabilityHintFixed)
    CONSTANT(SCNMovabilityHintMovable)
    CONSTANT(SCNChamferModeBoth)
    CONSTANT(SCNChamferModeFront)
    CONSTANT(SCNChamferModeBack)
    CONSTANT(SCNParticleSortingModeNone)
    CONSTANT(SCNParticleSortingModeProjectedDepth)
    CONSTANT(SCNParticleSortingModeDistance)
    CONSTANT(SCNParticleSortingModeOldestFirst)
    CONSTANT(SCNParticleSortingModeYoungestFirst)
    CONSTANT(SCNParticleBlendModeAdditive)
    CONSTANT(SCNParticleBlendModeSubtract)
    CONSTANT(SCNParticleBlendModeMultiply)
    CONSTANT(SCNParticleBlendModeScreen)
    CONSTANT(SCNParticleBlendModeAlpha)
    CONSTANT(SCNParticleBlendModeReplace)
    CONSTANT(SCNParticleOrientationModeBillboardScreenAligned)
    CONSTANT(SCNParticleOrientationModeBillboardViewAligned)
    CONSTANT(SCNParticleOrientationModeFree)
    CONSTANT(SCNParticleOrientationModeBillboardYAligned)
    CONSTANT(SCNParticleBirthLocationSurface)
    CONSTANT(SCNParticleBirthLocationVolume)
    CONSTANT(SCNParticleBirthLocationVertex)
    CONSTANT(SCNParticleBirthDirectionConstant)
    CONSTANT(SCNParticleBirthDirectionSurfaceNormal)
    CONSTANT(SCNParticleBirthDirectionRandom)
    CONSTANT(SCNParticleImageSequenceAnimationModeRepeat)
    CONSTANT(SCNParticleImageSequenceAnimationModeClamp)
    CONSTANT(SCNParticleImageSequenceAnimationModeAutoReverse)
    CONSTANT(SCNParticleInputModeOverLife)
    CONSTANT(SCNParticleInputModeOverDistance)
    CONSTANT(SCNParticleInputModeOverOtherProperty)
    CONSTANT(SCNParticleModifierStagePreDynamics)
    CONSTANT(SCNParticleModifierStagePostDynamics)
    CONSTANT(SCNParticleModifierStagePreCollision)
    CONSTANT(SCNParticleModifierStagePostCollision)
    CONSTANT(SCNParticleEventBirth)
    CONSTANT(SCNParticleEventDeath)
    CONSTANT(SCNParticleEventCollision)
    CONSTANT(SCNReferenceLoadingPolicyImmediate)
    CONSTANT(SCNReferenceLoadingPolicyOnDemand)
    CONSTANT(SCNAntialiasingModeNone)
    CONSTANT(SCNAntialiasingModeMultisampling2X)
    CONSTANT(SCNAntialiasingModeMultisampling4X)
    CONSTANT(SCNRenderingAPIMetal)
    CONSTANT(SCNRenderingAPIOpenGLLegacy)
    CONSTANT(SCNRenderingAPIOpenGLCore32)
    CONSTANT(SCNRenderingAPIOpenGLCore41)
    CONSTANT(SCNSceneSourceStatusParsing)
    CONSTANT(SCNSceneSourceStatusValidating)
    CONSTANT(SCNSceneSourceStatusProcessing)
    CONSTANT(SCNSceneSourceStatusComplete)
    CONSTANT(SCNSceneSourceStatusError)
    CONSTANT(SCNCullBack)
    CONSTANT(SCNCullFront)
    CONSTANT(SCNBufferFrequencyPerFrame)
    CONSTANT(SCNBufferFrequencyPerNode)
    CONSTANT(SCNBufferFrequencyPerShadable)
    CONSTANT(SCNFillModeFill)
    CONSTANT(SCNFillModeLines)
    CONSTANT(SCNCullModeBack)
    CONSTANT(SCNCullModeFront)
    CONSTANT(SCNTransparencyModeAOne)
    CONSTANT(SCNTransparencyModeRGBZero)
    CONSTANT(SCNTransparencyModeSingleLayer)
    CONSTANT(SCNTransparencyModeDualLayer)
    CONSTANT(SCNTransparencyModeDefault)
    CONSTANT(SCNBlendModeAlpha)
    CONSTANT(SCNBlendModeAdd)
    CONSTANT(SCNBlendModeSubtract)
    CONSTANT(SCNBlendModeMultiply)
    CONSTANT(SCNBlendModeScreen)
    CONSTANT(SCNBlendModeReplace)
    CONSTANT(SCNBlendModeMax)
    CONSTANT(SCNFilterModeNone)
    CONSTANT(SCNFilterModeNearest)
    CONSTANT(SCNFilterModeLinear)
    CONSTANT(SCNWrapModeClamp)
    CONSTANT(SCNWrapModeRepeat)
    CONSTANT(SCNWrapModeClampToBorder)
    CONSTANT(SCNWrapModeMirror)
    CONSTANT(SCNPhysicsBodyTypeStatic)
    CONSTANT(SCNPhysicsBodyTypeDynamic)
    CONSTANT(SCNPhysicsBodyTypeKinematic)
    CONSTANT(SCNPhysicsFieldScopeInsideExtent)
    CONSTANT(SCNPhysicsFieldScopeOutsideExtent)
}
