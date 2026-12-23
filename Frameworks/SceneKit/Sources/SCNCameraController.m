// Moving a camera by hand.
#import "Internal.h"

@implementation SCNCameraController {
    __unsafe_unretained id<SCNCameraControllerDelegate> _delegate;
    CGPoint _last;
    CGPoint _velocity;
    CGSize _viewport;
    NSTimer *_timer;
}
@synthesize delegate = _delegate, inertiaRunning = _inertiaRunning;
- (instancetype)init {
    if ((self = [super init])) {
        _worldUp = (SCNVector3){0, 1, 0};
        _interactionMode = SCNInteractionModeOrbitTurntable;
        _inertiaFriction = 0.05f;
    }
    return self;
}
- (void)dealloc { [_timer invalidate]; }
- (void)scnx_move:(NSInteger)movement x:(double)x y:(double)y z:(double)z about:(SCNVector3)target {
    if (!_pointOfView) return;
    float limits[4] = {_minimumVerticalAngle, _maximumVerticalAngle, _minimumHorizontalAngle, _maximumHorizontalAngle};
    SCNXCameraMove(_pointOfView, movement, x, y, z, target, _worldUp, limits);
}
- (void)translateInCameraSpaceByX:(float)x Y:(float)y Z:(float)z { [self scnx_move:SCNXTranslate x:x y:y z:z about:_target]; }
- (void)rotateByX:(float)x Y:(float)y {
    if (_interactionMode == SCNInteractionModeFly) [self scnx_move:SCNXLook x:x y:y z:0 about:_target];
    else if (_interactionMode == SCNInteractionModeOrbitTurntable || _interactionMode == SCNInteractionModeOrbitAngleMapping) [self scnx_move:SCNXOrbit x:x y:y z:0 about:_target];
}
- (void)rollAroundTarget:(float)delta { [self scnx_move:SCNXRoll x:delta y:0 z:0 about:_target]; }
// QUIRK: a positive distance goes away from the target. Observed on macOS 27; pinned by dollyToTarget: in Tests/main.swift.
- (void)dollyToTarget:(float)delta { [self scnx_move:SCNXDolly x:-delta y:0 z:0 about:_target]; }
- (void)clearRoll {
    // QUIRK: the modes that go around the target level the camera about the line to the target, the others about its own front. Observed
    // on macOS 27 with a camera that looks past its target; pinned by clearRoll in Tests/main.swift.
    BOOL isAround = _interactionMode >= SCNInteractionModeOrbitTurntable && _interactionMode <= SCNInteractionModeOrbitArcball;
    SCNVector3 place = _pointOfView.worldPosition, axis = isAround ? (SCNVector3){_target.x - place.x, _target.y - place.y, _target.z - place.z} : SCNVector3Zero;
    [self scnx_move:SCNXLevel x:axis.x y:axis.y z:axis.z about:_target];
}
/// A point in the scene under one of a view's, as far as the target.
- (SCNVector3)scnx_under:(CGPoint)point viewport:(CGSize)size {
    SCNNode *eye = _pointOfView;
    if (!eye || size.width <= 0 || size.height <= 0) return _target;
    SCNMatrix4 back = SCNMatrix4Invert(SCNXViewProjection(eye, size.width / size.height));
    SCNVector3 clip = {point.x / size.width * 2 - 1, point.y / size.height * 2 - 1, 0};
    double w = clip.x * back.m14 + clip.y * back.m24 + back.m44;
    SCNVector3 seen = SCNXTransformPoint(back, clip), from = eye.worldPosition;
    if (w == 0) return _target;
    SCNVector3 way = {seen.x - from.x, seen.y - from.y, seen.z - from.z};
    double length = sqrt(way.x * way.x + way.y * way.y + way.z * way.z);
    double reach = sqrt(pow(_target.x - from.x, 2) + pow(_target.y - from.y, 2) + pow(_target.z - from.z, 2));
    if (length == 0) return _target;
    double part = MAX(reach, 1e-3) / length;
    return (SCNVector3){from.x + way.x * part, from.y + way.y * part, from.z + way.z * part};
}
- (void)rollBy:(float)delta aroundScreenPoint:(CGPoint)point viewport:(CGSize)size { [self scnx_move:SCNXRoll x:delta y:0 z:0 about:[self scnx_under:point viewport:size]]; }
- (void)dollyBy:(float)delta onScreenPoint:(CGPoint)point viewport:(CGSize)size { [self scnx_move:SCNXDolly x:delta y:0 z:0 about:[self scnx_under:point viewport:size]]; }
- (void)frameNodes:(NSArray<SCNNode *> *)nodes {
    SCNVector3 low = {INFINITY, INFINITY, INFINITY}, high = {-INFINITY, -INFINITY, -INFINITY};
    BOOL found = NO;
    for (SCNNode *node in nodes) {
        SCNVector3 a, b;
        if (![node getBoundingBoxMin:&a max:&b]) continue;
        found = YES;
        SCNMatrix4 world = node.worldTransform;
        for (int corner = 0; corner < 8; corner++) {
            SCNVector3 p = SCNXTransformPoint(world, (SCNVector3){corner & 1 ? b.x : a.x, corner & 2 ? b.y : a.y, corner & 4 ? b.z : a.z});
            low = (SCNVector3){MIN(low.x, p.x), MIN(low.y, p.y), MIN(low.z, p.z)};
            high = (SCNVector3){MAX(high.x, p.x), MAX(high.y, p.y), MAX(high.z, p.z)};
        }
    }
    if (!found) return;
    SCNVector3 center = {(low.x + high.x) / 2, (low.y + high.y) / 2, (low.z + high.z) / 2};
    double radius = sqrt(pow(high.x - low.x, 2) + pow(high.y - low.y, 2) + pow(high.z - low.z, 2)) / 2;
    [self scnx_move:SCNXFrame x:radius y:_pointOfView.camera ? _pointOfView.camera.fieldOfView : 60 z:0 about:center];
    if (_automaticTarget) _target = center;
}

// MARK: Dragging

/// Moves by as far as a finger did, in points.
- (void)scnx_dragX:(double)x y:(double)y in:(CGSize)size {
    if (size.width <= 0 || size.height <= 0) return;
    double yaw = -x / size.width * 360, pitch = y / size.height * 180;
    switch (_interactionMode) {
        case SCNInteractionModeFly:
        case SCNInteractionModeOrbitTurntable:
        case SCNInteractionModeOrbitAngleMapping: [self rotateByX:(float)yaw Y:(float)pitch]; break;
        case SCNInteractionModeOrbitCenteredArcball:
        case SCNInteractionModeOrbitArcball: {
            // A ball half as high as the view, which the finger rolls.
            double ball = MIN(size.width, size.height) / 2;
            [self scnx_move:SCNXTumble x:-x / ball * 180 / M_PI y:y / ball * 180 / M_PI z:0 about:_interactionMode == SCNInteractionModeOrbitCenteredArcball ? SCNVector3Zero : _target];
            break;
        }
        case SCNInteractionModePan: [self translateInCameraSpaceByX:(float)-x Y:(float)-y Z:0]; break;
        case SCNInteractionModeTruck: [self translateInCameraSpaceByX:(float)x Y:0 Z:(float)y]; break;
    }
}
- (void)beginInteraction:(CGPoint)location withViewport:(CGSize)viewport {
    [self stopInertia];
    _last = location;
    _viewport = viewport;
}
- (void)continueInteraction:(CGPoint)location withViewport:(CGSize)viewport sensitivity:(CGFloat)sensitivity {
    CGPoint last = _last;
    _last = location;
    [self scnx_dragX:(location.x - last.x) * sensitivity y:(location.y - last.y) * sensitivity in:viewport];
}
- (void)endInteraction:(CGPoint)location withViewport:(CGSize)viewport velocity:(CGPoint)velocity {
    _last = location;
    if (!_inertiaEnabled || hypot(velocity.x, velocity.y) < 1) return;
    _velocity = velocity;
    _viewport = viewport;
    _inertiaRunning = YES;
    if ([_delegate respondsToSelector:@selector(cameraInertiaWillStartForController:)]) [_delegate cameraInertiaWillStartForController:self];
    __weak SCNCameraController *weakSelf = self;
    _timer = [NSTimer timerWithTimeInterval:1.0 / 60 repeats:YES block:^(NSTimer *timer) { [weakSelf scnx_coast]; }];
    [NSRunLoop.mainRunLoop addTimer:_timer forMode:NSRunLoopCommonModes];
}
- (void)scnx_coast {
    [self scnx_dragX:_velocity.x / 60 y:_velocity.y / 60 in:_viewport];
    double kept = 1 - MIN(MAX(_inertiaFriction, 0), 1);
    _velocity = CGPointMake(_velocity.x * kept, _velocity.y * kept);
    if (hypot(_velocity.x, _velocity.y) < 1) [self stopInertia];
}
- (void)stopInertia {
    [_timer invalidate];
    _timer = nil;
    if (!_inertiaRunning) return;
    _inertiaRunning = NO;
    if ([_delegate respondsToSelector:@selector(cameraInertiaDidEndForController:)]) [_delegate cameraInertiaDidEndForController:self];
}
@end
