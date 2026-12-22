#pragma once
#include <os/availability.h>

#ifdef __cplusplus
extern "C" {
#endif

struct cp_texture_topology;
typedef struct cp_texture_topology *cp_texture_topology_t API_AVAILABLE(visionos(1.0), macos(26.0));
uint64_t cp_texture_topology_get_array_length(cp_texture_topology_t _Nonnull texture_topology) __attribute__((swift_name("getter:cp_texture_topology_t.arrayLength(self:)"))) API_AVAILABLE(visionos(1.0), macos(26.0));
#ifdef __OBJC__
MTLTextureType cp_texture_topology_get_texture_type(cp_texture_topology_t _Nonnull texture_topology) __attribute__((swift_name("getter:cp_texture_topology_t.textureType(self:)"))) API_AVAILABLE(visionos(1.0), macos(26.0));

__attribute__((visibility("default"))) __attribute__((swift_private)) API_AVAILABLE(visionos(1.0), macos(26.0)) __attribute__((objc_subclassing_restricted))
@interface CP_OBJECT_cp_layer_renderer_properties : NSObject
- (nonnull instancetype)init __attribute__((unavailable));
+ (nonnull instancetype)new __attribute__((unavailable));
@end

typedef CP_OBJECT_cp_layer_renderer_properties *cp_layer_renderer_properties_t __attribute__((swift_private)) API_AVAILABLE(visionos(1.0), macos(26.0));
#else
struct cp_layer_renderer_properties_s;
typedef struct cp_layer_renderer_properties_s *cp_layer_renderer_properties_t API_AVAILABLE(visionos(1.0), macos(26.0));
#endif
cp_layer_renderer_properties_t _Nullable cp_layer_renderer_properties_create_using_configuration(cp_layer_renderer_configuration_t _Nonnull configuration, CFErrorRef _Nullable * _Nullable error) __attribute__((swift_private)) API_AVAILABLE(visionos(1.0), macos(26.0));
size_t cp_layer_renderer_properties_get_texture_topology_count(cp_layer_renderer_properties_t _Nonnull layer_properties) __attribute__((swift_private)) API_AVAILABLE(visionos(1.0), macos(26.0));
cp_texture_topology_t _Nonnull cp_layer_renderer_properties_get_texture_topology(cp_layer_renderer_properties_t _Nonnull layer_properties, size_t index) __attribute__((swift_private)) API_AVAILABLE(visionos(1.0), macos(26.0));
size_t cp_layer_renderer_properties_get_view_count(cp_layer_renderer_properties_t _Nonnull layer_properties) __attribute__((swift_private)) API_AVAILABLE(visionos(1.0), macos(26.0));
cp_tracking_area_render_value cp_layer_renderer_properties_get_tracking_areas_max_value(cp_layer_renderer_properties_t _Nonnull properties) __attribute__((swift_private)) API_AVAILABLE(visionos(26.0), macos(26.0));

#ifdef __cplusplus
}
#endif
