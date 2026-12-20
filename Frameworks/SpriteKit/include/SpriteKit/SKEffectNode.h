#pragma once
#if __has_include(<CoreImage/CIFilter.h>)
@class CIFilter;
#endif
#import <SpriteKit/SKNode.h>
#import <SpriteKit/SpriteKitBase.h>
#import <SpriteKit/SKShader.h>
#import <SpriteKit/SKWarpGeometry.h>
NS_ASSUME_NONNULL_BEGIN
/// A node that renders its children to an offscreen buffer and applies an effect to the result.
SK_EXPORT @interface SKEffectNode : SKNode <SKWarpable>
#if __has_include(<CoreImage/CIFilter.h>)
/// The Core Image filter applied to the rendered children.
@property (nonatomic, retain, nullable) CIFilter *filter;
#endif
/// Whether the filter is centered on the node's origin.
@property (nonatomic) BOOL shouldCenterFilter;
/// Whether the filter and shader are applied; when NO the children are drawn normally.
@property (nonatomic) BOOL shouldEnableEffects;
/// Whether the rendered result is cached and reused until a child changes.
@property (nonatomic) BOOL shouldRasterize;
/// How the effect node's output is blended with what is behind it.
@property (nonatomic) SKBlendMode blendMode;
/// A custom shader applied to the rendered children.
@property (nonatomic, retain, nullable) SKShader *shader;
/// Values for the custom shader attributes, keyed by attribute name.
@property (nonatomic, nonnull, copy) NSDictionary<NSString *, SKAttributeValue *> *attributeValues API_AVAILABLE(ios(10.0), tvos(10.0), watchos(3.0), macos(10.12));
/// Returns the value stored for the named shader attribute, or nil.
- (nullable SKAttributeValue*)valueForAttributeNamed:(nonnull NSString *)key API_AVAILABLE(ios(10.0), tvos(10.0), watchos(3.0), macos(10.12));
/// Stores a value for the named shader attribute.
- (void)setValue:(SKAttributeValue*)value forAttributeNamed:(nonnull NSString *)key NS_SWIFT_NAME(setValue(_:forAttribute:)) API_AVAILABLE(ios(10.0), tvos(10.0), watchos(3.0), macos(10.12));
@end
NS_ASSUME_NONNULL_END
