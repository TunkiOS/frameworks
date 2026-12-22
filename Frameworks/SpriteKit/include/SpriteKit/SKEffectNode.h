#pragma once
#if __has_include(<CoreImage/CIFilter.h>)
@class CIFilter;
#endif
#import <SpriteKit/SKNode.h>
#import <SpriteKit/SpriteKitBase.h>
#import <SpriteKit/SKShader.h>
#import <SpriteKit/SKWarpGeometry.h>
NS_ASSUME_NONNULL_BEGIN
/// A node that first draws its children into a picture of their own, then filters, shades or warps that picture and blends it into the scene.
/// See https://developer.apple.com/documentation/spritekit/skeffectnode
SK_EXPORT @interface SKEffectNode : SKNode <SKWarpable>
#if __has_include(<CoreImage/CIFilter.h>)
/// A Core Image filter run over the children's picture. The engine draws its own version of a few filters (Gaussian blur, color controls, color invert, exposure, gamma and color matrix), using the values the filter holds when it is assigned; any other filter is kept but leaves the picture unchanged.
@property (nonatomic, retain, nullable) CIFilter *filter;
#endif
/// Whether the filter is centered on the node's contents. Measured against the system, the picture comes out the same either way, so the value is stored and has no visible effect.
@property (nonatomic) BOOL shouldCenterFilter;
/// Whether the filter, shader and warp are used. When NO the children are drawn as if they had a plain parent.
@property (nonatomic) BOOL shouldEnableEffects;
/// Whether the finished picture is kept and drawn again in later frames instead of being made anew each frame.
@property (nonatomic) BOOL shouldRasterize;
/// How the finished picture is combined with what is already drawn behind it.
@property (nonatomic) SKBlendMode blendMode;
/// A custom fragment shader that draws the children's picture.
@property (nonatomic, retain, nullable) SKShader *shader;
/// The values this node gives the shader's per-node attributes, by attribute name.
@property (nonatomic, nonnull, copy) NSDictionary<NSString *, SKAttributeValue *> *attributeValues API_AVAILABLE(ios(10.0), tvos(10.0), watchos(3.0), macos(10.12));
/// The value this node gives the shader attribute of that name, or nil if none was set.
- (nullable SKAttributeValue*)valueForAttributeNamed:(nonnull NSString *)key API_AVAILABLE(ios(10.0), tvos(10.0), watchos(3.0), macos(10.12));
/// Sets the value this node gives the shader attribute of that name.
- (void)setValue:(SKAttributeValue*)value forAttributeNamed:(nonnull NSString *)key NS_SWIFT_NAME(setValue(_:forAttribute:)) API_AVAILABLE(ios(10.0), tvos(10.0), watchos(3.0), macos(10.12));
@end
NS_ASSUME_NONNULL_END
