#pragma once
#include <os/availability.h>

#ifdef __cplusplus
extern "C" {
#endif

#ifdef __OBJC__

__attribute__((visibility("default"))) __attribute__((swift_private)) API_AVAILABLE(visionos(1.0), macos(26.0)) __attribute__((objc_subclassing_restricted))
@interface CP_OBJECT_cp_layer_renderer_capabilities : NSObject
- (nonnull instancetype)init __attribute__((unavailable));
+ (nonnull instancetype)new __attribute__((unavailable));
@end

typedef CP_OBJECT_cp_layer_renderer_capabilities *cp_layer_renderer_capabilities_t __attribute__((swift_private)) API_AVAILABLE(visionos(1.0), macos(26.0));
#else
struct cp_layer_renderer_capabilities_s;
typedef struct cp_layer_renderer_capabilities_s *cp_layer_renderer_capabilities_t API_AVAILABLE(visionos(1.0), macos(26.0));
#endif
bool cp_layer_renderer_capabilities_supports_foveation(cp_layer_renderer_capabilities_t _Nonnull layer_capabilities) __attribute__((swift_private)) API_AVAILABLE(visionos(1.0), macos(26.0));
#ifdef __OBJC__
enum __attribute__((flag_enum)) __attribute__((enum_extensibility(open))) cp_supported_color_formats_options : uint32_t;
typedef enum cp_supported_color_formats_options cp_supported_color_formats_options;

enum __attribute__((swift_private)) API_AVAILABLE(visionos(26.0), macos(26.0)) cp_supported_color_formats_options : uint32_t {
    cp_supported_color_formats_options_none = 0,
    cp_supported_color_formats_options_progressive_immersion_enabled = 1 << 0
};
#else
typedef uint32_t cp_supported_color_formats_options;

enum __attribute__((swift_private)) API_AVAILABLE(visionos(26.0), macos(26.0)) {
    cp_supported_color_formats_options_none = 0,
    cp_supported_color_formats_options_progressive_immersion_enabled = 1 << 0
};
#endif
size_t cp_layer_renderer_capabilities_supported_color_formats_count_with_options(cp_layer_renderer_capabilities_t _Nonnull layer_capabilities, cp_supported_color_formats_options options) __attribute__((swift_private)) API_AVAILABLE(visionos(26.0), macos(26.0));
size_t cp_layer_renderer_capabilities_supported_color_formats_count(cp_layer_renderer_capabilities_t _Nonnull layer_capabilities) __attribute__((swift_private)) API_AVAILABLE(visionos(1.0)) API_UNAVAILABLE(macos, ios);
#ifdef __OBJC__
MTLPixelFormat cp_layer_renderer_capabilities_supported_color_format_with_options(cp_layer_renderer_capabilities_t _Nonnull layer_capabilities, cp_supported_color_formats_options options, size_t index) __attribute__((swift_private)) API_AVAILABLE(visionos(26.0), macos(26.0));
MTLPixelFormat cp_layer_renderer_capabilities_supported_color_format(cp_layer_renderer_capabilities_t _Nonnull layer_capabilities, size_t index) __attribute__((swift_private)) API_AVAILABLE(visionos(1.0)) API_UNAVAILABLE(macos, ios);
#endif
size_t cp_layer_renderer_capabilities_supported_depth_formats_count(cp_layer_renderer_capabilities_t _Nonnull layer_capabilities) __attribute__((swift_private)) API_AVAILABLE(visionos(1.0), macos(26.0));
#ifdef __OBJC__
MTLPixelFormat cp_layer_renderer_capabilities_supported_depth_format(cp_layer_renderer_capabilities_t _Nonnull layer_capabilities, size_t index) __attribute__((swift_private)) API_AVAILABLE(visionos(1.0), macos(26.0));
#endif
size_t cp_layer_renderer_capabilities_supported_tracking_areas_formats_count(cp_layer_renderer_capabilities_t _Nonnull layer_capabilities) __attribute__((swift_private)) API_AVAILABLE(visionos(26.0), macos(26.0));
#ifdef __OBJC__
MTLPixelFormat cp_layer_renderer_capabilities_supported_tracking_areas_format(cp_layer_renderer_capabilities_t _Nonnull layer_capabilities, size_t index) __attribute__((swift_private)) API_AVAILABLE(visionos(26.0), macos(26.0));
enum __attribute__((flag_enum)) __attribute__((enum_extensibility(open))) cp_supported_layouts_options : uint32_t;
typedef enum cp_supported_layouts_options cp_supported_layouts_options;

enum __attribute__((swift_private)) API_AVAILABLE(visionos(1.0), macos(26.0)) cp_supported_layouts_options : uint32_t {
    cp_supported_layouts_options_none = 0,
    cp_supported_layouts_options_foveation_enabled = 1 << 0,
    cp_supported_layouts_options_progressive_immersion_enabled API_AVAILABLE(visionos(26.0), macos(26.0)) = 1 << 1
};
#else
typedef uint32_t cp_supported_layouts_options;

enum __attribute__((swift_private)) API_AVAILABLE(visionos(1.0), macos(26.0)) {
    cp_supported_layouts_options_none = 0,
    cp_supported_layouts_options_foveation_enabled = 1 << 0,
    cp_supported_layouts_options_progressive_immersion_enabled API_AVAILABLE(visionos(26.0), macos(26.0)) = 1 << 1
};
#endif
size_t cp_layer_renderer_capabilities_supported_layouts_count(cp_layer_renderer_capabilities_t _Nonnull layer_capabilities, cp_supported_layouts_options options) __attribute__((swift_private)) API_AVAILABLE(visionos(1.0), macos(26.0));
cp_layer_renderer_layout cp_layer_renderer_capabilities_supported_layout(cp_layer_renderer_capabilities_t _Nonnull layer_capabilities, cp_supported_layouts_options options, size_t index) __attribute__((swift_private)) API_AVAILABLE(visionos(1.0), macos(26.0));
float cp_layer_renderer_capabilities_supported_minimum_near_plane_distance(cp_layer_renderer_capabilities_t _Nonnull layer_capabilities) __attribute__((swift_private)) API_AVAILABLE(visionos(1.0), macos(26.0));
size_t cp_layer_renderer_capabilities_drawable_render_context_supported_stencil_formats_count(cp_layer_renderer_capabilities_t _Nonnull layer_capabilities) __attribute__((swift_private)) API_AVAILABLE(visionos(26.0), macos(26.0));
#ifdef __OBJC__
MTLPixelFormat cp_layer_renderer_capabilities_drawable_render_context_supported_stencil_format(cp_layer_renderer_capabilities_t _Nonnull layer_capabilities, size_t index) __attribute__((swift_private)) API_AVAILABLE(visionos(26.0), macos(26.0));
#endif
cp_render_quality_t cp_layer_renderer_capabilities_get_default_render_quality(cp_layer_renderer_capabilities_t _Nonnull layer_capabilities) __attribute__((swift_private)) API_AVAILABLE(visionos(26.0), macos(26.0));

#ifdef __cplusplus
}
#endif
