// Moving scenes on and drawing them.
#import "Internal.h"
#pragma clang diagnostic ignored "-Wdeprecated-declarations"
#import <dlfcn.h>

NSInteger SCNXSamples(SCNAntialiasingMode mode) { return mode == SCNAntialiasingModeNone ? 1 : 1 << mode; }

@implementation SCNRenderer {
    CGLContextObj _context;
    BOOL _hasUpdated;
    CFTimeInterval _lastTime;
    CGRect _currentViewport;
    SCNNode *_ownCamera;
    NSUInteger _shownValues;
    MTLRenderPassDescriptor *_pass;
    BOOL _playing;
}
@synthesize scene = _scene, sceneTime = _sceneTime, delegate = _delegate, loops = _loops, pointOfView = _pointOfView, playing = _playing;
@synthesize autoenablesDefaultLighting = _autoenablesDefaultLighting, jitteringEnabled = _jitteringEnabled;
@synthesize temporalAntialiasingEnabled = _temporalAntialiasingEnabled, showsStatistics = _showsStatistics, debugOptions = _debugOptions;
@synthesize overlaySKScene = _overlaySKScene, device = _device, commandQueue = _commandQueue, audioListener = _audioListener;
@synthesize currentViewport = _currentViewport, usesReverseZ = _usesReverseZ, technique = _technique;

- (instancetype)init {
    if ((self = [super init])) {
        _loops = YES;
        _usesReverseZ = YES;
    }
    return self;
}
+ (instancetype)rendererWithContext:(CGLContextObj)context options:(NSDictionary *)options {
    SCNRenderer *renderer = [self new];
    renderer->_context = context ? CGLRetainContext(context) : NULL;
    return renderer;
}
+ (instancetype)rendererWithDevice:(id<MTLDevice>)device options:(NSDictionary *)options {
    SCNRenderer *renderer = [self new];
    renderer->_device = device;
    renderer->_commandQueue = [device newCommandQueue];
    return renderer;
}
- (void)dealloc { if (_context) CGLReleaseContext(_context); }

- (void)setScene:(SCNScene *)scene {
    if (scene == _scene) return;
    _scene = scene;
    _hasUpdated = NO;
    _sceneTime = 0;
    _ownCamera = nil;
    if (_pointOfView && _pointOfView.scnx_owningScene != scene) _pointOfView = nil;
}
// The change is shown at once: transitions belong to SpriteKit, and no way to draw them is public.
- (void)presentScene:(SCNScene *)scene withTransition:(SKTransition *)transition incomingPointOfView:(SCNNode *)pointOfView completionHandler:(void (^)(void))handler {
    self.scene = scene;
    self.pointOfView = pointOfView;
    if (handler) dispatch_async(dispatch_get_main_queue(), handler);
}
- (NSTimeInterval)currentTime { return _sceneTime; }
- (void)setCurrentTime:(NSTimeInterval)time { _sceneTime = time; }
- (id<SCNSceneRenderer>)scnx_told { return _scnx_owner ?: self; }

// MARK: Seeing

/// The node to see from: the one set, else the scene's first camera, else one that sees all of the scene.
- (SCNNode *)scnx_eye {
    if (_pointOfView || !_scene) return _pointOfView;
    __block SCNNode *found = nil;
    SCNXWalk(_scene.rootNode, ^BOOL(SCNNode *node) {
        if (!found && node.camera) found = node;
        return !found;
    });
    if (found) return found;
    if (!_ownCamera) {
        _ownCamera = [SCNNode node];
        _ownCamera.camera = [SCNCamera camera];
    }
    SCNVector3 center;
    CGFloat radius = 0;
    if (![_scene.rootNode getBoundingSphereCenter:&center radius:&radius]) center = SCNVector3Zero;
    radius = MAX(radius, 0.01);
    CGFloat distance = radius / sin(M_PI / 6);
    BOOL animated = SCNTransaction.disableActions;
    SCNTransaction.disableActions = YES;
    _ownCamera.position = (SCNVector3){center.x, center.y, center.z + distance};
    _ownCamera.camera.zNear = distance / 100;
    _ownCamera.camera.zFar = (distance + radius) * 2;
    SCNTransaction.disableActions = animated;
    return _ownCamera;
}
- (CGSize)scnx_places {
    CGSize size = _scnx_size.width > 0 && _scnx_size.height > 0 ? _scnx_size : _currentViewport.size;
    return size.width > 0 && size.height > 0 ? size : CGSizeMake(1, 1);
}
- (SCNVector3)projectPoint:(SCNVector3)p {
    CGSize size = self.scnx_places;
    SCNMatrix4 m = SCNXViewProjection(self.scnx_eye, size.width / size.height);
    double w = p.x * m.m14 + p.y * m.m24 + p.z * m.m34 + m.m44;
    if (w == 0) return SCNVector3Zero;
    SCNVector3 clip = SCNXTransformPoint(m, p);
    return (SCNVector3){(clip.x + 1) / 2 * size.width, (clip.y + 1) / 2 * size.height, (clip.z + 1) / 2};
}
- (SCNVector3)unprojectPoint:(SCNVector3)p {
    CGSize size = self.scnx_places;
    SCNMatrix4 m = SCNMatrix4Invert(SCNXViewProjection(self.scnx_eye, size.width / size.height));
    SCNVector3 clip = {p.x / size.width * 2 - 1, p.y / size.height * 2 - 1, p.z * 2 - 1};
    double w = clip.x * m.m14 + clip.y * m.m24 + clip.z * m.m34 + m.m44;
    if (w == 0) return SCNVector3Zero;
    return SCNXTransformPoint(m, clip);
}
- (NSArray<SCNHitTestResult *> *)hitTest:(CGPoint)point options:(NSDictionary<SCNHitTestOption, id> *)options {
    if (!_scene) return @[];
    if (!_hasUpdated) SCNXStageSync(_scene.scnx_stage);
    SCNVector3 near = [self unprojectPoint:(SCNVector3){point.x, point.y, 0}], far = [self unprojectPoint:(SCNVector3){point.x, point.y, 1}];
    return SCNXStageHitTest(_scene.scnx_stage, options[SCNHitTestRootNodeKey], near, far, options);
}
- (BOOL)isNodeInsideFrustum:(SCNNode *)node withPointOfView:(SCNNode *)pov {
    CGSize size = self.scnx_places;
    SCNVector3 low, high;
    if (![node getBoundingBoxMin:&low max:&high]) low = high = SCNVector3Zero;
    SCNMatrix4 world = node.presentationNode.worldTransform;
    SCNMatrix4 m = SCNMatrix4Mult(world, SCNXViewProjection(pov, size.width / size.height));
    // Outside when every corner is on the far side of one of the six planes.
    int outside[6] = {0};
    for (int corner = 0; corner < 8; corner++) {
        double x = corner & 1 ? high.x : low.x, y = corner & 2 ? high.y : low.y, z = corner & 4 ? high.z : low.z;
        double c[3] = {x * m.m11 + y * m.m21 + z * m.m31 + m.m41, x * m.m12 + y * m.m22 + z * m.m32 + m.m42, x * m.m13 + y * m.m23 + z * m.m33 + m.m43};
        double w = x * m.m14 + y * m.m24 + z * m.m34 + m.m44;
        for (int i = 0; i < 3; i++) {
            outside[i * 2] += c[i] < -w;
            outside[i * 2 + 1] += c[i] > w;
        }
    }
    for (int i = 0; i < 6; i++) if (outside[i] == 8) return NO;
    return YES;
}
- (NSArray<SCNNode *> *)nodesInsideFrustumWithPointOfView:(SCNNode *)pov {
    NSMutableArray *found = [NSMutableArray array];
    if (_scene) SCNXWalk(_scene.rootNode, ^BOOL(SCNNode *node) {
        if (node.geometry && [self isNodeInsideFrustum:node withPointOfView:pov]) [found addObject:node];
        return YES;
    });
    return found;
}

// MARK: Frames

- (void)updateAtTime:(CFTimeInterval)time {
    id<SCNSceneRenderer> told = self.scnx_told;
    id<SCNSceneRendererDelegate> delegate = _delegate;
    if ([delegate respondsToSelector:@selector(renderer:updateAtTime:)]) [delegate renderer:told updateAtTime:time];
    double step = _hasUpdated ? MAX(time - _lastTime, 0) : 0;
    _hasUpdated = YES;
    _lastTime = time;
    SCNScene *scene = _scene;
    if (!scene) return;
    if (scene.paused) step = 0;
    if (_playing) {
        double start = [[scene attributeForKey:SCNSceneStartTimeAttributeKey] doubleValue], end = [[scene attributeForKey:SCNSceneEndTimeAttributeKey] doubleValue];
        _sceneTime += step;
        if (end > start && _sceneTime > end) {
            _sceneTime = _loops ? start + fmod(_sceneTime - start, end - start) : end;
            _playing = _loops;
        }
    }
    NSArray *changes = SCNXAnimateTree(scene.rootNode, step, _sceneTime);
    _shownValues = changes.count;
    if ([delegate respondsToSelector:@selector(renderer:didApplyAnimationsAtTime:)]) [delegate renderer:told didApplyAnimationsAtTime:time];
    SCNXWithShownValues(changes, ^{ SCNXStageSync(scene.scnx_stage); });
    SCNXStageAdvance(scene.scnx_stage, step);
    if ([delegate respondsToSelector:@selector(renderer:didSimulatePhysicsAtTime:)]) [delegate renderer:told didSimulatePhysicsAtTime:time];
    if ([delegate respondsToSelector:@selector(renderer:didApplyConstraintsAtTime:)]) [delegate renderer:told didApplyConstraintsAtTime:time];
    [self scnx_listen];
}
/// Sounds are heard from the listener, or from where the scene is seen.
- (void)scnx_listen {
    __block BOOL heard = NO;
    SCNXWalk(_scene.rootNode, ^BOOL(SCNNode *node) {
        for (SCNAudioPlayer *player in node.audioPlayers) {
            heard = YES;
            [player scnx_place];
        }
        return YES;
    });
    if (!heard) return;
    SCNNode *ears = (_audioListener ?: self.scnx_eye).presentationNode;
    SCNVector3 place = ears.worldPosition, front = ears.worldFront, up = ears.worldUp;
    AVAudioEnvironmentNode *room = SCNXAudioEnvironment();
    room.listenerPosition = AVAudioMake3DPoint((float)place.x, (float)place.y, (float)place.z);
    room.listenerVectorOrientation = AVAudioMake3DVectorOrientation(AVAudioMake3DVector((float)front.x, (float)front.y, (float)front.z),
                                                                    AVAudioMake3DVector((float)up.x, (float)up.y, (float)up.z));
}
- (BOOL)scnx_isBusy {
    if (_playing || _shownValues > 0) return YES;
    __block BOOL busy = NO;
    if (_scene && !_scene.paused) SCNXWalk(_scene.rootNode, ^BOOL(SCNNode *node) {
        busy = busy || node.hasActions || node.particleSystems.count || node.constraints.count || (node.physicsBody && !node.physicsBody.isResting)
            || [node scnx_animator:NO].isBusy || [node.geometry scnx_animator:NO].isBusy || [node.morpher scnx_animator:NO].isBusy;
        for (SCNMaterial *material in node.geometry.materials) busy = busy || [material scnx_animator:NO].isBusy;
        return !busy;
    });
    return busy || (_scene && _scene.scnx_particleNodes.count > 0);
}

/// Draws between telling the delegate it's about to and that it has.
- (CGImageRef)scnx_drawAt:(CFTimeInterval)time pixels:(CGSize)pixels samples:(NSInteger)samples inContext:(BOOL)inContext CF_RETURNS_RETAINED {
    SCNScene *scene = _scene;
    if (!scene) return NULL;
    if (!_hasUpdated) SCNXStageSync(scene.scnx_stage);
    id<SCNSceneRenderer> told = self.scnx_told;
    id<SCNSceneRendererDelegate> delegate = _delegate;
    if ([delegate respondsToSelector:@selector(renderer:willRenderScene:atTime:)]) [delegate renderer:told willRenderScene:scene atTime:time];
    // The camera found for the first frame stays the point of view.
    SCNNode *eye = self.scnx_eye;
    if (eye != _ownCamera) _pointOfView = eye;
    CGImageRef image = SCNXStageDraw(scene.scnx_stage, eye, MAX((NSInteger)llround(pixels.width), 1), MAX((NSInteger)llround(pixels.height), 1),
                                     samples, _autoenablesDefaultLighting, _scnx_backdrop, inContext);
    if ([delegate respondsToSelector:@selector(renderer:didRenderScene:atTime:)]) [delegate renderer:told didRenderScene:scene atTime:time];
    return image;
}
- (CGImageRef)scnx_imageAt:(CFTimeInterval)time pixels:(CGSize)pixels samples:(NSInteger)samples { return [self scnx_drawAt:time pixels:pixels samples:samples inContext:NO]; }
- (CGImageRef)scnx_frameAt:(CFTimeInterval)time pixels:(CGSize)pixels samples:(NSInteger)samples {
    [self updateAtTime:time];
    return [self scnx_drawAt:time pixels:pixels samples:samples inContext:NO];
}
- (NSImage *)snapshotAtTime:(CFTimeInterval)time withSize:(CGSize)size antialiasingMode:(SCNAntialiasingMode)mode {
    _currentViewport = (CGRect){CGPointZero, size};
    CGImageRef image = [self scnx_frameAt:time pixels:size samples:SCNXSamples(mode)];
    if (!image) return [[NSImage alloc] initWithSize:size];
    NSImage *made = [[NSImage alloc] initWithCGImage:image size:size];
    CGImageRelease(image);
    return made;
}

// MARK: Drawing into the program's own

- (void)renderAtTime:(CFTimeInterval)time {
    CGLContextObj before = CGLGetCurrentContext();
    if (_context) CGLSetCurrentContext(_context);
    if (CGLGetCurrentContext()) {
        // The size is that of the viewport the program set.
        void (*getIntegers)(unsigned, int *) = dlsym(RTLD_DEFAULT, "glGetIntegerv");
        int place[4] = {0, 0, 1, 1};
        if (getIntegers) getIntegers(0x0BA2, place);
        _currentViewport = CGRectMake(place[0], place[1], place[2], place[3]);
        [self updateAtTime:time];
        CGImageRef image = [self scnx_drawAt:time pixels:_currentViewport.size samples:1 inContext:YES];
        CGImageRelease(image);
    }
    if (_context) CGLSetCurrentContext(before);
}
- (void)render { [self renderAtTime:CACurrentMediaTime()]; }
- (void)renderAtTime:(CFTimeInterval)time viewport:(CGRect)viewport commandBuffer:(id<MTLCommandBuffer>)commands passDescriptor:(MTLRenderPassDescriptor *)pass {
    [self updateAtTime:time];
    [self scnx_renderAt:time viewport:viewport commands:commands pass:pass];
}
- (void)renderWithViewport:(CGRect)viewport commandBuffer:(id<MTLCommandBuffer>)commands passDescriptor:(MTLRenderPassDescriptor *)pass {
    [self scnx_renderAt:_hasUpdated ? _lastTime : CACurrentMediaTime() viewport:viewport commands:commands pass:pass];
}
/// Draws the frame and copies it into the pass's texture, over what's there.
- (void)scnx_renderAt:(CFTimeInterval)time viewport:(CGRect)viewport commands:(id<MTLCommandBuffer>)commands pass:(MTLRenderPassDescriptor *)pass {
    _currentViewport = viewport;
    _pass = pass;
    id<MTLTexture> target = pass.colorAttachments[0].resolveTexture ?: pass.colorAttachments[0].texture;
    CGImageRef image = [self scnx_drawAt:time pixels:viewport.size samples:target ? MAX((NSInteger)pass.colorAttachments[0].texture.sampleCount, 1) : 1 inContext:NO];
    _pass = nil;
    MTLPixelFormat format = target.pixelFormat;
    BOOL blueFirst = format == MTLPixelFormatBGRA8Unorm || format == MTLPixelFormatBGRA8Unorm_sRGB;
    if (!image || !target || (!blueFirst && format != MTLPixelFormatRGBA8Unorm && format != MTLPixelFormatRGBA8Unorm_sRGB)) {
        CGImageRelease(image);
        return;
    }
    NSInteger x = MAX((NSInteger)viewport.origin.x, 0), y = MAX((NSInteger)viewport.origin.y, 0);
    NSInteger width = MIN((NSInteger)CGImageGetWidth(image), (NSInteger)target.width - x), height = MIN((NSInteger)CGImageGetHeight(image), (NSInteger)target.height - y);
    if (width > 0 && height > 0) {
        NSUInteger row = (CGImageGetWidth(image) * 4 + 255) / 256 * 256;
        id<MTLBuffer> pixels = [commands.device newBufferWithLength:row * CGImageGetHeight(image) options:MTLResourceStorageModeShared];
        CGColorSpaceRef space = CGColorSpaceCreateWithName(kCGColorSpaceSRGB);
        CGBitmapInfo order = blueFirst ? (CGBitmapInfo)kCGImageAlphaPremultipliedFirst | kCGBitmapByteOrder32Little : (CGBitmapInfo)kCGImageAlphaPremultipliedLast;
        CGContextRef context = CGBitmapContextCreate(pixels.contents, CGImageGetWidth(image), CGImageGetHeight(image), 8, row, space, order);
        CGColorSpaceRelease(space);
        if (context) {
            CGContextSetBlendMode(context, kCGBlendModeCopy);
            CGContextDrawImage(context, CGRectMake(0, 0, CGImageGetWidth(image), CGImageGetHeight(image)), image);
            CGContextRelease(context);
            id<MTLBlitCommandEncoder> copy = [commands blitCommandEncoder];
            [copy copyFromBuffer:pixels sourceOffset:0 sourceBytesPerRow:row sourceBytesPerImage:row * CGImageGetHeight(image)
                      sourceSize:MTLSizeMake(width, height, 1) toTexture:target destinationSlice:pass.colorAttachments[0].slice
                destinationLevel:pass.colorAttachments[0].level destinationOrigin:MTLOriginMake(x, y, 0)];
            [copy endEncoding];
        }
    }
    CGImageRelease(image);
}
- (CFTimeInterval)nextFrameTime { return self.scnx_isBusy ? (_hasUpdated ? _lastTime : CACurrentMediaTime()) : INFINITY; }
// Light probes light nothing here, so there's nothing to bring up to date.
- (void)updateProbes:(NSArray<SCNNode *> *)probes atTime:(CFTimeInterval)time {}

// Everything a frame needs is made as it's drawn, so an object is always ready.
- (BOOL)prepareObject:(id)object shouldAbortBlock:(NS_NOESCAPE BOOL (^)(void))block {
    if (block && block()) return NO;
    if ([object isKindOfClass:[SCNScene class]]) object = ((SCNScene *)object).rootNode;
    if ([object isKindOfClass:[SCNNode class]]) SCNXWalk(object, ^BOOL(SCNNode *node) { (void)node.geometry.geometrySources; return YES; });
    if ([object isKindOfClass:[SCNGeometry class]]) (void)((SCNGeometry *)object).geometrySources;
    return YES;
}
- (void)prepareObjects:(NSArray *)objects withCompletionHandler:(void (^)(BOOL))handler {
    for (id object in objects) [self prepareObject:object shouldAbortBlock:nil];
    if (handler) dispatch_async(dispatch_get_main_queue(), ^{ handler(YES); });
}

// MARK: What it draws with

- (SCNRenderingAPI)renderingAPI {
    if (!_context) return SCNRenderingAPIMetal;
    CGLPixelFormatObj format = CGLGetPixelFormat(_context);
    GLint profile = 0;
    CGLDescribePixelFormat(format, 0, kCGLPFAOpenGLProfile, &profile);
    return profile >= kCGLOGLPVersion_GL4_Core ? SCNRenderingAPIOpenGLCore41 : profile >= kCGLOGLPVersion_GL3_Core ? SCNRenderingAPIOpenGLCore32 : SCNRenderingAPIOpenGLLegacy;
}
- (void *)context { return _context; }
- (CGColorSpaceRef)workingColorSpace {
    static CGColorSpaceRef space;
    static dispatch_once_t once;
    dispatch_once(&once, ^{ space = CGColorSpaceCreateWithName(kCGColorSpaceLinearSRGB); });
    return space;
}
- (id<MTLRenderCommandEncoder>)currentRenderCommandEncoder { return nil; }
- (MTLRenderPassDescriptor *)currentRenderPassDescriptor { return _pass ?: [MTLRenderPassDescriptor renderPassDescriptor]; }
- (MTLPixelFormat)colorPixelFormat { return _pass.colorAttachments[0].texture.pixelFormat ?: MTLPixelFormatBGRA8Unorm_sRGB; }
- (MTLPixelFormat)depthPixelFormat { return _pass.depthAttachment.texture.pixelFormat ?: MTLPixelFormatDepth32Float; }
- (MTLPixelFormat)stencilPixelFormat { return _pass.stencilAttachment.texture.pixelFormat; }
- (AVAudioEngine *)audioEngine { return SCNXAudioEngine(); }
- (AVAudioEnvironmentNode *)audioEnvironmentNode { return SCNXAudioEnvironment(); }
@end
