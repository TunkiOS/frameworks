#pragma once
#include <os/availability.h>

#ifdef __cplusplus
extern "C" {
#endif

struct cp_tracking_area;
typedef struct cp_tracking_area *cp_tracking_area_t API_AVAILABLE(visionos(26.0), macos(26.0));
struct cp_hover_effect;
typedef struct cp_hover_effect *cp_hover_effect_t API_AVAILABLE(visionos(26.0), macos(26.0));
typedef uint16_t cp_tracking_area_render_value __attribute__((swift_wrapper(struct))) __attribute__((swift_name("cp_tracking_area_t.RenderValue"))) API_AVAILABLE(visionos(26.0), macos(26.0));
static const cp_tracking_area_render_value cp_tracking_area_render_value_invalid __attribute__((swift_private)) API_AVAILABLE(visionos(26.0), macos(26.0)) = 0;
typedef uint64_t cp_tracking_area_identifier __attribute__((swift_wrapper(struct))) __attribute__((swift_name("cp_tracking_area_t.Identifier"))) API_AVAILABLE(visionos(26.0), macos(26.0));
static const cp_tracking_area_identifier cp_tracking_area_identifier_invalid __attribute__((swift_private)) API_AVAILABLE(visionos(26.0), macos(26.0)) = 0;
cp_tracking_area_render_value cp_tracking_area_get_render_value(cp_tracking_area_t _Nonnull tracking_area) __attribute__((swift_name("getter:cp_tracking_area_t.renderValue(self:)"))) API_AVAILABLE(visionos(26.0), macos(26.0));
cp_tracking_area_identifier cp_tracking_area_get_identifier(cp_tracking_area_t _Nonnull tracking_area) __attribute__((swift_name("getter:cp_tracking_area_t.identifier(self:)"))) API_AVAILABLE(visionos(26.0), macos(26.0));
cp_hover_effect_t _Nonnull cp_tracking_area_add_automatic_hover_effect(cp_tracking_area_t _Nonnull tracking_area) __attribute__((swift_private)) API_AVAILABLE(visionos(26.0), macos(26.0));

#ifdef __cplusplus
}
#endif
