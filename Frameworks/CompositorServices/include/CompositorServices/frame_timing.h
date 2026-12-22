#pragma once
#include <os/availability.h>

#ifdef __cplusplus
extern "C" {
#endif

struct cp_frame_timing;
typedef struct cp_frame_timing *cp_frame_timing_t API_AVAILABLE(visionos(1.0), macos(26.0));
cp_time_t cp_frame_timing_get_optimal_input_time(cp_frame_timing_t _Nonnull frame_timing) __attribute__((swift_private)) API_AVAILABLE(visionos(1.0), macos(26.0));
cp_time_t cp_frame_timing_get_rendering_deadline(cp_frame_timing_t _Nonnull frame_timing) __attribute__((swift_private)) API_AVAILABLE(visionos(1.0), macos(26.0));
cp_time_t cp_frame_timing_get_presentation_time(cp_frame_timing_t _Nonnull frame_timing) __attribute__((swift_private)) API_AVAILABLE(visionos(1.0), macos(26.0));
cp_time_t cp_frame_timing_get_trackable_anchor_time(cp_frame_timing_t _Nonnull frame_timing) API_AVAILABLE(visionos(2.0), macos(26.0)) __attribute__((swift_private));

#ifdef __cplusplus
}
#endif
