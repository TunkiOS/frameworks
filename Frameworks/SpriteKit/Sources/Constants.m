#import <SpriteKit/SpriteKit.h>
#import <objc/message.h>
#import <objc/runtime.h>
#import <dlfcn.h>
#import <Metal/Metal.h>
#if TARGET_OS_IPHONE
#import <UIKit/UIKit.h>
#else
#import <AppKit/AppKit.h>
#endif

// SK3DNode is written in Objective-C, not Swift: its properties are SceneKit objects, and importing
// SceneKit into the Swift module would link the whole of it (and, through it, the system's own SpriteKit).
// SceneKit is not linked here either. Every SceneKit class and method is found at run time, and only
// when a scene was given, which means the program already loaded SceneKit; nothing is dlopen'ed, because
// loading it from here would bring in a second SpriteKit. Without SceneKit the node stays a blank sprite.

// What the Swift side of the node (SK3DNodeSprite.swift) provides: an engine sprite that calls back before
// each frame it is drawn, whose picture the node replaces.
@interface SKNode (SK3DSupport)
- (void)sk_install3DWithSize:(CGSize)size frameHandler:(void (^)(NSTimeInterval time))handler;
- (void)sk_set3DSize:(CGSize)size;
- (void)sk_set3DImage:(nullable CGImageRef)image;
- (void)sk_installEngineNode;
- (void)sk_writeArchive:(NSCoder *)coder;
- (void)sk_readArchive:(NSCoder *)coder;
@end

#if TARGET_OS_IPHONE || TARGET_OS_WATCH
typedef float SK3DFloat;
#else
typedef CGFloat SK3DFloat;
#endif
/// The layout of SceneKit's vector, which this file cannot name without importing SceneKit.
typedef struct { SK3DFloat x, y, z; } SK3DVector3;

static SK3DVector3 SK3DSendVector(id target, SEL selector, SK3DVector3 argument) {
#if defined(__x86_64__)
    SK3DVector3 result;
    ((void (*)(SK3DVector3 *, id, SEL, SK3DVector3))objc_msgSend_stret)(&result, target, selector, argument);
    return result;
#else
    return ((SK3DVector3 (*)(id, SEL, SK3DVector3))objc_msgSend)(target, selector, argument);
#endif
}

/// Pixels drawn for each point of the viewport.
static CGFloat SK3DScale(void) {
#if TARGET_OS_IPHONE
    return UIScreen.mainScreen.scale;
#else
    return NSScreen.mainScreen.backingScaleFactor ?: 1;
#endif
}

@implementation SK3DNode {
    id _renderer;
    NSTimeInterval _lastTime;
    BOOL _hasTime;
    /// Whether the renderer's picture, and so its projection, is older than a property that changes it.
    BOOL _stale;
    /// Whether a picture was made since the node got its scene.
    BOOL _rendered;
}

@synthesize viewportSize = _viewportSize;
@synthesize scnScene = _scnScene;
@synthesize pointOfView = _pointOfView;
@synthesize autoenablesDefaultLighting = _autoenablesDefaultLighting;
@synthesize sceneTime = _sceneTime;
@synthesize playing = _playing;
@synthesize loops = _loops;

- (instancetype)initWithViewportSize:(CGSize)viewportSize {
    self = [super init];
    if (self) [self sk_setUpWithViewportSize:viewportSize];
    return self;
}
- (instancetype)init { return [self initWithViewportSize:CGSizeMake(1, 1)]; }
- (nullable instancetype)initWithCoder:(NSCoder *)decoder {
    return [super initWithCoder:decoder];
}
- (void)sk_installEngineNode { [self sk_setUpWithViewportSize:CGSizeMake(1, 1)]; }

// QUIRK: an archive holds the viewport's size and the scene, and no other setting. Observed on macOS 27.0 by
// archiving a node with a size and a time; pinned by the node archive checks in Tests/ArchiveTests.swift.
- (void)sk_writeArchive:(NSCoder *)coder {
    [super sk_writeArchive:coder];
    [coder encodeObject:_scnScene forKey:@"_scene"];
#if TARGET_OS_IPHONE
    [coder encodeCGSize:_viewportSize forKey:@"viewportSize"];
#else
    [coder encodeSize:_viewportSize forKey:@"viewportSize"];
#endif
}
- (void)sk_readArchive:(NSCoder *)coder {
    [super sk_readArchive:coder];
#if TARGET_OS_IPHONE
    CGSize size = [coder decodeCGSizeForKey:@"viewportSize"];
#else
    CGSize size = [coder decodeSizeForKey:@"viewportSize"];
#endif
    if (size.width > 0 && size.height > 0) self.viewportSize = size;
    // The scene's class is there only when the program loaded SceneKit.
    Class sceneClass = NSClassFromString(@"SCNScene");
    if (sceneClass) self.scnScene = [coder decodeObjectOfClass:sceneClass forKey:@"_scene"];
}
+ (instancetype)nodeWithViewportSize:(CGSize)viewportSize { return [[self alloc] initWithViewportSize:viewportSize]; }

- (void)sk_setUpWithViewportSize:(CGSize)size {
    _viewportSize = size;
    // QUIRK: a new node lights its scene with the default light. Observed on macOS 27 by reading
    // autoenablesDefaultLighting of SK3DNode(viewportSize:); pinned by the "SK3DNode" block of Tests/main.swift.
    _autoenablesDefaultLighting = YES;
    _stale = YES;
    __weak SK3DNode *weakSelf = self;
    [self sk_install3DWithSize:size frameHandler:^(NSTimeInterval time) { [weakSelf sk_drawAtTime:time]; }];
}

- (CGSize)viewportSize { return _viewportSize; }
- (void)setViewportSize:(CGSize)size {
    _viewportSize = size;
    _stale = YES;
    [self sk_set3DSize:size];
}
- (SCNScene *)scnScene { return _scnScene; }
- (void)setScnScene:(SCNScene *)scene {
    _scnScene = scene;
    _stale = YES;
    _rendered = NO;
}
- (SCNNode *)pointOfView { return _pointOfView; }
- (void)setPointOfView:(SCNNode *)node {
    _pointOfView = node;
    _stale = YES;
}
- (BOOL)autoenablesDefaultLighting { return _autoenablesDefaultLighting; }
- (void)setAutoenablesDefaultLighting:(BOOL)value {
    _autoenablesDefaultLighting = value;
    _stale = YES;
}

/// The SceneKit renderer for the node's scene, or nil when there is no scene, no SceneKit or no Metal device.
- (id)sk_rendererForScene {
    if (!_scnScene) return nil;
    if (!_renderer) {
        Class rendererClass = NSClassFromString(@"SCNRenderer");
        id<MTLDevice> device = MTLCreateSystemDefaultDevice();
        if (!rendererClass || !device) return nil;
        _renderer = ((id (*)(Class, SEL, id, id))objc_msgSend)(rendererClass, NSSelectorFromString(@"rendererWithDevice:options:"), device, nil);
    }
    if (!_renderer) return nil;
    // Set on every picture: the scene's own objects change without telling the node.
    ((void (*)(id, SEL, id))objc_msgSend)(_renderer, NSSelectorFromString(@"setScene:"), _scnScene);
    ((void (*)(id, SEL, id))objc_msgSend)(_renderer, NSSelectorFromString(@"setPointOfView:"), _pointOfView);
    ((void (*)(id, SEL, BOOL))objc_msgSend)(_renderer, NSSelectorFromString(@"setAutoenablesDefaultLighting:"), _autoenablesDefaultLighting);
    ((void (*)(id, SEL, NSTimeInterval))objc_msgSend)(_renderer, NSSelectorFromString(@"setSceneTime:"), _sceneTime);
    return _renderer;
}

/// The end of the scene's animation timeline, or zero when the scene does not say.
- (NSTimeInterval)sk_sceneDuration {
    id scene = (id)_scnScene;
    if (![scene respondsToSelector:NSSelectorFromString(@"attributeForKey:")]) return 0;
    NSString *const *key = (NSString *const *)dlsym(RTLD_DEFAULT, "SCNSceneEndTimeAttributeKey");
    id end = ((id (*)(id, SEL, id))objc_msgSend)(scene, NSSelectorFromString(@"attributeForKey:"), key ? *key : @"endTime");
    return [end respondsToSelector:@selector(doubleValue)] ? [end doubleValue] : 0;
}

/// Moves the scene's clock on by the time since the last frame, while the node plays.
- (void)sk_advanceToTime:(NSTimeInterval)time {
    NSTimeInterval step = _hasTime ? MAX(time - _lastTime, 0) : 0;
    _lastTime = time;
    _hasTime = YES;
    if (!_playing || step == 0) return;
    _sceneTime += step;
    NSTimeInterval duration = _loops ? [self sk_sceneDuration] : 0;
    if (duration > 0 && _sceneTime >= duration) _sceneTime = fmod(_sceneTime, duration);
}

/// Draws the scene into the engine sprite, and leaves the renderer with the viewport the projections use.
- (void)sk_renderPicture {
    _stale = NO;
    id renderer = [self sk_rendererForScene];
    CGSize points = _viewportSize;
    CGFloat scale = SK3DScale();
    CGSize pixels = CGSizeMake(round(points.width * scale), round(points.height * scale));
    if (!renderer || pixels.width < 1 || pixels.height < 1 || pixels.width > 8192 || pixels.height > 8192) {
        [self sk_set3DImage:NULL];
        return;
    }
    // SCNAntialiasingModeNone is 0.
    id picture = ((id (*)(id, SEL, CFTimeInterval, CGSize, NSUInteger))objc_msgSend)(
        renderer, NSSelectorFromString(@"snapshotAtTime:withSize:antialiasingMode:"), _sceneTime, pixels, 0);
    CGImageRef image = NULL;
#if TARGET_OS_IPHONE
    image = [(UIImage *)picture CGImage];
#else
    image = [(NSImage *)picture CGImageForProposedRect:NULL context:nil hints:nil];
#endif
    _rendered = image != NULL;
    [self sk_set3DImage:image];
}

/// Called by the engine sprite before it draws a frame.
- (void)sk_drawAtTime:(NSTimeInterval)time {
    [self sk_advanceToTime:time];
    [self sk_renderPicture];
}

/// The renderer, once it has drawn the current scene, point of view and size, so its projections are valid.
- (id)sk_rendererForQueries {
    if (!_scnScene) return nil;
    if (_stale || !_rendered) [self sk_renderPicture];
    return _rendered ? _renderer : nil;
}

// QUIRK: SK3DNode answers in the viewport's pixels, with the origin at the bottom left and y growing up:
// for a 200 x 100 point viewport on a 2x display, a box at the scene's (2, 1, 0) up and to the right of the
// camera's axis projected to (234.6, 117.3) of a 400 x 200 picture, and hitTest(_:) found the box there and
// not at (234.6, 82.7). Observed by driving SK3DNode and SCNRenderer through their public API on macOS 27;
// pinned by the "SK3DNode" block of Tests/main.swift. Before the node's first frame the system answers zero
// and an empty list; this node draws once on demand instead.
- (NSArray<SCNHitTestResult *> *)hitTest:(CGPoint)point options:(NSDictionary<NSString *, id> *)options {
    id renderer = [self sk_rendererForQueries];
    if (!renderer) return @[];
    return ((NSArray *(*)(id, SEL, CGPoint, id))objc_msgSend)(renderer, NSSelectorFromString(@"hitTest:options:"), point, options) ?: @[];
}
- (vector_float3)projectPoint:(vector_float3)point {
    id renderer = [self sk_rendererForQueries];
    if (!renderer) return (vector_float3){0, 0, 0};
    SK3DVector3 result = SK3DSendVector(renderer, NSSelectorFromString(@"projectPoint:"), (SK3DVector3){point.x, point.y, point.z});
    return (vector_float3){(float)result.x, (float)result.y, (float)result.z};
}
- (vector_float3)unprojectPoint:(vector_float3)point {
    id renderer = [self sk_rendererForQueries];
    if (!renderer) return (vector_float3){0, 0, 0};
    SK3DVector3 result = SK3DSendVector(renderer, NSSelectorFromString(@"unprojectPoint:"), (SK3DVector3){point.x, point.y, point.z});
    return (vector_float3){(float)result.x, (float)result.y, (float)result.z};
}

@end

#if !TARGET_OS_IPHONE

// A reference that does not retain its target, kept as an associated object.
@interface SKWeakBox : NSObject
@property (nonatomic, weak) id target;
@end
@implementation SKWeakBox
@end

static char const kRole, kRoleDescription, kSubrole, kFrame, kParent, kChildren, kHelp, kLabel, kElement, kEnabled;

static id stored(id owner, void const *key) { return objc_getAssociatedObject(owner, key); }
static void store(id owner, void const *key, id value, objc_AssociationPolicy policy) {
    objc_setAssociatedObject(owner, key, value, policy);
}

/// The accessibility attributes of a node, kept outside the node because a category has no storage of its own.
@implementation SKNode (NSAccessibility)

- (BOOL)isAccessibilityElement { return [stored(self, &kElement) boolValue]; }
- (void)setAccessibilityElement:(BOOL)value { store(self, &kElement, @(value), OBJC_ASSOCIATION_RETAIN_NONATOMIC); }
- (NSString *)accessibilityRole { return stored(self, &kRole); }
- (void)setAccessibilityRole:(NSString *)value { store(self, &kRole, value, OBJC_ASSOCIATION_COPY_NONATOMIC); }
- (NSString *)accessibilityRoleDescription { return stored(self, &kRoleDescription); }
- (void)setAccessibilityRoleDescription:(NSString *)value { store(self, &kRoleDescription, value, OBJC_ASSOCIATION_COPY_NONATOMIC); }
- (NSString *)accessibilitySubrole { return stored(self, &kSubrole); }
- (void)setAccessibilitySubrole:(NSString *)value { store(self, &kSubrole, value, OBJC_ASSOCIATION_COPY_NONATOMIC); }
- (CGRect)accessibilityFrame { NSValue *v = stored(self, &kFrame); return v ? v.rectValue : CGRectZero; }
- (void)setAccessibilityFrame:(CGRect)value { store(self, &kFrame, [NSValue valueWithRect:value], OBJC_ASSOCIATION_RETAIN_NONATOMIC); }
- (id)accessibilityParent { return ((SKWeakBox *)stored(self, &kParent)).target; }
- (void)setAccessibilityParent:(id)value {
    SKWeakBox *box = [SKWeakBox new];
    box.target = value;
    store(self, &kParent, box, OBJC_ASSOCIATION_RETAIN_NONATOMIC);
}
- (NSArray *)accessibilityChildren { return stored(self, &kChildren); }
- (void)setAccessibilityChildren:(NSArray *)value { store(self, &kChildren, value, OBJC_ASSOCIATION_COPY_NONATOMIC); }
- (NSString *)accessibilityHelp { return stored(self, &kHelp); }
- (void)setAccessibilityHelp:(NSString *)value { store(self, &kHelp, value, OBJC_ASSOCIATION_COPY_NONATOMIC); }
- (NSString *)accessibilityLabel { return stored(self, &kLabel); }
- (void)setAccessibilityLabel:(NSString *)value { store(self, &kLabel, value, OBJC_ASSOCIATION_COPY_NONATOMIC); }
- (BOOL)isAccessibilityEnabled { return [stored(self, &kEnabled) boolValue]; }
- (void)setAccessibilityEnabled:(BOOL)value { store(self, &kEnabled, @(value), OBJC_ASSOCIATION_RETAIN_NONATOMIC); }
- (id)accessibilityHitTest:(CGPoint)point { return nil; }

@end

#endif

#pragma clang diagnostic push
#pragma clang diagnostic ignored "-Wobjc-protocol-method-implementation"
// The actions of scene files (SKActionLibrary.swift).
@interface SKAction (SKLibrary)
+ (nullable SKAction *)sk_libraryActionNamed:(NSString *)name url:(nullable NSURL *)url;
@end

// Class factories and event helpers declared in the headers. Swift imports a factory such as
// +uniformWithName: as an initializer, so the Swift implementation cannot define it as a class method;
// these forward to the matching initializer, or make a default object.
@implementation SKAction (SKImplementation)
+ (nullable SKAction *) actionNamed:(NSString *)name {
    return [self sk_libraryActionNamed:name url:nil];
}
+ (nullable SKAction *) actionNamed:(NSString *)name duration:(NSTimeInterval)duration {
    SKAction *action = [self sk_libraryActionNamed:name url:nil];
    action.duration = duration;
    return action;
}
+ (nullable SKAction *) actionNamed:(NSString *)name fromURL:(NSURL *)url {
    return [self sk_libraryActionNamed:name url:url];
}
+ (nullable SKAction *) actionNamed:(NSString *)name fromURL:(NSURL *)url duration:(NSTimeInterval)duration {
    SKAction *action = [self sk_libraryActionNamed:name url:url];
    action.duration = duration;
    return action;
}
@end
@implementation SKAttribute (SKImplementation)
+ (instancetype) attributeWithName:(NSString*)name type:(SKAttributeType)type {
    return [[self alloc] initWithName:name type:type];
}
@end
@implementation SKAttributeValue (SKImplementation)
+ (instancetype) valueWithFloat:(float)value {
    SKAttributeValue *result = [[self alloc] init];
    result.floatValue = value;
    return result;
}
+ (instancetype) valueWithVectorFloat2:(vector_float2)value {
    SKAttributeValue *result = [[self alloc] init];
    result.vectorFloat2Value = value;
    return result;
}
+ (instancetype) valueWithVectorFloat3:(vector_float3)value {
    SKAttributeValue *result = [[self alloc] init];
    result.vectorFloat3Value = value;
    return result;
}
+ (instancetype) valueWithVectorFloat4:(vector_float4)value {
    SKAttributeValue *result = [[self alloc] init];
    result.vectorFloat4Value = value;
    return result;
}
@end
@implementation SKRange (SKImplementation)
+ (instancetype) rangeWithLowerLimit:(CGFloat)lower upperLimit:(CGFloat)upper {
    return [[self alloc] initWithLowerLimit:lower upperLimit:upper];
}
+ (instancetype) rangeWithLowerLimit:(CGFloat)lower {
    return [[self alloc] initWithLowerLimit:lower upperLimit:CGFLOAT_MAX];
}
+ (instancetype) rangeWithUpperLimit:(CGFloat)upper {
    return [[self alloc] initWithLowerLimit:-CGFLOAT_MAX upperLimit:upper];
}
+ (instancetype) rangeWithConstantValue:(CGFloat)value {
    return [[self alloc] initWithLowerLimit:value upperLimit:value];
}
+ (instancetype) rangeWithValue:(CGFloat)value variance:(CGFloat)variance {
    return [[self alloc] initWithLowerLimit:value - variance upperLimit:value + variance];
}
@end
@implementation SKLabelNode (SKImplementation)
+ (instancetype) labelNodeWithText:(nullable NSString *)text {
    SKLabelNode *label = [[self alloc] init];
    label.text = text;
    return label;
}
+ (instancetype) labelNodeWithAttributedText:(nullable NSAttributedString *)attributedText {
    SKLabelNode *label = [[self alloc] init];
    label.attributedText = attributedText;
    return label;
}
+ (instancetype) labelNodeWithFontNamed:(nullable NSString *)fontName {
    return [[self alloc] initWithFontNamed:fontName];
}
@end
@implementation SKMutableTexture (SKImplementation)
+ (instancetype) mutableTextureWithSize:(CGSize)size {
    return [[self alloc] initWithSize:size];
}
@end
@interface SKNode (SKConfigure)
+ (nullable SKNode *)sk_loadNodeNamed:(NSString *)name class:(Class)cls error:(NSError **)error;
@end
@implementation SKNode (SKImplementation)
+ (instancetype) node {
    return [[self alloc] init];
}
+ (nullable instancetype) nodeWithFileNamed:(NSString*)filename {
    return (id)[SKNode sk_loadNodeNamed:filename class:self error:NULL];
}
+ (nullable instancetype) nodeWithFileNamed:(NSString *)filename securelyWithClasses:(NSSet<Class> *)classes andError:(NSError **)error {
    return (id)[SKNode sk_loadNodeNamed:filename class:self error:error];
}
@end
#if !(TARGET_OS_OSX && !TARGET_OS_MACCATALYST)
@implementation UITouch (SKImplementation)
- (CGPoint) locationInNode:(SKNode *)node {
    return (CGPoint){0};
}
- (CGPoint) previousLocationInNode:(SKNode *)node {
    return (CGPoint){0};
}
@end
#endif
#if TARGET_OS_OSX && !TARGET_OS_MACCATALYST
@implementation NSEvent (SKImplementation)
- (CGPoint) locationInNode:(SKNode *)node {
    return (CGPoint){0};
}
@end
#endif
@interface SKPhysicsBody (SKConfigure)
- (void)sk_configureWithCircleOfRadius:(CGFloat)radius center:(CGPoint)center;
- (void)sk_configureWithRectangleOfSize:(CGSize)size center:(CGPoint)center;
- (void)sk_configureWithPolygonFromPath:(CGPathRef)path;
- (void)sk_configureWithEdgeFromPoint:(CGPoint)start toPoint:(CGPoint)end;
- (void)sk_configureWithEdgeChainFromPath:(CGPathRef)path;
- (void)sk_configureWithEdgeLoopFromPath:(CGPathRef)path;
- (void)sk_configureWithEdgeLoopFromRect:(CGRect)rect;
- (void)sk_configureWithTexture:(SKTexture *)texture alphaThreshold:(float)alphaThreshold size:(CGSize)size;
- (void)sk_configureWithBodies:(NSArray<SKPhysicsBody *> *)bodies;
@end
@implementation SKPhysicsBody (SKImplementation)
+ (SKPhysicsBody *) bodyWithCircleOfRadius:(CGFloat)r {
    SKPhysicsBody *body = [[self alloc] init];
    [body sk_configureWithCircleOfRadius:r center:CGPointZero];
    return body;
}
+ (SKPhysicsBody *) bodyWithCircleOfRadius:(CGFloat)r center:(CGPoint)center {
    SKPhysicsBody *body = [[self alloc] init];
    [body sk_configureWithCircleOfRadius:r center:center];
    return body;
}
+ (SKPhysicsBody *) bodyWithRectangleOfSize:(CGSize)s {
    SKPhysicsBody *body = [[self alloc] init];
    [body sk_configureWithRectangleOfSize:s center:CGPointZero];
    return body;
}
+ (SKPhysicsBody *) bodyWithRectangleOfSize:(CGSize)s center:(CGPoint)center {
    SKPhysicsBody *body = [[self alloc] init];
    [body sk_configureWithRectangleOfSize:s center:center];
    return body;
}
+ (SKPhysicsBody *) bodyWithPolygonFromPath:(CGPathRef)path {
    SKPhysicsBody *body = [[self alloc] init];
    [body sk_configureWithPolygonFromPath:path];
    return body;
}
+ (SKPhysicsBody *) bodyWithEdgeFromPoint:(CGPoint)p1 toPoint:(CGPoint)p2 {
    SKPhysicsBody *body = [[self alloc] init];
    [body sk_configureWithEdgeFromPoint:p1 toPoint:p2];
    return body;
}
+ (SKPhysicsBody *) bodyWithEdgeChainFromPath:(CGPathRef)path {
    SKPhysicsBody *body = [[self alloc] init];
    [body sk_configureWithEdgeChainFromPath:path];
    return body;
}
+ (SKPhysicsBody *) bodyWithEdgeLoopFromPath:(CGPathRef)path {
    SKPhysicsBody *body = [[self alloc] init];
    [body sk_configureWithEdgeLoopFromPath:path];
    return body;
}
+ (SKPhysicsBody *) bodyWithEdgeLoopFromRect:(CGRect)rect {
    SKPhysicsBody *body = [[self alloc] init];
    [body sk_configureWithEdgeLoopFromRect:rect];
    return body;
}
+ (SKPhysicsBody *) bodyWithTexture:(SKTexture*)texture size:(CGSize)size {
    SKPhysicsBody *body = [[self alloc] init];
    [body sk_configureWithTexture:texture alphaThreshold:0 size:size];
    return body;
}
+ (SKPhysicsBody *) bodyWithTexture:(SKTexture*)texture alphaThreshold:(float)alphaThreshold size:(CGSize)size {
    SKPhysicsBody *body = [[self alloc] init];
    [body sk_configureWithTexture:texture alphaThreshold:alphaThreshold size:size];
    return body;
}
+ (SKPhysicsBody *) bodyWithBodies:(NSArray<SKPhysicsBody*> *)bodies {
    SKPhysicsBody *body = [[self alloc] init];
    [body sk_configureWithBodies:bodies];
    return body;
}
@end
@interface SKRenderer (SKConfigure)
- (void)sk_configureWithDevice:(id<MTLDevice>)device;
@end
@implementation SKRenderer (SKImplementation)
+ (SKRenderer *) rendererWithDevice:(id<MTLDevice>)device {
    SKRenderer *renderer = [[self alloc] init];
    [renderer sk_configureWithDevice:device];
    return renderer;
}
@end
@implementation SKReferenceNode (SKImplementation)
+ (instancetype) referenceNodeWithFileNamed:(NSString *)fileName {
    return [[self alloc] initWithFileNamed:fileName];
}
+ (instancetype) referenceNodeWithURL:(NSURL *)referenceURL {
    return [[self alloc] initWithURL:referenceURL];
}
@end
@implementation SKScene (SKImplementation)
+ (instancetype) sceneWithSize:(CGSize)size {
    return [[self alloc] initWithSize:size];
}
@end
@interface SKShader (SKConfigure)
- (void)sk_configureWithFileNamed:(NSString *)name;
@end
@implementation SKShader (SKImplementation)
+ (instancetype) shader {
    return [[self alloc] init];
}
+ (instancetype) shaderWithSource:(NSString *)source {
    return [[self alloc] initWithSource:source];
}
+ (instancetype) shaderWithSource:(NSString *)source uniforms:(NSArray<SKUniform*> *)uniforms {
    return [[self alloc] initWithSource:source uniforms:uniforms];
}
+ (instancetype) shaderWithFileNamed:(NSString *)name {
    SKShader *shader = [[self alloc] init];
    [shader sk_configureWithFileNamed:name];
    return shader;
}
@end
@interface SKShapeNode (SKConfigure)
- (void)sk_configureWithPath:(CGPathRef)path centered:(BOOL)centered;
- (void)sk_configureWithRoundedRect:(CGRect)rect cornerRadius:(CGFloat)cornerRadius;
- (void)sk_configureWithPoints:(CGPoint *)points count:(size_t)count;
- (void)sk_configureWithSplinePoints:(CGPoint *)points count:(size_t)count;
@end
@implementation SKShapeNode (SKImplementation)
+ (instancetype) shapeNodeWithPath:(CGPathRef)path {
    SKShapeNode *shape = [[self alloc] init];
    shape.path = path;
    return shape;
}
+ (instancetype) shapeNodeWithPath:(CGPathRef)path centered:(BOOL)centered {
    SKShapeNode *shape = [[self alloc] init];
    [shape sk_configureWithPath:path centered:centered];
    return shape;
}
+ (instancetype) shapeNodeWithRect:(CGRect)rect {
    SKShapeNode *shape = [[self alloc] init];
    CGPathRef path = CGPathCreateWithRect(rect, NULL);
    shape.path = path;
    CGPathRelease(path);
    return shape;
}
+ (instancetype) shapeNodeWithRectOfSize:(CGSize)size {
    return [self shapeNodeWithRect:CGRectMake(-size.width / 2, -size.height / 2, size.width, size.height)];
}
+ (instancetype) shapeNodeWithRect:(CGRect)rect cornerRadius:(CGFloat)cornerRadius {
    SKShapeNode *shape = [[self alloc] init];
    [shape sk_configureWithRoundedRect:rect cornerRadius:cornerRadius];
    return shape;
}
+ (instancetype) shapeNodeWithRectOfSize:(CGSize)size cornerRadius:(CGFloat)cornerRadius {
    return [self shapeNodeWithRect:CGRectMake(-size.width / 2, -size.height / 2, size.width, size.height) cornerRadius:cornerRadius];
}
+ (instancetype) shapeNodeWithCircleOfRadius:(CGFloat)radius {
    return [self shapeNodeWithEllipseInRect:CGRectMake(-radius, -radius, radius * 2, radius * 2)];
}
+ (instancetype) shapeNodeWithEllipseInRect:(CGRect)rect {
    SKShapeNode *shape = [[self alloc] init];
    CGPathRef path = CGPathCreateWithEllipseInRect(rect, NULL);
    shape.path = path;
    CGPathRelease(path);
    return shape;
}
+ (instancetype) shapeNodeWithEllipseOfSize:(CGSize)size {
    return [self shapeNodeWithEllipseInRect:CGRectMake(-size.width / 2, -size.height / 2, size.width, size.height)];
}
+ (instancetype) shapeNodeWithPoints:(CGPoint *)points count:(size_t)numPoints {
    SKShapeNode *shape = [[self alloc] init];
    [shape sk_configureWithPoints:points count:numPoints];
    return shape;
}
+ (instancetype) shapeNodeWithSplinePoints:(CGPoint *)points count:(size_t)numPoints {
    SKShapeNode *shape = [[self alloc] init];
    [shape sk_configureWithSplinePoints:points count:numPoints];
    return shape;
}
@end
@implementation SKSpriteNode (SKImplementation)
+ (instancetype) spriteNodeWithTexture:(nullable SKTexture *)texture size:(CGSize)size {
    return [[self alloc] initWithTexture:texture color:[SKColor whiteColor] size:size];
}
+ (instancetype) spriteNodeWithTexture:(nullable SKTexture *)texture {
    return [[self alloc] initWithTexture:texture];
}
+ (instancetype) spriteNodeWithTexture:(nullable SKTexture *)texture normalMap:(nullable SKTexture *)normalMap {
    SKSpriteNode *node = [[self alloc] initWithTexture:texture];
    node.normalTexture = normalMap;
    return node;
}
+ (instancetype) spriteNodeWithImageNamed:(NSString *)name {
    return [[self alloc] initWithImageNamed:name];
}
+ (instancetype) spriteNodeWithImageNamed:(NSString *)name normalMapped:(BOOL)generateNormalMap {
    SKSpriteNode *node = [[self alloc] initWithImageNamed:name];
    if (generateNormalMap) node.normalTexture = [node.texture textureByGeneratingNormalMap];
    return node;
}
+ (instancetype) spriteNodeWithColor:(SKColor *)color size:(CGSize)size {
    return [[self alloc] initWithColor:color size:size];
}
@end
@interface SKTexture (SKConfigure)
- (void)sk_configureWithNoiseSmoothness:(CGFloat)smoothness size:(CGSize)size kind:(NSInteger)kind;
- (void)sk_configureWithImageNamed:(NSString *)name;
- (void)sk_configureWithRect:(CGRect)rect inTexture:(SKTexture *)texture;
- (void)sk_configureWithCGImage:(CGImageRef)image;
- (void)sk_configureWithData:(NSData *)data size:(CGSize)size flipped:(BOOL)flipped;
- (void)sk_configureWithData:(NSData *)data size:(CGSize)size rowLength:(unsigned int)rowLength;
#if TARGET_OS_IPHONE
- (void)sk_configureWithImage:(UIImage *)image;
#else
- (void)sk_configureWithImage:(NSImage *)image;
#endif
@end
@implementation SKTexture (SKImplementation)
+ (instancetype) textureWithImageNamed:(NSString *)name {
    SKTexture *texture = [[self alloc] init];
    [texture sk_configureWithImageNamed:name];
    return texture;
}
+ (instancetype) textureWithRect:(CGRect)rect inTexture:(SKTexture *)texture {
    SKTexture *result = [[self alloc] init];
    [result sk_configureWithRect:rect inTexture:texture];
    return result;
}
+ (instancetype) textureVectorNoiseWithSmoothness:(CGFloat)smoothness size:(CGSize)size {
    SKTexture *texture = [[self alloc] init];
    [texture sk_configureWithNoiseSmoothness:smoothness size:size kind:2];
    return texture;
}
+ (instancetype) textureNoiseWithSmoothness:(CGFloat)smoothness size:(CGSize)size grayscale:(BOOL)grayscale {
    SKTexture *texture = [[self alloc] init];
    [texture sk_configureWithNoiseSmoothness:smoothness size:size kind:grayscale ? 0 : 1];
    return texture;
}
+ (instancetype) textureWithCGImage:(CGImageRef)image {
    SKTexture *texture = [[self alloc] init];
    [texture sk_configureWithCGImage:image];
    return texture;
}
#if TARGET_OS_IPHONE
+ (instancetype) textureWithImage:(UIImage *)image {
    SKTexture *texture = [[self alloc] init];
    [texture sk_configureWithImage:image];
    return texture;
}
#endif
#if !TARGET_OS_IPHONE
+ (instancetype) textureWithImage:(NSImage *)image {
    SKTexture *texture = [[self alloc] init];
    [texture sk_configureWithImage:image];
    return texture;
}
#endif
+ (instancetype) textureWithData:(NSData *)pixelData size:(CGSize)size {
    SKTexture *texture = [[self alloc] init];
    [texture sk_configureWithData:pixelData size:size flipped:NO];
    return texture;
}
+ (instancetype) textureWithData:(NSData *)pixelData size:(CGSize)size flipped:(BOOL)flipped {
    SKTexture *texture = [[self alloc] init];
    [texture sk_configureWithData:pixelData size:size flipped:flipped];
    return texture;
}
+ (instancetype) textureWithData:(NSData *)pixelData size:(CGSize)size rowLength:(unsigned int)rowLength alignment:(unsigned int)alignment {
    SKTexture *texture = [[self alloc] init];
    [texture sk_configureWithData:pixelData size:size rowLength:rowLength];
    return texture;
}
@end
@interface SKTextureAtlas (SKConfigure)
- (BOOL)sk_configureWithName:(NSString *)name;
- (void)sk_configureWithDictionary:(NSDictionary<NSString *, id> *)dictionary;
+ (SKTextureAtlas *)sk_sharedAtlasNamed:(NSString *)name;
@end
@implementation SKTextureAtlas (SKImplementation)
+ (instancetype) atlasNamed:(NSString *)name {
    return (id)[self sk_sharedAtlasNamed:name];
}
+ (instancetype) atlasWithDictionary:(NSDictionary<NSString*, id> *)properties {
    SKTextureAtlas *atlas = [[self alloc] init];
    [atlas sk_configureWithDictionary:properties];
    return atlas;
}
@end
@implementation SKTileDefinition (SKImplementation)
+ (instancetype) tileDefinitionWithTexture:(SKTexture *)texture {
    return [[self alloc] initWithTexture:texture];
}
+ (instancetype) tileDefinitionWithTexture:(SKTexture *)texture size:(CGSize)size {
    return [[self alloc] initWithTexture:texture size:size];
}
+ (instancetype) tileDefinitionWithTexture:(SKTexture *)texture normalTexture:(SKTexture *)normalTexture size:(CGSize)size {
    return [[self alloc] initWithTexture:texture normalTexture:normalTexture size:size];
}
+ (instancetype) tileDefinitionWithTextures:(NSArray<SKTexture *> *)textures size:(CGSize)size timePerFrame:(CGFloat)timePerFrame {
    return [[self alloc] initWithTextures:textures size:size timePerFrame:timePerFrame];
}
+ (instancetype) tileDefinitionWithTextures:(NSArray<SKTexture *> *)textures normalTextures:(NSArray<SKTexture *> *)normalTextures size:(CGSize)size timePerFrame:(CGFloat)timePerFrame {
    return [[self alloc] initWithTextures:textures normalTextures:normalTextures size:size timePerFrame:timePerFrame];
}
@end
@implementation SKTileMapNode (SKImplementation)
+ (instancetype) tileMapNodeWithTileSet:(SKTileSet *)tileSet columns:(NSUInteger)columns rows:(NSUInteger)rows tileSize:(CGSize)tileSize {
    return [[self alloc] initWithTileSet:tileSet columns:columns rows:rows tileSize:tileSize];
}
+ (instancetype) tileMapNodeWithTileSet:(SKTileSet *)tileSet columns:(NSUInteger)columns rows:(NSUInteger)rows tileSize:(CGSize)tileSize fillWithTileGroup:(SKTileGroup *)tileGroup {
    return [[self alloc] initWithTileSet:tileSet columns:columns rows:rows tileSize:tileSize fillWithTileGroup:tileGroup];
}
+ (instancetype) tileMapNodeWithTileSet:(SKTileSet *)tileSet columns:(NSUInteger)columns rows:(NSUInteger)rows tileSize:(CGSize)tileSize tileGroupLayout:(NSArray<SKTileGroup *> *)tileGroupLayout {
    return [[self alloc] initWithTileSet:tileSet columns:columns rows:rows tileSize:tileSize tileGroupLayout:tileGroupLayout];
}
@end
@interface SKTileSet (SKConfigure)
- (BOOL)sk_configureWithName:(NSString *)name;
- (BOOL)sk_configureWithURL:(NSURL *)url named:(nullable NSString *)name;
@end
@implementation SKTileSet (SKImplementation)
+ (instancetype) tileSetWithTileGroups:(NSArray<SKTileGroup *> *)tileGroups {
    return [[self alloc] initWithTileGroups:tileGroups];
}
+ (instancetype) tileSetWithTileGroups:(NSArray<SKTileGroup *> *)tileGroups tileSetType:(SKTileSetType)tileSetType {
    return [[self alloc] initWithTileGroups:tileGroups tileSetType:tileSetType];
}
+ (nullable instancetype) tileSetNamed:(NSString *)name {
    SKTileSet *tileSet = [[self alloc] init];
    return [tileSet sk_configureWithName:name] ? tileSet : nil;
}
+ (nullable instancetype) tileSetFromURL:(NSURL *)url {
    SKTileSet *tileSet = [[self alloc] init];
    return [tileSet sk_configureWithURL:url named:nil] ? tileSet : nil;
}
@end
@implementation SKTileGroup (SKImplementation)
+ (instancetype) tileGroupWithTileDefinition:(SKTileDefinition *)tileDefinition {
    return [[self alloc] initWithTileDefinition:tileDefinition];
}
+ (instancetype) tileGroupWithRules:(NSArray<SKTileGroupRule *> *)rules {
    return [[self alloc] initWithRules:rules];
}
@end
@implementation SKTileGroupRule (SKImplementation)
+ (instancetype) tileGroupRuleWithAdjacency:(SKTileAdjacencyMask)adjacency tileDefinitions:(NSArray<SKTileDefinition*>*)tileDefinitions {
    return [[self alloc] initWithAdjacency:adjacency tileDefinitions:tileDefinitions];
}
@end
@implementation SKTransition (SKImplementation)
+ (SKTransition *) transitionWithCIFilter:(CIFilter *)filter duration:(NSTimeInterval)sec {
    return [[self alloc] init];
}
@end
@implementation SKUniform (SKImplementation)
+ (instancetype) uniformWithName:(NSString *)name {
    return [[self alloc] initWithName:name];
}
+ (instancetype) uniformWithName:(NSString *)name texture:(nullable SKTexture*)texture {
    return [[self alloc] initWithName:name texture:texture];
}
+ (instancetype) uniformWithName:(NSString *)name float:(float)value {
    return [[self alloc] initWithName:name float:value];
}
+ (instancetype) uniformWithName:(NSString *)name vectorFloat2:(vector_float2)value {
    return [[self alloc] initWithName:name vectorFloat2:value];
}
+ (instancetype) uniformWithName:(NSString *)name vectorFloat3:(vector_float3)value {
    return [[self alloc] initWithName:name vectorFloat3:value];
}
+ (instancetype) uniformWithName:(NSString *)name vectorFloat4:(vector_float4)value {
    return [[self alloc] initWithName:name vectorFloat4:value];
}
+ (instancetype) uniformWithName:(NSString *)name matrixFloat2x2:(matrix_float2x2)value {
    return [[self alloc] initWithName:name matrixFloat2x2:value];
}
+ (instancetype) uniformWithName:(NSString *)name matrixFloat3x3:(matrix_float3x3)value {
    return [[self alloc] initWithName:name matrixFloat3x3:value];
}
+ (instancetype) uniformWithName:(NSString *)name matrixFloat4x4:(matrix_float4x4)value {
    return [[self alloc] initWithName:name matrixFloat4x4:value];
}
#if !TARGET_OS_MACCATALYST && __has_include(<GLKit/GLKMath.h>)
+ (instancetype) uniformWithName:(NSString *)name floatVector2:(GLKVector2)value {
    return [[self alloc] initWithName:name floatVector2:value];
}
#endif
#if !TARGET_OS_MACCATALYST && __has_include(<GLKit/GLKMath.h>)
+ (instancetype) uniformWithName:(NSString *)name floatVector3:(GLKVector3)value {
    return [[self alloc] initWithName:name floatVector3:value];
}
#endif
#if !TARGET_OS_MACCATALYST && __has_include(<GLKit/GLKMath.h>)
+ (instancetype) uniformWithName:(NSString *)name floatVector4:(GLKVector4)value {
    return [[self alloc] initWithName:name floatVector4:value];
}
#endif
#if !TARGET_OS_MACCATALYST && __has_include(<GLKit/GLKMath.h>)
+ (instancetype) uniformWithName:(NSString *)name floatMatrix2:(GLKMatrix2)value {
    return [[self alloc] initWithName:name floatMatrix2:value];
}
#endif
#if !TARGET_OS_MACCATALYST && __has_include(<GLKit/GLKMath.h>)
+ (instancetype) uniformWithName:(NSString *)name floatMatrix3:(GLKMatrix3)value {
    return [[self alloc] initWithName:name floatMatrix3:value];
}
#endif
#if !TARGET_OS_MACCATALYST && __has_include(<GLKit/GLKMath.h>)
+ (instancetype) uniformWithName:(NSString *)name floatMatrix4:(GLKMatrix4)value {
    return [[self alloc] initWithName:name floatMatrix4:value];
}
#endif
@end
@implementation SKVideoNode (SKImplementation)
+ (SKVideoNode *) videoNodeWithVideoFileNamed:(NSString *)videoFile {
    return [[self alloc] initWithVideoFileNamed:videoFile];
}
+ (SKVideoNode *) videoNodeWithFileNamed:(NSString *)videoFile {
    return [[self alloc] initWithFileNamed:videoFile];
}
+ (SKVideoNode *) videoNodeWithVideoURL:(NSURL *)videoURL {
    return [[self alloc] initWithVideoURL:videoURL];
}
+ (SKVideoNode *) videoNodeWithURL:(NSURL *)videoURL {
    return [[self alloc] initWithURL:videoURL];
}
@end
@implementation SKWarpGeometryGrid (SKImplementation)
+ (instancetype) grid {
    return [[self alloc] init];
}
+ (instancetype) gridWithColumns:(NSInteger)cols rows:(NSInteger)rows {
    return [[self alloc] initWithColumns:cols rows:rows sourcePositions:NULL destPositions:NULL];
}
+ (instancetype) gridWithColumns:(NSInteger)cols rows:(NSInteger)rows sourcePositions:(nullable const vector_float2 *)sourcePositions destPositions:(nullable const vector_float2 *)destPositions {
    return [[self alloc] initWithColumns:cols rows:rows sourcePositions:sourcePositions destPositions:destPositions];
}
@end
#pragma clang diagnostic pop

// QUIRK: SpriteKit's archives name a physics body's class PKPhysicsBody (observed on macOS 27.0.1 by
// archiving bodies with NSKeyedArchiver; pinned by the physics archive checks in Tests/ArchiveTests.swift). Bodies are
// written under that name and the name is read back as SKPhysicsBody, so archives pass both ways.
@implementation SKPhysicsBody (SKArchiveName)
+ (void)load {
    [NSKeyedArchiver setClassName:@"PKPhysicsBody" forClass:[SKPhysicsBody class]];
    [NSKeyedUnarchiver setClass:[SKPhysicsBody class] forClassName:@"PKPhysicsBody"];
}
@end

// QUIRK: joints, worlds and regions go by these names in SpriteKit's archives (observed on macOS 27.0 by
// archiving a world with its joints and a field's region; pinned by the physics archive checks in Tests/ArchiveTests.swift).
@interface SKRegionShape : NSObject
@end
@implementation SKPhysicsWorld (SKArchiveNames)
+ (void)load {
    NSDictionary<NSString *, Class> *names = @{
        @"PKPhysicsWorld" : [SKPhysicsWorld class],
        @"PKPhysicsJointRevolute" : [SKPhysicsJointPin class],
        @"PKPhysicsJointWeld" : [SKPhysicsJointFixed class],
        @"PKPhysicsJointPrismatic" : [SKPhysicsJointSliding class],
        @"PKPhysicsJointDistance" : [SKPhysicsJointSpring class],
        @"PKRegion" : [SKRegionShape class],
    };
    for (NSString *name in names) {
        [NSKeyedArchiver setClassName:name forClass:names[name]];
        [NSKeyedUnarchiver setClass:names[name] forClassName:name];
    }
}
@end

// A keyed archiver asks for `supportsSecureCoding` of every class with an initWithCoder: of its own, and refuses a
// secure archive of one that only inherits the answer. These classes have one; the answer is given here for all.
#define SK_SECURE(name) \
    @implementation name (SKSecureCoding) \
    + (BOOL)supportsSecureCoding { return YES; } \
    @end
SK_SECURE(SK3DNode)
SK_SECURE(SKAudioNode)
SK_SECURE(SKCameraNode)
SK_SECURE(SKCropNode)
SK_SECURE(SKEffectNode)
SK_SECURE(SKEmitterNode)
SK_SECURE(SKFieldNode)
SK_SECURE(SKLabelNode)
SK_SECURE(SKLightNode)
SK_SECURE(SKMutableTexture)
SK_SECURE(SKPhysicsJointFixed)
SK_SECURE(SKPhysicsJointLimit)
SK_SECURE(SKPhysicsJointPin)
SK_SECURE(SKPhysicsJointSliding)
SK_SECURE(SKPhysicsJointSpring)
SK_SECURE(SKReferenceNode)
SK_SECURE(SKScene)
SK_SECURE(SKShapeNode)
SK_SECURE(SKSpriteNode)
SK_SECURE(SKTileMapNode)
SK_SECURE(SKTransformNode)
SK_SECURE(SKVideoNode)
SK_SECURE(SKWarpGeometryGrid)
#undef SK_SECURE
