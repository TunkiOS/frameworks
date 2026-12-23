// What the framework's own files share. None of it is exported.
#import <SceneKit/SceneKit.h>
#import <AppKit/AppKit.h>
#import <AVFoundation/AVFoundation.h>
#import <objc/runtime.h>

#define HIDDEN __attribute__((visibility("hidden")))

NS_ASSUME_NONNULL_BEGIN

// MARK: Values

/// An NSValue with the bytes of a struct.
#define SCNXValue(s) ({ __typeof__(s) _s = (s); [NSValue valueWithBytes:&_s objCType:@encode(__typeof__(s))]; })

extern HIDDEN SCNMatrix4 SCNXMatrixFromSimd(simd_float4x4 m);
extern HIDDEN simd_float4x4 SCNXMatrixToSimd(SCNMatrix4 m);
extern HIDDEN SCNVector3 SCNXTransformPoint(SCNMatrix4 m, SCNVector3 p);
extern HIDDEN SCNVector3 SCNXTransformVector(SCNMatrix4 m, SCNVector3 v);
extern HIDDEN NSColor *SCNXColor(CGFloat red, CGFloat green, CGFloat blue, CGFloat alpha);

/// Something between two values that both are numbers, structs of numbers or colors; the second otherwise. A key path
/// that ends in a rotation or a transform turns the short way round.
extern HIDDEN id _Nullable SCNXInterpolate(id _Nullable from, id _Nullable to, double fraction, NSString *_Nullable keyPath);
/// Two values' sum, where they have one.
extern HIDDEN id _Nullable SCNXAdd(id _Nullable value, id _Nullable by, NSString *_Nullable keyPath);

/// Reads or changes a value by a key path that can end in a part of a struct (position.x), and can start with a node's
/// name (/arm.rotation).
extern HIDDEN id _Nullable SCNXGetValue(id owner, NSString *keyPath);
extern HIDDEN void SCNXPutValue(id owner, NSString *keyPath, id _Nullable value);

// MARK: Copying and archiving

/// Copies every property that has storage from an object to another of its class.
extern HIDDEN void SCNXCopyState(id from, id to);
extern HIDDEN void SCNXEncodeState(id object, NSCoder *coder);
extern HIDDEN void SCNXDecodeState(id object, NSCoder *coder);
/// The object of a class that an archive's root is; nil if it is another or can't be read.
extern HIDDEN id SCNXUnarchive(NSData *data, Class cls);

/// NSCopying and NSSecureCoding for a class whose properties are all it holds.
#define SCNX_COPYING \
- (id)copyWithZone:(NSZone *)zone { id copy = [[self class] new]; SCNXCopyState(self, copy); return copy; }
#define SCNX_CODING \
+ (BOOL)supportsSecureCoding { return YES; } \
- (void)encodeWithCoder:(NSCoder *)coder { SCNXEncodeState(self, coder); } \
- (instancetype)initWithCoder:(NSCoder *)coder { if ((self = [self init])) SCNXDecodeState(self, coder); return self; }

// MARK: Animations

/// The animations of one object.
HIDDEN @interface SCNXAnimator : NSObject
- (instancetype)initWithOwner:(id)owner;
@property (nonatomic, readonly) BOOL isBusy;
- (void)addPlayer:(SCNAnimationPlayer *)player key:(nullable NSString *)key plays:(BOOL)plays;
- (void)removeKey:(nullable NSString *)key fade:(NSTimeInterval)fade;
- (NSArray<NSString *> *)keys;
- (nullable SCNAnimationPlayer *)playerForKey:(NSString *)key;
/// Starts an animation of the current transaction, from what a property shows now to what it's about to be set to.
- (void)willChangeKey:(NSString *)key;
/// Moves the animations on, and adds what they show: @[owner, key path, value].
- (void)advanceBy:(NSTimeInterval)delta sceneTime:(NSTimeInterval)sceneTime into:(NSMutableArray<NSArray *> *)changes;
/// What a property showed at the last step, if it's animated.
- (nullable id)shownValueForKey:(NSString *)key;
@end

@protocol SCNXAnimated <NSObject>
- (nullable SCNXAnimator *)scnx_animator:(BOOL)make;
@end

/// Whether a property that changes now starts an animation.
extern HIDDEN BOOL SCNXAnimatesChanges(void);
/// Whether properties are being set for a moment to what they show.
extern HIDDEN BOOL SCNXIsShowing(void);
extern HIDDEN void SCNXSetShowing(BOOL showing);

#define SCNX_CHANGE(key) do { if (SCNXAnimatesChanges()) [[self scnx_animator:YES] willChangeKey:key]; } while (0)

/// A property whose changes a transaction animates.
#define SCNX_ANIMATED(type, getter, setter, key) \
- (void)setter:(type)value { SCNX_CHANGE(key); _##getter = value; }

/// The parts of SCNShadable that hold a program's blocks, over an ivar `_bindings`. Nothing here calls them.
#define SCNX_SHADABLE \
- (void)handleBindingOfSymbol:(NSString *)symbol usingBlock:(SCNBindingBlock)block { \
    if (!_bindings) _bindings = [NSMutableDictionary new]; _bindings[symbol] = [block copy]; } \
- (void)handleUnbindingOfSymbol:(NSString *)symbol usingBlock:(SCNBindingBlock)block { \
    if (!_bindings) _bindings = [NSMutableDictionary new]; _bindings[[@"-" stringByAppendingString:symbol]] = [block copy]; }

/// SCNAnimatable, over an ivar `_animator`.
#define SCNX_ANIMATABLE \
- (SCNXAnimator *)scnx_animator:(BOOL)make { if (!_animator && make) _animator = [[SCNXAnimator alloc] initWithOwner:self]; return _animator; } \
- (void)addAnimation:(id<SCNAnimation>)animation forKey:(NSString *)key { \
    if (!animation) return; \
    SCNAnimation *made = [(id)animation isKindOfClass:[CAAnimation class]] ? [SCNAnimation animationWithCAAnimation:(id)animation] : (id)animation; \
    [[self scnx_animator:YES] addPlayer:[SCNAnimationPlayer animationPlayerWithAnimation:made] key:key plays:YES]; } \
- (void)addAnimationPlayer:(SCNAnimationPlayer *)player forKey:(NSString *)key { if (player) [[self scnx_animator:YES] addPlayer:player key:key plays:NO]; } \
- (void)removeAllAnimations { [_animator removeKey:nil fade:0]; } \
- (void)removeAllAnimationsWithBlendOutDuration:(CGFloat)duration { [_animator removeKey:nil fade:duration]; } \
- (void)removeAnimationForKey:(NSString *)key { if (key) [_animator removeKey:key fade:0]; } \
- (void)removeAnimationForKey:(NSString *)key blendOutDuration:(CGFloat)duration { if (key) [_animator removeKey:key fade:duration]; } \
- (void)removeAnimationForKey:(NSString *)key fadeOutDuration:(CGFloat)duration { if (key) [_animator removeKey:key fade:duration]; } \
- (NSArray<NSString *> *)animationKeys { return _animator.keys ?: @[]; } \
- (SCNAnimationPlayer *)animationPlayerForKey:(NSString *)key { return [_animator playerForKey:key]; } \
- (CAAnimation *)animationForKey:(NSString *)key { SCNAnimationPlayer *player = [_animator playerForKey:key]; return player ? [CAAnimation animationWithSCNAnimation:player.animation] : nil; } \
- (void)pauseAnimationForKey:(NSString *)key { [_animator playerForKey:key].paused = YES; } \
- (void)resumeAnimationForKey:(NSString *)key { [_animator playerForKey:key].paused = NO; } \
- (void)setSpeed:(CGFloat)speed forAnimationKey:(NSString *)key { [_animator playerForKey:key].speed = speed; } \
- (BOOL)isAnimationForKeyPaused:(NSString *)key { return [_animator playerForKey:key].paused; }

/// Keys that aren't properties, which programs keep values of their own under, over an ivar `_ownValues`.
#define SCNX_OWN_KEYS \
- (id)valueForUndefinedKey:(NSString *)key { return _ownValues[key]; } \
- (void)setValue:(id)value forUndefinedKey:(NSString *)key { if (!_ownValues) _ownValues = [NSMutableDictionary new]; _ownValues[key] = value; }

/// The current transaction, for the animations it starts.
HIDDEN @interface SCNXTransaction : NSObject
@property (nonatomic) NSTimeInterval duration;
@property (nonatomic, copy, nullable) CAMediaTimingFunction *timing;
@property (nonatomic) BOOL disabled;
@property (nonatomic, copy, nullable) void (^completion)(void);
@property (nonatomic, strong, nullable) NSMutableDictionary *values;
/// The animations and nested transactions that aren't over.
@property (nonatomic) NSInteger pending;
@property (nonatomic) BOOL committed;
+ (nullable SCNXTransaction *)current;
- (void)finishOne;
@end

@interface SCNAnimation ()
/// The Core Animation animation with the values.
@property (nonatomic, strong, nullable) CAAnimation *scnx_source;
@end
@interface SCNTimingFunction ()
- (double)scnx_valueAt:(double)time;
@end
@interface SCNAnimationEvent ()
@property (nonatomic, readonly) CGFloat scnx_time;
@property (nonatomic, readonly) SCNAnimationEventBlock scnx_block;
@end
@interface SCNAnimationPlayer ()
@property (nonatomic) BOOL scnx_stopping;
@property (nonatomic) NSTimeInterval scnx_fade;
/// Counts how often it was told to play.
@property (nonatomic) NSUInteger scnx_plays;
@end

// MARK: Scenes

@interface SCNNode () <SCNXAnimated>
/// For a presentation node, the node it shows.
@property (nonatomic, readonly, nullable) SCNNode *scnx_model;
- (void)scnx_setParent:(nullable SCNNode *)parent;
/// The scene the node is the root of.
@property (nonatomic, weak, nullable) SCNScene *scnx_scene;
- (nullable SCNScene *)scnx_owningScene;
- (SCNMatrix4)scnx_localTransform;
/// Moves the node's actions on.
- (void)scnx_advanceActions:(NSTimeInterval)delta;
@end

@interface SCNScene ()
/// The stage that moves and draws the scene.
@property (nonatomic, readonly) id scnx_stage;
@property (nonatomic, strong) SCNNode *scnx_root;
/// Nodes that hold the scene's own particle systems.
@property (nonatomic, readonly) NSArray<SCNNode *> *scnx_particleNodes;
@end

@interface SCNPhysicsWorld ()
@property (nonatomic, weak, nullable) SCNScene *scnx_scene;
@end

@interface SCNHitTestResult ()
- (instancetype)initWithNode:(SCNNode *)node geometry:(NSInteger)geometry face:(NSInteger)face point:(SCNVector3)point
                      normal:(SCNVector3)normal world:(SCNMatrix4)world coordinates:(NSArray<NSValue *> *)coordinates;
@end

@interface SCNPhysicsContact ()
- (instancetype)initWithNodeA:(SCNNode *)a nodeB:(SCNNode *)b point:(SCNVector3)point normal:(SCNVector3)normal
                      impulse:(CGFloat)impulse penetration:(CGFloat)penetration fraction:(CGFloat)fraction;
@end

@interface SCNMaterialProperty ()
+ (instancetype)scnx_propertyWithContents:(nullable id)contents;
- (instancetype)scnx_copy;
@end

@interface SCNGeometry ()
/// Forgets the mesh of a parametric geometry.
- (void)scnx_reshape;
/// A parametric geometry's mesh: @[interleaved floats, @[the indices of a part…]], or nil.
- (nullable NSArray *)scnx_makeMesh;
@property (nonatomic, readonly, nullable) NSDictionary *scnx_uniforms;
@end

@interface SCNMaterial ()
@property (nonatomic, readonly, nullable) NSDictionary *scnx_uniforms;
@end

@interface SCNAction ()
/// The portable module's action.
@property (nonatomic, readonly) id scnx_model;
@end

@interface SCNPhysicsBody ()
@property (nonatomic, weak, nullable) SCNNode *scnx_node;
@end

@interface SCNPhysicsField ()
/// The kind of field, as the portable module numbers them, and a program's own block.
@property (nonatomic, readonly) NSInteger scnx_kind;
@property (nonatomic, readonly) CGFloat scnx_smoothness;
@property (nonatomic, readonly) CGFloat scnx_animationSpeed;
@property (nonatomic, readonly, nullable) SCNFieldForceEvaluator scnx_evaluator;
@end

@interface SCNTransformConstraint ()
@property (nonatomic, readonly) BOOL scnx_isWorld;
@property (nonatomic, readonly) SCNMatrix4 (^scnx_block)(SCNNode *, SCNMatrix4);
@end

@interface SCNPhysicsVehicle ()
/// The engine force, steering angle and braking force of each wheel.
@property (nonatomic, readonly) double *scnx_controls;
@end

@interface SCNAudioSource ()
@property (nonatomic, readonly, nullable) NSURL *scnx_url;
@property (nonatomic, readonly, nullable) AVAudioPCMBuffer *scnx_buffer;
@end

@interface SCNAudioPlayer ()
- (void)scnx_playOn:(SCNNode *)node engine:(nullable AVAudioEngine *)engine;
- (void)scnx_place;
- (void)scnx_stop;
@end

@interface SCNGeometry (SCNXAnimated) <SCNXAnimated> @end
@interface SCNMaterial (SCNXAnimated) <SCNXAnimated> @end
@interface SCNMaterialProperty (SCNXAnimated) <SCNXAnimated> @end
@interface SCNLight (SCNXAnimated) <SCNXAnimated> @end
@interface SCNCamera (SCNXAnimated) <SCNXAnimated> @end
@interface SCNConstraint (SCNXAnimated) <SCNXAnimated> @end
@interface SCNParticleSystem (SCNXAnimated) <SCNXAnimated> @end
@interface SCNMorpher (SCNXAnimated) <SCNXAnimated> @end
@interface SCNTechnique (SCNXAnimated) <SCNXAnimated> @end

@interface SCNRenderer ()
/// The view or layer the renderer draws for, which delegates are told about.
@property (nonatomic, weak, nullable) id<SCNSceneRenderer> scnx_owner;
/// The node to see from, whichever it is.
@property (nonatomic, readonly, nullable) SCNNode *scnx_eye;
/// The size points on screen are on, which a view keeps.
@property (nonatomic) CGSize scnx_size;
/// What's behind a scene without a background.
@property (nonatomic, nullable) NSColor *scnx_backdrop;
/// Whether anything is moving, so that another frame would look different.
@property (nonatomic, readonly) BOOL scnx_isBusy;
/// Moves the scene on to a time and draws it.
- (nullable CGImageRef)scnx_frameAt:(CFTimeInterval)time pixels:(CGSize)pixels samples:(NSInteger)samples CF_RETURNS_RETAINED;
/// Draws the scene as it is.
- (nullable CGImageRef)scnx_imageAt:(CFTimeInterval)time pixels:(CGSize)pixels samples:(NSInteger)samples CF_RETURNS_RETAINED;
@end

extern HIDDEN AVAudioEngine *SCNXAudioEngine(void);
extern HIDDEN AVAudioEnvironmentNode *SCNXAudioEnvironment(void);
extern HIDDEN NSInteger SCNXSamples(SCNAntialiasingMode mode);

/// SCNSceneRenderer for a class that draws with the renderer in its ivar `_renderer`, but for what differs between them.
#define SCNX_RENDERS \
- (NSArray<SCNHitTestResult *> *)hitTest:(CGPoint)point options:(NSDictionary<SCNHitTestOption, id> *)options { return [_renderer hitTest:point options:options]; } \
- (BOOL)isNodeInsideFrustum:(SCNNode *)node withPointOfView:(SCNNode *)pov { return [_renderer isNodeInsideFrustum:node withPointOfView:pov]; } \
- (NSArray<SCNNode *> *)nodesInsideFrustumWithPointOfView:(SCNNode *)pov { return [_renderer nodesInsideFrustumWithPointOfView:pov]; } \
- (SCNVector3)projectPoint:(SCNVector3)point { return [_renderer projectPoint:point]; } \
- (SCNVector3)unprojectPoint:(SCNVector3)point { return [_renderer unprojectPoint:point]; } \
- (NSTimeInterval)sceneTime { return _renderer.sceneTime; } \
- (void)setSceneTime:(NSTimeInterval)time { _renderer.sceneTime = time; [self scnx_changed]; } \
- (NSTimeInterval)currentTime { return _renderer.sceneTime; } \
- (void)setCurrentTime:(NSTimeInterval)time { self.sceneTime = time; } \
- (id<SCNSceneRendererDelegate>)delegate { return _renderer.delegate; } \
- (void)setDelegate:(id<SCNSceneRendererDelegate>)delegate { _renderer.delegate = delegate; [self scnx_changed]; } \
- (BOOL)isPlaying { return _renderer.playing; } \
- (void)setPlaying:(BOOL)playing { _renderer.playing = playing; [self scnx_changed]; } \
- (BOOL)loops { return _renderer.loops; } \
- (void)setLoops:(BOOL)loops { _renderer.loops = loops; } \
- (SCNNode *)pointOfView { return _renderer.pointOfView; } \
- (void)setPointOfView:(SCNNode *)node { _renderer.pointOfView = node; [self scnx_changed]; } \
- (BOOL)autoenablesDefaultLighting { return _renderer.autoenablesDefaultLighting; } \
- (void)setAutoenablesDefaultLighting:(BOOL)value { _renderer.autoenablesDefaultLighting = value; [self scnx_changed]; } \
- (BOOL)isJitteringEnabled { return _renderer.jitteringEnabled; } \
- (void)setJitteringEnabled:(BOOL)value { _renderer.jitteringEnabled = value; } \
- (BOOL)isTemporalAntialiasingEnabled { return _renderer.temporalAntialiasingEnabled; } \
- (void)setTemporalAntialiasingEnabled:(BOOL)value { _renderer.temporalAntialiasingEnabled = value; } \
- (BOOL)prepareObject:(id)object shouldAbortBlock:(NS_NOESCAPE BOOL (^)(void))block { return [_renderer prepareObject:object shouldAbortBlock:block]; } \
- (void)prepareObjects:(NSArray *)objects withCompletionHandler:(void (^)(BOOL))handler { [_renderer prepareObjects:objects withCompletionHandler:handler]; } \
- (BOOL)showsStatistics { return _renderer.showsStatistics; } \
- (void)setShowsStatistics:(BOOL)value { _renderer.showsStatistics = value; } \
- (SCNDebugOptions)debugOptions { return _renderer.debugOptions; } \
- (void)setDebugOptions:(SCNDebugOptions)options { _renderer.debugOptions = options; } \
- (SKScene *)overlaySKScene { return _renderer.overlaySKScene; } \
- (void)setOverlaySKScene:(SKScene *)scene { _renderer.overlaySKScene = scene; } \
- (CGColorSpaceRef)workingColorSpace { return _renderer.workingColorSpace; } \
- (id<MTLRenderCommandEncoder>)currentRenderCommandEncoder { return _renderer.currentRenderCommandEncoder; } \
- (MTLRenderPassDescriptor *)currentRenderPassDescriptor { return _renderer.currentRenderPassDescriptor; } \
- (id<MTLDevice>)device { return _renderer.device; } \
- (MTLPixelFormat)colorPixelFormat { return _renderer.colorPixelFormat; } \
- (MTLPixelFormat)depthPixelFormat { return _renderer.depthPixelFormat; } \
- (MTLPixelFormat)stencilPixelFormat { return _renderer.stencilPixelFormat; } \
- (id<MTLCommandQueue>)commandQueue { return _renderer.commandQueue; } \
- (AVAudioEngine *)audioEngine { return _renderer.audioEngine; } \
- (AVAudioEnvironmentNode *)audioEnvironmentNode { return _renderer.audioEnvironmentNode; } \
- (SCNNode *)audioListener { return _renderer.audioListener; } \
- (void)setAudioListener:(SCNNode *)node { _renderer.audioListener = node; } \
- (BOOL)usesReverseZ { return _renderer.usesReverseZ; } \
- (void)setUsesReverseZ:(BOOL)value { _renderer.usesReverseZ = value; } \
- (SCNTechnique *)technique { return _renderer.technique; } \
- (void)setTechnique:(SCNTechnique *)technique { _renderer.technique = technique; }

/// Sees every node of a tree, a node before its children. The block returns NO to leave out a node's children.
extern HIDDEN void SCNXWalk(SCNNode *root, BOOL (NS_NOESCAPE ^visit)(SCNNode *node));
/// One frame's model work: actions, then animations. `changes` gets what the animations show.
extern HIDDEN NSArray<NSArray *> *SCNXAnimateTree(SCNNode *root, NSTimeInterval delta, NSTimeInterval sceneTime);
extern HIDDEN void SCNXWithShownValues(NSArray<NSArray *> *changes, void (NS_NOESCAPE ^body)(void));

// MARK: What Swift does

extern HIDDEN SCNVector4 SCNXQuaternionFromEuler(SCNVector3 angles);
extern HIDDEN SCNVector3 SCNXEulerFromQuaternion(SCNVector4 q);
extern HIDDEN SCNVector4 SCNXQuaternionFromAxisAngle(SCNVector4 axisAngle);
extern HIDDEN SCNVector4 SCNXAxisAngleFromQuaternion(SCNVector4 q);
extern HIDDEN SCNVector4 SCNXQuaternionThen(SCNVector4 first, SCNVector4 second);
extern HIDDEN SCNVector4 SCNXQuaternionFromMatrix(SCNMatrix4 rotation);
extern HIDDEN SCNVector4 SCNXQuaternionBetween(SCNVector4 a, SCNVector4 b, double fraction);
extern HIDDEN SCNVector4 SCNXQuaternionLooking(SCNVector3 direction, SCNVector3 up, SCNVector3 front);
extern HIDDEN SCNVector3 SCNXRotate(SCNVector3 v, SCNVector4 q);
extern HIDDEN double SCNXTimingMode(NSInteger mode, double time);
extern HIDDEN double SCNXBezier(double x1, double y1, double x2, double y2, double time);
/// Where an animation is: 0 waiting, 1 playing, 2 holding, 3 over.
extern HIDDEN NSInteger SCNXClock(double time, double duration, double repeatCount, BOOL autoreverses, double delay, double offset,
                                  BOOL fillsForward, BOOL fillsBackward, double *fraction, NSInteger *pass);
extern HIDDEN NSInteger SCNXKeyframe(double fraction, NSInteger count, NSArray<NSNumber *> *_Nullable times, BOOL discrete, double *part);
extern HIDDEN SCNMatrix4 SCNXProjection(SCNCamera *camera, double aspect);

// Actions.
typedef NS_ENUM(NSInteger, SCNXActionKind) {
    SCNXActionMoveBy, SCNXActionMoveTo, SCNXActionRotateBy, SCNXActionRotateTo, SCNXActionRotateToShortest, SCNXActionTurnBy, SCNXActionTurnTo,
    SCNXActionScaleBy, SCNXActionScaleTo, SCNXActionFadeBy, SCNXActionFadeTo, SCNXActionFadeIn, SCNXActionFadeOut, SCNXActionHide,
    SCNXActionUnhide, SCNXActionWait, SCNXActionRemove, SCNXActionRun, SCNXActionCustom, SCNXActionSequence, SCNXActionGroup, SCNXActionRepeat,
};
extern HIDDEN id SCNXActionMake(NSInteger kind, SCNVector4 value, double duration, NSArray *_Nullable parts, id _Nullable block) NS_RETURNS_RETAINED;
extern HIDDEN id SCNXActionCopy(id model) NS_RETURNS_RETAINED;
extern HIDDEN id SCNXActionReversed(id model) NS_RETURNS_RETAINED;
extern HIDDEN double SCNXActionDuration(id model);
extern HIDDEN void SCNXActionConfigure(id model, double duration, NSInteger mode, double speed, float (^_Nullable timing)(float));
extern HIDDEN id SCNXActionStart(id model) NS_RETURNS_RETAINED;
/// Moves an action on; whether it's over.
extern HIDDEN BOOL SCNXActionAdvance(id run, SCNNode *node, double delta);

// Meshes of parametric geometries: @[interleaved floats, @[indices of a part…]].
extern HIDDEN NSArray *SCNXShapeMesh(NSString *shape, const double *numbers) NS_RETURNS_RETAINED;
/// Outlines, each an array of points as two doubles in data.
extern HIDDEN NSArray *SCNXExtrusion(NSArray<NSData *> *outlines, double depth, double chamfer, NSInteger mode) NS_RETURNS_RETAINED;
extern HIDDEN BOOL SCNXGeometryBounds(SCNGeometry *geometry, SCNVector3 *min, SCNVector3 *max);

// Stages.
extern HIDDEN id SCNXStageMake(SCNScene *scene) NS_RETURNS_RETAINED;
/// Makes the engine's copy of the tree what the nodes are now.
extern HIDDEN void SCNXStageSync(id stage);
/// Moves constraints, particles and physics on.
extern HIDDEN void SCNXStageAdvance(id stage, double delta);
extern HIDDEN CGImageRef _Nullable SCNXStageDraw(id stage, SCNNode *_Nullable pointOfView, NSInteger width, NSInteger height, NSInteger samples,
                                                 BOOL lights, NSColor *_Nullable background, BOOL inContext) CF_RETURNS_RETAINED;
extern HIDDEN NSArray<SCNHitTestResult *> *SCNXStageHitTest(id stage, SCNNode *_Nullable root, SCNVector3 from, SCNVector3 to,
                                                            NSDictionary *_Nullable options) NS_RETURNS_RETAINED;
/// What a node looks like: its transform and its world's, as last moved.
extern HIDDEN BOOL SCNXShownTransform(SCNNode *node, SCNMatrix4 *local, SCNMatrix4 *world);
extern HIDDEN SCNMatrix4 SCNXViewProjection(SCNNode *_Nullable pointOfView, double aspect);

// Physics.
extern HIDDEN void SCNXBodyPush(SCNPhysicsBody *body, NSInteger kind, SCNVector4 value, SCNVector3 position);
extern HIDDEN SCNVector4 SCNXBodyVelocity(SCNPhysicsBody *body, BOOL angular, SCNVector4 fallback);
extern HIDDEN BOOL SCNXBodyRests(SCNPhysicsBody *body);
extern HIDDEN NSArray<SCNHitTestResult *> *SCNXWorldRayTest(id stage, SCNVector3 from, SCNVector3 to, NSDictionary *_Nullable options) NS_RETURNS_RETAINED;
extern HIDDEN NSArray<SCNPhysicsContact *> *SCNXWorldContacts(id stage, SCNPhysicsBody *body, SCNPhysicsBody *_Nullable other,
                                                              NSDictionary *_Nullable options) NS_RETURNS_RETAINED;
extern HIDDEN NSArray<SCNPhysicsContact *> *SCNXWorldSweep(id stage, SCNPhysicsShape *shape, SCNMatrix4 from, SCNMatrix4 to,
                                                           NSDictionary *_Nullable options) NS_RETURNS_RETAINED;
extern HIDDEN double SCNXVehicleSpeed(SCNPhysicsVehicle *vehicle);

// Particles and files.
extern HIDDEN void SCNXParticlesReset(SCNParticleSystem *system);
extern HIDDEN BOOL SCNXReadScene(NSURL *_Nullable url, NSData *data, SCNScene *scene, NSError *_Nullable *_Nullable error);
extern HIDDEN NSArray<NSString *> *SCNXReadableExtensions(void) NS_RETURNS_RETAINED;

// The camera controller's movements, on a node.
enum { SCNXTranslate, SCNXLook, SCNXOrbit, SCNXTumble, SCNXRoll, SCNXDolly, SCNXLevel, SCNXFrame };
extern HIDDEN void SCNXCameraMove(SCNNode *camera, NSInteger movement, double x, double y, double z, SCNVector3 target, SCNVector3 up,
                                  const float *_Nullable limits);

NS_ASSUME_NONNULL_END
