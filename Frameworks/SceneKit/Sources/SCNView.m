// Views and layers that show a scene.
#import "Internal.h"
#pragma clang diagnostic ignored "-Wdeprecated-declarations"

HIDDEN @interface SCNXCameraControlConfiguration : NSObject <SCNCameraControlConfiguration>
@end
@implementation SCNXCameraControlConfiguration
@synthesize autoSwitchToFreeCamera, allowsTranslation, flyModeVelocity, panSensitivity, truckSensitivity, rotationSensitivity;
- (instancetype)init {
    if ((self = [super init])) {
        self.autoSwitchToFreeCamera = YES;
        self.allowsTranslation = YES;
        self.flyModeVelocity = 10;
        self.panSensitivity = 0.1;
        self.truckSensitivity = 0.1;
        self.rotationSensitivity = 1;
    }
    return self;
}
@end

@implementation SCNView {
    SCNRenderer *_renderer;
    SCNCameraController *_controller;
    SCNXCameraControlConfiguration *_configuration;
    NSTimer *_timer;
    BOOL _isStale;
    SCNNode *_freeCamera;
}
@synthesize openGLContext = _openGLContext, pixelFormat = _pixelFormat;

- (void)scnx_setUp:(NSDictionary *)options {
    id<MTLDevice> device = options[SCNPreferredDeviceKey] ?: MTLCreateSystemDefaultDevice();
    _renderer = [SCNRenderer rendererWithDevice:device options:nil];
    _renderer.scnx_owner = self;
    _backgroundColor = NSColor.whiteColor;
    _renderer.scnx_backdrop = _backgroundColor;
    _renderer.loops = YES;
    _antialiasingMode = SCNAntialiasingModeMultisampling4X;
    _drawableResizesAsynchronously = YES;
    _configuration = [SCNXCameraControlConfiguration new];
    self.wantsLayer = YES;
    [self scnx_changed];
}
- (instancetype)initWithFrame:(NSRect)frame { return [self initWithFrame:frame options:nil]; }
- (instancetype)initWithFrame:(NSRect)frame options:(NSDictionary<NSString *, id> *)options {
    if ((self = [super initWithFrame:frame])) {
        [self scnx_setUp:options];
        _renderer.scnx_size = frame.size;
    }
    return self;
}
- (instancetype)initWithCoder:(NSCoder *)coder {
    if ((self = [super initWithCoder:coder])) {
        [self scnx_setUp:nil];
        _renderer.scnx_size = self.bounds.size;
        // The names Interface Builder's documents use.
        if ([coder containsValueForKey:@"allowsCameraControl"]) self.allowsCameraControl = [coder decodeBoolForKey:@"allowsCameraControl"];
        if ([coder containsValueForKey:@"autoenablesDefaultLighting"]) self.autoenablesDefaultLighting = [coder decodeBoolForKey:@"autoenablesDefaultLighting"];
        if ([coder containsValueForKey:@"playing"]) self.playing = [coder decodeBoolForKey:@"playing"];
        if ([coder containsValueForKey:@"loops"]) self.loops = [coder decodeBoolForKey:@"loops"];
        NSColor *background = [coder decodeObjectOfClass:[NSColor class] forKey:@"backgroundColor"];
        if (background) self.backgroundColor = background;
        SCNScene *scene = [coder decodeObjectOfClass:[SCNScene class] forKey:@"scene"];
        if (scene) self.scene = scene;
    }
    return self;
}
- (void)encodeWithCoder:(NSCoder *)coder {
    [super encodeWithCoder:coder];
    [coder encodeBool:_allowsCameraControl forKey:@"allowsCameraControl"];
    [coder encodeBool:self.autoenablesDefaultLighting forKey:@"autoenablesDefaultLighting"];
    [coder encodeBool:self.playing forKey:@"playing"];
    [coder encodeBool:self.loops forKey:@"loops"];
    [coder encodeObject:_backgroundColor forKey:@"backgroundColor"];
    [coder encodeObject:self.scene forKey:@"scene"];
}
- (void)dealloc { [_timer invalidate]; }
SCNX_RENDERS

- (SCNRenderingAPI)renderingAPI { return SCNRenderingAPIMetal; }
- (void *)context { return _openGLContext.CGLContextObj; }
- (CGRect)currentViewport { return self.bounds; }
- (SCNScene *)scene { return _renderer.scene; }
- (void)setScene:(SCNScene *)scene {
    _renderer.scene = scene;
    _freeCamera = nil;
    [self scnx_changed];
}
- (void)presentScene:(SCNScene *)scene withTransition:(SKTransition *)transition incomingPointOfView:(SCNNode *)pointOfView completionHandler:(void (^)(void))handler {
    [_renderer presentScene:scene withTransition:transition incomingPointOfView:pointOfView completionHandler:handler];
    [self scnx_changed];
}
- (void)setBackgroundColor:(NSColor *)color {
    _backgroundColor = [color copy];
    _renderer.scnx_backdrop = _backgroundColor;
    [self scnx_changed];
}
- (void)setAntialiasingMode:(SCNAntialiasingMode)mode { _antialiasingMode = mode; [self scnx_changed]; }
- (void)setRendersContinuously:(BOOL)renders { _rendersContinuously = renders; [self scnx_changed]; }
- (void)setPreferredFramesPerSecond:(NSInteger)frames {
    _preferredFramesPerSecond = frames;
    [_timer invalidate];
    _timer = nil;
    [self scnx_changed];
}
- (IBAction)play:(id)sender { self.playing = YES; }
- (IBAction)pause:(id)sender { self.playing = NO; }
- (IBAction)stop:(id)sender {
    self.playing = NO;
    self.sceneTime = 0;
}

// MARK: Showing

/// The scene is looked at as often as the screen shows it, and drawn when something moved or changed.
- (void)scnx_changed {
    _isStale = YES;
    if (_timer || !self.window) return;
    double rate = _preferredFramesPerSecond > 0 ? _preferredFramesPerSecond : 60;
    __weak SCNView *weakSelf = self;
    _timer = [NSTimer timerWithTimeInterval:1 / rate repeats:YES block:^(NSTimer *timer) {
        SCNView *view = weakSelf;
        if (view) [view scnx_show:NO];
        else [timer invalidate];
    }];
    [NSRunLoop.mainRunLoop addTimer:_timer forMode:NSRunLoopCommonModes];
}
- (void)viewDidMoveToWindow {
    [super viewDidMoveToWindow];
    if (self.window) {
        [self scnx_changed];
        return;
    }
    [_timer invalidate];
    _timer = nil;
}
- (CGSize)scnx_pixels { return [self convertSizeToBacking:self.bounds.size]; }
- (void)scnx_show:(BOOL)always {
    CGSize pixels = self.scnx_pixels;
    if (!self.scene || pixels.width < 1 || pixels.height < 1 || self.hiddenOrHasHiddenAncestor) return;
    // A tree can change without telling, so frames go on being drawn while the delegate or anything in it may.
    if (!always && !_isStale && !_rendersContinuously && !self.delegate && !_renderer.scnx_isBusy && ![self scnx_treeChanged]) return;
    _isStale = NO;
    CGImageRef image = [_renderer scnx_frameAt:CACurrentMediaTime() pixels:pixels samples:SCNXSamples(_antialiasingMode)];
    if (!image) return;
    [CATransaction begin];
    CATransaction.disableActions = YES;
    self.layer.contents = (__bridge id)image;
    self.layer.contentsGravity = kCAGravityResize;
    [CATransaction commit];
    CGImageRelease(image);
}
/// Whether any node is somewhere else than at the last look, or anything was added or taken away.
- (BOOL)scnx_treeChanged {
    static const void *Key = &Key;
    __block NSUInteger now = 17;
    void (^mix)(const void *, size_t) = ^(const void *bytes, size_t size) {
        for (size_t i = 0; i + sizeof(NSUInteger) <= size; i += sizeof(NSUInteger)) {
            NSUInteger word;
            memcpy(&word, (const char *)bytes + i, sizeof(word));
            now = (now ^ word) * 0x100000001b3;
        }
    };
    SCNXWalk(self.scene.rootNode, ^BOOL(SCNNode *node) {
        SCNMatrix4 transform = node.scnx_localTransform;
        const void *parts[] = {(__bridge const void *)node, (__bridge const void *)node.geometry, (__bridge const void *)node.light, (__bridge const void *)node.camera};
        double opacity = node.hidden ? -1 : node.opacity;
        mix(&transform, sizeof(transform));
        mix(parts, sizeof(parts));
        mix(&opacity, sizeof(opacity));
        for (SCNMaterial *material in node.geometry.materials) {
            const void *contents[] = {(__bridge const void *)material, (__bridge const void *)material.diffuse.contents, (__bridge const void *)material.emission.contents};
            double numbers[] = {material.transparency, material.diffuse.intensity};
            mix(contents, sizeof(contents));
            mix(numbers, sizeof(numbers));
        }
        return YES;
    });
    NSNumber *before = objc_getAssociatedObject(self, Key);
    objc_setAssociatedObject(self, Key, @(now), OBJC_ASSOCIATION_RETAIN);
    return before.unsignedIntegerValue != now;
}
- (BOOL)wantsUpdateLayer { return YES; }
- (void)updateLayer { [self scnx_show:YES]; }
- (BOOL)isOpaque { return _backgroundColor.alphaComponent >= 1; }
- (void)setFrameSize:(NSSize)size {
    [super setFrameSize:size];
    _renderer.scnx_size = size;
    [self scnx_changed];
}
- (void)viewDidChangeBackingProperties {
    [super viewDidChangeBackingProperties];
    [self scnx_changed];
}
- (NSImage *)snapshot {
    CGSize size = self.bounds.size, pixels = self.scnx_pixels;
    CGImageRef image = pixels.width >= 1 && pixels.height >= 1 ? [_renderer scnx_frameAt:CACurrentMediaTime() pixels:pixels samples:SCNXSamples(_antialiasingMode)] : NULL;
    if (!image) return [[NSImage alloc] initWithSize:size];
    NSImage *made = [[NSImage alloc] initWithCGImage:image size:size];
    CGImageRelease(image);
    return made;
}

// MARK: Looking around

- (SCNCameraController *)defaultCameraController {
    if (!_controller) {
        _controller = [SCNCameraController new];
        _controller.inertiaEnabled = YES;
    }
    return _controller;
}
- (id<SCNCameraControlConfiguration>)cameraControlConfiguration { return _configuration; }
- (BOOL)acceptsFirstResponder { return YES; }

/// The camera to move: a copy of the one the scene is seen from, so that the scene's own stays where it is.
- (SCNCameraController *)scnx_moving {
    SCNCameraController *controller = self.defaultCameraController;
    if (!self.scene) return nil;
    if (!_freeCamera || self.pointOfView != _freeCamera) {
        SCNNode *eye = _renderer.scnx_eye, *place = eye.presentationNode;
        if (_configuration.autoSwitchToFreeCamera || !eye.scnx_owningScene) {
            SCNNode *copy = [SCNNode node];
            copy.camera = [eye.camera copy] ?: [SCNCamera camera];
            copy.transform = place.worldTransform;
            _freeCamera = copy;
            self.pointOfView = copy;
        } else {
            _freeCamera = eye;
            self.pointOfView = eye;
        }
        controller.pointOfView = _freeCamera;
    }
    return controller;
}
- (void)setAllowsCameraControl:(BOOL)allows { _allowsCameraControl = allows; }
- (NSPoint)scnx_place:(NSEvent *)event { return [self convertPoint:event.locationInWindow fromView:nil]; }
- (void)mouseDown:(NSEvent *)event {
    if (!_allowsCameraControl) { [super mouseDown:event]; return; }
    [self.scnx_moving beginInteraction:[self scnx_place:event] withViewport:self.bounds.size];
}
- (void)mouseDragged:(NSEvent *)event {
    if (!_allowsCameraControl) { [super mouseDragged:event]; return; }
    SCNCameraController *controller = self.scnx_moving;
    if (event.modifierFlags & NSEventModifierFlagOption && _configuration.allowsTranslation) {
        [controller translateInCameraSpaceByX:(float)(-event.deltaX * _configuration.panSensitivity) Y:(float)(event.deltaY * _configuration.panSensitivity) Z:0];
    } else {
        [controller continueInteraction:[self scnx_place:event] withViewport:self.bounds.size sensitivity:_configuration.rotationSensitivity];
    }
    [self scnx_changed];
}
- (void)mouseUp:(NSEvent *)event {
    if (!_allowsCameraControl) { [super mouseUp:event]; return; }
    if (event.clickCount == 2) {
        // Two clicks go back to where the scene is seen from.
        _freeCamera = nil;
        self.pointOfView = nil;
        return;
    }
    [self.scnx_moving endInteraction:[self scnx_place:event] withViewport:self.bounds.size velocity:CGPointZero];
}
- (void)scrollWheel:(NSEvent *)event {
    if (!_allowsCameraControl) { [super scrollWheel:event]; return; }
    SCNCameraController *controller = self.scnx_moving;
    if (event.modifierFlags & NSEventModifierFlagOption) [controller translateInCameraSpaceByX:0 Y:0 Z:(float)(-event.scrollingDeltaY * _configuration.truckSensitivity)];
    else if (_configuration.allowsTranslation)
        [controller translateInCameraSpaceByX:(float)(-event.scrollingDeltaX * _configuration.panSensitivity) Y:(float)(event.scrollingDeltaY * _configuration.panSensitivity) Z:0];
    [self scnx_changed];
}
- (void)magnifyWithEvent:(NSEvent *)event {
    if (!_allowsCameraControl) { [super magnifyWithEvent:event]; return; }
    SCNCameraController *controller = self.scnx_moving;
    SCNVector3 from = controller.pointOfView.worldPosition, to = controller.target;
    double distance = sqrt(pow(from.x - to.x, 2) + pow(from.y - to.y, 2) + pow(from.z - to.z, 2));
    [controller dollyToTarget:(float)(-event.magnification * distance)];
    [self scnx_changed];
}
- (void)rotateWithEvent:(NSEvent *)event {
    if (!_allowsCameraControl) { [super rotateWithEvent:event]; return; }
    [self.scnx_moving rollAroundTarget:-event.rotation];
    [self scnx_changed];
}
@end

@implementation SCNLayer {
    SCNRenderer *_renderer;
    NSTimer *_timer;
}
- (void)scnx_setUp {
    _renderer = [SCNRenderer new];
    _renderer.scnx_owner = self;
    _renderer.scnx_size = self.bounds.size;
}
- (instancetype)init {
    if ((self = [super init])) [self scnx_setUp];
    return self;
}
- (instancetype)initWithLayer:(id)layer {
    if ((self = [super initWithLayer:layer])) {
        [self scnx_setUp];
        if ([layer isKindOfClass:[SCNLayer class]]) self.scene = ((SCNLayer *)layer).scene;
    }
    return self;
}
- (instancetype)initWithCoder:(NSCoder *)coder {
    if ((self = [super initWithCoder:coder])) [self scnx_setUp];
    return self;
}
- (void)dealloc { [_timer invalidate]; }
SCNX_RENDERS
- (SCNRenderingAPI)renderingAPI { return SCNRenderingAPIOpenGLLegacy; }
- (void *)context { return NULL; }
- (CGRect)currentViewport { return self.bounds; }
- (SCNScene *)scene { return _renderer.scene; }
- (void)setScene:(SCNScene *)scene {
    _renderer.scene = scene;
    [self scnx_changed];
}
- (void)presentScene:(SCNScene *)scene withTransition:(SKTransition *)transition incomingPointOfView:(SCNNode *)pointOfView completionHandler:(void (^)(void))handler {
    [_renderer presentScene:scene withTransition:transition incomingPointOfView:pointOfView completionHandler:handler];
    [self scnx_changed];
}
- (void)setBounds:(CGRect)bounds {
    [super setBounds:bounds];
    _renderer.scnx_size = bounds.size;
    [self setNeedsDisplay];
}
- (void)scnx_changed {
    [self setNeedsDisplay];
    if (_timer || !self.scene) return;
    __weak SCNLayer *weakSelf = self;
    _timer = [NSTimer timerWithTimeInterval:1.0 / 60 repeats:YES block:^(NSTimer *timer) {
        SCNLayer *layer = weakSelf;
        if (!layer) [timer invalidate];
        else if (layer.superlayer && (layer.delegate || layer->_renderer.scnx_isBusy)) [layer setNeedsDisplay];
    }];
    [NSRunLoop.mainRunLoop addTimer:_timer forMode:NSRunLoopCommonModes];
}
/// The scene is drawn as an image rather than through the layer's own OpenGL context.
- (void)display {
    CGSize pixels = CGSizeMake(self.bounds.size.width * self.contentsScale, self.bounds.size.height * self.contentsScale);
    if (!self.scene || pixels.width < 1 || pixels.height < 1) return;
    CGColorRef back = self.backgroundColor;
    _renderer.scnx_backdrop = back ? [NSColor colorWithCGColor:back] : NSColor.clearColor;
    CGImageRef image = [_renderer scnx_frameAt:CACurrentMediaTime() pixels:pixels samples:1];
    if (image) self.contents = (__bridge id)image;
    CGImageRelease(image);
}
@end
