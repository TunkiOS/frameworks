// Cameras: how a scene is projected.
#import "Internal.h"
#pragma clang diagnostic ignored "-Wdeprecated-declarations"

@implementation SCNCamera {
    SCNXAnimator *_animator;
    BOOL _hasOwnProjection;
    SCNMatrix4 _ownProjection;
    double _xFov, _yFov;
}
@synthesize technique = _technique;
- (instancetype)init {
    if ((self = [super init])) {
        _fieldOfView = 60;
        _sensorHeight = 24;
        _zNear = 1;
        _zFar = 100;
        _orthographicScale = 1;
        _focusDistance = 2.5;
        _focalBlurSampleCount = 25;
        _fStop = 5.6f;
        _apertureBladeCount = 6;
        _screenSpaceAmbientOcclusionRadius = 5;
        _screenSpaceAmbientOcclusionBias = 0.03f;
        _screenSpaceAmbientOcclusionDepthThreshold = 0.2f;
        _screenSpaceAmbientOcclusionNormalThreshold = 0.3f;
        _averageGray = 0.18f;
        _whitePoint = 1;
        _wantsExposureAdaptation = YES;
        _exposureAdaptationBrighteningSpeedFactor = 0.4f;
        _exposureAdaptationDarkeningSpeedFactor = 0.6f;
        _minimumExposure = -15;
        _maximumExposure = 15;
        _bloomThreshold = 0.5;
        _bloomIterationCount = 1;
        _bloomBlurRadius = 4;
        _vignettingIntensity = 1;
        _colorFringeIntensity = 1;
        _saturation = 1;
        _grainScale = 1;
        _colorGrading = [SCNMaterialProperty scnx_propertyWithContents:nil];
        _categoryBitMask = NSUIntegerMax;
    }
    return self;
}
+ (instancetype)camera { return [self new]; }
SCNX_ANIMATABLE
SCNX_ANIMATED(double, zNear, setZNear, @"zNear")
SCNX_ANIMATED(double, zFar, setZFar, @"zFar")
SCNX_ANIMATED(double, orthographicScale, setOrthographicScale, @"orthographicScale")
SCNX_ANIMATED(CGFloat, focusDistance, setFocusDistance, @"focusDistance")
SCNX_ANIMATED(CGFloat, fStop, setFStop, @"fStop")
SCNX_ANIMATED(CGFloat, exposureOffset, setExposureOffset, @"exposureOffset")
SCNX_ANIMATED(CGFloat, bloomIntensity, setBloomIntensity, @"bloomIntensity")
SCNX_ANIMATED(CGFloat, saturation, setSaturation, @"saturation")
SCNX_ANIMATED(CGFloat, contrast, setContrast, @"contrast")

- (void)setFieldOfView:(CGFloat)angle {
    SCNX_CHANGE(@"fieldOfView");
    _fieldOfView = angle;
    _hasOwnProjection = NO;
}
- (CGFloat)focalLength { return _sensorHeight / (2 * tan(_fieldOfView * M_PI / 360)); }
- (void)setFocalLength:(CGFloat)length { if (length > 0) self.fieldOfView = 2 * atan(_sensorHeight / (2 * length)) * 180 / M_PI; }

- (SCNMatrix4)projectionTransform { return [self projectionTransformWithViewportSize:CGSizeMake(1, 1)]; }
- (void)setProjectionTransform:(SCNMatrix4)transform {
    SCNX_CHANGE(@"projectionTransform");
    _hasOwnProjection = YES;
    _ownProjection = transform;
}
- (SCNMatrix4)projectionTransformWithViewportSize:(CGSize)size {
    if (_hasOwnProjection) return _ownProjection;
    return SCNXProjection(self, size.height > 0 ? size.width / size.height : 1);
}

// The older names.
- (double)xFov { return _xFov; }
- (void)setXFov:(double)angle {
    _xFov = angle;
    if (angle <= 0) return;
    self.fieldOfView = angle;
    _projectionDirection = SCNCameraProjectionDirectionHorizontal;
}
- (double)yFov { return _yFov; }
- (void)setYFov:(double)angle {
    _yFov = angle;
    if (angle <= 0) return;
    self.fieldOfView = angle;
    _projectionDirection = SCNCameraProjectionDirectionVertical;
}
- (CGFloat)focalBlurRadius { return _wantsDepthOfField ? 1 : 0; }
- (void)setFocalBlurRadius:(CGFloat)radius { _wantsDepthOfField = radius > 0; }
- (CGFloat)focalSize { return 0; }
- (void)setFocalSize:(CGFloat)size {}
- (CGFloat)focalDistance { return _focusDistance; }
- (void)setFocalDistance:(CGFloat)distance { self.focusDistance = distance; }
- (CGFloat)aperture { return _fStop > 0 ? 1 / _fStop : 0; }
- (void)setAperture:(CGFloat)aperture { if (aperture > 0) self.fStop = 1 / aperture; }

- (id)copyWithZone:(NSZone *)zone {
    SCNCamera *copy = [[self class] new];
    SCNXCopyState(self, copy);
    copy->_hasOwnProjection = _hasOwnProjection;
    copy->_ownProjection = _ownProjection;
    copy->_xFov = _xFov;
    copy->_yFov = _yFov;
    copy->_technique = _technique;
    copy->_colorGrading = [_colorGrading scnx_copy];
    for (NSString *key in _animator.keys) [copy addAnimationPlayer:[[_animator playerForKey:key] copy] forKey:key];
    return copy;
}
+ (BOOL)supportsSecureCoding { return YES; }
- (void)encodeWithCoder:(NSCoder *)coder {
    SCNXEncodeState(self, coder);
    if (_hasOwnProjection) [coder encodeBytes:(const uint8_t *)&_ownProjection length:sizeof(_ownProjection) forKey:@"ownProjection"];
}
- (instancetype)initWithCoder:(NSCoder *)coder {
    if ((self = [self init])) {
        SCNXDecodeState(self, coder);
        NSUInteger length = 0;
        const uint8_t *bytes = [coder decodeBytesForKey:@"ownProjection" returnedLength:&length];
        if (bytes && length == sizeof(_ownProjection)) {
            memcpy(&_ownProjection, bytes, length);
            _hasOwnProjection = YES;
        }
    }
    return self;
}
@end
