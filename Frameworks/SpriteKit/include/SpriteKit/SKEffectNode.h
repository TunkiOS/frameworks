#pragma once
#if __has_include(<CoreImage/CIFilter.h>)
@class CIFilter;
#endif
#import <SpriteKit/SKNode.h>
#import <SpriteKit/SpriteKitBase.h>
#import <SpriteKit/SKShader.h>
#import <SpriteKit/SKWarpGeometry.h>
NS_ASSUME_NONNULL_BEGIN
/// The effect node class.
SK_EXPORT @interface SKEffectNode : SKNode <SKWarpable>
#if __has_include(<CoreImage/CIFilter.h>)
/// The filter.
@property (nonatomic, retain, nullable) CIFilter *filter;
#endif
/// Whether should center filter.
@property (nonatomic) BOOL shouldCenterFilter;
/// Whether should enable effects.
@property (nonatomic) BOOL shouldEnableEffects;
/// Whether should rasterize.
@property (nonatomic) BOOL shouldRasterize;
/// The blend mode.
@property (nonatomic) SKBlendMode blendMode;
/// The shader.
@property (nonatomic, retain, nullable) SKShader *shader;
/// The attribute values.
@property (nonatomic, nonnull, copy) NSDictionary<NSString *, SKAttributeValue *> *attributeValues API_AVAILABLE(ios(10.0), tvos(10.0), watchos(3.0), macos(10.12));
/// Instance method: value for attribute named.
- (nullable SKAttributeValue*)valueForAttributeNamed:(nonnull NSString *)key API_AVAILABLE(ios(10.0), tvos(10.0), watchos(3.0), macos(10.12));
/// Instance method: set value for attribute named for attribute.
- (void)setValue:(SKAttributeValue*)value forAttributeNamed:(nonnull NSString *)key NS_SWIFT_NAME(setValue(_:forAttribute:)) API_AVAILABLE(ios(10.0), tvos(10.0), watchos(3.0), macos(10.12));
@end
NS_ASSUME_NONNULL_END
