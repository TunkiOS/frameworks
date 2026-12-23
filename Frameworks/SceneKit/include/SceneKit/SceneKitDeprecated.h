#pragma once
#include <os/availability.h>
#import <SceneKit/SceneKit.h>

#ifdef __cplusplus
extern "C" {
#endif

/// An old name for one of a light's properties.
__attribute__((visibility("default"))) extern NSString *const SCNLightAttenuationStartKey API_DEPRECATED("No longer supported.", macos(10.8, 10.10)) API_UNAVAILABLE(ios, tvos, watchos, macCatalyst, visionos);
/// An old name for one of a light's properties.
__attribute__((visibility("default"))) extern NSString *const SCNLightAttenuationEndKey API_DEPRECATED("No longer supported.", macos(10.8, 10.10)) API_UNAVAILABLE(ios, tvos, watchos, macCatalyst, visionos);
/// An old name for one of a light's properties.
__attribute__((visibility("default"))) extern NSString *const SCNLightAttenuationFalloffExponentKey API_DEPRECATED("No longer supported.", macos(10.8, 10.10)) API_UNAVAILABLE(ios, tvos, watchos, macCatalyst, visionos);
/// An old name for one of a light's properties.
__attribute__((visibility("default"))) extern NSString *const SCNLightSpotInnerAngleKey API_DEPRECATED("No longer supported.", macos(10.8, 10.10)) API_UNAVAILABLE(ios, tvos, watchos, macCatalyst, visionos);
/// An old name for one of a light's properties.
__attribute__((visibility("default"))) extern NSString *const SCNLightSpotOuterAngleKey API_DEPRECATED("No longer supported.", macos(10.8, 10.10)) API_UNAVAILABLE(ios, tvos, watchos, macCatalyst, visionos);
/// An old name for one of a light's properties.
__attribute__((visibility("default"))) extern NSString *const SCNLightShadowNearClippingKey API_DEPRECATED("No longer supported.", macos(10.8, 10.10)) API_UNAVAILABLE(ios, tvos, watchos, macCatalyst, visionos);
/// An old name for one of a light's properties.
__attribute__((visibility("default"))) extern NSString *const SCNLightShadowFarClippingKey API_DEPRECATED("No longer supported.", macos(10.8, 10.10)) API_UNAVAILABLE(ios, tvos, watchos, macCatalyst, visionos);

/// A light's properties by key, as they used to be.
@interface SCNLight(SCNDeprecated) <SCNTechniqueSupport>
/// A property.
- (nullable id)attributeForKey:(nonnull NSString *)key API_DEPRECATED("No longer supported.", macos(10.8, 10.10)) API_UNAVAILABLE(ios, tvos, watchos, macCatalyst, visionos);
/// Sets a property.
- (void)setAttribute:(nullable id)attribute forKey:(nonnull NSString *)key API_DEPRECATED("No longer supported.", macos(10.8, 10.10)) API_UNAVAILABLE(ios, tvos, watchos, macCatalyst, visionos);
@end

/// A camera's older properties.
@interface SCNCamera(SCNDeprecated)
/// How much blur there is.
@property (nonatomic) CGFloat focalBlurRadius API_DEPRECATED("No longer supported.", ios(8.0, 11.0), macos(10.8, 10.13), tvos(9.0, 11.0), watchos(3.0, 4.0));
/// The angle that is seen from left to right, in degrees; 0 leaves it to the other.
@property (nonatomic) double xFov API_DEPRECATED("No longer supported.", ios(8.0, 11.0), macos(10.8, 10.13), tvos(9.0, 11.0), watchos(3.0, 4.0));
/// The angle that is seen from bottom to top, in degrees; 0 leaves it to the other.
@property (nonatomic) double yFov API_DEPRECATED("No longer supported.", ios(8.0, 11.0), macos(10.8, 10.13), tvos(9.0, 11.0), watchos(3.0, 4.0));
/// The opening of the lens.
@property (nonatomic) CGFloat aperture API_DEPRECATED("No longer supported.", ios(8.0, 11.0), macos(10.8, 10.13), tvos(9.0, 11.0), watchos(3.0, 4.0));
/// How deep the sharp part is.
@property (nonatomic) CGFloat focalSize API_DEPRECATED("No longer supported.", ios(8.0, 11.0), macos(10.9, 10.13), tvos(9.0, 11.0), watchos(3.0, 4.0));
/// The distance at which things are sharp.
@property (nonatomic) CGFloat focalDistance API_DEPRECATED("No longer supported.", ios(8.0, 11.0), macos(10.9, 10.13), tvos(9.0, 11.0), watchos(3.0, 4.0));
@end

/// An older way to draw.
@interface SCNRenderer(SCNDeprecated)
/// Draws the scene now, into the OpenGL context.
- (void)render API_DEPRECATED("No longer supported.", macos(10.8, 10.11), ios(8.0, 9.0)) API_UNAVAILABLE(watchos, tvos, macCatalyst, visionos);
@end

/// An older property.
@interface SCNMaterialProperty(SCNDeprecated)
/// The color past the edge of a picture.
@property (retain, nonatomic, nullable) id borderColor API_DEPRECATED("No longer supported.", ios(8.0, 10.0), macos(10.8, 10.12)) API_UNAVAILABLE(macCatalyst, tvos, watchos, visionos);
@end

#ifdef __cplusplus
}
#endif
