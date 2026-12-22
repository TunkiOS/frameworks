#pragma once
#include <os/availability.h>

typedef uint64_t cp_layer_frame_index_t __attribute__((swift_name("LayerFrameIndex"))) API_AVAILABLE(visionos(1.0), macos(26.0));
typedef uint64_t cp_compositor_frame_index_t __attribute__((swift_name("CompositorFrameIndex"))) API_AVAILABLE(visionos(1.0), macos(26.0));

#ifdef __cplusplus
extern "C" {
#endif

struct API_AVAILABLE(visionos(1.0), macos(26.0)) __attribute__((swift_private)) cp_time {
    uint64_t cp_mach_abs_time;
};
typedef struct cp_time cp_time_t __attribute__((swift_private)) API_AVAILABLE(visionos(1.0), macos(26.0));
CFTimeInterval cp_time_to_cf_time_interval(cp_time_t time) __attribute__((swift_private)) API_AVAILABLE(visionos(1.0), macos(26.0));
void cp_time_wait_until(cp_time_t time) __attribute__((swift_private)) API_AVAILABLE(visionos(1.0), macos(26.0));
#ifdef __OBJC__
enum __attribute__((enum_extensibility(open))) cp_axis_direction_convention : uint8_t;
typedef enum cp_axis_direction_convention cp_axis_direction_convention;

enum __attribute__((swift_name("AxisDirectionConvention"))) API_AVAILABLE(visionos(2.0), macos(26.0)) cp_axis_direction_convention : uint8_t {
    cp_axis_direction_convention_right_up_back __attribute__((swift_name("rightUpBack"))) = 0,
    cp_axis_direction_convention_right_up_forward __attribute__((swift_name("rightUpForward"))),
    cp_axis_direction_convention_right_down_back __attribute__((swift_name("rightDownBack"))),
    cp_axis_direction_convention_right_down_forward __attribute__((swift_name("rightDownForward")))
};
#else
typedef uint8_t cp_axis_direction_convention;

enum __attribute__((swift_name("AxisDirectionConvention"))) API_AVAILABLE(visionos(2.0), macos(26.0)) {
    cp_axis_direction_convention_right_up_back __attribute__((swift_name("rightUpBack"))) = 0,
    cp_axis_direction_convention_right_up_forward __attribute__((swift_name("rightUpForward"))),
    cp_axis_direction_convention_right_down_back __attribute__((swift_name("rightDownBack"))),
    cp_axis_direction_convention_right_down_forward __attribute__((swift_name("rightDownForward")))
};
#endif
typedef float cp_render_quality_t __attribute__((swift_wrapper(struct))) __attribute__((swift_name("CP_OBJECT_cp_layer_renderer.RenderQuality"))) API_AVAILABLE(visionos(26.0), macos(26.0));

#ifdef __cplusplus
}
#endif
