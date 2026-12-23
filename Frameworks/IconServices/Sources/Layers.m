#import <IconServices/IconServices.h>
#import <IconFoundation/IconFoundation.h>

/// The number that stands for every appearance.
// QUIRK: that is what a value has that is set for no appearance, and the one that an appearance without a value has. Observed on macOS 27.0, and
// pinned by the public tests ("layers").
static const NSInteger anyAppearance = 0xFFFF;

@implementation ISIconLayerElement {
    NSMutableDictionary<NSNumber *, NSNumber *> *_opacities;
    NSMutableDictionary<NSNumber *, IFColor *> *_fillColors;
    NSMutableDictionary<NSNumber *, NSNumber *> *_effects;
}

- (instancetype)initWithImages:(NSArray<IFImage *> *)images {
    if ((self = [super init])) {
        _images = [images copy];
        _opacities = [NSMutableDictionary dictionary];
        _fillColors = [NSMutableDictionary dictionary];
        _effects = [NSMutableDictionary dictionary];
    }
    return self;
}
- (instancetype)init { return [self initWithImages:@[]]; }

- (double)opacityForAppearance:(NSInteger)appearance { return (_opacities[@(appearance)] ?: _opacities[@(anyAppearance)] ?: @1).doubleValue; }
- (void)setOpacity:(double)opacity forAppearance:(NSInteger)appearance { _opacities[@(appearance)] = @(opacity); }
- (double)opacity { return [self opacityForAppearance:anyAppearance]; }
- (void)setOpacity:(double)opacity { [self setOpacity:opacity forAppearance:anyAppearance]; }

- (IFColor *)fillColorForAppearance:(NSInteger)appearance { return _fillColors[@(appearance)] ?: _fillColors[@(anyAppearance)]; }
- (void)setFillColor:(IFColor *)fillColor forAppearance:(NSInteger)appearance { _fillColors[@(appearance)] = [fillColor copy]; }
- (IFColor *)fillColor { return [self fillColorForAppearance:anyAppearance]; }
- (void)setFillColor:(IFColor *)fillColor { [self setFillColor:fillColor forAppearance:anyAppearance]; }

- (BOOL)hasEffectsForAppearance:(NSInteger)appearance { return (_effects[@(appearance)] ?: _effects[@(anyAppearance)]).boolValue; }
- (void)setHasEffects:(BOOL)hasEffects forAppearance:(NSInteger)appearance { _effects[@(appearance)] = @(hasEffects); }
- (BOOL)hasEffects { return [self hasEffectsForAppearance:anyAppearance]; }
- (void)setHasEffects:(BOOL)hasEffects { [self setHasEffects:hasEffects forAppearance:anyAppearance]; }

@end

@implementation ISIconLayerGroup {
    NSMutableDictionary<NSNumber *, NSNumber *> *_opacities;
    NSMutableDictionary<NSNumber *, NSNumber *> *_shadows;
    NSMutableDictionary<NSNumber *, NSNumber *> *_shadowStyles;
    NSMutableDictionary<NSNumber *, NSNumber *> *_blurs;
    NSMutableDictionary<NSNumber *, NSNumber *> *_translucencies;
    NSMutableDictionary<NSNumber *, NSNumber *> *_speculars;
    NSMutableDictionary<NSNumber *, NSNumber *> *_specularPlacements;
    NSMutableDictionary<NSNumber *, NSNumber *> *_combinations;
}

- (instancetype)initWithLayers:(NSArray<ISIconLayerElement *> *)layers {
    if ((self = [super init])) {
        _layers = [layers copy];
        _opacities = [NSMutableDictionary dictionary];
        _shadows = [NSMutableDictionary dictionary];
        _shadowStyles = [NSMutableDictionary dictionary];
        _blurs = [NSMutableDictionary dictionary];
        _translucencies = [NSMutableDictionary dictionary];
        _speculars = [NSMutableDictionary dictionary];
        _specularPlacements = [NSMutableDictionary dictionary];
        _combinations = [NSMutableDictionary dictionary];
    }
    return self;
}
- (instancetype)init { return [self initWithLayers:nil]; }

- (double)opacityForAppearance:(NSInteger)appearance { return (_opacities[@(appearance)] ?: _opacities[@(anyAppearance)] ?: @1).doubleValue; }
- (void)setOpacity:(double)opacity forAppearance:(NSInteger)appearance { _opacities[@(appearance)] = @(opacity); }
- (double)opacity { return [self opacityForAppearance:anyAppearance]; }
- (void)setOpacity:(double)opacity { [self setOpacity:opacity forAppearance:anyAppearance]; }

- (double)shadowForAppearance:(NSInteger)appearance { return (_shadows[@(appearance)] ?: _shadows[@(anyAppearance)]).doubleValue; }
- (void)setShadow:(double)shadow forAppearance:(NSInteger)appearance { _shadows[@(appearance)] = @(shadow); }
- (double)shadow { return [self shadowForAppearance:anyAppearance]; }
- (void)setShadow:(double)shadow { [self setShadow:shadow forAppearance:anyAppearance]; }

- (NSInteger)shadowStyleForAppearance:(NSInteger)appearance { return (_shadowStyles[@(appearance)] ?: _shadowStyles[@(anyAppearance)]).integerValue; }
- (void)setShadowStyle:(NSInteger)shadowStyle forAppearance:(NSInteger)appearance { _shadowStyles[@(appearance)] = @(shadowStyle); }
- (NSInteger)shadowStyle { return [self shadowStyleForAppearance:anyAppearance]; }
- (void)setShadowStyle:(NSInteger)shadowStyle { [self setShadowStyle:shadowStyle forAppearance:anyAppearance]; }

- (double)blurForAppearance:(NSInteger)appearance { return (_blurs[@(appearance)] ?: _blurs[@(anyAppearance)]).doubleValue; }
- (void)setBlur:(double)blur forAppearance:(NSInteger)appearance { _blurs[@(appearance)] = @(blur); }
- (double)blur { return [self blurForAppearance:anyAppearance]; }
- (void)setBlur:(double)blur { [self setBlur:blur forAppearance:anyAppearance]; }

- (double)translucencyForAppearance:(NSInteger)appearance { return (_translucencies[@(appearance)] ?: _translucencies[@(anyAppearance)]).doubleValue; }
- (void)setTranslucency:(double)translucency forAppearance:(NSInteger)appearance { _translucencies[@(appearance)] = @(translucency); }
- (double)translucency { return [self translucencyForAppearance:anyAppearance]; }
- (void)setTranslucency:(double)translucency { [self setTranslucency:translucency forAppearance:anyAppearance]; }

- (BOOL)hasSpecularForAppearance:(NSInteger)appearance { return (_speculars[@(appearance)] ?: _speculars[@(anyAppearance)]).boolValue; }
- (void)setHasSpecular:(BOOL)hasSpecular forAppearance:(NSInteger)appearance { _speculars[@(appearance)] = @(hasSpecular); }
- (BOOL)hasSpecular { return [self hasSpecularForAppearance:anyAppearance]; }
- (void)setHasSpecular:(BOOL)hasSpecular { [self setHasSpecular:hasSpecular forAppearance:anyAppearance]; }

- (NSInteger)specularPlacementForAppearance:(NSInteger)appearance { return (_specularPlacements[@(appearance)] ?: _specularPlacements[@(anyAppearance)]).integerValue; }
- (void)setSpecularPlacement:(NSInteger)specularPlacement forAppearance:(NSInteger)appearance { _specularPlacements[@(appearance)] = @(specularPlacement); }
- (NSInteger)specularPlacement { return [self specularPlacementForAppearance:anyAppearance]; }
- (void)setSpecularPlacement:(NSInteger)specularPlacement { [self setSpecularPlacement:specularPlacement forAppearance:anyAppearance]; }

- (BOOL)hasOverlappingChildSpecularsCombinedForAppearance:(NSInteger)appearance { return (_combinations[@(appearance)] ?: _combinations[@(anyAppearance)]).boolValue; }
- (void)setHasOverlappingChildSpecularsCombined:(BOOL)hasOverlappingChildSpecularsCombined forAppearance:(NSInteger)appearance { _combinations[@(appearance)] = @(hasOverlappingChildSpecularsCombined); }
- (BOOL)hasOverlappingChildSpecularsCombined { return [self hasOverlappingChildSpecularsCombinedForAppearance:anyAppearance]; }
- (void)setHasOverlappingChildSpecularsCombined:(BOOL)hasOverlappingChildSpecularsCombined { [self setHasOverlappingChildSpecularsCombined:hasOverlappingChildSpecularsCombined forAppearance:anyAppearance]; }

@end
