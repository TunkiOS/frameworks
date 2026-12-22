#pragma once
#include <os/availability.h>

#ifdef __cplusplus
extern "C" {
#endif

#ifdef __OBJC__

enum __attribute__((enum_extensibility(open))) cp_layer_renderer_state : uint32_t;
typedef enum cp_layer_renderer_state cp_layer_renderer_state;

enum __attribute__((swift_name("CP_OBJECT_cp_layer_renderer.State"))) API_AVAILABLE(visionos(1.0), macos(26.0)) cp_layer_renderer_state : uint32_t {
    cp_layer_renderer_state_paused = 1,
    cp_layer_renderer_state_running,
    cp_layer_renderer_state_invalidated
};
#else
typedef uint32_t cp_layer_renderer_state;

enum __attribute__((swift_name("CP_OBJECT_cp_layer_renderer.State"))) API_AVAILABLE(visionos(1.0), macos(26.0)) {
    cp_layer_renderer_state_paused = 1,
    cp_layer_renderer_state_running,
    cp_layer_renderer_state_invalidated
};
#endif
#ifdef __OBJC__

__attribute__((visibility("default"))) __attribute__((swift_name("LayerRenderer"))) API_AVAILABLE(visionos(1.0), macos(26.0)) __attribute__((objc_subclassing_restricted))
@interface CP_OBJECT_cp_layer_renderer : NSObject
- (nonnull instancetype)init __attribute__((unavailable));
+ (nonnull instancetype)new __attribute__((unavailable));
@end

typedef CP_OBJECT_cp_layer_renderer *cp_layer_renderer_t __attribute__((swift_private)) API_AVAILABLE(visionos(1.0), macos(26.0));
#else
struct cp_layer_renderer_s;
typedef struct cp_layer_renderer_s *cp_layer_renderer_t API_AVAILABLE(visionos(1.0), macos(26.0));
#endif
cp_layer_renderer_configuration_t _Nonnull cp_layer_renderer_get_configuration(cp_layer_renderer_t _Nonnull layer_renderer) __attribute__((swift_private)) API_AVAILABLE(visionos(1.0), macos(26.0));
cp_layer_renderer_properties_t _Nonnull cp_layer_renderer_get_properties(cp_layer_renderer_t _Nonnull layer_renderer) __attribute__((swift_private)) API_AVAILABLE(visionos(1.0), macos(26.0));
#ifdef __OBJC__
id<MTLDevice> _Nonnull cp_layer_renderer_get_device(cp_layer_renderer_t _Nonnull layer_renderer) __attribute__((swift_name("getter:CP_OBJECT_cp_layer_renderer.device(self:)"))) API_AVAILABLE(visionos(1.0), macos(26.0));
id<MTL4CommandQueue> _Nonnull cp_layer_renderer_get_mtl4_command_queue(cp_layer_renderer_t _Nonnull layer_renderer) __attribute__((swift_name("getter:CP_OBJECT_cp_layer_renderer.commandQueue(self:)"))) API_AVAILABLE(visionos(26.0), macos(26.0));
#else
enum cp_layer_renderer_state;
#endif
enum cp_layer_renderer_state cp_layer_renderer_get_state(cp_layer_renderer_t _Nonnull layer_renderer) __attribute__((swift_name("getter:CP_OBJECT_cp_layer_renderer.state(self:)"))) API_AVAILABLE(visionos(1.0), macos(26.0));
void cp_layer_renderer_wait_until_running(cp_layer_renderer_t _Nonnull layer_renderer) __attribute__((swift_name("CP_OBJECT_cp_layer_renderer.waitUntilRunning(self:)"))) API_AVAILABLE(visionos(1.0), macos(26.0));
cp_frame_t _Nullable cp_layer_renderer_query_next_frame(cp_layer_renderer_t _Nonnull layer_renderer) __attribute__((swift_private)) API_AVAILABLE(visionos(1.0), macos(26.0));
int cp_layer_renderer_get_minimum_frame_repeat_count(cp_layer_renderer_t _Nonnull layer_renderer) __attribute__((swift_name("getter:CP_OBJECT_cp_layer_renderer.minimumFrameRepeatCount(self:)"))) API_AVAILABLE(visionos(1.0), macos(26.0));
void cp_layer_renderer_set_minimum_frame_repeat_count(cp_layer_renderer_t _Nonnull layer_renderer, int frame_repeat_count) __attribute__((swift_name("setter:CP_OBJECT_cp_layer_renderer.minimumFrameRepeatCount(self:frame_repeat_count:)"))) API_AVAILABLE(visionos(1.0), macos(26.0));
cp_render_quality_t cp_layer_renderer_get_render_quality(cp_layer_renderer_t _Nonnull layer_renderer) __attribute__((swift_name("getter:CP_OBJECT_cp_layer_renderer.renderQuality(self:)"))) API_AVAILABLE(visionos(26.0), macos(26.0));
void cp_layer_renderer_set_render_quality(cp_layer_renderer_t _Nonnull layer_renderer, cp_render_quality_t render_quality) __attribute__((swift_name("setter:CP_OBJECT_cp_layer_renderer.renderQuality(self:renderQuality:)"))) API_AVAILABLE(visionos(26.0), macos(26.0));

#ifdef __cplusplus
}
#endif
