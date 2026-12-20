#import <SpriteKit/SpriteKit.h>
#import <objc/runtime.h>

// SK3DNode is written here, not in Swift: its properties are SceneKit objects, and importing SceneKit
// into the Swift module would link the whole of it (and, through it, the system's own SpriteKit).
@implementation SK3DNode

@synthesize viewportSize = _viewportSize;
@synthesize scnScene = _scnScene;
@synthesize sceneTime = _sceneTime;
@synthesize playing = _playing;
@synthesize loops = _loops;
@synthesize pointOfView = _pointOfView;
@synthesize autoenablesDefaultLighting = _autoenablesDefaultLighting;

- (instancetype)initWithViewportSize:(CGSize)viewportSize {
    self = [super init];
    if (self) _viewportSize = viewportSize;
    return self;
}
- (nullable instancetype)initWithCoder:(NSCoder *)decoder {
    self = [super initWithCoder:decoder];
    return self;
}
+ (instancetype)nodeWithViewportSize:(CGSize)viewportSize { return [[self alloc] initWithViewportSize:viewportSize]; }
- (NSArray<SCNHitTestResult *> *)hitTest:(CGPoint)point options:(NSDictionary<NSString *, id> *)options { return @[]; }
- (vector_float3)projectPoint:(vector_float3)point { return point; }
- (vector_float3)unprojectPoint:(vector_float3)point { return point; }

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
// Class factories and event helpers declared in the headers. Swift imports a factory such as
// +uniformWithName: as an initializer, so the Swift implementation cannot define it as a class method;
// these forward to the matching initializer, or make a default object.
@implementation SKAction (SKImplementation)
+ (nullable SKAction *) actionNamed:(NSString *)name {
    return [[self alloc] init];
}
+ (nullable SKAction *) actionNamed:(NSString *)name duration:(NSTimeInterval)duration {
    return [[self alloc] init];
}
+ (nullable SKAction *) actionNamed:(NSString *)name fromURL:(NSURL *)url {
    return [[self alloc] init];
}
+ (nullable SKAction *) actionNamed:(NSString *)name fromURL:(NSURL *)url duration:(NSTimeInterval)duration {
    return [[self alloc] init];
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
@end
@implementation SKTextureAtlas (SKImplementation)
+ (instancetype) atlasNamed:(NSString *)name {
    SKTextureAtlas *atlas = [[self alloc] init];
    [atlas sk_configureWithName:name];
    return atlas;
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
