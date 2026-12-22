#pragma once
#include <os/availability.h>

#ifdef __cplusplus
extern "C" {
#endif

#ifdef __OBJC__

__attribute__((visibility("default"))) __attribute__((swift_private)) API_AVAILABLE(visionos(1.0), macos(26.0)) __attribute__((objc_subclassing_restricted))
@interface CP_OBJECT_cp_layer_renderer_configuration : NSObject
- (nonnull instancetype)init __attribute__((unavailable));
+ (nonnull instancetype)new __attribute__((unavailable));
@end

typedef CP_OBJECT_cp_layer_renderer_configuration *cp_layer_renderer_configuration_t __attribute__((swift_private)) API_AVAILABLE(visionos(1.0), macos(26.0));
#else
struct cp_layer_renderer_configuration_s;
typedef struct cp_layer_renderer_configuration_s *cp_layer_renderer_configuration_t API_AVAILABLE(visionos(1.0), macos(26.0));
#endif
#ifdef __OBJC__
MTLPixelFormat cp_layer_renderer_configuration_get_color_format(cp_layer_renderer_configuration_t _Nonnull configuration) __attribute__((swift_private)) API_AVAILABLE(visionos(1.0), macos(26.0));
void cp_layer_renderer_configuration_set_color_format(cp_layer_renderer_configuration_t _Nonnull configuration, MTLPixelFormat color_format) __attribute__((swift_private)) API_AVAILABLE(visionos(1.0), macos(26.0));
MTLTextureUsage cp_layer_renderer_configuration_get_color_usage(cp_layer_renderer_configuration_t _Nonnull configuration) __attribute__((swift_private)) API_AVAILABLE(visionos(1.0), macos(26.0));
void cp_layer_renderer_configuration_set_color_usage(cp_layer_renderer_configuration_t _Nonnull configuration, MTLTextureUsage color_usage) __attribute__((swift_private)) API_AVAILABLE(visionos(1.0), macos(26.0));
MTLPixelFormat cp_layer_renderer_configuration_get_tracking_areas_format(cp_layer_renderer_configuration_t _Nonnull configuration) __attribute__((swift_private)) API_AVAILABLE(visionos(26.0), macos(26.0));
void cp_layer_renderer_configuration_set_tracking_areas_format(cp_layer_renderer_configuration_t _Nonnull configuration, MTLPixelFormat tracking_areas_format) __attribute__((swift_private)) API_AVAILABLE(visionos(26.0), macos(26.0));
MTLTextureUsage cp_layer_renderer_configuration_get_tracking_areas_usage(cp_layer_renderer_configuration_t _Nonnull configuration) __attribute__((swift_private)) API_AVAILABLE(visionos(26.0), macos(26.0));
void cp_layer_renderer_configuration_set_tracking_areas_usage(cp_layer_renderer_configuration_t _Nonnull configuration, MTLTextureUsage tracking_areas_usage) __attribute__((swift_private)) API_AVAILABLE(visionos(26.0), macos(26.0));
MTLPixelFormat cp_layer_renderer_configuration_get_depth_format(cp_layer_renderer_configuration_t _Nonnull configuration) __attribute__((swift_private)) API_AVAILABLE(visionos(1.0), macos(26.0));
void cp_layer_renderer_configuration_set_depth_format(cp_layer_renderer_configuration_t _Nonnull configuration, MTLPixelFormat depth_format) __attribute__((swift_private)) API_AVAILABLE(visionos(1.0), macos(26.0));
MTLTextureUsage cp_layer_renderer_configuration_get_depth_usage(cp_layer_renderer_configuration_t _Nonnull configuration) __attribute__((swift_private)) API_AVAILABLE(visionos(1.0), macos(26.0));
void cp_layer_renderer_configuration_set_depth_usage(cp_layer_renderer_configuration_t _Nonnull configuration, MTLTextureUsage depth_usage) __attribute__((swift_private)) API_AVAILABLE(visionos(1.0), macos(26.0));
#endif
bool cp_layer_renderer_configuration_get_foveation_enabled(cp_layer_renderer_configuration_t _Nonnull configuration) __attribute__((swift_private)) API_AVAILABLE(visionos(1.0), macos(26.0));
void cp_layer_renderer_configuration_set_foveation_enabled(cp_layer_renderer_configuration_t _Nonnull configuration, bool foveation_enabled) __attribute__((swift_private)) API_AVAILABLE(visionos(1.0), macos(26.0));
bool cp_layer_renderer_configuration_get_generate_flipped_rasterization_rate_maps(cp_layer_renderer_configuration_t _Nonnull configuration) __attribute__((swift_private)) API_AVAILABLE(visionos(1.0), macos(26.0));
void cp_layer_renderer_configuration_set_generate_flipped_rasterization_rate_maps(cp_layer_renderer_configuration_t _Nonnull configuration, bool generate_flipped_rasterization_rate_maps) __attribute__((swift_private)) API_AVAILABLE(visionos(1.0), macos(26.0));
cp_layer_renderer_layout cp_layer_renderer_configuration_get_layout(cp_layer_renderer_configuration_t _Nonnull configuration) __attribute__((swift_private)) API_AVAILABLE(visionos(1.0), macos(26.0));
void cp_layer_renderer_configuration_set_layout(cp_layer_renderer_configuration_t _Nonnull configuration, cp_layer_renderer_layout layout) __attribute__((swift_private)) API_AVAILABLE(visionos(1.0), macos(26.0));
simd_float2 cp_layer_renderer_configuration_get_default_depth_range(cp_layer_renderer_configuration_t _Nonnull configuration) __attribute__((swift_private)) API_AVAILABLE(visionos(1.0), macos(26.0));
void cp_layer_renderer_configuration_set_default_depth_range(cp_layer_renderer_configuration_t _Nonnull configuration, simd_float2 depth_range) __attribute__((swift_private)) API_AVAILABLE(visionos(1.0), macos(26.0));
#ifdef __OBJC__
void cp_layer_renderer_configuration_set_drawable_render_context_stencil_format(cp_layer_renderer_configuration_t _Nonnull configuration, MTLPixelFormat stencil_format) __attribute__((swift_private)) API_AVAILABLE(visionos(26.0), macos(26.0));
MTLPixelFormat cp_layer_renderer_configuration_get_drawable_render_context_stencil_format(cp_layer_renderer_configuration_t _Nonnull configuration) __attribute__((swift_private)) API_AVAILABLE(visionos(26.0), macos(26.0));
#endif
int cp_layer_renderer_configuration_get_drawable_render_context_raster_sample_count(cp_layer_renderer_configuration_t _Nonnull configuration) __attribute__((swift_private)) API_AVAILABLE(visionos(26.0), macos(26.0));
void cp_layer_renderer_configuration_set_drawable_render_context_raster_sample_count(cp_layer_renderer_configuration_t _Nonnull configuration, int raster_sample_count) __attribute__((swift_private)) API_AVAILABLE(visionos(26.0), macos(26.0));
cp_render_quality_t cp_layer_renderer_configuration_get_max_render_quality(cp_layer_renderer_configuration_t _Nonnull configuration) __attribute__((swift_private)) API_AVAILABLE(visionos(26.0), macos(26.0));
void cp_layer_renderer_configuration_set_max_render_quality(cp_layer_renderer_configuration_t _Nonnull configuration, cp_render_quality_t render_quality) __attribute__((swift_private)) API_AVAILABLE(visionos(26.0), macos(26.0));
bool cp_layer_renderer_configuration_get_supports_mtl4(cp_layer_renderer_configuration_t _Nonnull configuration) __attribute__((swift_private)) API_AVAILABLE(visionos(26.0));
void cp_layer_renderer_configuration_set_supports_mtl4(cp_layer_renderer_configuration_t _Nonnull configuration, bool supports_mtl4) __attribute__((swift_private)) API_AVAILABLE(visionos(26.0), macos(26.0));

#ifdef __cplusplus
}
#endif
