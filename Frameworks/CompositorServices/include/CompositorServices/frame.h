#pragma once
#include <os/availability.h>

#ifdef __cplusplus
extern "C" {
#endif

struct cp_frame;
typedef struct cp_frame *cp_frame_t API_AVAILABLE(visionos(1.0), macos(26.0));
cp_layer_frame_index_t cp_frame_get_frame_index(cp_frame_t _Nonnull frame) __attribute__((swift_name("getter:cp_frame_t.frameIndex(self:)"))) API_AVAILABLE(visionos(1.0), macos(26.0));
cp_frame_timing_t _Nullable cp_frame_predict_timing(cp_frame_t _Nonnull frame) __attribute__((swift_private)) API_AVAILABLE(visionos(1.0), macos(26.0));
cp_drawable_t _Nullable cp_frame_query_drawable(cp_frame_t _Nonnull frame) API_DEPRECATED("No longer supported.", visionos(1.0, 26.0)) API_UNAVAILABLE(macos, ios) __attribute__((swift_private));
cp_drawable_array_t _Nonnull cp_frame_query_drawables(cp_frame_t _Nonnull frame) __attribute__((swift_private)) API_AVAILABLE(visionos(26.0), macos(26.0));
void cp_frame_start_update(cp_frame_t _Nonnull frame) __attribute__((swift_name("cp_frame_t.startUpdate(self:)"))) API_AVAILABLE(visionos(1.0), macos(26.0));
void cp_frame_end_update(cp_frame_t _Nonnull frame) __attribute__((swift_name("cp_frame_t.endUpdate(self:)"))) API_AVAILABLE(visionos(1.0), macos(26.0));
void cp_frame_start_submission(cp_frame_t _Nonnull frame) __attribute__((swift_name("cp_frame_t.startSubmission(self:)"))) API_AVAILABLE(visionos(1.0), macos(26.0));
void cp_frame_end_submission(cp_frame_t _Nonnull frame) __attribute__((swift_name("cp_frame_t.endSubmission(self:)"))) API_AVAILABLE(visionos(1.0), macos(26.0));
simd_float4x4 cp_frame_monocular_frustum_matrix_for_drawable_target(cp_frame_t _Nonnull frame, cp_drawable_target drawable_target, cp_axis_direction_convention normalized_device_coordinates_convension, size_t view_index, simd_float4 increase_tangents, simd_float2 depth_range) __attribute__((swift_private)) API_AVAILABLE(visionos(26.0), macos(26.0));
simd_float4x4 cp_frame_binocular_frustum_matrix_for_drawable_target(cp_frame_t _Nonnull frame, cp_drawable_target drawable_target, cp_axis_direction_convention convention, simd_float4 increase_tangents, simd_float2 depth_range) __attribute__((swift_private)) API_AVAILABLE(visionos(26.0), macos(26.0));
size_t cp_frame_get_drawable_target_view_count(cp_frame_t _Nonnull frame, cp_drawable_target drawable_target) __attribute__((swift_name("cp_frame_t.drawableTargetViewCount(self:target:)"))) API_AVAILABLE(visionos(26.0), macos(26.0));
simd_float4x4 cp_frame_monocular_frustum_matrix(cp_frame_t _Nonnull frame, cp_axis_direction_convention normalized_device_coordinates_convension, size_t view_index, simd_float4 increase_tangents, simd_float2 depth_range) __attribute__((swift_private)) API_DEPRECATED("No longer supported.", visionos(2.0, 26.0));
simd_float4x4 cp_frame_binocular_frustum_matrix(cp_frame_t _Nonnull frame, cp_axis_direction_convention convention, simd_float4 increase_tangents, simd_float2 depth_range) __attribute__((swift_private)) API_DEPRECATED("No longer supported.", visionos(2.0, 26.0));

#ifdef __cplusplus
}
#endif
