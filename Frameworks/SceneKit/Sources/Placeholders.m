// Placeholder bodies for what SceneKit declares and this repository has not written yet.
// Written by Scripts/scaffold-framework.py.
#import <SceneKit/SceneKit.h>
#import <SceneKit/ModelIO.h>
#import <SceneKit/SCNAction.h>
#import <SceneKit/SCNAnimation.h>
#import <SceneKit/SCNAudioSource.h>
#import <SceneKit/SCNBoundingVolume.h>
#import <SceneKit/SCNCAAnimationExtensions.h>
#import <SceneKit/SCNCamera.h>
#import <SceneKit/SCNCameraController.h>
#import <SceneKit/SCNConstraint.h>
#import <SceneKit/SCNGeometry.h>
#import <SceneKit/SCNHitTest.h>
#import <SceneKit/SCNJavascript.h>
#import <SceneKit/SCNLayer.h>
#import <SceneKit/SCNLevelOfDetail.h>
#import <SceneKit/SCNLight.h>
#import <SceneKit/SCNMaterial.h>
#import <SceneKit/SCNMaterialProperty.h>
#import <SceneKit/SCNMorpher.h>
#import <SceneKit/SCNNode.h>
#import <SceneKit/SCNParametricGeometry.h>
#import <SceneKit/SCNParticleSystem.h>
#import <SceneKit/SCNPhysicsBehavior.h>
#import <SceneKit/SCNPhysicsBody.h>
#import <SceneKit/SCNPhysicsContact.h>
#import <SceneKit/SCNPhysicsField.h>
#import <SceneKit/SCNPhysicsShape.h>
#import <SceneKit/SCNPhysicsWorld.h>
#import <SceneKit/SCNReferenceNode.h>
#import <SceneKit/SCNRenderer.h>
#import <SceneKit/SCNScene.h>
#import <SceneKit/SCNSceneRenderer.h>
#import <SceneKit/SCNSceneSource.h>
#import <SceneKit/SCNShadable.h>
#import <SceneKit/SCNSkinner.h>
#import <SceneKit/SCNTechnique.h>
#import <SceneKit/SCNTransaction.h>
#import <SceneKit/SCNView.h>
#import <SceneKit/SceneKitAvailability.h>
#import <SceneKit/SceneKitDeprecated.h>
#import <SceneKit/SceneKitTypes.h>

// The frameworks the headers build on.
__asm__(".linker_option \"-framework\", \"AppKit\"");
__asm__(".linker_option \"-framework\", \"CoreGraphics\"");
__asm__(".linker_option \"-framework\", \"Foundation\"");
__asm__(".linker_option \"-framework\", \"GLKit\"");
__asm__(".linker_option \"-framework\", \"Metal\"");
__asm__(".linker_option \"-framework\", \"ModelIO\"");
__asm__(".linker_option \"-framework\", \"QuartzCore\"");

#include <stdio.h>
#include <stdlib.h>

__attribute__((noreturn, unused)) static void Stop(const char *name) {
    fprintf(stderr, "SceneKit: %s is not implemented\n", name);
    abort();
}

void SCNExportJavaScriptModule(JSContext * _Nonnull context) { Stop(__func__); }
bool SCNMatrix4EqualToMatrix4(SCNMatrix4 a, SCNMatrix4 b) { Stop(__func__); }
SCNMatrix4 SCNMatrix4FromGLKMatrix4(GLKMatrix4 mat) { Stop(__func__); }
SCNMatrix4 SCNMatrix4Invert(SCNMatrix4 m) { Stop(__func__); }
bool SCNMatrix4IsIdentity(SCNMatrix4 m) { Stop(__func__); }
SCNMatrix4 SCNMatrix4MakeRotation(CGFloat angle, CGFloat x, CGFloat y, CGFloat z) { Stop(__func__); }
SCNMatrix4 SCNMatrix4Mult(SCNMatrix4 a, SCNMatrix4 b) { Stop(__func__); }
SCNMatrix4 SCNMatrix4Rotate(SCNMatrix4 m, CGFloat angle, CGFloat x, CGFloat y, CGFloat z) { Stop(__func__); }
SCNMatrix4 SCNMatrix4Scale(SCNMatrix4 m, CGFloat sx, CGFloat sy, CGFloat sz) { Stop(__func__); }
GLKMatrix4 SCNMatrix4ToGLKMatrix4(SCNMatrix4 mat) { Stop(__func__); }
bool SCNVector3EqualToVector3(SCNVector3 a, SCNVector3 b) { Stop(__func__); }
bool SCNVector4EqualToVector4(SCNVector4 a, SCNVector4 b) { Stop(__func__); }

@implementation SCNAccelerationConstraint
+ (nonnull instancetype)accelerationConstraint { Stop(__func__); }
- (CGFloat)maximumLinearAcceleration { Stop(__func__); }
- (void)setMaximumLinearAcceleration:(CGFloat)value { Stop(__func__); }
- (CGFloat)maximumLinearVelocity { Stop(__func__); }
- (void)setMaximumLinearVelocity:(CGFloat)value { Stop(__func__); }
- (CGFloat)decelerationDistance { Stop(__func__); }
- (void)setDecelerationDistance:(CGFloat)value { Stop(__func__); }
- (CGFloat)damping { Stop(__func__); }
- (void)setDamping:(CGFloat)value { Stop(__func__); }
@end

@implementation SCNAction
- (NSTimeInterval)duration { Stop(__func__); }
- (void)setDuration:(NSTimeInterval)value { Stop(__func__); }
- (SCNActionTimingMode)timingMode { Stop(__func__); }
- (void)setTimingMode:(SCNActionTimingMode)value { Stop(__func__); }
- (SCNActionTimingFunction)timingFunction { Stop(__func__); }
- (void)setTimingFunction:(SCNActionTimingFunction)value { Stop(__func__); }
- (CGFloat)speed { Stop(__func__); }
- (void)setSpeed:(CGFloat)value { Stop(__func__); }
- (nonnull SCNAction *)reversedAction { Stop(__func__); }
+ (nonnull SCNAction *)moveByX:(CGFloat)deltaX y:(CGFloat)deltaY z:(CGFloat)deltaZ duration:(NSTimeInterval)duration { Stop(__func__); }
+ (nonnull SCNAction *)moveBy:(SCNVector3)delta duration:(NSTimeInterval)duration { Stop(__func__); }
+ (nonnull SCNAction *)moveTo:(SCNVector3)location duration:(NSTimeInterval)duration { Stop(__func__); }
+ (nonnull SCNAction *)rotateByX:(CGFloat)xAngle y:(CGFloat)yAngle z:(CGFloat)zAngle duration:(NSTimeInterval)duration { Stop(__func__); }
+ (nonnull SCNAction *)rotateToX:(CGFloat)xAngle y:(CGFloat)yAngle z:(CGFloat)zAngle duration:(NSTimeInterval)duration { Stop(__func__); }
+ (nonnull SCNAction *)rotateToX:(CGFloat)xAngle y:(CGFloat)yAngle z:(CGFloat)zAngle duration:(NSTimeInterval)duration shortestUnitArc:(BOOL)shortestUnitArc { Stop(__func__); }
+ (nonnull SCNAction *)rotateByAngle:(CGFloat)angle aroundAxis:(SCNVector3)axis duration:(NSTimeInterval)duration { Stop(__func__); }
+ (nonnull SCNAction *)rotateToAxisAngle:(SCNVector4)axisAngle duration:(NSTimeInterval)duration { Stop(__func__); }
+ (nonnull SCNAction *)scaleBy:(CGFloat)scale duration:(NSTimeInterval)sec { Stop(__func__); }
+ (nonnull SCNAction *)scaleTo:(CGFloat)scale duration:(NSTimeInterval)sec { Stop(__func__); }
+ (nonnull SCNAction *)sequence:(nonnull NSArray<SCNAction *> *)actions { Stop(__func__); }
+ (nonnull SCNAction *)group:(nonnull NSArray<SCNAction *> *)actions { Stop(__func__); }
+ (nonnull SCNAction *)repeatAction:(nonnull SCNAction *)action count:(NSUInteger)count { Stop(__func__); }
+ (nonnull SCNAction *)repeatActionForever:(nonnull SCNAction *)action { Stop(__func__); }
+ (nonnull SCNAction *)fadeInWithDuration:(NSTimeInterval)sec { Stop(__func__); }
+ (nonnull SCNAction *)fadeOutWithDuration:(NSTimeInterval)sec { Stop(__func__); }
+ (nonnull SCNAction *)fadeOpacityBy:(CGFloat)factor duration:(NSTimeInterval)sec { Stop(__func__); }
+ (nonnull SCNAction *)fadeOpacityTo:(CGFloat)opacity duration:(NSTimeInterval)sec { Stop(__func__); }
+ (nonnull SCNAction *)hide { Stop(__func__); }
+ (nonnull SCNAction *)unhide { Stop(__func__); }
+ (nonnull SCNAction *)waitForDuration:(NSTimeInterval)sec { Stop(__func__); }
+ (nonnull SCNAction *)waitForDuration:(NSTimeInterval)sec withRange:(NSTimeInterval)durationRange { Stop(__func__); }
+ (nonnull SCNAction *)removeFromParentNode { Stop(__func__); }
+ (nonnull SCNAction *)runBlock:(nonnull void (^)(SCNNode * _Nonnull))block { Stop(__func__); }
+ (nonnull SCNAction *)runBlock:(nonnull void (^)(SCNNode * _Nonnull))block queue:(nonnull dispatch_queue_t)queue { Stop(__func__); }
+ (nonnull SCNAction *)javaScriptActionWithScript:(nonnull NSString *)script duration:(NSTimeInterval)seconds { Stop(__func__); }
+ (nonnull SCNAction *)customActionWithDuration:(NSTimeInterval)seconds actionBlock:(nonnull void (^)(SCNNode * _Nonnull __strong, CGFloat))block { Stop(__func__); }
+ (nonnull SCNAction *)playAudioSource:(nonnull SCNAudioSource *)source waitForCompletion:(BOOL)wait { Stop(__func__); }
- (nonnull id)copyWithZone:(nullable NSZone *)zone { Stop(__func__); }
- (void)encodeWithCoder:(nonnull NSCoder *)coder { Stop(__func__); }
- (nullable instancetype)initWithCoder:(nonnull NSCoder *)coder { Stop(__func__); }
+ (BOOL)supportsSecureCoding { Stop(__func__); }
@end

@implementation SCNAnimation
+ (nonnull SCNAnimation *)animationWithContentsOfURL:(nonnull NSURL *)animationUrl { Stop(__func__); }
+ (nonnull SCNAnimation *)animationNamed:(nonnull NSString *)animationName { Stop(__func__); }
+ (nonnull SCNAnimation *)animationWithCAAnimation:(nonnull CAAnimation *)caAnimation { Stop(__func__); }
- (NSTimeInterval)duration { Stop(__func__); }
- (void)setDuration:(NSTimeInterval)value { Stop(__func__); }
- (NSString *)keyPath { Stop(__func__); }
- (void)setKeyPath:(NSString *)value { Stop(__func__); }
- (SCNTimingFunction *)timingFunction { Stop(__func__); }
- (void)setTimingFunction:(SCNTimingFunction *)value { Stop(__func__); }
- (NSTimeInterval)blendInDuration { Stop(__func__); }
- (void)setBlendInDuration:(NSTimeInterval)value { Stop(__func__); }
- (NSTimeInterval)blendOutDuration { Stop(__func__); }
- (void)setBlendOutDuration:(NSTimeInterval)value { Stop(__func__); }
- (BOOL)isRemovedOnCompletion { Stop(__func__); }
- (void)setRemovedOnCompletion:(BOOL)value { Stop(__func__); }
- (BOOL)isAppliedOnCompletion { Stop(__func__); }
- (void)setAppliedOnCompletion:(BOOL)value { Stop(__func__); }
- (CGFloat)repeatCount { Stop(__func__); }
- (void)setRepeatCount:(CGFloat)value { Stop(__func__); }
- (BOOL)autoreverses { Stop(__func__); }
- (void)setAutoreverses:(BOOL)value { Stop(__func__); }
- (NSTimeInterval)startDelay { Stop(__func__); }
- (void)setStartDelay:(NSTimeInterval)value { Stop(__func__); }
- (NSTimeInterval)timeOffset { Stop(__func__); }
- (void)setTimeOffset:(NSTimeInterval)value { Stop(__func__); }
- (BOOL)fillsForward { Stop(__func__); }
- (void)setFillsForward:(BOOL)value { Stop(__func__); }
- (BOOL)fillsBackward { Stop(__func__); }
- (void)setFillsBackward:(BOOL)value { Stop(__func__); }
- (BOOL)usesSceneTimeBase { Stop(__func__); }
- (void)setUsesSceneTimeBase:(BOOL)value { Stop(__func__); }
- (SCNAnimationDidStartBlock)animationDidStart { Stop(__func__); }
- (void)setAnimationDidStart:(SCNAnimationDidStartBlock)value { Stop(__func__); }
- (SCNAnimationDidStopBlock)animationDidStop { Stop(__func__); }
- (void)setAnimationDidStop:(SCNAnimationDidStopBlock)value { Stop(__func__); }
- (NSArray<SCNAnimationEvent *> *)animationEvents { Stop(__func__); }
- (void)setAnimationEvents:(NSArray<SCNAnimationEvent *> *)value { Stop(__func__); }
- (BOOL)isAdditive { Stop(__func__); }
- (void)setAdditive:(BOOL)value { Stop(__func__); }
- (BOOL)isCumulative { Stop(__func__); }
- (void)setCumulative:(BOOL)value { Stop(__func__); }
- (nonnull id)copyWithZone:(nullable NSZone *)zone { Stop(__func__); }
- (void)encodeWithCoder:(nonnull NSCoder *)coder { Stop(__func__); }
- (nullable instancetype)initWithCoder:(nonnull NSCoder *)coder { Stop(__func__); }
+ (BOOL)supportsSecureCoding { Stop(__func__); }
@end

@implementation SCNAnimationEvent
+ (nonnull instancetype)animationEventWithKeyTime:(CGFloat)time block:(nonnull SCNAnimationEventBlock)eventBlock { Stop(__func__); }
@end

@implementation SCNAnimationPlayer
+ (nonnull SCNAnimationPlayer *)animationPlayerWithAnimation:(nonnull SCNAnimation *)animation { Stop(__func__); }
- (SCNAnimation *)animation { Stop(__func__); }
- (CGFloat)speed { Stop(__func__); }
- (void)setSpeed:(CGFloat)value { Stop(__func__); }
- (CGFloat)blendFactor { Stop(__func__); }
- (void)setBlendFactor:(CGFloat)value { Stop(__func__); }
- (BOOL)paused { Stop(__func__); }
- (void)setPaused:(BOOL)value { Stop(__func__); }
- (void)play { Stop(__func__); }
- (void)stop { Stop(__func__); }
- (void)stopWithBlendOutDuration:(NSTimeInterval)duration { Stop(__func__); }
- (void)addAnimation:(nonnull id<SCNAnimation>)animation forKey:(nullable NSString *)key { Stop(__func__); }
- (void)addAnimationPlayer:(nonnull SCNAnimationPlayer *)player forKey:(nullable NSString *)key { Stop(__func__); }
- (void)removeAllAnimations { Stop(__func__); }
- (void)removeAllAnimationsWithBlendOutDuration:(CGFloat)duration { Stop(__func__); }
- (void)removeAnimationForKey:(nonnull NSString *)key { Stop(__func__); }
- (void)removeAnimationForKey:(nonnull NSString *)key blendOutDuration:(CGFloat)duration { Stop(__func__); }
- (NSArray<NSString *> *)animationKeys { Stop(__func__); }
- (nullable SCNAnimationPlayer *)animationPlayerForKey:(nonnull NSString *)key { Stop(__func__); }
- (void)removeAnimationForKey:(nonnull NSString *)key fadeOutDuration:(CGFloat)duration { Stop(__func__); }
- (nullable CAAnimation *)animationForKey:(nonnull NSString *)key { Stop(__func__); }
- (void)pauseAnimationForKey:(nonnull NSString *)key { Stop(__func__); }
- (void)resumeAnimationForKey:(nonnull NSString *)key { Stop(__func__); }
- (void)setSpeed:(CGFloat)speed forAnimationKey:(nonnull NSString *)key { Stop(__func__); }
- (BOOL)isAnimationForKeyPaused:(nonnull NSString *)key { Stop(__func__); }
- (nonnull id)copyWithZone:(nullable NSZone *)zone { Stop(__func__); }
- (void)encodeWithCoder:(nonnull NSCoder *)coder { Stop(__func__); }
- (nullable instancetype)initWithCoder:(nonnull NSCoder *)coder { Stop(__func__); }
+ (BOOL)supportsSecureCoding { Stop(__func__); }
@end

@implementation SCNAudioPlayer
- (nonnull instancetype)initWithSource:(nonnull SCNAudioSource *)source { Stop(__func__); }
- (nonnull instancetype)initWithAVAudioNode:(nonnull AVAudioNode *)audioNode { Stop(__func__); }
+ (nonnull instancetype)audioPlayerWithSource:(nonnull SCNAudioSource *)source { Stop(__func__); }
+ (nonnull instancetype)audioPlayerWithAVAudioNode:(nonnull AVAudioNode *)audioNode { Stop(__func__); }
- (void (^)(void))willStartPlayback { Stop(__func__); }
- (void)setWillStartPlayback:(void (^)(void))value { Stop(__func__); }
- (void (^)(void))didFinishPlayback { Stop(__func__); }
- (void)setDidFinishPlayback:(void (^)(void))value { Stop(__func__); }
- (AVAudioNode *)audioNode { Stop(__func__); }
- (SCNAudioSource *)audioSource { Stop(__func__); }
@end

@implementation SCNAudioSource
- (nullable instancetype)initWithFileNamed:(nonnull NSString *)name { Stop(__func__); }
- (nullable instancetype)initWithURL:(nonnull NSURL *)url { Stop(__func__); }
+ (nullable instancetype)audioSourceNamed:(nonnull NSString *)fileName { Stop(__func__); }
- (BOOL)isPositional { Stop(__func__); }
- (void)setPositional:(BOOL)value { Stop(__func__); }
- (float)volume { Stop(__func__); }
- (void)setVolume:(float)value { Stop(__func__); }
- (float)rate { Stop(__func__); }
- (void)setRate:(float)value { Stop(__func__); }
- (float)reverbBlend { Stop(__func__); }
- (void)setReverbBlend:(float)value { Stop(__func__); }
- (BOOL)loops { Stop(__func__); }
- (void)setLoops:(BOOL)value { Stop(__func__); }
- (BOOL)shouldStream { Stop(__func__); }
- (void)setShouldStream:(BOOL)value { Stop(__func__); }
- (void)load { Stop(__func__); }
- (nonnull id)copyWithZone:(nullable NSZone *)zone { Stop(__func__); }
- (void)encodeWithCoder:(nonnull NSCoder *)coder { Stop(__func__); }
- (nullable instancetype)initWithCoder:(nonnull NSCoder *)coder { Stop(__func__); }
+ (BOOL)supportsSecureCoding { Stop(__func__); }
@end

@implementation SCNAvoidOccluderConstraint
+ (nonnull instancetype)avoidOccluderConstraintWithTarget:(nullable SCNNode *)target { Stop(__func__); }
- (id<SCNAvoidOccluderConstraintDelegate>)delegate { Stop(__func__); }
- (void)setDelegate:(id<SCNAvoidOccluderConstraintDelegate>)value { Stop(__func__); }
- (SCNNode *)target { Stop(__func__); }
- (void)setTarget:(SCNNode *)value { Stop(__func__); }
- (NSUInteger)occluderCategoryBitMask { Stop(__func__); }
- (void)setOccluderCategoryBitMask:(NSUInteger)value { Stop(__func__); }
- (CGFloat)bias { Stop(__func__); }
- (void)setBias:(CGFloat)value { Stop(__func__); }
@end

@implementation SCNBillboardConstraint
+ (nonnull instancetype)billboardConstraint { Stop(__func__); }
- (SCNBillboardAxis)freeAxes { Stop(__func__); }
- (void)setFreeAxes:(SCNBillboardAxis)value { Stop(__func__); }
@end

@implementation SCNBox
+ (nonnull instancetype)boxWithWidth:(CGFloat)width height:(CGFloat)height length:(CGFloat)length chamferRadius:(CGFloat)chamferRadius { Stop(__func__); }
- (CGFloat)width { Stop(__func__); }
- (void)setWidth:(CGFloat)value { Stop(__func__); }
- (CGFloat)height { Stop(__func__); }
- (void)setHeight:(CGFloat)value { Stop(__func__); }
- (CGFloat)length { Stop(__func__); }
- (void)setLength:(CGFloat)value { Stop(__func__); }
- (CGFloat)chamferRadius { Stop(__func__); }
- (void)setChamferRadius:(CGFloat)value { Stop(__func__); }
- (NSInteger)widthSegmentCount { Stop(__func__); }
- (void)setWidthSegmentCount:(NSInteger)value { Stop(__func__); }
- (NSInteger)heightSegmentCount { Stop(__func__); }
- (void)setHeightSegmentCount:(NSInteger)value { Stop(__func__); }
- (NSInteger)lengthSegmentCount { Stop(__func__); }
- (void)setLengthSegmentCount:(NSInteger)value { Stop(__func__); }
- (NSInteger)chamferSegmentCount { Stop(__func__); }
- (void)setChamferSegmentCount:(NSInteger)value { Stop(__func__); }
@end

@implementation SCNCamera
+ (nonnull instancetype)camera { Stop(__func__); }
- (NSString *)name { Stop(__func__); }
- (void)setName:(NSString *)value { Stop(__func__); }
- (CGFloat)fieldOfView { Stop(__func__); }
- (void)setFieldOfView:(CGFloat)value { Stop(__func__); }
- (SCNCameraProjectionDirection)projectionDirection { Stop(__func__); }
- (void)setProjectionDirection:(SCNCameraProjectionDirection)value { Stop(__func__); }
- (CGFloat)focalLength { Stop(__func__); }
- (void)setFocalLength:(CGFloat)value { Stop(__func__); }
- (CGFloat)sensorHeight { Stop(__func__); }
- (void)setSensorHeight:(CGFloat)value { Stop(__func__); }
- (double)zNear { Stop(__func__); }
- (void)setZNear:(double)value { Stop(__func__); }
- (double)zFar { Stop(__func__); }
- (void)setZFar:(double)value { Stop(__func__); }
- (BOOL)automaticallyAdjustsZRange { Stop(__func__); }
- (void)setAutomaticallyAdjustsZRange:(BOOL)value { Stop(__func__); }
- (BOOL)usesOrthographicProjection { Stop(__func__); }
- (void)setUsesOrthographicProjection:(BOOL)value { Stop(__func__); }
- (double)orthographicScale { Stop(__func__); }
- (void)setOrthographicScale:(double)value { Stop(__func__); }
- (SCNMatrix4)projectionTransform { Stop(__func__); }
- (void)setProjectionTransform:(SCNMatrix4)value { Stop(__func__); }
- (SCNMatrix4)projectionTransformWithViewportSize:(CGSize)viewportSize { Stop(__func__); }
- (BOOL)wantsDepthOfField { Stop(__func__); }
- (void)setWantsDepthOfField:(BOOL)value { Stop(__func__); }
- (CGFloat)focusDistance { Stop(__func__); }
- (void)setFocusDistance:(CGFloat)value { Stop(__func__); }
- (NSInteger)focalBlurSampleCount { Stop(__func__); }
- (void)setFocalBlurSampleCount:(NSInteger)value { Stop(__func__); }
- (CGFloat)fStop { Stop(__func__); }
- (void)setFStop:(CGFloat)value { Stop(__func__); }
- (NSInteger)apertureBladeCount { Stop(__func__); }
- (void)setApertureBladeCount:(NSInteger)value { Stop(__func__); }
- (CGFloat)motionBlurIntensity { Stop(__func__); }
- (void)setMotionBlurIntensity:(CGFloat)value { Stop(__func__); }
- (CGFloat)screenSpaceAmbientOcclusionIntensity { Stop(__func__); }
- (void)setScreenSpaceAmbientOcclusionIntensity:(CGFloat)value { Stop(__func__); }
- (CGFloat)screenSpaceAmbientOcclusionRadius { Stop(__func__); }
- (void)setScreenSpaceAmbientOcclusionRadius:(CGFloat)value { Stop(__func__); }
- (CGFloat)screenSpaceAmbientOcclusionBias { Stop(__func__); }
- (void)setScreenSpaceAmbientOcclusionBias:(CGFloat)value { Stop(__func__); }
- (CGFloat)screenSpaceAmbientOcclusionDepthThreshold { Stop(__func__); }
- (void)setScreenSpaceAmbientOcclusionDepthThreshold:(CGFloat)value { Stop(__func__); }
- (CGFloat)screenSpaceAmbientOcclusionNormalThreshold { Stop(__func__); }
- (void)setScreenSpaceAmbientOcclusionNormalThreshold:(CGFloat)value { Stop(__func__); }
- (BOOL)wantsHDR { Stop(__func__); }
- (void)setWantsHDR:(BOOL)value { Stop(__func__); }
- (CGFloat)exposureOffset { Stop(__func__); }
- (void)setExposureOffset:(CGFloat)value { Stop(__func__); }
- (CGFloat)averageGray { Stop(__func__); }
- (void)setAverageGray:(CGFloat)value { Stop(__func__); }
- (CGFloat)whitePoint { Stop(__func__); }
- (void)setWhitePoint:(CGFloat)value { Stop(__func__); }
- (BOOL)wantsExposureAdaptation { Stop(__func__); }
- (void)setWantsExposureAdaptation:(BOOL)value { Stop(__func__); }
- (CGFloat)exposureAdaptationBrighteningSpeedFactor { Stop(__func__); }
- (void)setExposureAdaptationBrighteningSpeedFactor:(CGFloat)value { Stop(__func__); }
- (CGFloat)exposureAdaptationDarkeningSpeedFactor { Stop(__func__); }
- (void)setExposureAdaptationDarkeningSpeedFactor:(CGFloat)value { Stop(__func__); }
- (CGFloat)minimumExposure { Stop(__func__); }
- (void)setMinimumExposure:(CGFloat)value { Stop(__func__); }
- (CGFloat)maximumExposure { Stop(__func__); }
- (void)setMaximumExposure:(CGFloat)value { Stop(__func__); }
- (CGFloat)bloomThreshold { Stop(__func__); }
- (void)setBloomThreshold:(CGFloat)value { Stop(__func__); }
- (NSInteger)bloomIterationCount { Stop(__func__); }
- (void)setBloomIterationCount:(NSInteger)value { Stop(__func__); }
- (CGFloat)bloomIterationSpread { Stop(__func__); }
- (void)setBloomIterationSpread:(CGFloat)value { Stop(__func__); }
- (CGFloat)bloomIntensity { Stop(__func__); }
- (void)setBloomIntensity:(CGFloat)value { Stop(__func__); }
- (CGFloat)bloomBlurRadius { Stop(__func__); }
- (void)setBloomBlurRadius:(CGFloat)value { Stop(__func__); }
- (CGFloat)vignettingPower { Stop(__func__); }
- (void)setVignettingPower:(CGFloat)value { Stop(__func__); }
- (CGFloat)vignettingIntensity { Stop(__func__); }
- (void)setVignettingIntensity:(CGFloat)value { Stop(__func__); }
- (CGFloat)colorFringeStrength { Stop(__func__); }
- (void)setColorFringeStrength:(CGFloat)value { Stop(__func__); }
- (CGFloat)colorFringeIntensity { Stop(__func__); }
- (void)setColorFringeIntensity:(CGFloat)value { Stop(__func__); }
- (CGFloat)saturation { Stop(__func__); }
- (void)setSaturation:(CGFloat)value { Stop(__func__); }
- (CGFloat)contrast { Stop(__func__); }
- (void)setContrast:(CGFloat)value { Stop(__func__); }
- (CGFloat)grainIntensity { Stop(__func__); }
- (void)setGrainIntensity:(CGFloat)value { Stop(__func__); }
- (CGFloat)grainScale { Stop(__func__); }
- (void)setGrainScale:(CGFloat)value { Stop(__func__); }
- (BOOL)grainIsColored { Stop(__func__); }
- (void)setGrainIsColored:(BOOL)value { Stop(__func__); }
- (CGFloat)whiteBalanceTemperature { Stop(__func__); }
- (void)setWhiteBalanceTemperature:(CGFloat)value { Stop(__func__); }
- (CGFloat)whiteBalanceTint { Stop(__func__); }
- (void)setWhiteBalanceTint:(CGFloat)value { Stop(__func__); }
- (SCNMaterialProperty *)colorGrading { Stop(__func__); }
- (NSUInteger)categoryBitMask { Stop(__func__); }
- (void)setCategoryBitMask:(NSUInteger)value { Stop(__func__); }
+ (nonnull instancetype)cameraWithMDLCamera:(nonnull MDLCamera *)mdlCamera { Stop(__func__); }
- (CGFloat)focalBlurRadius { Stop(__func__); }
- (void)setFocalBlurRadius:(CGFloat)value { Stop(__func__); }
- (double)xFov { Stop(__func__); }
- (void)setXFov:(double)value { Stop(__func__); }
- (double)yFov { Stop(__func__); }
- (void)setYFov:(double)value { Stop(__func__); }
- (CGFloat)aperture { Stop(__func__); }
- (void)setAperture:(CGFloat)value { Stop(__func__); }
- (CGFloat)focalSize { Stop(__func__); }
- (void)setFocalSize:(CGFloat)value { Stop(__func__); }
- (CGFloat)focalDistance { Stop(__func__); }
- (void)setFocalDistance:(CGFloat)value { Stop(__func__); }
- (void)addAnimation:(nonnull id<SCNAnimation>)animation forKey:(nullable NSString *)key { Stop(__func__); }
- (void)addAnimationPlayer:(nonnull SCNAnimationPlayer *)player forKey:(nullable NSString *)key { Stop(__func__); }
- (void)removeAllAnimations { Stop(__func__); }
- (void)removeAllAnimationsWithBlendOutDuration:(CGFloat)duration { Stop(__func__); }
- (void)removeAnimationForKey:(nonnull NSString *)key { Stop(__func__); }
- (void)removeAnimationForKey:(nonnull NSString *)key blendOutDuration:(CGFloat)duration { Stop(__func__); }
- (NSArray<NSString *> *)animationKeys { Stop(__func__); }
- (nullable SCNAnimationPlayer *)animationPlayerForKey:(nonnull NSString *)key { Stop(__func__); }
- (void)removeAnimationForKey:(nonnull NSString *)key fadeOutDuration:(CGFloat)duration { Stop(__func__); }
- (nullable CAAnimation *)animationForKey:(nonnull NSString *)key { Stop(__func__); }
- (void)pauseAnimationForKey:(nonnull NSString *)key { Stop(__func__); }
- (void)resumeAnimationForKey:(nonnull NSString *)key { Stop(__func__); }
- (void)setSpeed:(CGFloat)speed forAnimationKey:(nonnull NSString *)key { Stop(__func__); }
- (BOOL)isAnimationForKeyPaused:(nonnull NSString *)key { Stop(__func__); }
- (SCNTechnique *)technique { Stop(__func__); }
- (void)setTechnique:(SCNTechnique *)value { Stop(__func__); }
- (nonnull id)copyWithZone:(nullable NSZone *)zone { Stop(__func__); }
- (void)encodeWithCoder:(nonnull NSCoder *)coder { Stop(__func__); }
- (nullable instancetype)initWithCoder:(nonnull NSCoder *)coder { Stop(__func__); }
+ (BOOL)supportsSecureCoding { Stop(__func__); }
@end

@implementation SCNCameraController
- (id<SCNCameraControllerDelegate>)delegate { Stop(__func__); }
- (void)setDelegate:(id<SCNCameraControllerDelegate>)value { Stop(__func__); }
- (SCNNode *)pointOfView { Stop(__func__); }
- (void)setPointOfView:(SCNNode *)value { Stop(__func__); }
- (SCNInteractionMode)interactionMode { Stop(__func__); }
- (void)setInteractionMode:(SCNInteractionMode)value { Stop(__func__); }
- (SCNVector3)target { Stop(__func__); }
- (void)setTarget:(SCNVector3)value { Stop(__func__); }
- (BOOL)automaticTarget { Stop(__func__); }
- (void)setAutomaticTarget:(BOOL)value { Stop(__func__); }
- (SCNVector3)worldUp { Stop(__func__); }
- (void)setWorldUp:(SCNVector3)value { Stop(__func__); }
- (BOOL)inertiaEnabled { Stop(__func__); }
- (void)setInertiaEnabled:(BOOL)value { Stop(__func__); }
- (float)inertiaFriction { Stop(__func__); }
- (void)setInertiaFriction:(float)value { Stop(__func__); }
- (BOOL)isInertiaRunning { Stop(__func__); }
- (float)minimumVerticalAngle { Stop(__func__); }
- (void)setMinimumVerticalAngle:(float)value { Stop(__func__); }
- (float)maximumVerticalAngle { Stop(__func__); }
- (void)setMaximumVerticalAngle:(float)value { Stop(__func__); }
- (float)minimumHorizontalAngle { Stop(__func__); }
- (void)setMinimumHorizontalAngle:(float)value { Stop(__func__); }
- (float)maximumHorizontalAngle { Stop(__func__); }
- (void)setMaximumHorizontalAngle:(float)value { Stop(__func__); }
- (void)translateInCameraSpaceByX:(float)deltaX Y:(float)deltaY Z:(float)deltaZ { Stop(__func__); }
- (void)frameNodes:(nonnull NSArray<SCNNode *> *)nodes { Stop(__func__); }
- (void)rotateByX:(float)deltaX Y:(float)deltaY { Stop(__func__); }
- (void)rollBy:(float)delta aroundScreenPoint:(CGPoint)point viewport:(CGSize)viewport { Stop(__func__); }
- (void)dollyBy:(float)delta onScreenPoint:(CGPoint)point viewport:(CGSize)viewport { Stop(__func__); }
- (void)rollAroundTarget:(float)delta { Stop(__func__); }
- (void)dollyToTarget:(float)delta { Stop(__func__); }
- (void)clearRoll { Stop(__func__); }
- (void)stopInertia { Stop(__func__); }
- (void)beginInteraction:(CGPoint)location withViewport:(CGSize)viewport { Stop(__func__); }
- (void)continueInteraction:(CGPoint)location withViewport:(CGSize)viewport sensitivity:(CGFloat)sensitivity { Stop(__func__); }
- (void)endInteraction:(CGPoint)location withViewport:(CGSize)viewport velocity:(CGPoint)velocity { Stop(__func__); }
@end

@implementation SCNCapsule
+ (nonnull instancetype)capsuleWithCapRadius:(CGFloat)capRadius height:(CGFloat)height { Stop(__func__); }
- (CGFloat)capRadius { Stop(__func__); }
- (void)setCapRadius:(CGFloat)value { Stop(__func__); }
- (CGFloat)height { Stop(__func__); }
- (void)setHeight:(CGFloat)value { Stop(__func__); }
- (NSInteger)radialSegmentCount { Stop(__func__); }
- (void)setRadialSegmentCount:(NSInteger)value { Stop(__func__); }
- (NSInteger)heightSegmentCount { Stop(__func__); }
- (void)setHeightSegmentCount:(NSInteger)value { Stop(__func__); }
- (NSInteger)capSegmentCount { Stop(__func__); }
- (void)setCapSegmentCount:(NSInteger)value { Stop(__func__); }
@end

@implementation SCNCone
+ (nonnull instancetype)coneWithTopRadius:(CGFloat)topRadius bottomRadius:(CGFloat)bottomRadius height:(CGFloat)height { Stop(__func__); }
- (CGFloat)topRadius { Stop(__func__); }
- (void)setTopRadius:(CGFloat)value { Stop(__func__); }
- (CGFloat)bottomRadius { Stop(__func__); }
- (void)setBottomRadius:(CGFloat)value { Stop(__func__); }
- (CGFloat)height { Stop(__func__); }
- (void)setHeight:(CGFloat)value { Stop(__func__); }
- (NSInteger)radialSegmentCount { Stop(__func__); }
- (void)setRadialSegmentCount:(NSInteger)value { Stop(__func__); }
- (NSInteger)heightSegmentCount { Stop(__func__); }
- (void)setHeightSegmentCount:(NSInteger)value { Stop(__func__); }
@end

@implementation SCNConstraint
- (BOOL)isEnabled { Stop(__func__); }
- (void)setEnabled:(BOOL)value { Stop(__func__); }
- (CGFloat)influenceFactor { Stop(__func__); }
- (void)setInfluenceFactor:(CGFloat)value { Stop(__func__); }
- (BOOL)isIncremental { Stop(__func__); }
- (void)setIncremental:(BOOL)value { Stop(__func__); }
- (nonnull id)copyWithZone:(nullable NSZone *)zone { Stop(__func__); }
- (void)encodeWithCoder:(nonnull NSCoder *)coder { Stop(__func__); }
- (nullable instancetype)initWithCoder:(nonnull NSCoder *)coder { Stop(__func__); }
+ (BOOL)supportsSecureCoding { Stop(__func__); }
- (void)addAnimation:(nonnull id<SCNAnimation>)animation forKey:(nullable NSString *)key { Stop(__func__); }
- (void)addAnimationPlayer:(nonnull SCNAnimationPlayer *)player forKey:(nullable NSString *)key { Stop(__func__); }
- (void)removeAllAnimations { Stop(__func__); }
- (void)removeAllAnimationsWithBlendOutDuration:(CGFloat)duration { Stop(__func__); }
- (void)removeAnimationForKey:(nonnull NSString *)key { Stop(__func__); }
- (void)removeAnimationForKey:(nonnull NSString *)key blendOutDuration:(CGFloat)duration { Stop(__func__); }
- (NSArray<NSString *> *)animationKeys { Stop(__func__); }
- (nullable SCNAnimationPlayer *)animationPlayerForKey:(nonnull NSString *)key { Stop(__func__); }
- (void)removeAnimationForKey:(nonnull NSString *)key fadeOutDuration:(CGFloat)duration { Stop(__func__); }
- (nullable CAAnimation *)animationForKey:(nonnull NSString *)key { Stop(__func__); }
- (void)pauseAnimationForKey:(nonnull NSString *)key { Stop(__func__); }
- (void)resumeAnimationForKey:(nonnull NSString *)key { Stop(__func__); }
- (void)setSpeed:(CGFloat)speed forAnimationKey:(nonnull NSString *)key { Stop(__func__); }
- (BOOL)isAnimationForKeyPaused:(nonnull NSString *)key { Stop(__func__); }
@end

@implementation SCNCylinder
+ (nonnull instancetype)cylinderWithRadius:(CGFloat)radius height:(CGFloat)height { Stop(__func__); }
- (CGFloat)radius { Stop(__func__); }
- (void)setRadius:(CGFloat)value { Stop(__func__); }
- (CGFloat)height { Stop(__func__); }
- (void)setHeight:(CGFloat)value { Stop(__func__); }
- (NSInteger)radialSegmentCount { Stop(__func__); }
- (void)setRadialSegmentCount:(NSInteger)value { Stop(__func__); }
- (NSInteger)heightSegmentCount { Stop(__func__); }
- (void)setHeightSegmentCount:(NSInteger)value { Stop(__func__); }
@end

@implementation SCNDistanceConstraint
+ (nonnull instancetype)distanceConstraintWithTarget:(nullable SCNNode *)target { Stop(__func__); }
- (SCNNode *)target { Stop(__func__); }
- (void)setTarget:(SCNNode *)value { Stop(__func__); }
- (CGFloat)minimumDistance { Stop(__func__); }
- (void)setMinimumDistance:(CGFloat)value { Stop(__func__); }
- (CGFloat)maximumDistance { Stop(__func__); }
- (void)setMaximumDistance:(CGFloat)value { Stop(__func__); }
@end

@implementation SCNFloor
+ (nonnull instancetype)floor { Stop(__func__); }
- (CGFloat)reflectivity { Stop(__func__); }
- (void)setReflectivity:(CGFloat)value { Stop(__func__); }
- (CGFloat)reflectionFalloffStart { Stop(__func__); }
- (void)setReflectionFalloffStart:(CGFloat)value { Stop(__func__); }
- (CGFloat)reflectionFalloffEnd { Stop(__func__); }
- (void)setReflectionFalloffEnd:(CGFloat)value { Stop(__func__); }
- (NSUInteger)reflectionCategoryBitMask { Stop(__func__); }
- (void)setReflectionCategoryBitMask:(NSUInteger)value { Stop(__func__); }
- (CGFloat)width { Stop(__func__); }
- (void)setWidth:(CGFloat)value { Stop(__func__); }
- (CGFloat)length { Stop(__func__); }
- (void)setLength:(CGFloat)value { Stop(__func__); }
- (CGFloat)reflectionResolutionScaleFactor { Stop(__func__); }
- (void)setReflectionResolutionScaleFactor:(CGFloat)value { Stop(__func__); }
@end

@implementation SCNGeometry
+ (nonnull instancetype)geometry { Stop(__func__); }
- (NSString *)name { Stop(__func__); }
- (void)setName:(NSString *)value { Stop(__func__); }
- (NSArray<SCNMaterial *> *)materials { Stop(__func__); }
- (void)setMaterials:(NSArray<SCNMaterial *> *)value { Stop(__func__); }
- (SCNMaterial *)firstMaterial { Stop(__func__); }
- (void)setFirstMaterial:(SCNMaterial *)value { Stop(__func__); }
- (void)insertMaterial:(nonnull SCNMaterial *)material atIndex:(NSUInteger)index { Stop(__func__); }
- (void)removeMaterialAtIndex:(NSUInteger)index { Stop(__func__); }
- (void)replaceMaterialAtIndex:(NSUInteger)index withMaterial:(nonnull SCNMaterial *)material { Stop(__func__); }
- (nullable SCNMaterial *)materialWithName:(nonnull NSString *)name { Stop(__func__); }
+ (nonnull instancetype)geometryWithSources:(nonnull NSArray<SCNGeometrySource *> *)sources elements:(nullable NSArray<SCNGeometryElement *> *)elements { Stop(__func__); }
+ (nonnull instancetype)geometryWithSources:(nonnull NSArray<SCNGeometrySource *> *)sources elements:(nullable NSArray<SCNGeometryElement *> *)elements sourceChannels:(nullable NSArray<NSNumber *> *)sourceChannels { Stop(__func__); }
- (NSArray<SCNGeometrySource *> *)geometrySources { Stop(__func__); }
- (nonnull NSArray<SCNGeometrySource *> *)geometrySourcesForSemantic:(nonnull SCNGeometrySourceSemantic)semantic { Stop(__func__); }
- (NSArray<SCNGeometryElement *> *)geometryElements { Stop(__func__); }
- (NSInteger)geometryElementCount { Stop(__func__); }
- (nonnull SCNGeometryElement *)geometryElementAtIndex:(NSInteger)elementIndex { Stop(__func__); }
- (NSArray<NSNumber *> *)geometrySourceChannels { Stop(__func__); }
- (NSArray<SCNLevelOfDetail *> *)levelsOfDetail { Stop(__func__); }
- (void)setLevelsOfDetail:(NSArray<SCNLevelOfDetail *> *)value { Stop(__func__); }
- (SCNGeometryTessellator *)tessellator { Stop(__func__); }
- (void)setTessellator:(SCNGeometryTessellator *)value { Stop(__func__); }
- (NSUInteger)subdivisionLevel { Stop(__func__); }
- (void)setSubdivisionLevel:(NSUInteger)value { Stop(__func__); }
- (BOOL)wantsAdaptiveSubdivision { Stop(__func__); }
- (void)setWantsAdaptiveSubdivision:(BOOL)value { Stop(__func__); }
- (SCNGeometryElement *)edgeCreasesElement { Stop(__func__); }
- (void)setEdgeCreasesElement:(SCNGeometryElement *)value { Stop(__func__); }
- (SCNGeometrySource *)edgeCreasesSource { Stop(__func__); }
- (void)setEdgeCreasesSource:(SCNGeometrySource *)value { Stop(__func__); }
+ (nonnull instancetype)geometryWithMDLMesh:(nonnull MDLMesh *)mdlMesh { Stop(__func__); }
- (void)addAnimation:(nonnull id<SCNAnimation>)animation forKey:(nullable NSString *)key { Stop(__func__); }
- (void)addAnimationPlayer:(nonnull SCNAnimationPlayer *)player forKey:(nullable NSString *)key { Stop(__func__); }
- (void)removeAllAnimations { Stop(__func__); }
- (void)removeAllAnimationsWithBlendOutDuration:(CGFloat)duration { Stop(__func__); }
- (void)removeAnimationForKey:(nonnull NSString *)key { Stop(__func__); }
- (void)removeAnimationForKey:(nonnull NSString *)key blendOutDuration:(CGFloat)duration { Stop(__func__); }
- (NSArray<NSString *> *)animationKeys { Stop(__func__); }
- (nullable SCNAnimationPlayer *)animationPlayerForKey:(nonnull NSString *)key { Stop(__func__); }
- (void)removeAnimationForKey:(nonnull NSString *)key fadeOutDuration:(CGFloat)duration { Stop(__func__); }
- (nullable CAAnimation *)animationForKey:(nonnull NSString *)key { Stop(__func__); }
- (void)pauseAnimationForKey:(nonnull NSString *)key { Stop(__func__); }
- (void)resumeAnimationForKey:(nonnull NSString *)key { Stop(__func__); }
- (void)setSpeed:(CGFloat)speed forAnimationKey:(nonnull NSString *)key { Stop(__func__); }
- (BOOL)isAnimationForKeyPaused:(nonnull NSString *)key { Stop(__func__); }
- (BOOL)getBoundingBoxMin:(nullable SCNVector3 *)min max:(nullable SCNVector3 *)max { Stop(__func__); }
- (void)setBoundingBoxMin:(nullable SCNVector3 *)min max:(nullable SCNVector3 *)max { Stop(__func__); }
- (BOOL)getBoundingSphereCenter:(nullable SCNVector3 *)center radius:(nullable CGFloat *)radius { Stop(__func__); }
- (nonnull id)copyWithZone:(nullable NSZone *)zone { Stop(__func__); }
- (void)encodeWithCoder:(nonnull NSCoder *)coder { Stop(__func__); }
- (nullable instancetype)initWithCoder:(nonnull NSCoder *)coder { Stop(__func__); }
+ (BOOL)supportsSecureCoding { Stop(__func__); }
@end

@implementation SCNGeometryElement
+ (nonnull instancetype)geometryElementWithData:(nullable NSData *)data primitiveType:(SCNGeometryPrimitiveType)primitiveType primitiveCount:(NSInteger)primitiveCount bytesPerIndex:(NSInteger)bytesPerIndex { Stop(__func__); }
+ (nonnull instancetype)geometryElementWithData:(nullable NSData *)data primitiveType:(SCNGeometryPrimitiveType)primitiveType primitiveCount:(NSInteger)primitiveCount indicesChannelCount:(NSInteger)indicesChannelCount interleavedIndicesChannels:(BOOL)interleavedIndicesChannels bytesPerIndex:(NSInteger)bytesPerIndex { Stop(__func__); }
+ (nonnull instancetype)geometryElementWithBuffer:(nonnull id<MTLBuffer>)buffer primitiveType:(SCNGeometryPrimitiveType)primitiveType primitiveCount:(NSInteger)primitiveCount bytesPerIndex:(NSInteger)bytesPerIndex { Stop(__func__); }
+ (nonnull instancetype)geometryElementWithBuffer:(nonnull id<MTLBuffer>)buffer primitiveType:(SCNGeometryPrimitiveType)primitiveType primitiveCount:(NSInteger)primitiveCount indicesChannelCount:(NSInteger)indicesChannelCount interleavedIndicesChannels:(BOOL)interleavedIndicesChannels bytesPerIndex:(NSInteger)bytesPerIndex { Stop(__func__); }
- (NSData *)data { Stop(__func__); }
- (SCNGeometryPrimitiveType)primitiveType { Stop(__func__); }
- (NSInteger)primitiveCount { Stop(__func__); }
- (BOOL)hasInterleavedIndicesChannels { Stop(__func__); }
- (NSInteger)indicesChannelCount { Stop(__func__); }
- (NSInteger)bytesPerIndex { Stop(__func__); }
- (NSRange)primitiveRange { Stop(__func__); }
- (void)setPrimitiveRange:(NSRange)value { Stop(__func__); }
- (CGFloat)pointSize { Stop(__func__); }
- (void)setPointSize:(CGFloat)value { Stop(__func__); }
- (CGFloat)minimumPointScreenSpaceRadius { Stop(__func__); }
- (void)setMinimumPointScreenSpaceRadius:(CGFloat)value { Stop(__func__); }
- (CGFloat)maximumPointScreenSpaceRadius { Stop(__func__); }
- (void)setMaximumPointScreenSpaceRadius:(CGFloat)value { Stop(__func__); }
+ (nonnull instancetype)geometryElementWithMDLSubmesh:(nonnull MDLSubmesh *)mdlSubMesh { Stop(__func__); }
- (void)encodeWithCoder:(nonnull NSCoder *)coder { Stop(__func__); }
- (nullable instancetype)initWithCoder:(nonnull NSCoder *)coder { Stop(__func__); }
+ (BOOL)supportsSecureCoding { Stop(__func__); }
@end

@implementation SCNGeometrySource
+ (nonnull instancetype)geometrySourceWithData:(nonnull NSData *)data semantic:(nonnull SCNGeometrySourceSemantic)semantic vectorCount:(NSInteger)vectorCount floatComponents:(BOOL)floatComponents componentsPerVector:(NSInteger)componentsPerVector bytesPerComponent:(NSInteger)bytesPerComponent dataOffset:(NSInteger)offset dataStride:(NSInteger)stride { Stop(__func__); }
+ (nonnull instancetype)geometrySourceWithVertices:(nonnull const SCNVector3 *)vertices count:(NSInteger)count { Stop(__func__); }
+ (nonnull instancetype)geometrySourceWithNormals:(nonnull const SCNVector3 *)normals count:(NSInteger)count { Stop(__func__); }
+ (nonnull instancetype)geometrySourceWithTextureCoordinates:(nonnull const CGPoint *)texcoord count:(NSInteger)count { Stop(__func__); }
+ (nonnull instancetype)geometrySourceWithBuffer:(nonnull id<MTLBuffer>)buffer vertexFormat:(MTLVertexFormat)vertexFormat semantic:(nonnull SCNGeometrySourceSemantic)semantic vertexCount:(NSInteger)vertexCount dataOffset:(NSInteger)offset dataStride:(NSInteger)stride { Stop(__func__); }
- (NSData *)data { Stop(__func__); }
- (SCNGeometrySourceSemantic)semantic { Stop(__func__); }
- (NSInteger)vectorCount { Stop(__func__); }
- (BOOL)floatComponents { Stop(__func__); }
- (NSInteger)componentsPerVector { Stop(__func__); }
- (NSInteger)bytesPerComponent { Stop(__func__); }
- (NSInteger)dataOffset { Stop(__func__); }
- (NSInteger)dataStride { Stop(__func__); }
- (void)encodeWithCoder:(nonnull NSCoder *)coder { Stop(__func__); }
- (nullable instancetype)initWithCoder:(nonnull NSCoder *)coder { Stop(__func__); }
+ (BOOL)supportsSecureCoding { Stop(__func__); }
@end

@implementation SCNGeometryTessellator
- (CGFloat)tessellationFactorScale { Stop(__func__); }
- (void)setTessellationFactorScale:(CGFloat)value { Stop(__func__); }
- (MTLTessellationPartitionMode)tessellationPartitionMode { Stop(__func__); }
- (void)setTessellationPartitionMode:(MTLTessellationPartitionMode)value { Stop(__func__); }
- (BOOL)isAdaptive { Stop(__func__); }
- (void)setAdaptive:(BOOL)value { Stop(__func__); }
- (BOOL)isScreenSpace { Stop(__func__); }
- (void)setScreenSpace:(BOOL)value { Stop(__func__); }
- (CGFloat)edgeTessellationFactor { Stop(__func__); }
- (void)setEdgeTessellationFactor:(CGFloat)value { Stop(__func__); }
- (CGFloat)insideTessellationFactor { Stop(__func__); }
- (void)setInsideTessellationFactor:(CGFloat)value { Stop(__func__); }
- (CGFloat)maximumEdgeLength { Stop(__func__); }
- (void)setMaximumEdgeLength:(CGFloat)value { Stop(__func__); }
- (SCNTessellationSmoothingMode)smoothingMode { Stop(__func__); }
- (void)setSmoothingMode:(SCNTessellationSmoothingMode)value { Stop(__func__); }
- (nonnull id)copyWithZone:(nullable NSZone *)zone { Stop(__func__); }
- (void)encodeWithCoder:(nonnull NSCoder *)coder { Stop(__func__); }
- (nullable instancetype)initWithCoder:(nonnull NSCoder *)coder { Stop(__func__); }
+ (BOOL)supportsSecureCoding { Stop(__func__); }
@end

@implementation SCNHitTestResult
- (SCNNode *)node { Stop(__func__); }
- (NSInteger)geometryIndex { Stop(__func__); }
- (NSInteger)faceIndex { Stop(__func__); }
- (SCNVector3)localCoordinates { Stop(__func__); }
- (SCNVector3)worldCoordinates { Stop(__func__); }
- (SCNVector3)localNormal { Stop(__func__); }
- (SCNVector3)worldNormal { Stop(__func__); }
- (SCNMatrix4)modelTransform { Stop(__func__); }
- (SCNNode *)boneNode { Stop(__func__); }
- (CGPoint)textureCoordinatesWithMappingChannel:(NSInteger)channel { Stop(__func__); }
- (simd_float3)simdLocalCoordinates { Stop(__func__); }
- (simd_float3)simdWorldCoordinates { Stop(__func__); }
- (simd_float3)simdLocalNormal { Stop(__func__); }
- (simd_float3)simdWorldNormal { Stop(__func__); }
- (simd_float4x4)simdModelTransform { Stop(__func__); }
@end

@implementation SCNIKConstraint
- (nonnull instancetype)initWithChainRootNode:(nonnull SCNNode *)chainRootNode { Stop(__func__); }
+ (nonnull instancetype)inverseKinematicsConstraintWithChainRootNode:(nonnull SCNNode *)chainRootNode { Stop(__func__); }
- (SCNNode *)chainRootNode { Stop(__func__); }
- (SCNVector3)targetPosition { Stop(__func__); }
- (void)setTargetPosition:(SCNVector3)value { Stop(__func__); }
- (void)setMaxAllowedRotationAngle:(CGFloat)angle forJoint:(nonnull SCNNode *)node { Stop(__func__); }
- (CGFloat)maxAllowedRotationAngleForJoint:(nonnull SCNNode *)node { Stop(__func__); }
@end

@implementation SCNLayer
- (SCNScene *)scene { Stop(__func__); }
- (void)setScene:(SCNScene *)value { Stop(__func__); }
- (void)presentScene:(nonnull SCNScene *)scene withTransition:(nonnull SKTransition *)transition incomingPointOfView:(nullable SCNNode *)pointOfView completionHandler:(nullable void (^)(void))completionHandler { Stop(__func__); }
- (NSTimeInterval)sceneTime { Stop(__func__); }
- (void)setSceneTime:(NSTimeInterval)value { Stop(__func__); }
- (id<SCNSceneRendererDelegate>)delegate { Stop(__func__); }
- (void)setDelegate:(id<SCNSceneRendererDelegate>)value { Stop(__func__); }
- (nonnull NSArray<SCNHitTestResult *> *)hitTest:(CGPoint)point options:(nullable NSDictionary<SCNHitTestOption,id> *)options { Stop(__func__); }
- (BOOL)isNodeInsideFrustum:(nonnull SCNNode *)node withPointOfView:(nonnull SCNNode *)pointOfView { Stop(__func__); }
- (nonnull NSArray<SCNNode *> *)nodesInsideFrustumWithPointOfView:(nonnull SCNNode *)pointOfView { Stop(__func__); }
- (SCNVector3)projectPoint:(SCNVector3)point { Stop(__func__); }
- (SCNVector3)unprojectPoint:(SCNVector3)point { Stop(__func__); }
- (BOOL)isPlaying { Stop(__func__); }
- (void)setPlaying:(BOOL)value { Stop(__func__); }
- (BOOL)loops { Stop(__func__); }
- (void)setLoops:(BOOL)value { Stop(__func__); }
- (SCNNode *)pointOfView { Stop(__func__); }
- (void)setPointOfView:(SCNNode *)value { Stop(__func__); }
- (BOOL)autoenablesDefaultLighting { Stop(__func__); }
- (void)setAutoenablesDefaultLighting:(BOOL)value { Stop(__func__); }
- (BOOL)isJitteringEnabled { Stop(__func__); }
- (void)setJitteringEnabled:(BOOL)value { Stop(__func__); }
- (BOOL)isTemporalAntialiasingEnabled { Stop(__func__); }
- (void)setTemporalAntialiasingEnabled:(BOOL)value { Stop(__func__); }
- (BOOL)prepareObject:(nonnull id)object shouldAbortBlock:(nullable BOOL (^)(void))block { Stop(__func__); }
- (void)prepareObjects:(nonnull NSArray *)objects withCompletionHandler:(nullable void (^)(BOOL))completionHandler { Stop(__func__); }
- (BOOL)showsStatistics { Stop(__func__); }
- (void)setShowsStatistics:(BOOL)value { Stop(__func__); }
- (SCNDebugOptions)debugOptions { Stop(__func__); }
- (void)setDebugOptions:(SCNDebugOptions)value { Stop(__func__); }
- (SKScene *)overlaySKScene { Stop(__func__); }
- (void)setOverlaySKScene:(SKScene *)value { Stop(__func__); }
- (SCNRenderingAPI)renderingAPI { Stop(__func__); }
- (CGColorSpaceRef)workingColorSpace { Stop(__func__); }
- (void *)context { Stop(__func__); }
- (id<MTLRenderCommandEncoder>)currentRenderCommandEncoder { Stop(__func__); }
- (MTLRenderPassDescriptor *)currentRenderPassDescriptor { Stop(__func__); }
- (id<MTLDevice>)device { Stop(__func__); }
- (MTLPixelFormat)colorPixelFormat { Stop(__func__); }
- (MTLPixelFormat)depthPixelFormat { Stop(__func__); }
- (MTLPixelFormat)stencilPixelFormat { Stop(__func__); }
- (id<MTLCommandQueue>)commandQueue { Stop(__func__); }
- (AVAudioEngine *)audioEngine { Stop(__func__); }
- (AVAudioEnvironmentNode *)audioEnvironmentNode { Stop(__func__); }
- (SCNNode *)audioListener { Stop(__func__); }
- (void)setAudioListener:(SCNNode *)value { Stop(__func__); }
- (CGRect)currentViewport { Stop(__func__); }
- (NSTimeInterval)currentTime { Stop(__func__); }
- (void)setCurrentTime:(NSTimeInterval)value { Stop(__func__); }
- (BOOL)usesReverseZ { Stop(__func__); }
- (void)setUsesReverseZ:(BOOL)value { Stop(__func__); }
- (SCNTechnique *)technique { Stop(__func__); }
- (void)setTechnique:(SCNTechnique *)value { Stop(__func__); }
@end

@implementation SCNLevelOfDetail
+ (nonnull instancetype)levelOfDetailWithGeometry:(nullable SCNGeometry *)geometry screenSpaceRadius:(CGFloat)radius { Stop(__func__); }
+ (nonnull instancetype)levelOfDetailWithGeometry:(nullable SCNGeometry *)geometry worldSpaceDistance:(CGFloat)distance { Stop(__func__); }
- (SCNGeometry *)geometry { Stop(__func__); }
- (CGFloat)screenSpaceRadius { Stop(__func__); }
- (CGFloat)worldSpaceDistance { Stop(__func__); }
- (nonnull id)copyWithZone:(nullable NSZone *)zone { Stop(__func__); }
- (void)encodeWithCoder:(nonnull NSCoder *)coder { Stop(__func__); }
- (nullable instancetype)initWithCoder:(nonnull NSCoder *)coder { Stop(__func__); }
+ (BOOL)supportsSecureCoding { Stop(__func__); }
@end

@implementation SCNLight
+ (nonnull instancetype)light { Stop(__func__); }
- (SCNLightType)type { Stop(__func__); }
- (void)setType:(SCNLightType)value { Stop(__func__); }
- (id)color { Stop(__func__); }
- (void)setColor:(id)value { Stop(__func__); }
- (CGFloat)temperature { Stop(__func__); }
- (void)setTemperature:(CGFloat)value { Stop(__func__); }
- (CGFloat)intensity { Stop(__func__); }
- (void)setIntensity:(CGFloat)value { Stop(__func__); }
- (NSString *)name { Stop(__func__); }
- (void)setName:(NSString *)value { Stop(__func__); }
- (BOOL)castsShadow { Stop(__func__); }
- (void)setCastsShadow:(BOOL)value { Stop(__func__); }
- (id)shadowColor { Stop(__func__); }
- (void)setShadowColor:(id)value { Stop(__func__); }
- (CGFloat)shadowRadius { Stop(__func__); }
- (void)setShadowRadius:(CGFloat)value { Stop(__func__); }
- (CGSize)shadowMapSize { Stop(__func__); }
- (void)setShadowMapSize:(CGSize)value { Stop(__func__); }
- (NSUInteger)shadowSampleCount { Stop(__func__); }
- (void)setShadowSampleCount:(NSUInteger)value { Stop(__func__); }
- (SCNShadowMode)shadowMode { Stop(__func__); }
- (void)setShadowMode:(SCNShadowMode)value { Stop(__func__); }
- (CGFloat)shadowBias { Stop(__func__); }
- (void)setShadowBias:(CGFloat)value { Stop(__func__); }
- (BOOL)automaticallyAdjustsShadowProjection { Stop(__func__); }
- (void)setAutomaticallyAdjustsShadowProjection:(BOOL)value { Stop(__func__); }
- (CGFloat)maximumShadowDistance { Stop(__func__); }
- (void)setMaximumShadowDistance:(CGFloat)value { Stop(__func__); }
- (BOOL)forcesBackFaceCasters { Stop(__func__); }
- (void)setForcesBackFaceCasters:(BOOL)value { Stop(__func__); }
- (BOOL)sampleDistributedShadowMaps { Stop(__func__); }
- (void)setSampleDistributedShadowMaps:(BOOL)value { Stop(__func__); }
- (NSUInteger)shadowCascadeCount { Stop(__func__); }
- (void)setShadowCascadeCount:(NSUInteger)value { Stop(__func__); }
- (CGFloat)shadowCascadeSplittingFactor { Stop(__func__); }
- (void)setShadowCascadeSplittingFactor:(CGFloat)value { Stop(__func__); }
- (CGFloat)orthographicScale { Stop(__func__); }
- (void)setOrthographicScale:(CGFloat)value { Stop(__func__); }
- (CGFloat)zNear { Stop(__func__); }
- (void)setZNear:(CGFloat)value { Stop(__func__); }
- (CGFloat)zFar { Stop(__func__); }
- (void)setZFar:(CGFloat)value { Stop(__func__); }
- (CGFloat)attenuationStartDistance { Stop(__func__); }
- (void)setAttenuationStartDistance:(CGFloat)value { Stop(__func__); }
- (CGFloat)attenuationEndDistance { Stop(__func__); }
- (void)setAttenuationEndDistance:(CGFloat)value { Stop(__func__); }
- (CGFloat)attenuationFalloffExponent { Stop(__func__); }
- (void)setAttenuationFalloffExponent:(CGFloat)value { Stop(__func__); }
- (CGFloat)spotInnerAngle { Stop(__func__); }
- (void)setSpotInnerAngle:(CGFloat)value { Stop(__func__); }
- (CGFloat)spotOuterAngle { Stop(__func__); }
- (void)setSpotOuterAngle:(CGFloat)value { Stop(__func__); }
- (NSURL *)IESProfileURL { Stop(__func__); }
- (void)setIESProfileURL:(NSURL *)value { Stop(__func__); }
- (NSData *)sphericalHarmonicsCoefficients { Stop(__func__); }
- (SCNLightProbeType)probeType { Stop(__func__); }
- (void)setProbeType:(SCNLightProbeType)value { Stop(__func__); }
- (SCNLightProbeUpdateType)probeUpdateType { Stop(__func__); }
- (void)setProbeUpdateType:(SCNLightProbeUpdateType)value { Stop(__func__); }
- (simd_float3)probeExtents { Stop(__func__); }
- (void)setProbeExtents:(simd_float3)value { Stop(__func__); }
- (simd_float3)probeOffset { Stop(__func__); }
- (void)setProbeOffset:(simd_float3)value { Stop(__func__); }
- (BOOL)parallaxCorrectionEnabled { Stop(__func__); }
- (void)setParallaxCorrectionEnabled:(BOOL)value { Stop(__func__); }
- (simd_float3)parallaxExtentsFactor { Stop(__func__); }
- (void)setParallaxExtentsFactor:(simd_float3)value { Stop(__func__); }
- (simd_float3)parallaxCenterOffset { Stop(__func__); }
- (void)setParallaxCenterOffset:(simd_float3)value { Stop(__func__); }
- (SCNMaterialProperty *)probeEnvironment { Stop(__func__); }
- (SCNLightAreaType)areaType { Stop(__func__); }
- (void)setAreaType:(SCNLightAreaType)value { Stop(__func__); }
- (simd_float3)areaExtents { Stop(__func__); }
- (void)setAreaExtents:(simd_float3)value { Stop(__func__); }
- (NSArray<NSValue *> *)areaPolygonVertices { Stop(__func__); }
- (void)setAreaPolygonVertices:(NSArray<NSValue *> *)value { Stop(__func__); }
- (BOOL)drawsArea { Stop(__func__); }
- (void)setDrawsArea:(BOOL)value { Stop(__func__); }
- (BOOL)doubleSided { Stop(__func__); }
- (void)setDoubleSided:(BOOL)value { Stop(__func__); }
- (SCNMaterialProperty *)gobo { Stop(__func__); }
- (NSUInteger)categoryBitMask { Stop(__func__); }
- (void)setCategoryBitMask:(NSUInteger)value { Stop(__func__); }
+ (nonnull instancetype)lightWithMDLLight:(nonnull MDLLight *)mdlLight { Stop(__func__); }
- (nullable id)attributeForKey:(nonnull NSString *)key { Stop(__func__); }
- (void)setAttribute:(nullable id)attribute forKey:(nonnull NSString *)key { Stop(__func__); }
- (void)addAnimation:(nonnull id<SCNAnimation>)animation forKey:(nullable NSString *)key { Stop(__func__); }
- (void)addAnimationPlayer:(nonnull SCNAnimationPlayer *)player forKey:(nullable NSString *)key { Stop(__func__); }
- (void)removeAllAnimations { Stop(__func__); }
- (void)removeAllAnimationsWithBlendOutDuration:(CGFloat)duration { Stop(__func__); }
- (void)removeAnimationForKey:(nonnull NSString *)key { Stop(__func__); }
- (void)removeAnimationForKey:(nonnull NSString *)key blendOutDuration:(CGFloat)duration { Stop(__func__); }
- (NSArray<NSString *> *)animationKeys { Stop(__func__); }
- (nullable SCNAnimationPlayer *)animationPlayerForKey:(nonnull NSString *)key { Stop(__func__); }
- (void)removeAnimationForKey:(nonnull NSString *)key fadeOutDuration:(CGFloat)duration { Stop(__func__); }
- (nullable CAAnimation *)animationForKey:(nonnull NSString *)key { Stop(__func__); }
- (void)pauseAnimationForKey:(nonnull NSString *)key { Stop(__func__); }
- (void)resumeAnimationForKey:(nonnull NSString *)key { Stop(__func__); }
- (void)setSpeed:(CGFloat)speed forAnimationKey:(nonnull NSString *)key { Stop(__func__); }
- (BOOL)isAnimationForKeyPaused:(nonnull NSString *)key { Stop(__func__); }
- (nonnull id)copyWithZone:(nullable NSZone *)zone { Stop(__func__); }
- (void)encodeWithCoder:(nonnull NSCoder *)coder { Stop(__func__); }
- (nullable instancetype)initWithCoder:(nonnull NSCoder *)coder { Stop(__func__); }
+ (BOOL)supportsSecureCoding { Stop(__func__); }
- (SCNTechnique *)technique { Stop(__func__); }
- (void)setTechnique:(SCNTechnique *)value { Stop(__func__); }
@end

@implementation SCNLookAtConstraint
+ (nonnull instancetype)lookAtConstraintWithTarget:(nullable SCNNode *)target { Stop(__func__); }
- (SCNNode *)target { Stop(__func__); }
- (void)setTarget:(SCNNode *)value { Stop(__func__); }
- (SCNVector3)targetOffset { Stop(__func__); }
- (void)setTargetOffset:(SCNVector3)value { Stop(__func__); }
- (SCNVector3)localFront { Stop(__func__); }
- (void)setLocalFront:(SCNVector3)value { Stop(__func__); }
- (SCNVector3)worldUp { Stop(__func__); }
- (void)setWorldUp:(SCNVector3)value { Stop(__func__); }
- (BOOL)gimbalLockEnabled { Stop(__func__); }
- (void)setGimbalLockEnabled:(BOOL)value { Stop(__func__); }
@end

@implementation SCNMaterial
+ (nonnull instancetype)material { Stop(__func__); }
- (NSString *)name { Stop(__func__); }
- (void)setName:(NSString *)value { Stop(__func__); }
- (SCNMaterialProperty *)diffuse { Stop(__func__); }
- (SCNMaterialProperty *)ambient { Stop(__func__); }
- (SCNMaterialProperty *)specular { Stop(__func__); }
- (SCNMaterialProperty *)emission { Stop(__func__); }
- (SCNMaterialProperty *)transparent { Stop(__func__); }
- (SCNMaterialProperty *)reflective { Stop(__func__); }
- (SCNMaterialProperty *)multiply { Stop(__func__); }
- (SCNMaterialProperty *)normal { Stop(__func__); }
- (SCNMaterialProperty *)displacement { Stop(__func__); }
- (SCNMaterialProperty *)ambientOcclusion { Stop(__func__); }
- (SCNMaterialProperty *)selfIllumination { Stop(__func__); }
- (SCNMaterialProperty *)metalness { Stop(__func__); }
- (SCNMaterialProperty *)roughness { Stop(__func__); }
- (SCNMaterialProperty *)clearCoat { Stop(__func__); }
- (SCNMaterialProperty *)clearCoatRoughness { Stop(__func__); }
- (SCNMaterialProperty *)clearCoatNormal { Stop(__func__); }
- (CGFloat)shininess { Stop(__func__); }
- (void)setShininess:(CGFloat)value { Stop(__func__); }
- (CGFloat)transparency { Stop(__func__); }
- (void)setTransparency:(CGFloat)value { Stop(__func__); }
- (SCNLightingModel)lightingModelName { Stop(__func__); }
- (void)setLightingModelName:(SCNLightingModel)value { Stop(__func__); }
- (BOOL)isLitPerPixel { Stop(__func__); }
- (void)setLitPerPixel:(BOOL)value { Stop(__func__); }
- (BOOL)isDoubleSided { Stop(__func__); }
- (void)setDoubleSided:(BOOL)value { Stop(__func__); }
- (SCNFillMode)fillMode { Stop(__func__); }
- (void)setFillMode:(SCNFillMode)value { Stop(__func__); }
- (SCNCullMode)cullMode { Stop(__func__); }
- (void)setCullMode:(SCNCullMode)value { Stop(__func__); }
- (SCNTransparencyMode)transparencyMode { Stop(__func__); }
- (void)setTransparencyMode:(SCNTransparencyMode)value { Stop(__func__); }
- (BOOL)locksAmbientWithDiffuse { Stop(__func__); }
- (void)setLocksAmbientWithDiffuse:(BOOL)value { Stop(__func__); }
- (BOOL)writesToDepthBuffer { Stop(__func__); }
- (void)setWritesToDepthBuffer:(BOOL)value { Stop(__func__); }
- (SCNColorMask)colorBufferWriteMask { Stop(__func__); }
- (void)setColorBufferWriteMask:(SCNColorMask)value { Stop(__func__); }
- (BOOL)readsFromDepthBuffer { Stop(__func__); }
- (void)setReadsFromDepthBuffer:(BOOL)value { Stop(__func__); }
- (CGFloat)fresnelExponent { Stop(__func__); }
- (void)setFresnelExponent:(CGFloat)value { Stop(__func__); }
- (SCNBlendMode)blendMode { Stop(__func__); }
- (void)setBlendMode:(SCNBlendMode)value { Stop(__func__); }
+ (nonnull instancetype)materialWithMDLMaterial:(nonnull MDLMaterial *)mdlMaterial { Stop(__func__); }
- (void)addAnimation:(nonnull id<SCNAnimation>)animation forKey:(nullable NSString *)key { Stop(__func__); }
- (void)addAnimationPlayer:(nonnull SCNAnimationPlayer *)player forKey:(nullable NSString *)key { Stop(__func__); }
- (void)removeAllAnimations { Stop(__func__); }
- (void)removeAllAnimationsWithBlendOutDuration:(CGFloat)duration { Stop(__func__); }
- (void)removeAnimationForKey:(nonnull NSString *)key { Stop(__func__); }
- (void)removeAnimationForKey:(nonnull NSString *)key blendOutDuration:(CGFloat)duration { Stop(__func__); }
- (NSArray<NSString *> *)animationKeys { Stop(__func__); }
- (nullable SCNAnimationPlayer *)animationPlayerForKey:(nonnull NSString *)key { Stop(__func__); }
- (void)removeAnimationForKey:(nonnull NSString *)key fadeOutDuration:(CGFloat)duration { Stop(__func__); }
- (nullable CAAnimation *)animationForKey:(nonnull NSString *)key { Stop(__func__); }
- (void)pauseAnimationForKey:(nonnull NSString *)key { Stop(__func__); }
- (void)resumeAnimationForKey:(nonnull NSString *)key { Stop(__func__); }
- (void)setSpeed:(CGFloat)speed forAnimationKey:(nonnull NSString *)key { Stop(__func__); }
- (BOOL)isAnimationForKeyPaused:(nonnull NSString *)key { Stop(__func__); }
- (nonnull id)copyWithZone:(nullable NSZone *)zone { Stop(__func__); }
- (void)encodeWithCoder:(nonnull NSCoder *)coder { Stop(__func__); }
- (nullable instancetype)initWithCoder:(nonnull NSCoder *)coder { Stop(__func__); }
+ (BOOL)supportsSecureCoding { Stop(__func__); }
@end

@implementation SCNMaterialProperty
+ (nonnull instancetype)materialPropertyWithContents:(nonnull id)contents { Stop(__func__); }
- (id)contents { Stop(__func__); }
- (void)setContents:(id)value { Stop(__func__); }
- (CGFloat)intensity { Stop(__func__); }
- (void)setIntensity:(CGFloat)value { Stop(__func__); }
- (SCNFilterMode)minificationFilter { Stop(__func__); }
- (void)setMinificationFilter:(SCNFilterMode)value { Stop(__func__); }
- (SCNFilterMode)magnificationFilter { Stop(__func__); }
- (void)setMagnificationFilter:(SCNFilterMode)value { Stop(__func__); }
- (SCNFilterMode)mipFilter { Stop(__func__); }
- (void)setMipFilter:(SCNFilterMode)value { Stop(__func__); }
- (SCNMatrix4)contentsTransform { Stop(__func__); }
- (void)setContentsTransform:(SCNMatrix4)value { Stop(__func__); }
- (SCNWrapMode)wrapS { Stop(__func__); }
- (void)setWrapS:(SCNWrapMode)value { Stop(__func__); }
- (SCNWrapMode)wrapT { Stop(__func__); }
- (void)setWrapT:(SCNWrapMode)value { Stop(__func__); }
- (NSInteger)mappingChannel { Stop(__func__); }
- (void)setMappingChannel:(NSInteger)value { Stop(__func__); }
- (SCNColorMask)textureComponents { Stop(__func__); }
- (void)setTextureComponents:(SCNColorMask)value { Stop(__func__); }
- (CGFloat)maxAnisotropy { Stop(__func__); }
- (void)setMaxAnisotropy:(CGFloat)value { Stop(__func__); }
+ (nullable id)precomputedLightingEnvironmentContentsWithURL:(nonnull NSURL *)url error:(NSError * _Nullable * _Nullable)error { Stop(__func__); }
+ (nullable id)precomputedLightingEnvironmentContentsWithData:(nonnull NSData *)data error:(NSError * _Nullable * _Nullable)error { Stop(__func__); }
+ (nullable NSData *)precomputedLightingEnvironmentDataForContents:(nonnull id)contents device:(nullable id<MTLDevice>)device error:(NSError * _Nullable * _Nullable)error { Stop(__func__); }
- (id)borderColor { Stop(__func__); }
- (void)setBorderColor:(id)value { Stop(__func__); }
- (void)addAnimation:(nonnull id<SCNAnimation>)animation forKey:(nullable NSString *)key { Stop(__func__); }
- (void)addAnimationPlayer:(nonnull SCNAnimationPlayer *)player forKey:(nullable NSString *)key { Stop(__func__); }
- (void)removeAllAnimations { Stop(__func__); }
- (void)removeAllAnimationsWithBlendOutDuration:(CGFloat)duration { Stop(__func__); }
- (void)removeAnimationForKey:(nonnull NSString *)key { Stop(__func__); }
- (void)removeAnimationForKey:(nonnull NSString *)key blendOutDuration:(CGFloat)duration { Stop(__func__); }
- (NSArray<NSString *> *)animationKeys { Stop(__func__); }
- (nullable SCNAnimationPlayer *)animationPlayerForKey:(nonnull NSString *)key { Stop(__func__); }
- (void)removeAnimationForKey:(nonnull NSString *)key fadeOutDuration:(CGFloat)duration { Stop(__func__); }
- (nullable CAAnimation *)animationForKey:(nonnull NSString *)key { Stop(__func__); }
- (void)pauseAnimationForKey:(nonnull NSString *)key { Stop(__func__); }
- (void)resumeAnimationForKey:(nonnull NSString *)key { Stop(__func__); }
- (void)setSpeed:(CGFloat)speed forAnimationKey:(nonnull NSString *)key { Stop(__func__); }
- (BOOL)isAnimationForKeyPaused:(nonnull NSString *)key { Stop(__func__); }
- (void)encodeWithCoder:(nonnull NSCoder *)coder { Stop(__func__); }
- (nullable instancetype)initWithCoder:(nonnull NSCoder *)coder { Stop(__func__); }
+ (BOOL)supportsSecureCoding { Stop(__func__); }
@end

@implementation SCNMorpher
- (NSArray<SCNGeometry *> *)targets { Stop(__func__); }
- (void)setTargets:(NSArray<SCNGeometry *> *)value { Stop(__func__); }
- (NSArray<NSNumber *> *)weights { Stop(__func__); }
- (void)setWeights:(NSArray<NSNumber *> *)value { Stop(__func__); }
- (void)setWeight:(CGFloat)weight forTargetAtIndex:(NSUInteger)targetIndex { Stop(__func__); }
- (CGFloat)weightForTargetAtIndex:(NSUInteger)targetIndex { Stop(__func__); }
- (void)setWeight:(CGFloat)weight forTargetNamed:(nonnull NSString *)targetName { Stop(__func__); }
- (CGFloat)weightForTargetNamed:(nonnull NSString *)targetName { Stop(__func__); }
- (SCNMorpherCalculationMode)calculationMode { Stop(__func__); }
- (void)setCalculationMode:(SCNMorpherCalculationMode)value { Stop(__func__); }
- (BOOL)unifiesNormals { Stop(__func__); }
- (void)setUnifiesNormals:(BOOL)value { Stop(__func__); }
- (void)addAnimation:(nonnull id<SCNAnimation>)animation forKey:(nullable NSString *)key { Stop(__func__); }
- (void)addAnimationPlayer:(nonnull SCNAnimationPlayer *)player forKey:(nullable NSString *)key { Stop(__func__); }
- (void)removeAllAnimations { Stop(__func__); }
- (void)removeAllAnimationsWithBlendOutDuration:(CGFloat)duration { Stop(__func__); }
- (void)removeAnimationForKey:(nonnull NSString *)key { Stop(__func__); }
- (void)removeAnimationForKey:(nonnull NSString *)key blendOutDuration:(CGFloat)duration { Stop(__func__); }
- (NSArray<NSString *> *)animationKeys { Stop(__func__); }
- (nullable SCNAnimationPlayer *)animationPlayerForKey:(nonnull NSString *)key { Stop(__func__); }
- (void)removeAnimationForKey:(nonnull NSString *)key fadeOutDuration:(CGFloat)duration { Stop(__func__); }
- (nullable CAAnimation *)animationForKey:(nonnull NSString *)key { Stop(__func__); }
- (void)pauseAnimationForKey:(nonnull NSString *)key { Stop(__func__); }
- (void)resumeAnimationForKey:(nonnull NSString *)key { Stop(__func__); }
- (void)setSpeed:(CGFloat)speed forAnimationKey:(nonnull NSString *)key { Stop(__func__); }
- (BOOL)isAnimationForKeyPaused:(nonnull NSString *)key { Stop(__func__); }
- (void)encodeWithCoder:(nonnull NSCoder *)coder { Stop(__func__); }
- (nullable instancetype)initWithCoder:(nonnull NSCoder *)coder { Stop(__func__); }
+ (BOOL)supportsSecureCoding { Stop(__func__); }
@end

@implementation SCNNode
+ (nonnull instancetype)node { Stop(__func__); }
+ (nonnull SCNNode *)nodeWithGeometry:(nullable SCNGeometry *)geometry { Stop(__func__); }
- (nonnull instancetype)clone { Stop(__func__); }
- (nonnull instancetype)flattenedClone { Stop(__func__); }
- (NSString *)name { Stop(__func__); }
- (void)setName:(NSString *)value { Stop(__func__); }
- (SCNLight *)light { Stop(__func__); }
- (void)setLight:(SCNLight *)value { Stop(__func__); }
- (SCNCamera *)camera { Stop(__func__); }
- (void)setCamera:(SCNCamera *)value { Stop(__func__); }
- (SCNGeometry *)geometry { Stop(__func__); }
- (void)setGeometry:(SCNGeometry *)value { Stop(__func__); }
- (SCNSkinner *)skinner { Stop(__func__); }
- (void)setSkinner:(SCNSkinner *)value { Stop(__func__); }
- (SCNMorpher *)morpher { Stop(__func__); }
- (void)setMorpher:(SCNMorpher *)value { Stop(__func__); }
- (SCNMatrix4)transform { Stop(__func__); }
- (void)setTransform:(SCNMatrix4)value { Stop(__func__); }
- (SCNMatrix4)worldTransform { Stop(__func__); }
- (void)setWorldTransform:(SCNMatrix4)worldTransform { Stop(__func__); }
- (SCNVector3)position { Stop(__func__); }
- (void)setPosition:(SCNVector3)value { Stop(__func__); }
- (SCNVector3)worldPosition { Stop(__func__); }
- (void)setWorldPosition:(SCNVector3)value { Stop(__func__); }
- (SCNVector4)rotation { Stop(__func__); }
- (void)setRotation:(SCNVector4)value { Stop(__func__); }
- (SCNQuaternion)orientation { Stop(__func__); }
- (void)setOrientation:(SCNQuaternion)value { Stop(__func__); }
- (SCNQuaternion)worldOrientation { Stop(__func__); }
- (void)setWorldOrientation:(SCNQuaternion)value { Stop(__func__); }
- (SCNVector3)eulerAngles { Stop(__func__); }
- (void)setEulerAngles:(SCNVector3)value { Stop(__func__); }
- (SCNVector3)scale { Stop(__func__); }
- (void)setScale:(SCNVector3)value { Stop(__func__); }
- (SCNMatrix4)pivot { Stop(__func__); }
- (void)setPivot:(SCNMatrix4)value { Stop(__func__); }
- (BOOL)isHidden { Stop(__func__); }
- (void)setHidden:(BOOL)value { Stop(__func__); }
- (CGFloat)opacity { Stop(__func__); }
- (void)setOpacity:(CGFloat)value { Stop(__func__); }
- (NSInteger)renderingOrder { Stop(__func__); }
- (void)setRenderingOrder:(NSInteger)value { Stop(__func__); }
- (BOOL)castsShadow { Stop(__func__); }
- (void)setCastsShadow:(BOOL)value { Stop(__func__); }
- (SCNMovabilityHint)movabilityHint { Stop(__func__); }
- (void)setMovabilityHint:(SCNMovabilityHint)value { Stop(__func__); }
- (SCNNode *)parentNode { Stop(__func__); }
- (NSArray<SCNNode *> *)childNodes { Stop(__func__); }
- (void)addChildNode:(nonnull SCNNode *)child { Stop(__func__); }
- (void)insertChildNode:(nonnull SCNNode *)child atIndex:(NSUInteger)index { Stop(__func__); }
- (void)removeFromParentNode { Stop(__func__); }
- (void)replaceChildNode:(nonnull SCNNode *)oldChild with:(nonnull SCNNode *)newChild { Stop(__func__); }
- (nullable SCNNode *)childNodeWithName:(nonnull NSString *)name recursively:(BOOL)recursively { Stop(__func__); }
- (nonnull NSArray<SCNNode *> *)childNodesPassingTest:(nonnull BOOL (^)(SCNNode * _Nonnull __strong, BOOL * _Nonnull))predicate { Stop(__func__); }
- (void)enumerateChildNodesUsingBlock:(nonnull void (^)(SCNNode * _Nonnull __strong, BOOL * _Nonnull))block { Stop(__func__); }
- (void)enumerateHierarchyUsingBlock:(nonnull void (^)(SCNNode * _Nonnull __strong, BOOL * _Nonnull))block { Stop(__func__); }
- (SCNVector3)convertPosition:(SCNVector3)position toNode:(nullable SCNNode *)node { Stop(__func__); }
- (SCNVector3)convertPosition:(SCNVector3)position fromNode:(nullable SCNNode *)node { Stop(__func__); }
- (SCNVector3)convertVector:(SCNVector3)vector toNode:(nullable SCNNode *)node { Stop(__func__); }
- (SCNVector3)convertVector:(SCNVector3)vector fromNode:(nullable SCNNode *)node { Stop(__func__); }
- (SCNMatrix4)convertTransform:(SCNMatrix4)transform toNode:(nullable SCNNode *)node { Stop(__func__); }
- (SCNMatrix4)convertTransform:(SCNMatrix4)transform fromNode:(nullable SCNNode *)node { Stop(__func__); }
- (SCNPhysicsBody *)physicsBody { Stop(__func__); }
- (void)setPhysicsBody:(SCNPhysicsBody *)value { Stop(__func__); }
- (SCNPhysicsField *)physicsField { Stop(__func__); }
- (void)setPhysicsField:(SCNPhysicsField *)value { Stop(__func__); }
- (NSArray<SCNConstraint *> *)constraints { Stop(__func__); }
- (void)setConstraints:(NSArray<SCNConstraint *> *)value { Stop(__func__); }
- (NSArray<CIFilter *> *)filters { Stop(__func__); }
- (void)setFilters:(NSArray<CIFilter *> *)value { Stop(__func__); }
- (SCNNode *)presentationNode { Stop(__func__); }
- (BOOL)isPaused { Stop(__func__); }
- (void)setPaused:(BOOL)value { Stop(__func__); }
- (id<SCNNodeRendererDelegate>)rendererDelegate { Stop(__func__); }
- (void)setRendererDelegate:(id<SCNNodeRendererDelegate>)value { Stop(__func__); }
- (nonnull NSArray<SCNHitTestResult *> *)hitTestWithSegmentFromPoint:(SCNVector3)pointA toPoint:(SCNVector3)pointB options:(nullable NSDictionary<NSString *,id> *)options { Stop(__func__); }
- (NSUInteger)categoryBitMask { Stop(__func__); }
- (void)setCategoryBitMask:(NSUInteger)value { Stop(__func__); }
+ (nonnull instancetype)nodeWithMDLObject:(nonnull MDLObject *)mdlObject { Stop(__func__); }
- (void)addAudioPlayer:(nonnull SCNAudioPlayer *)player { Stop(__func__); }
- (void)removeAllAudioPlayers { Stop(__func__); }
- (void)removeAudioPlayer:(nonnull SCNAudioPlayer *)player { Stop(__func__); }
- (NSArray<SCNAudioPlayer *> *)audioPlayers { Stop(__func__); }
+ (SCNVector3)localUp { Stop(__func__); }
+ (SCNVector3)localRight { Stop(__func__); }
+ (SCNVector3)localFront { Stop(__func__); }
- (SCNVector3)worldUp { Stop(__func__); }
- (SCNVector3)worldRight { Stop(__func__); }
- (SCNVector3)worldFront { Stop(__func__); }
- (void)lookAt:(SCNVector3)worldTarget { Stop(__func__); }
- (void)lookAt:(SCNVector3)worldTarget up:(SCNVector3)worldUp localFront:(SCNVector3)localFront { Stop(__func__); }
- (void)localTranslateBy:(SCNVector3)translation { Stop(__func__); }
- (void)localRotateBy:(SCNQuaternion)rotation { Stop(__func__); }
- (void)rotateBy:(SCNQuaternion)worldRotation aroundTarget:(SCNVector3)worldTarget { Stop(__func__); }
- (simd_float4x4)simdTransform { Stop(__func__); }
- (void)setSimdTransform:(simd_float4x4)value { Stop(__func__); }
- (simd_float3)simdPosition { Stop(__func__); }
- (void)setSimdPosition:(simd_float3)value { Stop(__func__); }
- (simd_float4)simdRotation { Stop(__func__); }
- (void)setSimdRotation:(simd_float4)value { Stop(__func__); }
- (simd_quatf)simdOrientation { Stop(__func__); }
- (void)setSimdOrientation:(simd_quatf)value { Stop(__func__); }
- (simd_float3)simdEulerAngles { Stop(__func__); }
- (void)setSimdEulerAngles:(simd_float3)value { Stop(__func__); }
- (simd_float3)simdScale { Stop(__func__); }
- (void)setSimdScale:(simd_float3)value { Stop(__func__); }
- (simd_float4x4)simdPivot { Stop(__func__); }
- (void)setSimdPivot:(simd_float4x4)value { Stop(__func__); }
- (simd_float3)simdWorldPosition { Stop(__func__); }
- (void)setSimdWorldPosition:(simd_float3)value { Stop(__func__); }
- (simd_quatf)simdWorldOrientation { Stop(__func__); }
- (void)setSimdWorldOrientation:(simd_quatf)value { Stop(__func__); }
- (simd_float4x4)simdWorldTransform { Stop(__func__); }
- (void)setSimdWorldTransform:(simd_float4x4)value { Stop(__func__); }
- (simd_float3)simdConvertPosition:(simd_float3)position toNode:(nullable SCNNode *)node { Stop(__func__); }
- (simd_float3)simdConvertPosition:(simd_float3)position fromNode:(nullable SCNNode *)node { Stop(__func__); }
- (simd_float3)simdConvertVector:(simd_float3)vector toNode:(nullable SCNNode *)node { Stop(__func__); }
- (simd_float3)simdConvertVector:(simd_float3)vector fromNode:(nullable SCNNode *)node { Stop(__func__); }
- (simd_float4x4)simdConvertTransform:(simd_float4x4)transform toNode:(nullable SCNNode *)node { Stop(__func__); }
- (simd_float4x4)simdConvertTransform:(simd_float4x4)transform fromNode:(nullable SCNNode *)node { Stop(__func__); }
+ (simd_float3)simdLocalUp { Stop(__func__); }
+ (simd_float3)simdLocalRight { Stop(__func__); }
+ (simd_float3)simdLocalFront { Stop(__func__); }
- (simd_float3)simdWorldUp { Stop(__func__); }
- (simd_float3)simdWorldRight { Stop(__func__); }
- (simd_float3)simdWorldFront { Stop(__func__); }
- (void)simdLookAt:(simd_float3)worldTarget { Stop(__func__); }
- (void)simdLookAt:(simd_float3)worldTarget up:(simd_float3)worldUp localFront:(simd_float3)localFront { Stop(__func__); }
- (void)simdLocalTranslateBy:(simd_float3)translation { Stop(__func__); }
- (void)simdLocalRotateBy:(simd_quatf)rotation { Stop(__func__); }
- (void)simdRotateBy:(simd_quatf)worldRotation aroundTarget:(simd_float3)worldTarget { Stop(__func__); }
- (SCNNodeFocusBehavior)focusBehavior { Stop(__func__); }
- (void)setFocusBehavior:(SCNNodeFocusBehavior)value { Stop(__func__); }
- (void)addParticleSystem:(nonnull SCNParticleSystem *)system { Stop(__func__); }
- (void)removeAllParticleSystems { Stop(__func__); }
- (void)removeParticleSystem:(nonnull SCNParticleSystem *)system { Stop(__func__); }
- (NSArray<SCNParticleSystem *> *)particleSystems { Stop(__func__); }
- (nonnull id)copyWithZone:(nullable NSZone *)zone { Stop(__func__); }
- (void)encodeWithCoder:(nonnull NSCoder *)coder { Stop(__func__); }
- (nullable instancetype)initWithCoder:(nonnull NSCoder *)coder { Stop(__func__); }
+ (BOOL)supportsSecureCoding { Stop(__func__); }
- (void)addAnimation:(nonnull id<SCNAnimation>)animation forKey:(nullable NSString *)key { Stop(__func__); }
- (void)addAnimationPlayer:(nonnull SCNAnimationPlayer *)player forKey:(nullable NSString *)key { Stop(__func__); }
- (void)removeAllAnimations { Stop(__func__); }
- (void)removeAllAnimationsWithBlendOutDuration:(CGFloat)duration { Stop(__func__); }
- (void)removeAnimationForKey:(nonnull NSString *)key { Stop(__func__); }
- (void)removeAnimationForKey:(nonnull NSString *)key blendOutDuration:(CGFloat)duration { Stop(__func__); }
- (NSArray<NSString *> *)animationKeys { Stop(__func__); }
- (nullable SCNAnimationPlayer *)animationPlayerForKey:(nonnull NSString *)key { Stop(__func__); }
- (void)removeAnimationForKey:(nonnull NSString *)key fadeOutDuration:(CGFloat)duration { Stop(__func__); }
- (nullable CAAnimation *)animationForKey:(nonnull NSString *)key { Stop(__func__); }
- (void)pauseAnimationForKey:(nonnull NSString *)key { Stop(__func__); }
- (void)resumeAnimationForKey:(nonnull NSString *)key { Stop(__func__); }
- (void)setSpeed:(CGFloat)speed forAnimationKey:(nonnull NSString *)key { Stop(__func__); }
- (BOOL)isAnimationForKeyPaused:(nonnull NSString *)key { Stop(__func__); }
- (void)runAction:(nonnull SCNAction *)action { Stop(__func__); }
- (void)runAction:(nonnull SCNAction *)action completionHandler:(nullable void (^)(void))block { Stop(__func__); }
- (void)runAction:(nonnull SCNAction *)action forKey:(nullable NSString *)key { Stop(__func__); }
- (void)runAction:(nonnull SCNAction *)action forKey:(nullable NSString *)key completionHandler:(nullable void (^)(void))block { Stop(__func__); }
- (BOOL)hasActions { Stop(__func__); }
- (nullable SCNAction *)actionForKey:(nonnull NSString *)key { Stop(__func__); }
- (void)removeActionForKey:(nonnull NSString *)key { Stop(__func__); }
- (void)removeAllActions { Stop(__func__); }
- (NSArray<NSString *> *)actionKeys { Stop(__func__); }
- (BOOL)getBoundingBoxMin:(nullable SCNVector3 *)min max:(nullable SCNVector3 *)max { Stop(__func__); }
- (void)setBoundingBoxMin:(nullable SCNVector3 *)min max:(nullable SCNVector3 *)max { Stop(__func__); }
- (BOOL)getBoundingSphereCenter:(nullable SCNVector3 *)center radius:(nullable CGFloat *)radius { Stop(__func__); }
@end

@implementation SCNParticlePropertyController
+ (nonnull instancetype)controllerWithAnimation:(nonnull CAAnimation *)animation { Stop(__func__); }
- (CAAnimation *)animation { Stop(__func__); }
- (void)setAnimation:(CAAnimation *)value { Stop(__func__); }
- (SCNParticleInputMode)inputMode { Stop(__func__); }
- (void)setInputMode:(SCNParticleInputMode)value { Stop(__func__); }
- (CGFloat)inputScale { Stop(__func__); }
- (void)setInputScale:(CGFloat)value { Stop(__func__); }
- (CGFloat)inputBias { Stop(__func__); }
- (void)setInputBias:(CGFloat)value { Stop(__func__); }
- (SCNNode *)inputOrigin { Stop(__func__); }
- (void)setInputOrigin:(SCNNode *)value { Stop(__func__); }
- (SCNParticleProperty)inputProperty { Stop(__func__); }
- (void)setInputProperty:(SCNParticleProperty)value { Stop(__func__); }
- (void)encodeWithCoder:(nonnull NSCoder *)coder { Stop(__func__); }
- (nullable instancetype)initWithCoder:(nonnull NSCoder *)coder { Stop(__func__); }
+ (BOOL)supportsSecureCoding { Stop(__func__); }
- (nonnull id)copyWithZone:(nullable NSZone *)zone { Stop(__func__); }
@end

@implementation SCNParticleSystem
+ (nonnull instancetype)particleSystem { Stop(__func__); }
+ (nullable instancetype)particleSystemNamed:(nonnull NSString *)name inDirectory:(nullable NSString *)directory { Stop(__func__); }
- (CGFloat)emissionDuration { Stop(__func__); }
- (void)setEmissionDuration:(CGFloat)value { Stop(__func__); }
- (CGFloat)emissionDurationVariation { Stop(__func__); }
- (void)setEmissionDurationVariation:(CGFloat)value { Stop(__func__); }
- (CGFloat)idleDuration { Stop(__func__); }
- (void)setIdleDuration:(CGFloat)value { Stop(__func__); }
- (CGFloat)idleDurationVariation { Stop(__func__); }
- (void)setIdleDurationVariation:(CGFloat)value { Stop(__func__); }
- (BOOL)loops { Stop(__func__); }
- (void)setLoops:(BOOL)value { Stop(__func__); }
- (CGFloat)birthRate { Stop(__func__); }
- (void)setBirthRate:(CGFloat)value { Stop(__func__); }
- (CGFloat)birthRateVariation { Stop(__func__); }
- (void)setBirthRateVariation:(CGFloat)value { Stop(__func__); }
- (CGFloat)warmupDuration { Stop(__func__); }
- (void)setWarmupDuration:(CGFloat)value { Stop(__func__); }
- (SCNGeometry *)emitterShape { Stop(__func__); }
- (void)setEmitterShape:(SCNGeometry *)value { Stop(__func__); }
- (SCNParticleBirthLocation)birthLocation { Stop(__func__); }
- (void)setBirthLocation:(SCNParticleBirthLocation)value { Stop(__func__); }
- (SCNParticleBirthDirection)birthDirection { Stop(__func__); }
- (void)setBirthDirection:(SCNParticleBirthDirection)value { Stop(__func__); }
- (CGFloat)spreadingAngle { Stop(__func__); }
- (void)setSpreadingAngle:(CGFloat)value { Stop(__func__); }
- (SCNVector3)emittingDirection { Stop(__func__); }
- (void)setEmittingDirection:(SCNVector3)value { Stop(__func__); }
- (SCNVector3)orientationDirection { Stop(__func__); }
- (void)setOrientationDirection:(SCNVector3)value { Stop(__func__); }
- (SCNVector3)acceleration { Stop(__func__); }
- (void)setAcceleration:(SCNVector3)value { Stop(__func__); }
- (BOOL)isLocal { Stop(__func__); }
- (void)setLocal:(BOOL)value { Stop(__func__); }
- (CGFloat)particleAngle { Stop(__func__); }
- (void)setParticleAngle:(CGFloat)value { Stop(__func__); }
- (CGFloat)particleAngleVariation { Stop(__func__); }
- (void)setParticleAngleVariation:(CGFloat)value { Stop(__func__); }
- (CGFloat)particleVelocity { Stop(__func__); }
- (void)setParticleVelocity:(CGFloat)value { Stop(__func__); }
- (CGFloat)particleVelocityVariation { Stop(__func__); }
- (void)setParticleVelocityVariation:(CGFloat)value { Stop(__func__); }
- (CGFloat)particleAngularVelocity { Stop(__func__); }
- (void)setParticleAngularVelocity:(CGFloat)value { Stop(__func__); }
- (CGFloat)particleAngularVelocityVariation { Stop(__func__); }
- (void)setParticleAngularVelocityVariation:(CGFloat)value { Stop(__func__); }
- (CGFloat)particleLifeSpan { Stop(__func__); }
- (void)setParticleLifeSpan:(CGFloat)value { Stop(__func__); }
- (CGFloat)particleLifeSpanVariation { Stop(__func__); }
- (void)setParticleLifeSpanVariation:(CGFloat)value { Stop(__func__); }
- (SCNParticleSystem *)systemSpawnedOnDying { Stop(__func__); }
- (void)setSystemSpawnedOnDying:(SCNParticleSystem *)value { Stop(__func__); }
- (SCNParticleSystem *)systemSpawnedOnCollision { Stop(__func__); }
- (void)setSystemSpawnedOnCollision:(SCNParticleSystem *)value { Stop(__func__); }
- (SCNParticleSystem *)systemSpawnedOnLiving { Stop(__func__); }
- (void)setSystemSpawnedOnLiving:(SCNParticleSystem *)value { Stop(__func__); }
- (id)particleImage { Stop(__func__); }
- (void)setParticleImage:(id)value { Stop(__func__); }
- (NSUInteger)imageSequenceColumnCount { Stop(__func__); }
- (void)setImageSequenceColumnCount:(NSUInteger)value { Stop(__func__); }
- (NSUInteger)imageSequenceRowCount { Stop(__func__); }
- (void)setImageSequenceRowCount:(NSUInteger)value { Stop(__func__); }
- (CGFloat)imageSequenceInitialFrame { Stop(__func__); }
- (void)setImageSequenceInitialFrame:(CGFloat)value { Stop(__func__); }
- (CGFloat)imageSequenceInitialFrameVariation { Stop(__func__); }
- (void)setImageSequenceInitialFrameVariation:(CGFloat)value { Stop(__func__); }
- (CGFloat)imageSequenceFrameRate { Stop(__func__); }
- (void)setImageSequenceFrameRate:(CGFloat)value { Stop(__func__); }
- (CGFloat)imageSequenceFrameRateVariation { Stop(__func__); }
- (void)setImageSequenceFrameRateVariation:(CGFloat)value { Stop(__func__); }
- (SCNParticleImageSequenceAnimationMode)imageSequenceAnimationMode { Stop(__func__); }
- (void)setImageSequenceAnimationMode:(SCNParticleImageSequenceAnimationMode)value { Stop(__func__); }
- (NSColor *)particleColor { Stop(__func__); }
- (void)setParticleColor:(NSColor *)value { Stop(__func__); }
- (SCNVector4)particleColorVariation { Stop(__func__); }
- (void)setParticleColorVariation:(SCNVector4)value { Stop(__func__); }
- (CGFloat)particleSize { Stop(__func__); }
- (void)setParticleSize:(CGFloat)value { Stop(__func__); }
- (CGFloat)particleSizeVariation { Stop(__func__); }
- (void)setParticleSizeVariation:(CGFloat)value { Stop(__func__); }
- (CGFloat)particleIntensity { Stop(__func__); }
- (void)setParticleIntensity:(CGFloat)value { Stop(__func__); }
- (CGFloat)particleIntensityVariation { Stop(__func__); }
- (void)setParticleIntensityVariation:(CGFloat)value { Stop(__func__); }
- (SCNParticleBlendMode)blendMode { Stop(__func__); }
- (void)setBlendMode:(SCNParticleBlendMode)value { Stop(__func__); }
- (BOOL)isBlackPassEnabled { Stop(__func__); }
- (void)setBlackPassEnabled:(BOOL)value { Stop(__func__); }
- (SCNParticleOrientationMode)orientationMode { Stop(__func__); }
- (void)setOrientationMode:(SCNParticleOrientationMode)value { Stop(__func__); }
- (SCNParticleSortingMode)sortingMode { Stop(__func__); }
- (void)setSortingMode:(SCNParticleSortingMode)value { Stop(__func__); }
- (BOOL)isLightingEnabled { Stop(__func__); }
- (void)setLightingEnabled:(BOOL)value { Stop(__func__); }
- (BOOL)affectedByGravity { Stop(__func__); }
- (void)setAffectedByGravity:(BOOL)value { Stop(__func__); }
- (BOOL)affectedByPhysicsFields { Stop(__func__); }
- (void)setAffectedByPhysicsFields:(BOOL)value { Stop(__func__); }
- (BOOL)particleDiesOnCollision { Stop(__func__); }
- (void)setParticleDiesOnCollision:(BOOL)value { Stop(__func__); }
- (NSArray<SCNNode *> *)colliderNodes { Stop(__func__); }
- (void)setColliderNodes:(NSArray<SCNNode *> *)value { Stop(__func__); }
- (CGFloat)particleMass { Stop(__func__); }
- (void)setParticleMass:(CGFloat)value { Stop(__func__); }
- (CGFloat)particleMassVariation { Stop(__func__); }
- (void)setParticleMassVariation:(CGFloat)value { Stop(__func__); }
- (CGFloat)particleBounce { Stop(__func__); }
- (void)setParticleBounce:(CGFloat)value { Stop(__func__); }
- (CGFloat)particleBounceVariation { Stop(__func__); }
- (void)setParticleBounceVariation:(CGFloat)value { Stop(__func__); }
- (CGFloat)particleFriction { Stop(__func__); }
- (void)setParticleFriction:(CGFloat)value { Stop(__func__); }
- (CGFloat)particleFrictionVariation { Stop(__func__); }
- (void)setParticleFrictionVariation:(CGFloat)value { Stop(__func__); }
- (CGFloat)particleCharge { Stop(__func__); }
- (void)setParticleCharge:(CGFloat)value { Stop(__func__); }
- (CGFloat)particleChargeVariation { Stop(__func__); }
- (void)setParticleChargeVariation:(CGFloat)value { Stop(__func__); }
- (CGFloat)dampingFactor { Stop(__func__); }
- (void)setDampingFactor:(CGFloat)value { Stop(__func__); }
- (CGFloat)speedFactor { Stop(__func__); }
- (void)setSpeedFactor:(CGFloat)value { Stop(__func__); }
- (CGFloat)stretchFactor { Stop(__func__); }
- (void)setStretchFactor:(CGFloat)value { Stop(__func__); }
- (CGFloat)fresnelExponent { Stop(__func__); }
- (void)setFresnelExponent:(CGFloat)value { Stop(__func__); }
- (BOOL)writesToDepthBuffer { Stop(__func__); }
- (void)setWritesToDepthBuffer:(BOOL)value { Stop(__func__); }
- (NSDictionary<SCNParticleProperty,SCNParticlePropertyController *> *)propertyControllers { Stop(__func__); }
- (void)setPropertyControllers:(NSDictionary<SCNParticleProperty,SCNParticlePropertyController *> *)value { Stop(__func__); }
- (void)reset { Stop(__func__); }
- (void)handleEvent:(SCNParticleEvent)event forProperties:(nonnull NSArray<SCNParticleProperty> *)properties withBlock:(nonnull SCNParticleEventBlock)block { Stop(__func__); }
- (void)addModifierForProperties:(nonnull NSArray<SCNParticleProperty> *)properties atStage:(SCNParticleModifierStage)stage withBlock:(nonnull SCNParticleModifierBlock)block { Stop(__func__); }
- (void)removeModifiersOfStage:(SCNParticleModifierStage)stage { Stop(__func__); }
- (void)removeAllModifiers { Stop(__func__); }
- (nonnull id)copyWithZone:(nullable NSZone *)zone { Stop(__func__); }
- (void)encodeWithCoder:(nonnull NSCoder *)coder { Stop(__func__); }
- (nullable instancetype)initWithCoder:(nonnull NSCoder *)coder { Stop(__func__); }
+ (BOOL)supportsSecureCoding { Stop(__func__); }
- (void)addAnimation:(nonnull id<SCNAnimation>)animation forKey:(nullable NSString *)key { Stop(__func__); }
- (void)addAnimationPlayer:(nonnull SCNAnimationPlayer *)player forKey:(nullable NSString *)key { Stop(__func__); }
- (void)removeAllAnimations { Stop(__func__); }
- (void)removeAllAnimationsWithBlendOutDuration:(CGFloat)duration { Stop(__func__); }
- (void)removeAnimationForKey:(nonnull NSString *)key { Stop(__func__); }
- (void)removeAnimationForKey:(nonnull NSString *)key blendOutDuration:(CGFloat)duration { Stop(__func__); }
- (NSArray<NSString *> *)animationKeys { Stop(__func__); }
- (nullable SCNAnimationPlayer *)animationPlayerForKey:(nonnull NSString *)key { Stop(__func__); }
- (void)removeAnimationForKey:(nonnull NSString *)key fadeOutDuration:(CGFloat)duration { Stop(__func__); }
- (nullable CAAnimation *)animationForKey:(nonnull NSString *)key { Stop(__func__); }
- (void)pauseAnimationForKey:(nonnull NSString *)key { Stop(__func__); }
- (void)resumeAnimationForKey:(nonnull NSString *)key { Stop(__func__); }
- (void)setSpeed:(CGFloat)speed forAnimationKey:(nonnull NSString *)key { Stop(__func__); }
- (BOOL)isAnimationForKeyPaused:(nonnull NSString *)key { Stop(__func__); }
@end

@implementation SCNPhysicsBallSocketJoint
+ (nonnull instancetype)jointWithBodyA:(nonnull SCNPhysicsBody *)bodyA anchorA:(SCNVector3)anchorA bodyB:(nonnull SCNPhysicsBody *)bodyB anchorB:(SCNVector3)anchorB { Stop(__func__); }
+ (nonnull instancetype)jointWithBody:(nonnull SCNPhysicsBody *)body anchor:(SCNVector3)anchor { Stop(__func__); }
- (SCNPhysicsBody *)bodyA { Stop(__func__); }
- (SCNVector3)anchorA { Stop(__func__); }
- (void)setAnchorA:(SCNVector3)value { Stop(__func__); }
- (SCNPhysicsBody *)bodyB { Stop(__func__); }
- (SCNVector3)anchorB { Stop(__func__); }
- (void)setAnchorB:(SCNVector3)value { Stop(__func__); }
@end

@implementation SCNPhysicsBehavior
- (void)encodeWithCoder:(nonnull NSCoder *)coder { Stop(__func__); }
- (nullable instancetype)initWithCoder:(nonnull NSCoder *)coder { Stop(__func__); }
+ (BOOL)supportsSecureCoding { Stop(__func__); }
@end

@implementation SCNPhysicsBody
+ (nonnull instancetype)staticBody { Stop(__func__); }
+ (nonnull instancetype)dynamicBody { Stop(__func__); }
+ (nonnull instancetype)kinematicBody { Stop(__func__); }
+ (nonnull instancetype)bodyWithType:(SCNPhysicsBodyType)type shape:(nullable SCNPhysicsShape *)shape { Stop(__func__); }
- (SCNPhysicsBodyType)type { Stop(__func__); }
- (void)setType:(SCNPhysicsBodyType)value { Stop(__func__); }
- (CGFloat)mass { Stop(__func__); }
- (void)setMass:(CGFloat)value { Stop(__func__); }
- (SCNVector3)momentOfInertia { Stop(__func__); }
- (void)setMomentOfInertia:(SCNVector3)value { Stop(__func__); }
- (BOOL)usesDefaultMomentOfInertia { Stop(__func__); }
- (void)setUsesDefaultMomentOfInertia:(BOOL)value { Stop(__func__); }
- (CGFloat)charge { Stop(__func__); }
- (void)setCharge:(CGFloat)value { Stop(__func__); }
- (CGFloat)friction { Stop(__func__); }
- (void)setFriction:(CGFloat)value { Stop(__func__); }
- (CGFloat)restitution { Stop(__func__); }
- (void)setRestitution:(CGFloat)value { Stop(__func__); }
- (CGFloat)rollingFriction { Stop(__func__); }
- (void)setRollingFriction:(CGFloat)value { Stop(__func__); }
- (SCNPhysicsShape *)physicsShape { Stop(__func__); }
- (void)setPhysicsShape:(SCNPhysicsShape *)value { Stop(__func__); }
- (BOOL)isResting { Stop(__func__); }
- (BOOL)allowsResting { Stop(__func__); }
- (void)setAllowsResting:(BOOL)value { Stop(__func__); }
- (SCNVector3)velocity { Stop(__func__); }
- (void)setVelocity:(SCNVector3)value { Stop(__func__); }
- (SCNVector4)angularVelocity { Stop(__func__); }
- (void)setAngularVelocity:(SCNVector4)value { Stop(__func__); }
- (CGFloat)damping { Stop(__func__); }
- (void)setDamping:(CGFloat)value { Stop(__func__); }
- (CGFloat)angularDamping { Stop(__func__); }
- (void)setAngularDamping:(CGFloat)value { Stop(__func__); }
- (SCNVector3)velocityFactor { Stop(__func__); }
- (void)setVelocityFactor:(SCNVector3)value { Stop(__func__); }
- (SCNVector3)angularVelocityFactor { Stop(__func__); }
- (void)setAngularVelocityFactor:(SCNVector3)value { Stop(__func__); }
- (NSUInteger)categoryBitMask { Stop(__func__); }
- (void)setCategoryBitMask:(NSUInteger)value { Stop(__func__); }
- (NSUInteger)collisionBitMask { Stop(__func__); }
- (void)setCollisionBitMask:(NSUInteger)value { Stop(__func__); }
- (NSUInteger)contactTestBitMask { Stop(__func__); }
- (void)setContactTestBitMask:(NSUInteger)value { Stop(__func__); }
- (BOOL)isAffectedByGravity { Stop(__func__); }
- (void)setAffectedByGravity:(BOOL)value { Stop(__func__); }
- (void)applyForce:(SCNVector3)direction impulse:(BOOL)impulse { Stop(__func__); }
- (void)applyForce:(SCNVector3)direction atPosition:(SCNVector3)position impulse:(BOOL)impulse { Stop(__func__); }
- (void)applyTorque:(SCNVector4)torque impulse:(BOOL)impulse { Stop(__func__); }
- (void)clearAllForces { Stop(__func__); }
- (void)resetTransform { Stop(__func__); }
- (void)setResting:(BOOL)resting { Stop(__func__); }
- (CGFloat)continuousCollisionDetectionThreshold { Stop(__func__); }
- (void)setContinuousCollisionDetectionThreshold:(CGFloat)value { Stop(__func__); }
- (SCNVector3)centerOfMassOffset { Stop(__func__); }
- (void)setCenterOfMassOffset:(SCNVector3)value { Stop(__func__); }
- (CGFloat)linearRestingThreshold { Stop(__func__); }
- (void)setLinearRestingThreshold:(CGFloat)value { Stop(__func__); }
- (CGFloat)angularRestingThreshold { Stop(__func__); }
- (void)setAngularRestingThreshold:(CGFloat)value { Stop(__func__); }
- (nonnull id)copyWithZone:(nullable NSZone *)zone { Stop(__func__); }
- (void)encodeWithCoder:(nonnull NSCoder *)coder { Stop(__func__); }
- (nullable instancetype)initWithCoder:(nonnull NSCoder *)coder { Stop(__func__); }
+ (BOOL)supportsSecureCoding { Stop(__func__); }
@end

@implementation SCNPhysicsConeTwistJoint
+ (nonnull instancetype)jointWithBodyA:(nonnull SCNPhysicsBody *)bodyA frameA:(SCNMatrix4)frameA bodyB:(nonnull SCNPhysicsBody *)bodyB frameB:(SCNMatrix4)frameB { Stop(__func__); }
+ (nonnull instancetype)jointWithBody:(nonnull SCNPhysicsBody *)body frame:(SCNMatrix4)frame { Stop(__func__); }
- (SCNPhysicsBody *)bodyA { Stop(__func__); }
- (SCNMatrix4)frameA { Stop(__func__); }
- (void)setFrameA:(SCNMatrix4)value { Stop(__func__); }
- (SCNPhysicsBody *)bodyB { Stop(__func__); }
- (SCNMatrix4)frameB { Stop(__func__); }
- (void)setFrameB:(SCNMatrix4)value { Stop(__func__); }
- (CGFloat)maximumAngularLimit1 { Stop(__func__); }
- (void)setMaximumAngularLimit1:(CGFloat)value { Stop(__func__); }
- (CGFloat)maximumAngularLimit2 { Stop(__func__); }
- (void)setMaximumAngularLimit2:(CGFloat)value { Stop(__func__); }
- (CGFloat)maximumTwistAngle { Stop(__func__); }
- (void)setMaximumTwistAngle:(CGFloat)value { Stop(__func__); }
@end

@implementation SCNPhysicsContact
- (SCNNode *)nodeA { Stop(__func__); }
- (SCNNode *)nodeB { Stop(__func__); }
- (SCNVector3)contactPoint { Stop(__func__); }
- (SCNVector3)contactNormal { Stop(__func__); }
- (CGFloat)collisionImpulse { Stop(__func__); }
- (CGFloat)penetrationDistance { Stop(__func__); }
- (CGFloat)sweepTestFraction { Stop(__func__); }
@end

@implementation SCNPhysicsField
- (CGFloat)strength { Stop(__func__); }
- (void)setStrength:(CGFloat)value { Stop(__func__); }
- (CGFloat)falloffExponent { Stop(__func__); }
- (void)setFalloffExponent:(CGFloat)value { Stop(__func__); }
- (CGFloat)minimumDistance { Stop(__func__); }
- (void)setMinimumDistance:(CGFloat)value { Stop(__func__); }
- (BOOL)isActive { Stop(__func__); }
- (void)setActive:(BOOL)value { Stop(__func__); }
- (BOOL)isExclusive { Stop(__func__); }
- (void)setExclusive:(BOOL)value { Stop(__func__); }
- (SCNVector3)halfExtent { Stop(__func__); }
- (void)setHalfExtent:(SCNVector3)value { Stop(__func__); }
- (BOOL)usesEllipsoidalExtent { Stop(__func__); }
- (void)setUsesEllipsoidalExtent:(BOOL)value { Stop(__func__); }
- (SCNPhysicsFieldScope)scope { Stop(__func__); }
- (void)setScope:(SCNPhysicsFieldScope)value { Stop(__func__); }
- (SCNVector3)offset { Stop(__func__); }
- (void)setOffset:(SCNVector3)value { Stop(__func__); }
- (SCNVector3)direction { Stop(__func__); }
- (void)setDirection:(SCNVector3)value { Stop(__func__); }
- (NSUInteger)categoryBitMask { Stop(__func__); }
- (void)setCategoryBitMask:(NSUInteger)value { Stop(__func__); }
+ (nonnull SCNPhysicsField *)dragField { Stop(__func__); }
+ (nonnull SCNPhysicsField *)vortexField { Stop(__func__); }
+ (nonnull SCNPhysicsField *)radialGravityField { Stop(__func__); }
+ (nonnull SCNPhysicsField *)linearGravityField { Stop(__func__); }
+ (nonnull SCNPhysicsField *)noiseFieldWithSmoothness:(CGFloat)smoothness animationSpeed:(CGFloat)speed { Stop(__func__); }
+ (nonnull SCNPhysicsField *)turbulenceFieldWithSmoothness:(CGFloat)smoothness animationSpeed:(CGFloat)speed { Stop(__func__); }
+ (nonnull SCNPhysicsField *)springField { Stop(__func__); }
+ (nonnull SCNPhysicsField *)electricField { Stop(__func__); }
+ (nonnull SCNPhysicsField *)magneticField { Stop(__func__); }
+ (nonnull SCNPhysicsField *)customFieldWithEvaluationBlock:(nonnull SCNFieldForceEvaluator)block { Stop(__func__); }
- (nonnull id)copyWithZone:(nullable NSZone *)zone { Stop(__func__); }
- (void)encodeWithCoder:(nonnull NSCoder *)coder { Stop(__func__); }
- (nullable instancetype)initWithCoder:(nonnull NSCoder *)coder { Stop(__func__); }
+ (BOOL)supportsSecureCoding { Stop(__func__); }
@end

@implementation SCNPhysicsHingeJoint
+ (nonnull instancetype)jointWithBodyA:(nonnull SCNPhysicsBody *)bodyA axisA:(SCNVector3)axisA anchorA:(SCNVector3)anchorA bodyB:(nonnull SCNPhysicsBody *)bodyB axisB:(SCNVector3)axisB anchorB:(SCNVector3)anchorB { Stop(__func__); }
+ (nonnull instancetype)jointWithBody:(nonnull SCNPhysicsBody *)body axis:(SCNVector3)axis anchor:(SCNVector3)anchor { Stop(__func__); }
- (SCNPhysicsBody *)bodyA { Stop(__func__); }
- (SCNVector3)axisA { Stop(__func__); }
- (void)setAxisA:(SCNVector3)value { Stop(__func__); }
- (SCNVector3)anchorA { Stop(__func__); }
- (void)setAnchorA:(SCNVector3)value { Stop(__func__); }
- (SCNPhysicsBody *)bodyB { Stop(__func__); }
- (SCNVector3)axisB { Stop(__func__); }
- (void)setAxisB:(SCNVector3)value { Stop(__func__); }
- (SCNVector3)anchorB { Stop(__func__); }
- (void)setAnchorB:(SCNVector3)value { Stop(__func__); }
@end

@implementation SCNPhysicsShape
+ (nonnull instancetype)shapeWithGeometry:(nonnull SCNGeometry *)geometry options:(nullable NSDictionary<SCNPhysicsShapeOption,id> *)options { Stop(__func__); }
+ (nonnull instancetype)shapeWithNode:(nonnull SCNNode *)node options:(nullable NSDictionary<SCNPhysicsShapeOption,id> *)options { Stop(__func__); }
+ (nonnull instancetype)shapeWithShapes:(nonnull NSArray<SCNPhysicsShape *> *)shapes transforms:(nullable NSArray<NSValue *> *)transforms { Stop(__func__); }
- (NSDictionary<SCNPhysicsShapeOption,id> *)options { Stop(__func__); }
- (id)sourceObject { Stop(__func__); }
- (NSArray<NSValue *> *)transforms { Stop(__func__); }
- (nonnull id)copyWithZone:(nullable NSZone *)zone { Stop(__func__); }
- (void)encodeWithCoder:(nonnull NSCoder *)coder { Stop(__func__); }
- (nullable instancetype)initWithCoder:(nonnull NSCoder *)coder { Stop(__func__); }
+ (BOOL)supportsSecureCoding { Stop(__func__); }
@end

@implementation SCNPhysicsSliderJoint
+ (nonnull instancetype)jointWithBodyA:(nonnull SCNPhysicsBody *)bodyA axisA:(SCNVector3)axisA anchorA:(SCNVector3)anchorA bodyB:(nonnull SCNPhysicsBody *)bodyB axisB:(SCNVector3)axisB anchorB:(SCNVector3)anchorB { Stop(__func__); }
+ (nonnull instancetype)jointWithBody:(nonnull SCNPhysicsBody *)body axis:(SCNVector3)axis anchor:(SCNVector3)anchor { Stop(__func__); }
- (SCNPhysicsBody *)bodyA { Stop(__func__); }
- (SCNVector3)axisA { Stop(__func__); }
- (void)setAxisA:(SCNVector3)value { Stop(__func__); }
- (SCNVector3)anchorA { Stop(__func__); }
- (void)setAnchorA:(SCNVector3)value { Stop(__func__); }
- (SCNPhysicsBody *)bodyB { Stop(__func__); }
- (SCNVector3)axisB { Stop(__func__); }
- (void)setAxisB:(SCNVector3)value { Stop(__func__); }
- (SCNVector3)anchorB { Stop(__func__); }
- (void)setAnchorB:(SCNVector3)value { Stop(__func__); }
- (CGFloat)minimumLinearLimit { Stop(__func__); }
- (void)setMinimumLinearLimit:(CGFloat)value { Stop(__func__); }
- (CGFloat)maximumLinearLimit { Stop(__func__); }
- (void)setMaximumLinearLimit:(CGFloat)value { Stop(__func__); }
- (CGFloat)minimumAngularLimit { Stop(__func__); }
- (void)setMinimumAngularLimit:(CGFloat)value { Stop(__func__); }
- (CGFloat)maximumAngularLimit { Stop(__func__); }
- (void)setMaximumAngularLimit:(CGFloat)value { Stop(__func__); }
- (CGFloat)motorTargetLinearVelocity { Stop(__func__); }
- (void)setMotorTargetLinearVelocity:(CGFloat)value { Stop(__func__); }
- (CGFloat)motorMaximumForce { Stop(__func__); }
- (void)setMotorMaximumForce:(CGFloat)value { Stop(__func__); }
- (CGFloat)motorTargetAngularVelocity { Stop(__func__); }
- (void)setMotorTargetAngularVelocity:(CGFloat)value { Stop(__func__); }
- (CGFloat)motorMaximumTorque { Stop(__func__); }
- (void)setMotorMaximumTorque:(CGFloat)value { Stop(__func__); }
@end

@implementation SCNPhysicsVehicle
+ (nonnull instancetype)vehicleWithChassisBody:(nonnull SCNPhysicsBody *)chassisBody wheels:(nonnull NSArray<SCNPhysicsVehicleWheel *> *)wheels { Stop(__func__); }
- (CGFloat)speedInKilometersPerHour { Stop(__func__); }
- (NSArray<SCNPhysicsVehicleWheel *> *)wheels { Stop(__func__); }
- (SCNPhysicsBody *)chassisBody { Stop(__func__); }
- (void)applyEngineForce:(CGFloat)value forWheelAtIndex:(NSInteger)index { Stop(__func__); }
- (void)setSteeringAngle:(CGFloat)value forWheelAtIndex:(NSInteger)index { Stop(__func__); }
- (void)applyBrakingForce:(CGFloat)value forWheelAtIndex:(NSInteger)index { Stop(__func__); }
@end

@implementation SCNPhysicsVehicleWheel
+ (nonnull instancetype)wheelWithNode:(nonnull SCNNode *)node { Stop(__func__); }
- (SCNNode *)node { Stop(__func__); }
- (CGFloat)suspensionStiffness { Stop(__func__); }
- (void)setSuspensionStiffness:(CGFloat)value { Stop(__func__); }
- (CGFloat)suspensionCompression { Stop(__func__); }
- (void)setSuspensionCompression:(CGFloat)value { Stop(__func__); }
- (CGFloat)suspensionDamping { Stop(__func__); }
- (void)setSuspensionDamping:(CGFloat)value { Stop(__func__); }
- (CGFloat)maximumSuspensionTravel { Stop(__func__); }
- (void)setMaximumSuspensionTravel:(CGFloat)value { Stop(__func__); }
- (CGFloat)frictionSlip { Stop(__func__); }
- (void)setFrictionSlip:(CGFloat)value { Stop(__func__); }
- (CGFloat)maximumSuspensionForce { Stop(__func__); }
- (void)setMaximumSuspensionForce:(CGFloat)value { Stop(__func__); }
- (SCNVector3)connectionPosition { Stop(__func__); }
- (void)setConnectionPosition:(SCNVector3)value { Stop(__func__); }
- (SCNVector3)steeringAxis { Stop(__func__); }
- (void)setSteeringAxis:(SCNVector3)value { Stop(__func__); }
- (SCNVector3)axle { Stop(__func__); }
- (void)setAxle:(SCNVector3)value { Stop(__func__); }
- (CGFloat)radius { Stop(__func__); }
- (void)setRadius:(CGFloat)value { Stop(__func__); }
- (CGFloat)suspensionRestLength { Stop(__func__); }
- (void)setSuspensionRestLength:(CGFloat)value { Stop(__func__); }
- (nonnull id)copyWithZone:(nullable NSZone *)zone { Stop(__func__); }
- (void)encodeWithCoder:(nonnull NSCoder *)coder { Stop(__func__); }
- (nullable instancetype)initWithCoder:(nonnull NSCoder *)coder { Stop(__func__); }
+ (BOOL)supportsSecureCoding { Stop(__func__); }
@end

@implementation SCNPhysicsWorld
- (SCNVector3)gravity { Stop(__func__); }
- (void)setGravity:(SCNVector3)value { Stop(__func__); }
- (CGFloat)speed { Stop(__func__); }
- (void)setSpeed:(CGFloat)value { Stop(__func__); }
- (NSTimeInterval)timeStep { Stop(__func__); }
- (void)setTimeStep:(NSTimeInterval)value { Stop(__func__); }
- (id<SCNPhysicsContactDelegate>)contactDelegate { Stop(__func__); }
- (void)setContactDelegate:(id<SCNPhysicsContactDelegate>)value { Stop(__func__); }
- (void)addBehavior:(nonnull SCNPhysicsBehavior *)behavior { Stop(__func__); }
- (void)removeBehavior:(nonnull SCNPhysicsBehavior *)behavior { Stop(__func__); }
- (void)removeAllBehaviors { Stop(__func__); }
- (NSArray<SCNPhysicsBehavior *> *)allBehaviors { Stop(__func__); }
- (nonnull NSArray<SCNHitTestResult *> *)rayTestWithSegmentFromPoint:(SCNVector3)origin toPoint:(SCNVector3)dest options:(nullable NSDictionary<SCNPhysicsTestOption,id> *)options { Stop(__func__); }
- (nonnull NSArray<SCNPhysicsContact *> *)contactTestBetweenBody:(nonnull SCNPhysicsBody *)bodyA andBody:(nonnull SCNPhysicsBody *)bodyB options:(nullable NSDictionary<SCNPhysicsTestOption,id> *)options { Stop(__func__); }
- (nonnull NSArray<SCNPhysicsContact *> *)contactTestWithBody:(nonnull SCNPhysicsBody *)body options:(nullable NSDictionary<SCNPhysicsTestOption,id> *)options { Stop(__func__); }
- (nonnull NSArray<SCNPhysicsContact *> *)convexSweepTestWithShape:(nonnull SCNPhysicsShape *)shape fromTransform:(SCNMatrix4)from toTransform:(SCNMatrix4)to options:(nullable NSDictionary<SCNPhysicsTestOption,id> *)options { Stop(__func__); }
- (void)updateCollisionPairs { Stop(__func__); }
- (void)encodeWithCoder:(nonnull NSCoder *)coder { Stop(__func__); }
- (nullable instancetype)initWithCoder:(nonnull NSCoder *)coder { Stop(__func__); }
+ (BOOL)supportsSecureCoding { Stop(__func__); }
@end

@implementation SCNPlane
+ (nonnull instancetype)planeWithWidth:(CGFloat)width height:(CGFloat)height { Stop(__func__); }
- (CGFloat)width { Stop(__func__); }
- (void)setWidth:(CGFloat)value { Stop(__func__); }
- (CGFloat)height { Stop(__func__); }
- (void)setHeight:(CGFloat)value { Stop(__func__); }
- (NSInteger)widthSegmentCount { Stop(__func__); }
- (void)setWidthSegmentCount:(NSInteger)value { Stop(__func__); }
- (NSInteger)heightSegmentCount { Stop(__func__); }
- (void)setHeightSegmentCount:(NSInteger)value { Stop(__func__); }
- (CGFloat)cornerRadius { Stop(__func__); }
- (void)setCornerRadius:(CGFloat)value { Stop(__func__); }
- (NSInteger)cornerSegmentCount { Stop(__func__); }
- (void)setCornerSegmentCount:(NSInteger)value { Stop(__func__); }
@end

@implementation SCNProgram
+ (nonnull instancetype)program { Stop(__func__); }
- (NSString *)vertexShader { Stop(__func__); }
- (void)setVertexShader:(NSString *)value { Stop(__func__); }
- (NSString *)fragmentShader { Stop(__func__); }
- (void)setFragmentShader:(NSString *)value { Stop(__func__); }
- (NSString *)tessellationControlShader { Stop(__func__); }
- (void)setTessellationControlShader:(NSString *)value { Stop(__func__); }
- (NSString *)tessellationEvaluationShader { Stop(__func__); }
- (void)setTessellationEvaluationShader:(NSString *)value { Stop(__func__); }
- (NSString *)geometryShader { Stop(__func__); }
- (void)setGeometryShader:(NSString *)value { Stop(__func__); }
- (NSString *)vertexFunctionName { Stop(__func__); }
- (void)setVertexFunctionName:(NSString *)value { Stop(__func__); }
- (NSString *)fragmentFunctionName { Stop(__func__); }
- (void)setFragmentFunctionName:(NSString *)value { Stop(__func__); }
- (void)handleBindingOfBufferNamed:(nonnull NSString *)name frequency:(SCNBufferFrequency)frequency usingBlock:(nonnull SCNBufferBindingBlock)block { Stop(__func__); }
- (BOOL)isOpaque { Stop(__func__); }
- (void)setOpaque:(BOOL)value { Stop(__func__); }
- (void)setSemantic:(nullable NSString *)semantic forSymbol:(nonnull NSString *)symbol options:(nullable NSDictionary<NSString *,id> *)options { Stop(__func__); }
- (nullable NSString *)semanticForSymbol:(nonnull NSString *)symbol { Stop(__func__); }
- (id<SCNProgramDelegate>)delegate { Stop(__func__); }
- (void)setDelegate:(id<SCNProgramDelegate>)value { Stop(__func__); }
- (id<MTLLibrary>)library { Stop(__func__); }
- (void)setLibrary:(id<MTLLibrary>)value { Stop(__func__); }
- (nonnull id)copyWithZone:(nullable NSZone *)zone { Stop(__func__); }
- (void)encodeWithCoder:(nonnull NSCoder *)coder { Stop(__func__); }
- (nullable instancetype)initWithCoder:(nonnull NSCoder *)coder { Stop(__func__); }
+ (BOOL)supportsSecureCoding { Stop(__func__); }
@end

@implementation SCNPyramid
+ (nonnull instancetype)pyramidWithWidth:(CGFloat)width height:(CGFloat)height length:(CGFloat)length { Stop(__func__); }
- (CGFloat)width { Stop(__func__); }
- (void)setWidth:(CGFloat)value { Stop(__func__); }
- (CGFloat)height { Stop(__func__); }
- (void)setHeight:(CGFloat)value { Stop(__func__); }
- (CGFloat)length { Stop(__func__); }
- (void)setLength:(CGFloat)value { Stop(__func__); }
- (NSInteger)widthSegmentCount { Stop(__func__); }
- (void)setWidthSegmentCount:(NSInteger)value { Stop(__func__); }
- (NSInteger)heightSegmentCount { Stop(__func__); }
- (void)setHeightSegmentCount:(NSInteger)value { Stop(__func__); }
- (NSInteger)lengthSegmentCount { Stop(__func__); }
- (void)setLengthSegmentCount:(NSInteger)value { Stop(__func__); }
@end

@implementation SCNReferenceNode
- (nullable instancetype)initWithURL:(nonnull NSURL *)referenceURL { Stop(__func__); }
- (nullable instancetype)initWithCoder:(nonnull NSCoder *)aDecoder { Stop(__func__); }
+ (nullable instancetype)referenceNodeWithURL:(nonnull NSURL *)referenceURL { Stop(__func__); }
- (NSURL *)referenceURL { Stop(__func__); }
- (void)setReferenceURL:(NSURL *)value { Stop(__func__); }
- (SCNReferenceLoadingPolicy)loadingPolicy { Stop(__func__); }
- (void)setLoadingPolicy:(SCNReferenceLoadingPolicy)value { Stop(__func__); }
- (void)load { Stop(__func__); }
- (void)unload { Stop(__func__); }
- (BOOL)isLoaded { Stop(__func__); }
@end

@implementation SCNRenderer
+ (nonnull instancetype)rendererWithContext:(nullable CGLContextObj)context options:(nullable NSDictionary *)options { Stop(__func__); }
+ (nonnull instancetype)rendererWithDevice:(nullable id<MTLDevice>)device options:(nullable NSDictionary *)options { Stop(__func__); }
- (SCNScene *)scene { Stop(__func__); }
- (void)setScene:(SCNScene *)value { Stop(__func__); }
- (void)renderAtTime:(CFTimeInterval)time viewport:(CGRect)viewport commandBuffer:(nonnull id<MTLCommandBuffer>)commandBuffer passDescriptor:(nonnull MTLRenderPassDescriptor *)renderPassDescriptor { Stop(__func__); }
- (void)renderAtTime:(CFTimeInterval)time { Stop(__func__); }
- (void)updateAtTime:(CFTimeInterval)time { Stop(__func__); }
- (void)renderWithViewport:(CGRect)viewport commandBuffer:(nonnull id<MTLCommandBuffer>)commandBuffer passDescriptor:(nonnull MTLRenderPassDescriptor *)renderPassDescriptor { Stop(__func__); }
- (CFTimeInterval)nextFrameTime { Stop(__func__); }
- (nonnull NSImage *)snapshotAtTime:(CFTimeInterval)time withSize:(CGSize)size antialiasingMode:(SCNAntialiasingMode)antialiasingMode { Stop(__func__); }
- (void)updateProbes:(nonnull NSArray<SCNNode *> *)lightProbes atTime:(CFTimeInterval)time { Stop(__func__); }
- (void)render { Stop(__func__); }
- (void)presentScene:(nonnull SCNScene *)scene withTransition:(nonnull SKTransition *)transition incomingPointOfView:(nullable SCNNode *)pointOfView completionHandler:(nullable void (^)(void))completionHandler { Stop(__func__); }
- (NSTimeInterval)sceneTime { Stop(__func__); }
- (void)setSceneTime:(NSTimeInterval)value { Stop(__func__); }
- (id<SCNSceneRendererDelegate>)delegate { Stop(__func__); }
- (void)setDelegate:(id<SCNSceneRendererDelegate>)value { Stop(__func__); }
- (nonnull NSArray<SCNHitTestResult *> *)hitTest:(CGPoint)point options:(nullable NSDictionary<SCNHitTestOption,id> *)options { Stop(__func__); }
- (BOOL)isNodeInsideFrustum:(nonnull SCNNode *)node withPointOfView:(nonnull SCNNode *)pointOfView { Stop(__func__); }
- (nonnull NSArray<SCNNode *> *)nodesInsideFrustumWithPointOfView:(nonnull SCNNode *)pointOfView { Stop(__func__); }
- (SCNVector3)projectPoint:(SCNVector3)point { Stop(__func__); }
- (SCNVector3)unprojectPoint:(SCNVector3)point { Stop(__func__); }
- (BOOL)isPlaying { Stop(__func__); }
- (void)setPlaying:(BOOL)value { Stop(__func__); }
- (BOOL)loops { Stop(__func__); }
- (void)setLoops:(BOOL)value { Stop(__func__); }
- (SCNNode *)pointOfView { Stop(__func__); }
- (void)setPointOfView:(SCNNode *)value { Stop(__func__); }
- (BOOL)autoenablesDefaultLighting { Stop(__func__); }
- (void)setAutoenablesDefaultLighting:(BOOL)value { Stop(__func__); }
- (BOOL)isJitteringEnabled { Stop(__func__); }
- (void)setJitteringEnabled:(BOOL)value { Stop(__func__); }
- (BOOL)isTemporalAntialiasingEnabled { Stop(__func__); }
- (void)setTemporalAntialiasingEnabled:(BOOL)value { Stop(__func__); }
- (BOOL)prepareObject:(nonnull id)object shouldAbortBlock:(nullable BOOL (^)(void))block { Stop(__func__); }
- (void)prepareObjects:(nonnull NSArray *)objects withCompletionHandler:(nullable void (^)(BOOL))completionHandler { Stop(__func__); }
- (BOOL)showsStatistics { Stop(__func__); }
- (void)setShowsStatistics:(BOOL)value { Stop(__func__); }
- (SCNDebugOptions)debugOptions { Stop(__func__); }
- (void)setDebugOptions:(SCNDebugOptions)value { Stop(__func__); }
- (SKScene *)overlaySKScene { Stop(__func__); }
- (void)setOverlaySKScene:(SKScene *)value { Stop(__func__); }
- (SCNRenderingAPI)renderingAPI { Stop(__func__); }
- (CGColorSpaceRef)workingColorSpace { Stop(__func__); }
- (void *)context { Stop(__func__); }
- (id<MTLRenderCommandEncoder>)currentRenderCommandEncoder { Stop(__func__); }
- (MTLRenderPassDescriptor *)currentRenderPassDescriptor { Stop(__func__); }
- (id<MTLDevice>)device { Stop(__func__); }
- (MTLPixelFormat)colorPixelFormat { Stop(__func__); }
- (MTLPixelFormat)depthPixelFormat { Stop(__func__); }
- (MTLPixelFormat)stencilPixelFormat { Stop(__func__); }
- (id<MTLCommandQueue>)commandQueue { Stop(__func__); }
- (AVAudioEngine *)audioEngine { Stop(__func__); }
- (AVAudioEnvironmentNode *)audioEnvironmentNode { Stop(__func__); }
- (SCNNode *)audioListener { Stop(__func__); }
- (void)setAudioListener:(SCNNode *)value { Stop(__func__); }
- (CGRect)currentViewport { Stop(__func__); }
- (NSTimeInterval)currentTime { Stop(__func__); }
- (void)setCurrentTime:(NSTimeInterval)value { Stop(__func__); }
- (BOOL)usesReverseZ { Stop(__func__); }
- (void)setUsesReverseZ:(BOOL)value { Stop(__func__); }
- (SCNTechnique *)technique { Stop(__func__); }
- (void)setTechnique:(SCNTechnique *)value { Stop(__func__); }
@end

@implementation SCNReplicatorConstraint
+ (nonnull instancetype)replicatorConstraintWithTarget:(nullable SCNNode *)target { Stop(__func__); }
- (SCNNode *)target { Stop(__func__); }
- (void)setTarget:(SCNNode *)value { Stop(__func__); }
- (BOOL)replicatesOrientation { Stop(__func__); }
- (void)setReplicatesOrientation:(BOOL)value { Stop(__func__); }
- (BOOL)replicatesPosition { Stop(__func__); }
- (void)setReplicatesPosition:(BOOL)value { Stop(__func__); }
- (BOOL)replicatesScale { Stop(__func__); }
- (void)setReplicatesScale:(BOOL)value { Stop(__func__); }
- (SCNQuaternion)orientationOffset { Stop(__func__); }
- (void)setOrientationOffset:(SCNQuaternion)value { Stop(__func__); }
- (SCNVector3)positionOffset { Stop(__func__); }
- (void)setPositionOffset:(SCNVector3)value { Stop(__func__); }
- (SCNVector3)scaleOffset { Stop(__func__); }
- (void)setScaleOffset:(SCNVector3)value { Stop(__func__); }
@end

@implementation SCNScene
+ (nonnull instancetype)scene { Stop(__func__); }
- (SCNNode *)rootNode { Stop(__func__); }
- (SCNPhysicsWorld *)physicsWorld { Stop(__func__); }
- (nullable id)attributeForKey:(nonnull NSString *)key { Stop(__func__); }
- (void)setAttribute:(nullable id)attribute forKey:(nonnull NSString *)key { Stop(__func__); }
- (SCNMaterialProperty *)background { Stop(__func__); }
- (SCNMaterialProperty *)lightingEnvironment { Stop(__func__); }
+ (nullable instancetype)sceneNamed:(nonnull NSString *)name { Stop(__func__); }
+ (nullable instancetype)sceneNamed:(nonnull NSString *)name inDirectory:(nullable NSString *)directory options:(nullable NSDictionary<SCNSceneSourceLoadingOption,id> *)options { Stop(__func__); }
+ (nullable instancetype)sceneWithURL:(nonnull NSURL *)url options:(nullable NSDictionary<SCNSceneSourceLoadingOption,id> *)options error:(NSError * _Nullable * _Nullable)error { Stop(__func__); }
- (BOOL)writeToURL:(nonnull NSURL *)url options:(nullable NSDictionary<NSString *,id> *)options delegate:(nullable id<SCNSceneExportDelegate>)delegate progressHandler:(nullable SCNSceneExportProgressHandler)progressHandler { Stop(__func__); }
- (CGFloat)fogStartDistance { Stop(__func__); }
- (void)setFogStartDistance:(CGFloat)value { Stop(__func__); }
- (CGFloat)fogEndDistance { Stop(__func__); }
- (void)setFogEndDistance:(CGFloat)value { Stop(__func__); }
- (CGFloat)fogDensityExponent { Stop(__func__); }
- (void)setFogDensityExponent:(CGFloat)value { Stop(__func__); }
- (id)fogColor { Stop(__func__); }
- (void)setFogColor:(id)value { Stop(__func__); }
- (BOOL)wantsScreenSpaceReflection { Stop(__func__); }
- (void)setWantsScreenSpaceReflection:(BOOL)value { Stop(__func__); }
- (NSInteger)screenSpaceReflectionSampleCount { Stop(__func__); }
- (void)setScreenSpaceReflectionSampleCount:(NSInteger)value { Stop(__func__); }
- (CGFloat)screenSpaceReflectionMaximumDistance { Stop(__func__); }
- (void)setScreenSpaceReflectionMaximumDistance:(CGFloat)value { Stop(__func__); }
- (CGFloat)screenSpaceReflectionStride { Stop(__func__); }
- (void)setScreenSpaceReflectionStride:(CGFloat)value { Stop(__func__); }
- (BOOL)isPaused { Stop(__func__); }
- (void)setPaused:(BOOL)value { Stop(__func__); }
+ (nonnull instancetype)sceneWithMDLAsset:(nonnull MDLAsset *)mdlAsset { Stop(__func__); }
- (void)addParticleSystem:(nonnull SCNParticleSystem *)system withTransform:(SCNMatrix4)transform { Stop(__func__); }
- (void)removeAllParticleSystems { Stop(__func__); }
- (void)removeParticleSystem:(nonnull SCNParticleSystem *)system { Stop(__func__); }
- (NSArray<SCNParticleSystem *> *)particleSystems { Stop(__func__); }
- (void)encodeWithCoder:(nonnull NSCoder *)coder { Stop(__func__); }
- (nullable instancetype)initWithCoder:(nonnull NSCoder *)coder { Stop(__func__); }
+ (BOOL)supportsSecureCoding { Stop(__func__); }
@end

@implementation SCNSceneSource
+ (nullable instancetype)sceneSourceWithURL:(nonnull NSURL *)url options:(nullable NSDictionary<SCNSceneSourceLoadingOption,id> *)options { Stop(__func__); }
+ (nullable instancetype)sceneSourceWithData:(nonnull NSData *)data options:(nullable NSDictionary<SCNSceneSourceLoadingOption,id> *)options { Stop(__func__); }
- (nullable instancetype)initWithURL:(nonnull NSURL *)url options:(nullable NSDictionary<SCNSceneSourceLoadingOption,id> *)options { Stop(__func__); }
- (nullable instancetype)initWithData:(nonnull NSData *)data options:(nullable NSDictionary<SCNSceneSourceLoadingOption,id> *)options { Stop(__func__); }
- (NSURL *)url { Stop(__func__); }
- (NSData *)data { Stop(__func__); }
- (nullable SCNScene *)sceneWithOptions:(nullable NSDictionary<SCNSceneSourceLoadingOption,id> *)options statusHandler:(nullable SCNSceneSourceStatusHandler)statusHandler { Stop(__func__); }
- (nullable SCNScene *)sceneWithOptions:(nullable NSDictionary<SCNSceneSourceLoadingOption,id> *)options error:(NSError * _Nullable * _Nullable)error { Stop(__func__); }
- (nullable id)propertyForKey:(nonnull NSString *)key { Stop(__func__); }
- (nullable id)entryWithIdentifier:(nonnull NSString *)uid withClass:(nonnull Class)entryClass { Stop(__func__); }
- (nonnull NSArray<NSString *> *)identifiersOfEntriesWithClass:(nonnull Class)entryClass { Stop(__func__); }
- (nonnull NSArray<id> *)entriesPassingTest:(nonnull BOOL (^)(id _Nonnull __strong, NSString * _Nonnull __strong, BOOL * _Nonnull))predicate { Stop(__func__); }
@end

@implementation SCNShape
+ (nonnull instancetype)shapeWithPath:(nullable NSBezierPath *)path extrusionDepth:(CGFloat)extrusionDepth { Stop(__func__); }
- (NSBezierPath *)path { Stop(__func__); }
- (void)setPath:(NSBezierPath *)value { Stop(__func__); }
- (CGFloat)extrusionDepth { Stop(__func__); }
- (void)setExtrusionDepth:(CGFloat)value { Stop(__func__); }
- (SCNChamferMode)chamferMode { Stop(__func__); }
- (void)setChamferMode:(SCNChamferMode)value { Stop(__func__); }
- (CGFloat)chamferRadius { Stop(__func__); }
- (void)setChamferRadius:(CGFloat)value { Stop(__func__); }
- (NSBezierPath *)chamferProfile { Stop(__func__); }
- (void)setChamferProfile:(NSBezierPath *)value { Stop(__func__); }
@end

@implementation SCNSkinner
- (SCNNode *)skeleton { Stop(__func__); }
- (void)setSkeleton:(SCNNode *)value { Stop(__func__); }
+ (nonnull instancetype)skinnerWithBaseGeometry:(nullable SCNGeometry *)baseGeometry bones:(nonnull NSArray<SCNNode *> *)bones boneInverseBindTransforms:(nullable NSArray<NSValue *> *)boneInverseBindTransforms boneWeights:(nonnull SCNGeometrySource *)boneWeights boneIndices:(nonnull SCNGeometrySource *)boneIndices { Stop(__func__); }
- (SCNGeometry *)baseGeometry { Stop(__func__); }
- (void)setBaseGeometry:(SCNGeometry *)value { Stop(__func__); }
- (SCNMatrix4)baseGeometryBindTransform { Stop(__func__); }
- (void)setBaseGeometryBindTransform:(SCNMatrix4)value { Stop(__func__); }
- (NSArray<NSValue *> *)boneInverseBindTransforms { Stop(__func__); }
- (NSArray<SCNNode *> *)bones { Stop(__func__); }
- (SCNGeometrySource *)boneWeights { Stop(__func__); }
- (SCNGeometrySource *)boneIndices { Stop(__func__); }
- (void)encodeWithCoder:(nonnull NSCoder *)coder { Stop(__func__); }
- (nullable instancetype)initWithCoder:(nonnull NSCoder *)coder { Stop(__func__); }
+ (BOOL)supportsSecureCoding { Stop(__func__); }
@end

@implementation SCNSliderConstraint
+ (nonnull instancetype)sliderConstraint { Stop(__func__); }
- (NSUInteger)collisionCategoryBitMask { Stop(__func__); }
- (void)setCollisionCategoryBitMask:(NSUInteger)value { Stop(__func__); }
- (CGFloat)radius { Stop(__func__); }
- (void)setRadius:(CGFloat)value { Stop(__func__); }
- (SCNVector3)offset { Stop(__func__); }
- (void)setOffset:(SCNVector3)value { Stop(__func__); }
@end

@implementation SCNSphere
+ (nonnull instancetype)sphereWithRadius:(CGFloat)radius { Stop(__func__); }
- (CGFloat)radius { Stop(__func__); }
- (void)setRadius:(CGFloat)value { Stop(__func__); }
- (BOOL)isGeodesic { Stop(__func__); }
- (void)setGeodesic:(BOOL)value { Stop(__func__); }
- (NSInteger)segmentCount { Stop(__func__); }
- (void)setSegmentCount:(NSInteger)value { Stop(__func__); }
@end

@implementation SCNTechnique
+ (nullable SCNTechnique *)techniqueWithDictionary:(nonnull NSDictionary<NSString *,id> *)dictionary { Stop(__func__); }
+ (nullable SCNTechnique *)techniqueBySequencingTechniques:(nonnull NSArray<SCNTechnique *> *)techniques { Stop(__func__); }
- (void)handleBindingOfSymbol:(nonnull NSString *)symbol usingBlock:(nullable SCNBindingBlock)block { Stop(__func__); }
- (NSDictionary<NSString *,id> *)dictionaryRepresentation { Stop(__func__); }
- (nullable id)objectForKeyedSubscript:(nonnull id)key { Stop(__func__); }
- (void)setObject:(nullable id)obj forKeyedSubscript:(nonnull id<NSCopying>)key { Stop(__func__); }
- (id<MTLLibrary>)library { Stop(__func__); }
- (void)setLibrary:(id<MTLLibrary>)value { Stop(__func__); }
- (void)addAnimation:(nonnull id<SCNAnimation>)animation forKey:(nullable NSString *)key { Stop(__func__); }
- (void)addAnimationPlayer:(nonnull SCNAnimationPlayer *)player forKey:(nullable NSString *)key { Stop(__func__); }
- (void)removeAllAnimations { Stop(__func__); }
- (void)removeAllAnimationsWithBlendOutDuration:(CGFloat)duration { Stop(__func__); }
- (void)removeAnimationForKey:(nonnull NSString *)key { Stop(__func__); }
- (void)removeAnimationForKey:(nonnull NSString *)key blendOutDuration:(CGFloat)duration { Stop(__func__); }
- (NSArray<NSString *> *)animationKeys { Stop(__func__); }
- (nullable SCNAnimationPlayer *)animationPlayerForKey:(nonnull NSString *)key { Stop(__func__); }
- (void)removeAnimationForKey:(nonnull NSString *)key fadeOutDuration:(CGFloat)duration { Stop(__func__); }
- (nullable CAAnimation *)animationForKey:(nonnull NSString *)key { Stop(__func__); }
- (void)pauseAnimationForKey:(nonnull NSString *)key { Stop(__func__); }
- (void)resumeAnimationForKey:(nonnull NSString *)key { Stop(__func__); }
- (void)setSpeed:(CGFloat)speed forAnimationKey:(nonnull NSString *)key { Stop(__func__); }
- (BOOL)isAnimationForKeyPaused:(nonnull NSString *)key { Stop(__func__); }
- (nonnull id)copyWithZone:(nullable NSZone *)zone { Stop(__func__); }
- (void)encodeWithCoder:(nonnull NSCoder *)coder { Stop(__func__); }
- (nullable instancetype)initWithCoder:(nonnull NSCoder *)coder { Stop(__func__); }
+ (BOOL)supportsSecureCoding { Stop(__func__); }
@end

@implementation SCNText
+ (nonnull instancetype)textWithString:(nullable id)string extrusionDepth:(CGFloat)extrusionDepth { Stop(__func__); }
- (CGFloat)extrusionDepth { Stop(__func__); }
- (void)setExtrusionDepth:(CGFloat)value { Stop(__func__); }
- (id)string { Stop(__func__); }
- (void)setString:(id)value { Stop(__func__); }
- (NSFont *)font { Stop(__func__); }
- (void)setFont:(NSFont *)value { Stop(__func__); }
- (BOOL)isWrapped { Stop(__func__); }
- (void)setWrapped:(BOOL)value { Stop(__func__); }
- (CGRect)containerFrame { Stop(__func__); }
- (void)setContainerFrame:(CGRect)value { Stop(__func__); }
- (CGSize)textSize { Stop(__func__); }
- (NSString *)truncationMode { Stop(__func__); }
- (void)setTruncationMode:(NSString *)value { Stop(__func__); }
- (NSString *)alignmentMode { Stop(__func__); }
- (void)setAlignmentMode:(NSString *)value { Stop(__func__); }
- (CGFloat)chamferRadius { Stop(__func__); }
- (void)setChamferRadius:(CGFloat)value { Stop(__func__); }
- (NSInteger)chamferSegmentCount { Stop(__func__); }
- (void)setChamferSegmentCount:(NSInteger)value { Stop(__func__); }
- (NSBezierPath *)chamferProfile { Stop(__func__); }
- (void)setChamferProfile:(NSBezierPath *)value { Stop(__func__); }
- (CGFloat)flatness { Stop(__func__); }
- (void)setFlatness:(CGFloat)value { Stop(__func__); }
@end

@implementation SCNTimingFunction
+ (nonnull SCNTimingFunction *)functionWithTimingMode:(SCNActionTimingMode)timingMode { Stop(__func__); }
+ (nonnull SCNTimingFunction *)functionWithCAMediaTimingFunction:(nonnull CAMediaTimingFunction *)caTimingFunction { Stop(__func__); }
- (void)encodeWithCoder:(nonnull NSCoder *)coder { Stop(__func__); }
- (nullable instancetype)initWithCoder:(nonnull NSCoder *)coder { Stop(__func__); }
+ (BOOL)supportsSecureCoding { Stop(__func__); }
@end

@implementation SCNTorus
+ (nonnull instancetype)torusWithRingRadius:(CGFloat)ringRadius pipeRadius:(CGFloat)pipeRadius { Stop(__func__); }
- (CGFloat)ringRadius { Stop(__func__); }
- (void)setRingRadius:(CGFloat)value { Stop(__func__); }
- (CGFloat)pipeRadius { Stop(__func__); }
- (void)setPipeRadius:(CGFloat)value { Stop(__func__); }
- (NSInteger)ringSegmentCount { Stop(__func__); }
- (void)setRingSegmentCount:(NSInteger)value { Stop(__func__); }
- (NSInteger)pipeSegmentCount { Stop(__func__); }
- (void)setPipeSegmentCount:(NSInteger)value { Stop(__func__); }
@end

@implementation SCNTransaction
+ (void)begin { Stop(__func__); }
+ (void)commit { Stop(__func__); }
+ (void)flush { Stop(__func__); }
+ (void)lock { Stop(__func__); }
+ (void)unlock { Stop(__func__); }
+ (CFTimeInterval)animationDuration { Stop(__func__); }
+ (void)setAnimationDuration:(CFTimeInterval)value { Stop(__func__); }
+ (CAMediaTimingFunction *)animationTimingFunction { Stop(__func__); }
+ (void)setAnimationTimingFunction:(CAMediaTimingFunction *)value { Stop(__func__); }
+ (BOOL)disableActions { Stop(__func__); }
+ (void)setDisableActions:(BOOL)value { Stop(__func__); }
+ (void (^)(void))completionBlock { Stop(__func__); }
+ (void)setCompletionBlock:(void (^)(void))value { Stop(__func__); }
+ (nullable id)valueForKey:(nonnull NSString *)key { Stop(__func__); }
+ (void)setValue:(nullable id)value forKey:(nonnull NSString *)key { Stop(__func__); }
@end

@implementation SCNTransformConstraint
+ (nonnull instancetype)transformConstraintInWorldSpace:(BOOL)world withBlock:(nonnull SCNMatrix4 (^)(SCNNode * _Nonnull __strong, SCNMatrix4))block { Stop(__func__); }
+ (nonnull instancetype)positionConstraintInWorldSpace:(BOOL)world withBlock:(nonnull SCNVector3 (^)(SCNNode * _Nonnull __strong, SCNVector3))block { Stop(__func__); }
+ (nonnull instancetype)orientationConstraintInWorldSpace:(BOOL)world withBlock:(nonnull SCNQuaternion (^)(SCNNode * _Nonnull __strong, SCNQuaternion))block { Stop(__func__); }
@end

@implementation SCNTube
+ (nonnull instancetype)tubeWithInnerRadius:(CGFloat)innerRadius outerRadius:(CGFloat)outerRadius height:(CGFloat)height { Stop(__func__); }
- (CGFloat)innerRadius { Stop(__func__); }
- (void)setInnerRadius:(CGFloat)value { Stop(__func__); }
- (CGFloat)outerRadius { Stop(__func__); }
- (void)setOuterRadius:(CGFloat)value { Stop(__func__); }
- (CGFloat)height { Stop(__func__); }
- (void)setHeight:(CGFloat)value { Stop(__func__); }
- (NSInteger)radialSegmentCount { Stop(__func__); }
- (void)setRadialSegmentCount:(NSInteger)value { Stop(__func__); }
- (NSInteger)heightSegmentCount { Stop(__func__); }
- (void)setHeightSegmentCount:(NSInteger)value { Stop(__func__); }
@end

@implementation SCNView
- (nonnull instancetype)initWithFrame:(NSRect)frame options:(nullable NSDictionary<NSString *,id> *)options { Stop(__func__); }
- (SCNScene *)scene { Stop(__func__); }
- (void)setScene:(SCNScene *)value { Stop(__func__); }
- (BOOL)rendersContinuously { Stop(__func__); }
- (void)setRendersContinuously:(BOOL)value { Stop(__func__); }
- (NSColor *)backgroundColor { Stop(__func__); }
- (void)setBackgroundColor:(NSColor *)value { Stop(__func__); }
- (BOOL)allowsCameraControl { Stop(__func__); }
- (void)setAllowsCameraControl:(BOOL)value { Stop(__func__); }
- (id<SCNCameraControlConfiguration>)cameraControlConfiguration { Stop(__func__); }
- (SCNCameraController *)defaultCameraController { Stop(__func__); }
- (nonnull NSImage *)snapshot { Stop(__func__); }
- (void)play:(nullable id)sender { Stop(__func__); }
- (void)pause:(nullable id)sender { Stop(__func__); }
- (void)stop:(nullable id)sender { Stop(__func__); }
- (NSInteger)preferredFramesPerSecond { Stop(__func__); }
- (void)setPreferredFramesPerSecond:(NSInteger)value { Stop(__func__); }
- (BOOL)drawableResizesAsynchronously { Stop(__func__); }
- (void)setDrawableResizesAsynchronously:(BOOL)value { Stop(__func__); }
- (NSOpenGLContext *)openGLContext { Stop(__func__); }
- (void)setOpenGLContext:(NSOpenGLContext *)value { Stop(__func__); }
- (SCNAntialiasingMode)antialiasingMode { Stop(__func__); }
- (void)setAntialiasingMode:(SCNAntialiasingMode)value { Stop(__func__); }
- (NSOpenGLPixelFormat *)pixelFormat { Stop(__func__); }
- (void)setPixelFormat:(NSOpenGLPixelFormat *)value { Stop(__func__); }
- (void)presentScene:(nonnull SCNScene *)scene withTransition:(nonnull SKTransition *)transition incomingPointOfView:(nullable SCNNode *)pointOfView completionHandler:(nullable void (^)(void))completionHandler { Stop(__func__); }
- (NSTimeInterval)sceneTime { Stop(__func__); }
- (void)setSceneTime:(NSTimeInterval)value { Stop(__func__); }
- (id<SCNSceneRendererDelegate>)delegate { Stop(__func__); }
- (void)setDelegate:(id<SCNSceneRendererDelegate>)value { Stop(__func__); }
- (nonnull NSArray<SCNHitTestResult *> *)hitTest:(CGPoint)point options:(nullable NSDictionary<SCNHitTestOption,id> *)options { Stop(__func__); }
- (BOOL)isNodeInsideFrustum:(nonnull SCNNode *)node withPointOfView:(nonnull SCNNode *)pointOfView { Stop(__func__); }
- (nonnull NSArray<SCNNode *> *)nodesInsideFrustumWithPointOfView:(nonnull SCNNode *)pointOfView { Stop(__func__); }
- (SCNVector3)projectPoint:(SCNVector3)point { Stop(__func__); }
- (SCNVector3)unprojectPoint:(SCNVector3)point { Stop(__func__); }
- (BOOL)isPlaying { Stop(__func__); }
- (void)setPlaying:(BOOL)value { Stop(__func__); }
- (BOOL)loops { Stop(__func__); }
- (void)setLoops:(BOOL)value { Stop(__func__); }
- (SCNNode *)pointOfView { Stop(__func__); }
- (void)setPointOfView:(SCNNode *)value { Stop(__func__); }
- (BOOL)autoenablesDefaultLighting { Stop(__func__); }
- (void)setAutoenablesDefaultLighting:(BOOL)value { Stop(__func__); }
- (BOOL)isJitteringEnabled { Stop(__func__); }
- (void)setJitteringEnabled:(BOOL)value { Stop(__func__); }
- (BOOL)isTemporalAntialiasingEnabled { Stop(__func__); }
- (void)setTemporalAntialiasingEnabled:(BOOL)value { Stop(__func__); }
- (BOOL)prepareObject:(nonnull id)object shouldAbortBlock:(nullable BOOL (^)(void))block { Stop(__func__); }
- (void)prepareObjects:(nonnull NSArray *)objects withCompletionHandler:(nullable void (^)(BOOL))completionHandler { Stop(__func__); }
- (BOOL)showsStatistics { Stop(__func__); }
- (void)setShowsStatistics:(BOOL)value { Stop(__func__); }
- (SCNDebugOptions)debugOptions { Stop(__func__); }
- (void)setDebugOptions:(SCNDebugOptions)value { Stop(__func__); }
- (SKScene *)overlaySKScene { Stop(__func__); }
- (void)setOverlaySKScene:(SKScene *)value { Stop(__func__); }
- (SCNRenderingAPI)renderingAPI { Stop(__func__); }
- (CGColorSpaceRef)workingColorSpace { Stop(__func__); }
- (void *)context { Stop(__func__); }
- (id<MTLRenderCommandEncoder>)currentRenderCommandEncoder { Stop(__func__); }
- (MTLRenderPassDescriptor *)currentRenderPassDescriptor { Stop(__func__); }
- (id<MTLDevice>)device { Stop(__func__); }
- (MTLPixelFormat)colorPixelFormat { Stop(__func__); }
- (MTLPixelFormat)depthPixelFormat { Stop(__func__); }
- (MTLPixelFormat)stencilPixelFormat { Stop(__func__); }
- (id<MTLCommandQueue>)commandQueue { Stop(__func__); }
- (AVAudioEngine *)audioEngine { Stop(__func__); }
- (AVAudioEnvironmentNode *)audioEnvironmentNode { Stop(__func__); }
- (SCNNode *)audioListener { Stop(__func__); }
- (void)setAudioListener:(SCNNode *)value { Stop(__func__); }
- (CGRect)currentViewport { Stop(__func__); }
- (NSTimeInterval)currentTime { Stop(__func__); }
- (void)setCurrentTime:(NSTimeInterval)value { Stop(__func__); }
- (BOOL)usesReverseZ { Stop(__func__); }
- (void)setUsesReverseZ:(BOOL)value { Stop(__func__); }
- (SCNTechnique *)technique { Stop(__func__); }
- (void)setTechnique:(SCNTechnique *)value { Stop(__func__); }
@end

@implementation CAAnimation (SceneKitPlaceholders)
+ (nonnull CAAnimation *)animationWithSCNAnimation:(nonnull SCNAnimation *)animation { Stop(__func__); }
- (BOOL)usesSceneTimeBase { Stop(__func__); }
- (void)setUsesSceneTimeBase:(BOOL)value { Stop(__func__); }
- (CGFloat)fadeInDuration { Stop(__func__); }
- (void)setFadeInDuration:(CGFloat)value { Stop(__func__); }
- (CGFloat)fadeOutDuration { Stop(__func__); }
- (void)setFadeOutDuration:(CGFloat)value { Stop(__func__); }
- (NSArray<SCNAnimationEvent *> *)animationEvents { Stop(__func__); }
- (void)setAnimationEvents:(NSArray<SCNAnimationEvent *> *)value { Stop(__func__); }
@end

@implementation MDLAsset (SceneKitPlaceholders)
+ (nonnull instancetype)assetWithSCNScene:(nonnull SCNScene *)scnScene { Stop(__func__); }
+ (nonnull instancetype)assetWithSCNScene:(nonnull SCNScene *)scnScene bufferAllocator:(nullable id<MDLMeshBufferAllocator>)bufferAllocator { Stop(__func__); }
@end

@implementation MDLCamera (SceneKitPlaceholders)
+ (nonnull instancetype)cameraWithSCNCamera:(nonnull SCNCamera *)scnCamera { Stop(__func__); }
@end

@implementation MDLLight (SceneKitPlaceholders)
+ (nonnull instancetype)lightWithSCNLight:(nonnull SCNLight *)scnLight { Stop(__func__); }
@end

@implementation MDLMaterial (SceneKitPlaceholders)
+ (nonnull instancetype)materialWithSCNMaterial:(nonnull SCNMaterial *)scnMaterial { Stop(__func__); }
@end

@implementation MDLMesh (SceneKitPlaceholders)
+ (nonnull instancetype)meshWithSCNGeometry:(nonnull SCNGeometry *)scnGeometry { Stop(__func__); }
+ (nonnull instancetype)meshWithSCNGeometry:(nonnull SCNGeometry *)scnGeometry bufferAllocator:(nullable id<MDLMeshBufferAllocator>)bufferAllocator { Stop(__func__); }
@end

@implementation MDLObject (SceneKitPlaceholders)
+ (nonnull instancetype)objectWithSCNNode:(nonnull SCNNode *)scnNode { Stop(__func__); }
+ (nonnull instancetype)objectWithSCNNode:(nonnull SCNNode *)scnNode bufferAllocator:(nullable id<MDLMeshBufferAllocator>)bufferAllocator { Stop(__func__); }
@end

@implementation MDLSubmesh (SceneKitPlaceholders)
+ (nonnull instancetype)submeshWithSCNGeometryElement:(nonnull SCNGeometryElement *)scnGeometryElement { Stop(__func__); }
+ (nonnull instancetype)submeshWithSCNGeometryElement:(nonnull SCNGeometryElement *)scnGeometryElement bufferAllocator:(nullable id<MDLMeshBufferAllocator>)bufferAllocator { Stop(__func__); }
@end

@implementation NSValue (SceneKitPlaceholders)
+ (nonnull NSValue *)valueWithSCNVector3:(SCNVector3)v { Stop(__func__); }
+ (nonnull NSValue *)valueWithSCNVector4:(SCNVector4)v { Stop(__func__); }
+ (nonnull NSValue *)valueWithSCNMatrix4:(SCNMatrix4)v { Stop(__func__); }
- (SCNVector3)SCNVector3Value { Stop(__func__); }
- (SCNVector4)SCNVector4Value { Stop(__func__); }
- (SCNMatrix4)SCNMatrix4Value { Stop(__func__); }
@end
