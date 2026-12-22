#pragma once
#include <os/availability.h>

#ifdef __cplusplus
extern "C" {
#endif

struct cp_view_texture_map;
typedef struct cp_view_texture_map *cp_view_texture_map_t API_AVAILABLE(visionos(1.0), macos(26.0));
size_t cp_view_texture_map_get_texture_index(cp_view_texture_map_t _Nonnull view_texture_map) __attribute__((swift_name("getter:cp_view_texture_map_t.textureIndex(self:)"))) API_AVAILABLE(visionos(1.0), macos(26.0));
size_t cp_view_texture_map_get_slice_index(cp_view_texture_map_t _Nonnull view_texture_map) __attribute__((swift_name("getter:cp_view_texture_map_t.sliceIndex(self:)"))) API_AVAILABLE(visionos(1.0), macos(26.0));
#ifdef __OBJC__
MTLViewport cp_view_texture_map_get_viewport(cp_view_texture_map_t _Nonnull view_texture_map) __attribute__((swift_name("getter:cp_view_texture_map_t.viewport(self:)"))) API_AVAILABLE(visionos(1.0), macos(26.0));
#endif
struct cp_view;
typedef struct cp_view *cp_view_t API_AVAILABLE(visionos(1.0), macos(26.0));
cp_view_texture_map_t _Nonnull cp_view_get_view_texture_map(cp_view_t _Nonnull view) __attribute__((swift_name("getter:cp_view_t.textureMap(self:)"))) API_AVAILABLE(visionos(1.0), macos(26.0));
simd_float4x4 cp_view_get_transform(cp_view_t _Nonnull view) __attribute__((swift_name("getter:cp_view_t.transform(self:)"))) API_AVAILABLE(visionos(1.0), macos(26.0));
simd_float4 cp_view_get_tangents(cp_view_t _Nonnull view) API_DEPRECATED("No longer supported.", visionos(1.0, 2.0)) API_UNAVAILABLE(macos, ios) __attribute__((swift_name("getter:cp_view_t.tangents(self:)")));

#ifdef __cplusplus
}
#endif
