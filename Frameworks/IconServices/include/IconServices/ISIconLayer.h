// Written for this project: Apple publishes no header for these classes. The names and types are those the Objective-C runtime
// lists on macOS 27.0.
#import <Foundation/Foundation.h>

@class IFColor, IFImage;

NS_ASSUME_NONNULL_BEGIN

/// A layer of an icon: one picture in some sizes. What isn't set for an appearance is as it is for all of them.
__attribute__((visibility("default")))
@interface ISIconLayerElement : NSObject

/// A layer with a picture in some sizes.
- (instancetype)initWithImages:(NSArray<IFImage *> *)images;
/// The picture's sizes.
@property (readonly) NSArray<IFImage *> *images;

/// How opaque the layer is, from 0 to 1.
@property double opacity;
/// How opaque the layer is in an appearance.
- (double)opacityForAppearance:(NSInteger)appearance;
/// Sets how opaque the layer is in an appearance.
- (void)setOpacity:(double)opacity forAppearance:(NSInteger)appearance;

/// A color for the picture's shape in place of its own.
@property (copy, nullable) IFColor *fillColor;
/// The color of the shape in an appearance.
- (nullable IFColor *)fillColorForAppearance:(NSInteger)appearance;
/// Sets the color of the shape in an appearance.
- (void)setFillColor:(nullable IFColor *)color forAppearance:(NSInteger)appearance;

/// Whether the layer looks like glass.
@property BOOL hasEffects;
/// Whether the layer looks like glass in an appearance.
- (BOOL)hasEffectsForAppearance:(NSInteger)appearance;
/// Sets whether the layer looks like glass in an appearance.
- (void)setHasEffects:(BOOL)hasEffects forAppearance:(NSInteger)appearance;

@end

/// Layers of an icon that light falls on as one.
__attribute__((visibility("default")))
@interface ISIconLayerGroup : NSObject

/// A group of layers, the lowest first.
- (instancetype)initWithLayers:(nullable NSArray<ISIconLayerElement *> *)layers;
/// The layers, the lowest first.
@property (copy, nullable) NSArray<ISIconLayerElement *> *layers;

/// How opaque the group is, from 0 to 1.
@property double opacity;
/// How opaque the group is in an appearance.
- (double)opacityForAppearance:(NSInteger)appearance;
/// Sets how opaque the group is in an appearance.
- (void)setOpacity:(double)opacity forAppearance:(NSInteger)appearance;

/// How strong the shadow is.
@property double shadow;
/// How strong the shadow is in an appearance.
- (double)shadowForAppearance:(NSInteger)appearance;
/// Sets how strong the shadow is in an appearance.
- (void)setShadow:(double)shadow forAppearance:(NSInteger)appearance;
/// The kind of shadow.
@property NSInteger shadowStyle;
/// The kind of shadow in an appearance.
- (NSInteger)shadowStyleForAppearance:(NSInteger)appearance;
/// Sets the kind of shadow in an appearance.
- (void)setShadowStyle:(NSInteger)style forAppearance:(NSInteger)appearance;

/// How much what is below the group is blurred.
@property double blur;
/// How much is blurred in an appearance.
- (double)blurForAppearance:(NSInteger)appearance;
/// Sets how much is blurred in an appearance.
- (void)setBlur:(double)blur forAppearance:(NSInteger)appearance;
/// How much of what is below shows through.
@property double translucency;
/// How much shows through in an appearance.
- (double)translucencyForAppearance:(NSInteger)appearance;
/// Sets how much shows through in an appearance.
- (void)setTranslucency:(double)translucency forAppearance:(NSInteger)appearance;

/// Whether the edges have highlights.
@property BOOL hasSpecular;
/// Whether the edges have highlights in an appearance.
- (BOOL)hasSpecularForAppearance:(NSInteger)appearance;
/// Sets whether the edges have highlights in an appearance.
- (void)setHasSpecular:(BOOL)hasSpecular forAppearance:(NSInteger)appearance;
/// Where the highlights are.
@property NSInteger specularPlacement;
/// Where the highlights are in an appearance.
- (NSInteger)specularPlacementForAppearance:(NSInteger)appearance;
/// Sets where the highlights are in an appearance.
- (void)setSpecularPlacement:(NSInteger)placement forAppearance:(NSInteger)appearance;
/// Whether layers that overlap have highlights together.
@property BOOL hasOverlappingChildSpecularsCombined;
/// Whether they have highlights together in an appearance.
- (BOOL)hasOverlappingChildSpecularsCombinedForAppearance:(NSInteger)appearance;
/// Sets whether they have highlights together in an appearance.
- (void)setHasOverlappingChildSpecularsCombined:(BOOL)areCombined forAppearance:(NSInteger)appearance;

@end

NS_ASSUME_NONNULL_END
