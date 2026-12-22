#pragma once
#include <os/availability.h>

#ifdef __cplusplus
extern "C" {
#endif

extern const CFErrorDomain cp_layer_renderer_configuration_error_domain __attribute__((swift_private)) API_AVAILABLE(visionos(1.0), macos(26.0));
#ifdef __OBJC__
enum __attribute__((ns_error_domain(cp_layer_renderer_configuration_error_domain))) cp_layer_renderer_configuration_error_code : CFIndex;
typedef enum cp_layer_renderer_configuration_error_code cp_layer_renderer_configuration_error_code;

enum __attribute__((swift_private)) API_AVAILABLE(visionos(1.0), macos(26.0)) cp_layer_renderer_configuration_error_code : CFIndex {
    cp_layer_renderer_configuration_error_code_missing_configuration = -20,
    cp_layer_renderer_configuration_error_code_unsupported_color_format = -4,
    cp_layer_renderer_configuration_error_code_unsupported_color_usage = -5,
    cp_layer_renderer_configuration_error_code_unsupported_depth_format = -7,
    cp_layer_renderer_configuration_error_code_unsupported_depth_usage = -8,
    cp_layer_renderer_configuration_error_code_variable_rasterization_rate_is_not_supported = -16,
    cp_layer_renderer_configuration_error_code_temporal_anti_aliasing_not_supported = -17,
    cp_layer_renderer_configuration_error_code_not_enough_frames_requested = -10,
    cp_layer_renderer_configuration_error_code_too_many_frames_requested = -11,
    cp_layer_renderer_configuration_error_code_unsupported_forward_depth_range = -101,
    cp_layer_renderer_configuration_error_code_layout_not_supported = -6,
    cp_layer_renderer_configuration_error_code_unsupported_near_plane_distance = -104,
    cp_layer_renderer_configuration_error_code_unsupported_tracking_areas_format API_AVAILABLE(visionos(26.0), macos(26.0)) = -21,
    cp_layer_renderer_configuration_error_code_unsupported_tracking_areas_usage API_AVAILABLE(visionos(26.0), macos(26.0)) = -22,
    cp_layer_renderer_configuration_error_code_unsupported_drawable_render_context_stencil_format API_AVAILABLE(visionos(26.0), macos(26.0)) = -23,
    cp_layer_renderer_configuration_error_code_unsupported_render_quality API_AVAILABLE(visionos(26.0)) = -18
};
#else
typedef CFIndex cp_layer_renderer_configuration_error_code;

enum __attribute__((swift_private)) API_AVAILABLE(visionos(1.0), macos(26.0)) {
    cp_layer_renderer_configuration_error_code_missing_configuration = -20,
    cp_layer_renderer_configuration_error_code_unsupported_color_format = -4,
    cp_layer_renderer_configuration_error_code_unsupported_color_usage = -5,
    cp_layer_renderer_configuration_error_code_unsupported_depth_format = -7,
    cp_layer_renderer_configuration_error_code_unsupported_depth_usage = -8,
    cp_layer_renderer_configuration_error_code_variable_rasterization_rate_is_not_supported = -16,
    cp_layer_renderer_configuration_error_code_temporal_anti_aliasing_not_supported = -17,
    cp_layer_renderer_configuration_error_code_not_enough_frames_requested = -10,
    cp_layer_renderer_configuration_error_code_too_many_frames_requested = -11,
    cp_layer_renderer_configuration_error_code_unsupported_forward_depth_range = -101,
    cp_layer_renderer_configuration_error_code_layout_not_supported = -6,
    cp_layer_renderer_configuration_error_code_unsupported_near_plane_distance = -104,
    cp_layer_renderer_configuration_error_code_unsupported_tracking_areas_format API_AVAILABLE(visionos(26.0), macos(26.0)) = -21,
    cp_layer_renderer_configuration_error_code_unsupported_tracking_areas_usage API_AVAILABLE(visionos(26.0), macos(26.0)) = -22,
    cp_layer_renderer_configuration_error_code_unsupported_drawable_render_context_stencil_format API_AVAILABLE(visionos(26.0), macos(26.0)) = -23,
    cp_layer_renderer_configuration_error_code_unsupported_render_quality API_AVAILABLE(visionos(26.0)) = -18
};
#endif

#ifdef __cplusplus
}
#endif
