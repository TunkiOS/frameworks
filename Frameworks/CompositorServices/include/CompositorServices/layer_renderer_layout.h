#pragma once
#include <os/availability.h>

#ifdef __cplusplus
extern "C" {
#endif

#ifdef __OBJC__

enum __attribute__((enum_extensibility(open))) cp_layer_renderer_layout : uint32_t;
typedef enum cp_layer_renderer_layout cp_layer_renderer_layout;

enum __attribute__((swift_name("CP_OBJECT_cp_layer_renderer.Layout"))) API_AVAILABLE(visionos(1.0), macos(26.0)) cp_layer_renderer_layout : uint32_t {
    cp_layer_renderer_layout_dedicated = 0,
    cp_layer_renderer_layout_shared = 1,
    cp_layer_renderer_layout_layered = 2
};
#else
typedef uint32_t cp_layer_renderer_layout;

enum __attribute__((swift_name("CP_OBJECT_cp_layer_renderer.Layout"))) API_AVAILABLE(visionos(1.0), macos(26.0)) {
    cp_layer_renderer_layout_dedicated = 0,
    cp_layer_renderer_layout_shared = 1,
    cp_layer_renderer_layout_layered = 2
};
#endif

#ifdef __cplusplus
}
#endif
