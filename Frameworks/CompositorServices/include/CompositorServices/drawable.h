#pragma once
#include <os/availability.h>

#ifdef __cplusplus
extern "C" {
#endif

#ifdef __OBJC__

enum __attribute__((enum_extensibility(open))) cp_drawable_state : uint32_t;
typedef enum cp_drawable_state cp_drawable_state;

enum __attribute__((swift_name("cp_drawable_t.State"))) API_AVAILABLE(visionos(1.0), macos(26.0)) cp_drawable_state : uint32_t {
    cp_drawable_state_available = 0,
    cp_drawable_state_rendering,
    cp_drawable_state_presenting
};
#else
typedef uint32_t cp_drawable_state;

enum __attribute__((swift_name("cp_drawable_t.State"))) API_AVAILABLE(visionos(1.0), macos(26.0)) {
    cp_drawable_state_available = 0,
    cp_drawable_state_rendering,
    cp_drawable_state_presenting
};
#endif
#ifdef __OBJC__
enum __attribute__((enum_extensibility(open))) cp_drawable_target : uint32_t;
typedef enum cp_drawable_target cp_drawable_target;

enum __attribute__((swift_name("cp_drawable_t.Target"))) API_AVAILABLE(visionos(26.0), macos(26.0)) cp_drawable_target : uint32_t {
    cp_drawable_target_built_in __attribute__((swift_name("builtIn"))) = 0,
    cp_drawable_target_capture
};
#else
typedef uint32_t cp_drawable_target;

enum __attribute__((swift_name("cp_drawable_t.Target"))) API_AVAILABLE(visionos(26.0), macos(26.0)) {
    cp_drawable_target_built_in __attribute__((swift_name("builtIn"))) = 0,
    cp_drawable_target_capture
};
#endif
struct cp_drawable;
typedef struct cp_drawable *cp_drawable_t API_AVAILABLE(visionos(1.0), macos(26.0));
size_t cp_drawable_get_texture_count(cp_drawable_t _Nonnull drawable) __attribute__((swift_private)) API_AVAILABLE(visionos(1.0), macos(26.0));
size_t cp_drawable_get_tracking_areas_texture_count(cp_drawable_t _Nonnull drawable) __attribute__((swift_private)) API_AVAILABLE(visionos(26.0), macos(26.0));
#ifdef __OBJC__
id<MTLTexture> _Nonnull cp_drawable_get_depth_texture(cp_drawable_t _Nonnull drawable, size_t index) __attribute__((swift_private)) API_AVAILABLE(visionos(1.0), macos(26.0));
id<MTLTexture> _Nonnull cp_drawable_get_color_texture(cp_drawable_t _Nonnull drawable, size_t index) __attribute__((swift_private)) API_AVAILABLE(visionos(1.0), macos(26.0));
id<MTLTexture> _Nonnull cp_drawable_get_tracking_areas_texture(cp_drawable_t _Nonnull drawable, size_t index) __attribute__((swift_private)) API_AVAILABLE(visionos(26.0), macos(26.0));
#endif
cp_tracking_area_t _Nullable cp_drawable_add_tracking_area(cp_drawable_t _Nonnull drawable, cp_tracking_area_identifier identifier) __attribute__((swift_name("cp_drawable_t.addTrackingArea(self:identifier:)"))) API_AVAILABLE(visionos(26.0), macos(26.0));
size_t cp_drawable_get_rasterization_rate_map_count(cp_drawable_t _Nonnull drawable) __attribute__((swift_private)) API_AVAILABLE(visionos(1.0), macos(26.0));
#ifdef __OBJC__
id<MTLRasterizationRateMap> _Nonnull cp_drawable_get_rasterization_rate_map(cp_drawable_t _Nonnull drawable, size_t index) __attribute__((swift_private)) API_AVAILABLE(visionos(1.0), macos(26.0));
id<MTLRasterizationRateMap> _Nonnull cp_drawable_get_flipped_rasterization_rate_map(cp_drawable_t _Nonnull drawable, size_t index) __attribute__((swift_private)) API_AVAILABLE(visionos(1.0), macos(26.0));
#endif
size_t cp_drawable_get_view_count(cp_drawable_t _Nonnull drawable) __attribute__((swift_private)) API_AVAILABLE(visionos(1.0), macos(26.0));
cp_view_t _Nonnull cp_drawable_get_view(cp_drawable_t _Nonnull drawable, size_t index) __attribute__((swift_private)) API_AVAILABLE(visionos(1.0), macos(26.0));
#ifdef __OBJC__
void cp_drawable_set_device_anchor(cp_drawable_t _Nonnull drawable, ar_device_anchor_t _Nullable device_anchor) __attribute__((swift_private)) API_AVAILABLE(visionos(1.0), macos(26.0));
ar_device_anchor_t _Nullable cp_drawable_get_device_anchor(cp_drawable_t _Nonnull drawable) __attribute__((swift_private)) API_AVAILABLE(visionos(1.0), macos(26.0));
#endif
simd_float2 cp_drawable_get_depth_range(cp_drawable_t _Nonnull drawable) __attribute__((swift_name("getter:cp_drawable_t.depthRange(self:)"))) API_AVAILABLE(visionos(1.0), macos(26.0));
void cp_drawable_set_depth_range(cp_drawable_t _Nonnull drawable, simd_float2 depth_range) __attribute__((swift_name("setter:cp_drawable_t.depthRange(self:depthRange:)"))) API_AVAILABLE(visionos(1.0), macos(26.0));
#ifdef __OBJC__
void cp_drawable_encode_present(cp_drawable_t _Nonnull drawable, id<MTLCommandBuffer> _Nonnull command_buffer) __attribute__((swift_name("cp_drawable_t.encodePresent(self:commandBuffer:)"))) API_AVAILABLE(visionos(1.0), macos(26.0));
void cp_drawable_mtl4_encode_present(cp_drawable_t _Nonnull drawable) __attribute__((swift_name("cp_drawable_t.encodePresent(self:)"))) API_AVAILABLE(visionos(26.0), macos(26.0));
#else
enum cp_drawable_state;
#endif
enum cp_drawable_state cp_drawable_get_state(cp_drawable_t _Nonnull drawable) __attribute__((swift_name("getter:cp_drawable_t.state(self:)"))) API_AVAILABLE(visionos(1.0), macos(26.0));
cp_drawable_target cp_drawable_get_target(cp_drawable_t _Nonnull drawable) __attribute__((swift_name("getter:cp_drawable_t.target(self:)"))) API_AVAILABLE(visionos(26.0), macos(26.0));
cp_compositor_frame_index_t cp_drawable_get_presentation_frame_index(cp_drawable_t _Nonnull drawable) __attribute__((swift_name("getter:cp_drawable_t.presentationFrameIndex(self:)"))) API_AVAILABLE(visionos(1.0), macos(26.0));
cp_frame_timing_t _Nonnull cp_drawable_get_frame_timing(cp_drawable_t _Nonnull drawable) __attribute__((swift_name("getter:cp_drawable_t.frameTiming(self:)"))) API_AVAILABLE(visionos(1.0), macos(26.0));
simd_float4x4 cp_drawable_compute_projection(cp_drawable_t _Nonnull drawable, cp_axis_direction_convention normalized_device_coordinates_convension, size_t view_index) __attribute__((swift_private)) API_AVAILABLE(visionos(2.0), macos(26.0));
bool cp_drawable_is_content_capture_protected(cp_drawable_t _Nonnull drawable) __attribute__((swift_name("getter:cp_drawable_t.isContentCaptureProtected(self:)"))) API_AVAILABLE(visionos(26.0)) API_UNAVAILABLE(macos, ios);
#ifdef __OBJC__
cp_drawable_render_context_t _Nonnull cp_drawable_add_render_context(cp_drawable_t _Nonnull drawable, id<MTLCommandBuffer> _Nonnull cmd_buffer) __attribute__((swift_name("cp_drawable_t.addRenderContext(self:commandBuffer:)"))) API_AVAILABLE(visionos(26.0), macos(26.0));
cp_drawable_render_context_t _Nonnull cp_drawable_add_mtl4_render_context(cp_drawable_t _Nonnull drawable) __attribute__((swift_name("cp_drawable_t.addRenderContext(self:)"))) API_AVAILABLE(visionos(26.0), macos(26.0));
#endif
struct cp_drawable_array;
typedef struct cp_drawable_array *cp_drawable_array_t API_AVAILABLE(visionos(26.0), macos(26.0));
cp_drawable_t _Nonnull cp_drawable_array_get_drawable(cp_drawable_array_t _Nonnull drawable_array, size_t index) __attribute__((swift_private)) API_AVAILABLE(visionos(26.0), macos(26.0));
size_t cp_drawable_array_get_count(cp_drawable_array_t _Nonnull drawable_array) __attribute__((swift_private)) API_AVAILABLE(visionos(26.0), macos(26.0));

#ifdef __cplusplus
}
#endif
