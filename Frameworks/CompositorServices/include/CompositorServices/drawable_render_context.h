#pragma once
#include <os/availability.h>

#ifdef __cplusplus
extern "C" {
#endif

struct cp_drawable_render_context;
typedef struct cp_drawable_render_context *cp_drawable_render_context_t API_AVAILABLE(visionos(26.0), macos(26.0));
#ifdef __OBJC__
void cp_drawable_render_context_draw_mask_on_stencil_attachment(cp_drawable_render_context_t _Nonnull render_context, id<MTLRenderCommandEncoder> _Nonnull command_encoder, uint8_t value) __attribute__((swift_name("cp_drawable_render_context_t.drawMaskOnStencilAttachment(self:commandEncoder:value:)"))) API_AVAILABLE(visionos(26.0), macos(26.0));
void cp_drawable_render_context_end_encoding(cp_drawable_render_context_t _Nonnull render_context, id<MTLRenderCommandEncoder> _Nonnull command_encoder) __attribute__((swift_name("cp_drawable_render_context_t.endEncoding(self:commandEncoder:)"))) API_AVAILABLE(visionos(26.0), macos(26.0));
void cp_drawable_render_context_mtl4_draw_mask_on_stencil_attachment(cp_drawable_render_context_t _Nonnull render_context, id<MTL4RenderCommandEncoder> _Nonnull command_encoder, uint8_t value) __attribute__((swift_name("cp_drawable_render_context_t.drawMaskOnStencilAttachment(self:commandEncoder:value:)"))) API_AVAILABLE(visionos(26.0), macos(26.0));
void cp_drawable_render_context_mtl4_end_encoding(cp_drawable_render_context_t _Nonnull render_context, id<MTL4RenderCommandEncoder> _Nonnull command_encoder) __attribute__((swift_name("cp_drawable_render_context_t.endEncoding(self:commandEncoder:)"))) API_AVAILABLE(visionos(26.0), macos(26.0));
#endif

#ifdef __cplusplus
}
#endif
