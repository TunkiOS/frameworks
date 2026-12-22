// Materials, and the colors and images of their surfaces.
#import "Internal.h"
#import <ImageIO/ImageIO.h>

@implementation SCNMaterialProperty {
    SCNXAnimator *_animator;
    id _contents;
}
- (instancetype)init {
    if ((self = [super init])) {
        _intensity = 1;
        _minificationFilter = _magnificationFilter = SCNFilterModeLinear;
        _mipFilter = SCNFilterModeNearest;
        _contentsTransform = SCNMatrix4Identity;
        _wrapS = _wrapT = SCNWrapModeClamp;
        _textureComponents = SCNColorMaskAll;
        _maxAnisotropy = FLT_MAX;
    }
    return self;
}
+ (instancetype)materialPropertyWithContents:(id)contents { return [self scnx_propertyWithContents:contents]; }
+ (instancetype)scnx_propertyWithContents:(id)contents {
    SCNMaterialProperty *property = [self new];
    property->_contents = contents;
    return property;
}
- (instancetype)scnx_copy {
    SCNMaterialProperty *copy = [[self class] new];
    SCNXCopyState(self, copy);
    for (NSString *key in _animator.keys) [copy addAnimationPlayer:[[_animator playerForKey:key] copy] forKey:key];
    return copy;
}
SCNX_ANIMATABLE
SCNX_CODING
- (id)contents { return _contents; }
- (void)setContents:(id)contents { SCNX_CHANGE(@"contents"); _contents = contents; }
SCNX_ANIMATED(CGFloat, intensity, setIntensity, @"intensity")
SCNX_ANIMATED(SCNMatrix4, contentsTransform, setContentsTransform, @"contentsTransform")

// A lighting environment is an image; there's no other form of it to make ahead of time.
+ (id)precomputedLightingEnvironmentContentsWithURL:(NSURL *)url error:(NSError **)error {
    NSData *data = [NSData dataWithContentsOfURL:url options:0 error:error];
    return data ? [self precomputedLightingEnvironmentContentsWithData:data error:error] : nil;
}
+ (id)precomputedLightingEnvironmentContentsWithData:(NSData *)data error:(NSError **)error {
    NSImage *image = [[NSImage alloc] initWithData:data];
    if (!image && error) *error = [NSError errorWithDomain:SCNErrorDomain code:0 userInfo:@{NSLocalizedDescriptionKey: @"The data isn't an image."}];
    return image;
}
+ (NSData *)precomputedLightingEnvironmentDataForContents:(id)contents device:(id<MTLDevice>)device error:(NSError **)error {
    if ([contents isKindOfClass:[NSString class]]) contents = [NSURL fileURLWithPath:contents];
    if ([contents isKindOfClass:[NSURL class]]) return [NSData dataWithContentsOfURL:contents options:0 error:error];
    NSData *data = [contents isKindOfClass:[NSImage class]] ? [(NSImage *)contents TIFFRepresentation] : nil;
    if (!data && error) *error = [NSError errorWithDomain:SCNErrorDomain code:0 userInfo:@{NSLocalizedDescriptionKey: @"The contents aren't an image."}];
    return data;
}
@end

@implementation SCNMaterial {
    SCNXAnimator *_animator;
    NSMutableDictionary *_ownValues;
    NSMutableDictionary *_bindings;
}
@synthesize program = _program, shaderModifiers = _shaderModifiers, minimumLanguageVersion = _minimumLanguageVersion;

- (instancetype)init {
    if ((self = [super init])) {
        SCNMaterialProperty *(^gray)(CGFloat) = ^(CGFloat level) { return [SCNMaterialProperty scnx_propertyWithContents:SCNXColor(level, level, level, 1)]; };
        // A dark gray that is 0.2 in linear light.
        const CGFloat middle = 0.484529;
        _diffuse = gray(1);
        _ambient = gray(middle);
        _specular = gray(0);
        _emission = gray(0);
        _transparent = gray(1);
        _reflective = gray(0);
        _multiply = gray(1);
        _normal = gray(1);
        _displacement = gray(0);
        _displacement.textureComponents = SCNColorMaskRed;
        _ambientOcclusion = gray(1);
        _selfIllumination = gray(0);
        _metalness = gray(0);
        _roughness = gray(middle);
        _clearCoat = gray(0);
        _clearCoatRoughness = gray(0);
        _clearCoatNormal = gray(1);
        _shininess = 1;
        _transparency = 1;
        _lightingModelName = SCNLightingModelBlinn;
        _litPerPixel = YES;
        _locksAmbientWithDiffuse = YES;
        _writesToDepthBuffer = YES;
        _readsFromDepthBuffer = YES;
        _colorBufferWriteMask = SCNColorMaskAll;
    }
    return self;
}
+ (instancetype)material { return [self new]; }
SCNX_ANIMATABLE
SCNX_SHADABLE
SCNX_OWN_KEYS
- (NSDictionary *)scnx_uniforms { return [_ownValues copy]; }
SCNX_ANIMATED(CGFloat, shininess, setShininess, @"shininess")
SCNX_ANIMATED(CGFloat, transparency, setTransparency, @"transparency")
SCNX_ANIMATED(CGFloat, fresnelExponent, setFresnelExponent, @"fresnelExponent")

- (id)copyWithZone:(NSZone *)zone {
    SCNMaterial *copy = [[self class] new];
    SCNXCopyState(self, copy);
    #define OWN(slot) copy->_##slot = [_##slot scnx_copy];
    OWN(diffuse) OWN(ambient) OWN(specular) OWN(emission) OWN(transparent) OWN(reflective) OWN(multiply) OWN(normal) OWN(displacement)
    OWN(ambientOcclusion) OWN(selfIllumination) OWN(metalness) OWN(roughness) OWN(clearCoat) OWN(clearCoatRoughness) OWN(clearCoatNormal)
    copy->_ownValues = [_ownValues mutableCopy];
    copy->_bindings = [_bindings mutableCopy];
    for (NSString *key in _animator.keys) [copy addAnimationPlayer:[[_animator playerForKey:key] copy] forKey:key];
    return copy;
}
SCNX_CODING
- (NSString *)description {
    return _name ? [NSString stringWithFormat:@"<%@: %p '%@'>", self.class, self, _name] : [NSString stringWithFormat:@"<%@: %p>", self.class, self];
}
@end
