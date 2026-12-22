// Placeholder bodies for what CompositorServices declares and this repository has not written yet.
// Written by Scripts/scaffold-framework.py.
#import <CompositorServices/CompositorServices.h>

// The frameworks the headers build on.
__asm__(".linker_option \"-framework\", \"ARKit\"");
__asm__(".linker_option \"-framework\", \"CoreFoundation\"");
__asm__(".linker_option \"-framework\", \"Foundation\"");
__asm__(".linker_option \"-framework\", \"Metal\"");

#include <stdio.h>
#include <stdlib.h>

__attribute__((noreturn, unused)) static void Stop(const char *name) {
    fprintf(stderr, "CompositorServices: %s is not implemented\n", name);
    abort();
}

cp_drawable_render_context_t _Nonnull cp_drawable_add_mtl4_render_context(cp_drawable_t _Nonnull drawable) { Stop(__func__); }
cp_drawable_render_context_t _Nonnull cp_drawable_add_render_context(cp_drawable_t _Nonnull drawable, id<MTLCommandBuffer> _Nonnull cmd_buffer) { Stop(__func__); }
cp_tracking_area_t _Nullable cp_drawable_add_tracking_area(cp_drawable_t _Nonnull drawable, cp_tracking_area_identifier identifier) { Stop(__func__); }
size_t cp_drawable_array_get_count(cp_drawable_array_t _Nonnull drawable_array) { Stop(__func__); }
cp_drawable_t _Nonnull cp_drawable_array_get_drawable(cp_drawable_array_t _Nonnull drawable_array, size_t index) { Stop(__func__); }
simd_float4x4 cp_drawable_compute_projection(cp_drawable_t _Nonnull drawable, cp_axis_direction_convention normalized_device_coordinates_convension, size_t view_index) { Stop(__func__); }
void cp_drawable_encode_present(cp_drawable_t _Nonnull drawable, id<MTLCommandBuffer> _Nonnull command_buffer) { Stop(__func__); }
id<MTLTexture> _Nonnull cp_drawable_get_color_texture(cp_drawable_t _Nonnull drawable, size_t index) { Stop(__func__); }
simd_float2 cp_drawable_get_depth_range(cp_drawable_t _Nonnull drawable) { Stop(__func__); }
id<MTLTexture> _Nonnull cp_drawable_get_depth_texture(cp_drawable_t _Nonnull drawable, size_t index) { Stop(__func__); }
ar_device_anchor_t _Nullable cp_drawable_get_device_anchor(cp_drawable_t _Nonnull drawable) { Stop(__func__); }
id<MTLRasterizationRateMap> _Nonnull cp_drawable_get_flipped_rasterization_rate_map(cp_drawable_t _Nonnull drawable, size_t index) { Stop(__func__); }
cp_frame_timing_t _Nonnull cp_drawable_get_frame_timing(cp_drawable_t _Nonnull drawable) { Stop(__func__); }
cp_compositor_frame_index_t cp_drawable_get_presentation_frame_index(cp_drawable_t _Nonnull drawable) { Stop(__func__); }
id<MTLRasterizationRateMap> _Nonnull cp_drawable_get_rasterization_rate_map(cp_drawable_t _Nonnull drawable, size_t index) { Stop(__func__); }
size_t cp_drawable_get_rasterization_rate_map_count(cp_drawable_t _Nonnull drawable) { Stop(__func__); }
enum cp_drawable_state cp_drawable_get_state(cp_drawable_t _Nonnull drawable) { Stop(__func__); }
cp_drawable_target cp_drawable_get_target(cp_drawable_t _Nonnull drawable) { Stop(__func__); }
size_t cp_drawable_get_texture_count(cp_drawable_t _Nonnull drawable) { Stop(__func__); }
id<MTLTexture> _Nonnull cp_drawable_get_tracking_areas_texture(cp_drawable_t _Nonnull drawable, size_t index) { Stop(__func__); }
size_t cp_drawable_get_tracking_areas_texture_count(cp_drawable_t _Nonnull drawable) { Stop(__func__); }
cp_view_t _Nonnull cp_drawable_get_view(cp_drawable_t _Nonnull drawable, size_t index) { Stop(__func__); }
size_t cp_drawable_get_view_count(cp_drawable_t _Nonnull drawable) { Stop(__func__); }
void cp_drawable_mtl4_encode_present(cp_drawable_t _Nonnull drawable) { Stop(__func__); }
void cp_drawable_render_context_draw_mask_on_stencil_attachment(cp_drawable_render_context_t _Nonnull render_context, id<MTLRenderCommandEncoder> _Nonnull command_encoder, uint8_t value) { Stop(__func__); }
void cp_drawable_render_context_end_encoding(cp_drawable_render_context_t _Nonnull render_context, id<MTLRenderCommandEncoder> _Nonnull command_encoder) { Stop(__func__); }
void cp_drawable_render_context_mtl4_draw_mask_on_stencil_attachment(cp_drawable_render_context_t _Nonnull render_context, id<MTL4RenderCommandEncoder> _Nonnull command_encoder, uint8_t value) { Stop(__func__); }
void cp_drawable_render_context_mtl4_end_encoding(cp_drawable_render_context_t _Nonnull render_context, id<MTL4RenderCommandEncoder> _Nonnull command_encoder) { Stop(__func__); }
void cp_drawable_set_depth_range(cp_drawable_t _Nonnull drawable, simd_float2 depth_range) { Stop(__func__); }
void cp_drawable_set_device_anchor(cp_drawable_t _Nonnull drawable, ar_device_anchor_t _Nullable device_anchor) { Stop(__func__); }
simd_float4x4 cp_frame_binocular_frustum_matrix(cp_frame_t _Nonnull frame, cp_axis_direction_convention convention, simd_float4 increase_tangents, simd_float2 depth_range) { Stop(__func__); }
simd_float4x4 cp_frame_binocular_frustum_matrix_for_drawable_target(cp_frame_t _Nonnull frame, cp_drawable_target drawable_target, cp_axis_direction_convention convention, simd_float4 increase_tangents, simd_float2 depth_range) { Stop(__func__); }
void cp_frame_end_submission(cp_frame_t _Nonnull frame) { Stop(__func__); }
void cp_frame_end_update(cp_frame_t _Nonnull frame) { Stop(__func__); }
size_t cp_frame_get_drawable_target_view_count(cp_frame_t _Nonnull frame, cp_drawable_target drawable_target) { Stop(__func__); }
cp_layer_frame_index_t cp_frame_get_frame_index(cp_frame_t _Nonnull frame) { Stop(__func__); }
simd_float4x4 cp_frame_monocular_frustum_matrix(cp_frame_t _Nonnull frame, cp_axis_direction_convention normalized_device_coordinates_convension, size_t view_index, simd_float4 increase_tangents, simd_float2 depth_range) { Stop(__func__); }
simd_float4x4 cp_frame_monocular_frustum_matrix_for_drawable_target(cp_frame_t _Nonnull frame, cp_drawable_target drawable_target, cp_axis_direction_convention normalized_device_coordinates_convension, size_t view_index, simd_float4 increase_tangents, simd_float2 depth_range) { Stop(__func__); }
cp_frame_timing_t _Nullable cp_frame_predict_timing(cp_frame_t _Nonnull frame) { Stop(__func__); }
cp_drawable_array_t _Nonnull cp_frame_query_drawables(cp_frame_t _Nonnull frame) { Stop(__func__); }
void cp_frame_start_submission(cp_frame_t _Nonnull frame) { Stop(__func__); }
void cp_frame_start_update(cp_frame_t _Nonnull frame) { Stop(__func__); }
cp_time_t cp_frame_timing_get_optimal_input_time(cp_frame_timing_t _Nonnull frame_timing) { Stop(__func__); }
cp_time_t cp_frame_timing_get_presentation_time(cp_frame_timing_t _Nonnull frame_timing) { Stop(__func__); }
cp_time_t cp_frame_timing_get_rendering_deadline(cp_frame_timing_t _Nonnull frame_timing) { Stop(__func__); }
cp_time_t cp_frame_timing_get_trackable_anchor_time(cp_frame_timing_t _Nonnull frame_timing) { Stop(__func__); }
MTLPixelFormat cp_layer_renderer_capabilities_drawable_render_context_supported_stencil_format(cp_layer_renderer_capabilities_t _Nonnull layer_capabilities, size_t index) { Stop(__func__); }
size_t cp_layer_renderer_capabilities_drawable_render_context_supported_stencil_formats_count(cp_layer_renderer_capabilities_t _Nonnull layer_capabilities) { Stop(__func__); }
cp_render_quality_t cp_layer_renderer_capabilities_get_default_render_quality(cp_layer_renderer_capabilities_t _Nonnull layer_capabilities) { Stop(__func__); }
MTLPixelFormat cp_layer_renderer_capabilities_supported_color_format_with_options(cp_layer_renderer_capabilities_t _Nonnull layer_capabilities, cp_supported_color_formats_options options, size_t index) { Stop(__func__); }
size_t cp_layer_renderer_capabilities_supported_color_formats_count_with_options(cp_layer_renderer_capabilities_t _Nonnull layer_capabilities, cp_supported_color_formats_options options) { Stop(__func__); }
MTLPixelFormat cp_layer_renderer_capabilities_supported_depth_format(cp_layer_renderer_capabilities_t _Nonnull layer_capabilities, size_t index) { Stop(__func__); }
size_t cp_layer_renderer_capabilities_supported_depth_formats_count(cp_layer_renderer_capabilities_t _Nonnull layer_capabilities) { Stop(__func__); }
cp_layer_renderer_layout cp_layer_renderer_capabilities_supported_layout(cp_layer_renderer_capabilities_t _Nonnull layer_capabilities, cp_supported_layouts_options options, size_t index) { Stop(__func__); }
size_t cp_layer_renderer_capabilities_supported_layouts_count(cp_layer_renderer_capabilities_t _Nonnull layer_capabilities, cp_supported_layouts_options options) { Stop(__func__); }
float cp_layer_renderer_capabilities_supported_minimum_near_plane_distance(cp_layer_renderer_capabilities_t _Nonnull layer_capabilities) { Stop(__func__); }
MTLPixelFormat cp_layer_renderer_capabilities_supported_tracking_areas_format(cp_layer_renderer_capabilities_t _Nonnull layer_capabilities, size_t index) { Stop(__func__); }
size_t cp_layer_renderer_capabilities_supported_tracking_areas_formats_count(cp_layer_renderer_capabilities_t _Nonnull layer_capabilities) { Stop(__func__); }
bool cp_layer_renderer_capabilities_supports_foveation(cp_layer_renderer_capabilities_t _Nonnull layer_capabilities) { Stop(__func__); }
MTLPixelFormat cp_layer_renderer_configuration_get_color_format(cp_layer_renderer_configuration_t _Nonnull configuration) { Stop(__func__); }
MTLTextureUsage cp_layer_renderer_configuration_get_color_usage(cp_layer_renderer_configuration_t _Nonnull configuration) { Stop(__func__); }
simd_float2 cp_layer_renderer_configuration_get_default_depth_range(cp_layer_renderer_configuration_t _Nonnull configuration) { Stop(__func__); }
MTLPixelFormat cp_layer_renderer_configuration_get_depth_format(cp_layer_renderer_configuration_t _Nonnull configuration) { Stop(__func__); }
MTLTextureUsage cp_layer_renderer_configuration_get_depth_usage(cp_layer_renderer_configuration_t _Nonnull configuration) { Stop(__func__); }
int cp_layer_renderer_configuration_get_drawable_render_context_raster_sample_count(cp_layer_renderer_configuration_t _Nonnull configuration) { Stop(__func__); }
MTLPixelFormat cp_layer_renderer_configuration_get_drawable_render_context_stencil_format(cp_layer_renderer_configuration_t _Nonnull configuration) { Stop(__func__); }
bool cp_layer_renderer_configuration_get_foveation_enabled(cp_layer_renderer_configuration_t _Nonnull configuration) { Stop(__func__); }
bool cp_layer_renderer_configuration_get_generate_flipped_rasterization_rate_maps(cp_layer_renderer_configuration_t _Nonnull configuration) { Stop(__func__); }
cp_layer_renderer_layout cp_layer_renderer_configuration_get_layout(cp_layer_renderer_configuration_t _Nonnull configuration) { Stop(__func__); }
cp_render_quality_t cp_layer_renderer_configuration_get_max_render_quality(cp_layer_renderer_configuration_t _Nonnull configuration) { Stop(__func__); }
bool cp_layer_renderer_configuration_get_supports_mtl4(cp_layer_renderer_configuration_t _Nonnull configuration) { Stop(__func__); }
MTLPixelFormat cp_layer_renderer_configuration_get_tracking_areas_format(cp_layer_renderer_configuration_t _Nonnull configuration) { Stop(__func__); }
MTLTextureUsage cp_layer_renderer_configuration_get_tracking_areas_usage(cp_layer_renderer_configuration_t _Nonnull configuration) { Stop(__func__); }
void cp_layer_renderer_configuration_set_color_format(cp_layer_renderer_configuration_t _Nonnull configuration, MTLPixelFormat color_format) { Stop(__func__); }
void cp_layer_renderer_configuration_set_color_usage(cp_layer_renderer_configuration_t _Nonnull configuration, MTLTextureUsage color_usage) { Stop(__func__); }
void cp_layer_renderer_configuration_set_default_depth_range(cp_layer_renderer_configuration_t _Nonnull configuration, simd_float2 depth_range) { Stop(__func__); }
void cp_layer_renderer_configuration_set_depth_format(cp_layer_renderer_configuration_t _Nonnull configuration, MTLPixelFormat depth_format) { Stop(__func__); }
void cp_layer_renderer_configuration_set_depth_usage(cp_layer_renderer_configuration_t _Nonnull configuration, MTLTextureUsage depth_usage) { Stop(__func__); }
void cp_layer_renderer_configuration_set_drawable_render_context_raster_sample_count(cp_layer_renderer_configuration_t _Nonnull configuration, int raster_sample_count) { Stop(__func__); }
void cp_layer_renderer_configuration_set_drawable_render_context_stencil_format(cp_layer_renderer_configuration_t _Nonnull configuration, MTLPixelFormat stencil_format) { Stop(__func__); }
void cp_layer_renderer_configuration_set_foveation_enabled(cp_layer_renderer_configuration_t _Nonnull configuration, bool foveation_enabled) { Stop(__func__); }
void cp_layer_renderer_configuration_set_generate_flipped_rasterization_rate_maps(cp_layer_renderer_configuration_t _Nonnull configuration, bool generate_flipped_rasterization_rate_maps) { Stop(__func__); }
void cp_layer_renderer_configuration_set_layout(cp_layer_renderer_configuration_t _Nonnull configuration, cp_layer_renderer_layout layout) { Stop(__func__); }
void cp_layer_renderer_configuration_set_max_render_quality(cp_layer_renderer_configuration_t _Nonnull configuration, cp_render_quality_t render_quality) { Stop(__func__); }
void cp_layer_renderer_configuration_set_supports_mtl4(cp_layer_renderer_configuration_t _Nonnull configuration, bool supports_mtl4) { Stop(__func__); }
void cp_layer_renderer_configuration_set_tracking_areas_format(cp_layer_renderer_configuration_t _Nonnull configuration, MTLPixelFormat tracking_areas_format) { Stop(__func__); }
void cp_layer_renderer_configuration_set_tracking_areas_usage(cp_layer_renderer_configuration_t _Nonnull configuration, MTLTextureUsage tracking_areas_usage) { Stop(__func__); }
cp_layer_renderer_configuration_t _Nonnull cp_layer_renderer_get_configuration(cp_layer_renderer_t _Nonnull layer_renderer) { Stop(__func__); }
id<MTLDevice> _Nonnull cp_layer_renderer_get_device(cp_layer_renderer_t _Nonnull layer_renderer) { Stop(__func__); }
int cp_layer_renderer_get_minimum_frame_repeat_count(cp_layer_renderer_t _Nonnull layer_renderer) { Stop(__func__); }
id<MTL4CommandQueue> _Nonnull cp_layer_renderer_get_mtl4_command_queue(cp_layer_renderer_t _Nonnull layer_renderer) { Stop(__func__); }
cp_layer_renderer_properties_t _Nonnull cp_layer_renderer_get_properties(cp_layer_renderer_t _Nonnull layer_renderer) { Stop(__func__); }
cp_render_quality_t cp_layer_renderer_get_render_quality(cp_layer_renderer_t _Nonnull layer_renderer) { Stop(__func__); }
enum cp_layer_renderer_state cp_layer_renderer_get_state(cp_layer_renderer_t _Nonnull layer_renderer) { Stop(__func__); }
cp_layer_renderer_properties_t _Nullable cp_layer_renderer_properties_create_using_configuration(cp_layer_renderer_configuration_t _Nonnull configuration, CFErrorRef _Nullable * _Nullable error) { Stop(__func__); }
cp_texture_topology_t _Nonnull cp_layer_renderer_properties_get_texture_topology(cp_layer_renderer_properties_t _Nonnull layer_properties, size_t index) { Stop(__func__); }
size_t cp_layer_renderer_properties_get_texture_topology_count(cp_layer_renderer_properties_t _Nonnull layer_properties) { Stop(__func__); }
cp_tracking_area_render_value cp_layer_renderer_properties_get_tracking_areas_max_value(cp_layer_renderer_properties_t _Nonnull properties) { Stop(__func__); }
size_t cp_layer_renderer_properties_get_view_count(cp_layer_renderer_properties_t _Nonnull layer_properties) { Stop(__func__); }
cp_frame_t _Nullable cp_layer_renderer_query_next_frame(cp_layer_renderer_t _Nonnull layer_renderer) { Stop(__func__); }
void cp_layer_renderer_set_minimum_frame_repeat_count(cp_layer_renderer_t _Nonnull layer_renderer, int frame_repeat_count) { Stop(__func__); }
void cp_layer_renderer_set_render_quality(cp_layer_renderer_t _Nonnull layer_renderer, cp_render_quality_t render_quality) { Stop(__func__); }
void cp_layer_renderer_wait_until_running(cp_layer_renderer_t _Nonnull layer_renderer) { Stop(__func__); }
uint64_t cp_texture_topology_get_array_length(cp_texture_topology_t _Nonnull texture_topology) { Stop(__func__); }
MTLTextureType cp_texture_topology_get_texture_type(cp_texture_topology_t _Nonnull texture_topology) { Stop(__func__); }
CFTimeInterval cp_time_to_cf_time_interval(cp_time_t time) { Stop(__func__); }
void cp_time_wait_until(cp_time_t time) { Stop(__func__); }
cp_hover_effect_t _Nonnull cp_tracking_area_add_automatic_hover_effect(cp_tracking_area_t _Nonnull tracking_area) { Stop(__func__); }
cp_tracking_area_identifier cp_tracking_area_get_identifier(cp_tracking_area_t _Nonnull tracking_area) { Stop(__func__); }
cp_tracking_area_render_value cp_tracking_area_get_render_value(cp_tracking_area_t _Nonnull tracking_area) { Stop(__func__); }
simd_float4x4 cp_view_get_transform(cp_view_t _Nonnull view) { Stop(__func__); }
cp_view_texture_map_t _Nonnull cp_view_get_view_texture_map(cp_view_t _Nonnull view) { Stop(__func__); }
size_t cp_view_texture_map_get_slice_index(cp_view_texture_map_t _Nonnull view_texture_map) { Stop(__func__); }
size_t cp_view_texture_map_get_texture_index(cp_view_texture_map_t _Nonnull view_texture_map) { Stop(__func__); }
MTLViewport cp_view_texture_map_get_viewport(cp_view_texture_map_t _Nonnull view_texture_map) { Stop(__func__); }

@implementation CP_OBJECT_cp_layer_renderer
@end

@implementation CP_OBJECT_cp_layer_renderer_capabilities
@end

@implementation CP_OBJECT_cp_layer_renderer_configuration
@end

@implementation CP_OBJECT_cp_layer_renderer_properties
@end
