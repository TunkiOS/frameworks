// Lights.
#import "Internal.h"
#pragma clang diagnostic ignored "-Wdeprecated-declarations"

@implementation SCNLight {
    SCNXAnimator *_animator;
}
@synthesize technique = _technique;
- (instancetype)init {
    if ((self = [super init])) {
        _type = SCNLightTypeOmni;
        _color = SCNXColor(1, 1, 1, 1);
        _temperature = 6500;
        _intensity = 1000;
        _shadowColor = SCNXColor(0, 0, 0, 1);
        _shadowRadius = 3;
        _shadowBias = 1;
        _automaticallyAdjustsShadowProjection = YES;
        _maximumShadowDistance = 100;
        _shadowCascadeCount = 1;
        _shadowCascadeSplittingFactor = 0.15f;
        _orthographicScale = 1;
        _zNear = 1;
        _zFar = 100;
        _attenuationFalloffExponent = 2;
        _spotOuterAngle = 45;
        _areaType = SCNLightAreaTypeRectangle;
        _areaExtents = simd_make_float3(1, 1, 1);
        _probeExtents = simd_make_float3(1, 1, 1);
        _parallaxExtentsFactor = simd_make_float3(1, 1, 1);
        _categoryBitMask = NSUIntegerMax;
        _probeEnvironment = [SCNMaterialProperty scnx_propertyWithContents:nil];
        _gobo = [SCNMaterialProperty scnx_propertyWithContents:nil];
    }
    return self;
}
+ (instancetype)light { return [self new]; }
SCNX_ANIMATABLE
SCNX_ANIMATED(id, color, setColor, @"color")
SCNX_ANIMATED(CGFloat, temperature, setTemperature, @"temperature")
SCNX_ANIMATED(CGFloat, intensity, setIntensity, @"intensity")
SCNX_ANIMATED(id, shadowColor, setShadowColor, @"shadowColor")
SCNX_ANIMATED(CGFloat, shadowRadius, setShadowRadius, @"shadowRadius")
SCNX_ANIMATED(CGFloat, attenuationStartDistance, setAttenuationStartDistance, @"attenuationStartDistance")
SCNX_ANIMATED(CGFloat, attenuationEndDistance, setAttenuationEndDistance, @"attenuationEndDistance")
SCNX_ANIMATED(CGFloat, attenuationFalloffExponent, setAttenuationFalloffExponent, @"attenuationFalloffExponent")
SCNX_ANIMATED(CGFloat, spotInnerAngle, setSpotInnerAngle, @"spotInnerAngle")
SCNX_ANIMATED(CGFloat, spotOuterAngle, setSpotOuterAngle, @"spotOuterAngle")

// The older names of some of the properties.
static NSString *PropertyFor(NSString *key) {
    return @{SCNLightAttenuationStartKey: @"attenuationStartDistance", SCNLightAttenuationEndKey: @"attenuationEndDistance",
             SCNLightAttenuationFalloffExponentKey: @"attenuationFalloffExponent", SCNLightSpotInnerAngleKey: @"spotInnerAngle",
             SCNLightSpotOuterAngleKey: @"spotOuterAngle", SCNLightShadowNearClippingKey: @"zNear", SCNLightShadowFarClippingKey: @"zFar"}[key];
}
- (id)attributeForKey:(NSString *)key { NSString *property = PropertyFor(key); return property ? [self valueForKey:property] : nil; }
- (void)setAttribute:(id)attribute forKey:(NSString *)key { NSString *property = PropertyFor(key); if (property && attribute) [self setValue:attribute forKey:property]; }

static void Vectors(SCNLight *light, simd_float3 *vectors[5]) {
    vectors[0] = &light->_probeExtents; vectors[1] = &light->_probeOffset; vectors[2] = &light->_parallaxExtentsFactor;
    vectors[3] = &light->_parallaxCenterOffset; vectors[4] = &light->_areaExtents;
}
- (id)copyWithZone:(NSZone *)zone {
    SCNLight *copy = [[self class] new];
    SCNXCopyState(self, copy);
    simd_float3 *from[5], *to[5];
    Vectors(self, from);
    Vectors(copy, to);
    for (int i = 0; i < 5; i++) *to[i] = *from[i];
    copy->_gobo = [_gobo scnx_copy];
    copy->_probeEnvironment = [_probeEnvironment scnx_copy];
    copy->_technique = _technique;
    for (NSString *key in _animator.keys) [copy addAnimationPlayer:[[_animator playerForKey:key] copy] forKey:key];
    return copy;
}
+ (BOOL)supportsSecureCoding { return YES; }
- (void)encodeWithCoder:(NSCoder *)coder {
    SCNXEncodeState(self, coder);
    simd_float3 *vectors[5];
    Vectors(self, vectors);
    float numbers[15];
    for (int i = 0; i < 5; i++) for (int j = 0; j < 3; j++) numbers[i * 3 + j] = (*vectors[i])[j];
    [coder encodeBytes:(const uint8_t *)numbers length:sizeof(numbers) forKey:@"vectors"];
}
- (instancetype)initWithCoder:(NSCoder *)coder {
    if ((self = [self init])) {
        SCNXDecodeState(self, coder);
        NSUInteger length = 0;
        const uint8_t *bytes = [coder decodeBytesForKey:@"vectors" returnedLength:&length];
        if (bytes && length == 15 * sizeof(float)) {
            float numbers[15];
            memcpy(numbers, bytes, length);
            simd_float3 *vectors[5];
            Vectors(self, vectors);
            for (int i = 0; i < 5; i++) *vectors[i] = simd_make_float3(numbers[i * 3], numbers[i * 3 + 1], numbers[i * 3 + 2]);
        }
    }
    return self;
}
- (NSString *)description { return [NSString stringWithFormat:@"<%@: %p | type=%@>", self.class, self, _type]; }
@end
