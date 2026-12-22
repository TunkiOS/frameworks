#pragma once
#include <os/availability.h>
#import <SceneKit/SceneKit.h>

#ifdef __cplusplus
extern "C" {
#endif

__attribute__((visibility("default"))) extern NSString *const SCNLightAttenuationStartKey API_DEPRECATED("No longer supported.", macos(10.8, 10.10)) API_UNAVAILABLE(ios, tvos, watchos, macCatalyst, visionos);
__attribute__((visibility("default"))) extern NSString *const SCNLightAttenuationEndKey API_DEPRECATED("No longer supported.", macos(10.8, 10.10)) API_UNAVAILABLE(ios, tvos, watchos, macCatalyst, visionos);
__attribute__((visibility("default"))) extern NSString *const SCNLightAttenuationFalloffExponentKey API_DEPRECATED("No longer supported.", macos(10.8, 10.10)) API_UNAVAILABLE(ios, tvos, watchos, macCatalyst, visionos);
__attribute__((visibility("default"))) extern NSString *const SCNLightSpotInnerAngleKey API_DEPRECATED("No longer supported.", macos(10.8, 10.10)) API_UNAVAILABLE(ios, tvos, watchos, macCatalyst, visionos);
__attribute__((visibility("default"))) extern NSString *const SCNLightSpotOuterAngleKey API_DEPRECATED("No longer supported.", macos(10.8, 10.10)) API_UNAVAILABLE(ios, tvos, watchos, macCatalyst, visionos);
__attribute__((visibility("default"))) extern NSString *const SCNLightShadowNearClippingKey API_DEPRECATED("No longer supported.", macos(10.8, 10.10)) API_UNAVAILABLE(ios, tvos, watchos, macCatalyst, visionos);
__attribute__((visibility("default"))) extern NSString *const SCNLightShadowFarClippingKey API_DEPRECATED("No longer supported.", macos(10.8, 10.10)) API_UNAVAILABLE(ios, tvos, watchos, macCatalyst, visionos);

@interface SCNLight(SCNDeprecated) <SCNTechniqueSupport>
- (nullable id)attributeForKey:(nonnull NSString *)key API_DEPRECATED("No longer supported.", macos(10.8, 10.10)) API_UNAVAILABLE(ios, tvos, watchos, macCatalyst, visionos);
- (void)setAttribute:(nullable id)attribute forKey:(nonnull NSString *)key API_DEPRECATED("No longer supported.", macos(10.8, 10.10)) API_UNAVAILABLE(ios, tvos, watchos, macCatalyst, visionos);
@end

@interface SCNCamera(SCNDeprecated)
@property (nonatomic) CGFloat focalBlurRadius API_DEPRECATED("No longer supported.", ios(8.0, 11.0), macos(10.8, 10.13), tvos(9.0, 11.0), watchos(3.0, 4.0));
@property (nonatomic) double xFov API_DEPRECATED("No longer supported.", ios(8.0, 11.0), macos(10.8, 10.13), tvos(9.0, 11.0), watchos(3.0, 4.0));
@property (nonatomic) double yFov API_DEPRECATED("No longer supported.", ios(8.0, 11.0), macos(10.8, 10.13), tvos(9.0, 11.0), watchos(3.0, 4.0));
@property (nonatomic) CGFloat aperture API_DEPRECATED("No longer supported.", ios(8.0, 11.0), macos(10.8, 10.13), tvos(9.0, 11.0), watchos(3.0, 4.0));
@property (nonatomic) CGFloat focalSize API_DEPRECATED("No longer supported.", ios(8.0, 11.0), macos(10.9, 10.13), tvos(9.0, 11.0), watchos(3.0, 4.0));
@property (nonatomic) CGFloat focalDistance API_DEPRECATED("No longer supported.", ios(8.0, 11.0), macos(10.9, 10.13), tvos(9.0, 11.0), watchos(3.0, 4.0));
@end

@interface SCNRenderer(SCNDeprecated)
- (void)render API_DEPRECATED("No longer supported.", macos(10.8, 10.11), ios(8.0, 9.0)) API_UNAVAILABLE(watchos, tvos, macCatalyst, visionos);
@end

@interface SCNMaterialProperty(SCNDeprecated)
@property (retain, nonatomic, nullable) id borderColor API_DEPRECATED("No longer supported.", ios(8.0, 10.0), macos(10.8, 10.12)) API_UNAVAILABLE(macCatalyst, tvos, watchos, visionos);
@end

#ifdef __cplusplus
}
#endif
