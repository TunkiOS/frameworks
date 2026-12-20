#include "TKPMetal.h"
#include <stdlib.h>
#include <string.h>
#include <assert.h>

static unsigned opens, commits, ends, live;
static void *allocate(size_t size) { ++live; return calloc(1, size); }
static void drop(void *ptr) { assert(ptr && live); --live; free(ptr); }
static const char *name(void *device) { return "Fixture"; }
static void properties(void *device, TKPMetal_device_properties *p) { p->max_buffer_length = 32; }
static void *buffer(void *device, const void *src, uint64_t length, uint64_t options, char **error) {
    assert(length == 32);
    void *p = allocate(length);
    if (src) memcpy(p, src, length);
    return p;
}
static void *contents(void *p) { return p; }
static uint64_t length(void *p) { return 32; }
static void *make(void *parent, char **error) { return allocate(1); }
static bool fill(void *e, void *b, uint64_t off, uint64_t n, uint8_t v, char **error) {
    memset((char *)b + off, v, n);
    return true;
}
static bool end(void *e, char **error) { ++ends; drop(e); return true; }
static bool commit(void *c, char **error) {
    if (++commits == 2) { *error = strdup("submission failed"); return false; }
    return true;
}
static bool wait_done(void *c, char **error) { return true; }
static uint32_t status(void *c) { return 4; }
static void *texture(void *d, const TKPMetal_texture_descriptor *desc, char **error) {
    if (desc->pixel_format != 81 || desc->width != 16 || desc->height != 16) return NULL;
    return allocate(16 * 16 * 4);
}
static void *render(void *c, const TKPMetal_render_pass_descriptor *pass, char **error) {
    assert(pass->color_attachments[0].texture && pass->color_attachments[0].load_action == 2);
    assert(pass->color_attachments[0].clear[2] == 0.5);
    return allocate(1);
}
static bool draw(void *encoder, uint64_t type, uint32_t start, uint32_t count,
                 uint32_t instances, uint32_t first, char **error) {
    assert(type == 3 && start == 0 && count == 6 && instances == 1 && first == 0);
    return true;
}
static const TKPMetalOperations ops = {
    .device_new_texture = texture, .texture_release = drop,
    .command_buffer_render_command_encoder = render, .render_encoder_release = drop,
    .render_encoder_draw_primitives = draw, .render_encoder_end = end,
    .device_name = name, .device_properties_get = properties, .device_release = drop,
    .string_free = (void (*)(char *))free, .device_new_buffer = buffer,
    .buffer_release = drop, .buffer_length = length, .buffer_contents = contents,
    .device_new_command_queue = make, .command_queue_release = drop,
    .command_queue_command_buffer = make, .command_buffer_release = drop,
    .command_buffer_blit_command_encoder = make, .blit_encoder_release = drop,
    .blit_encoder_fill_buffer = fill, .blit_encoder_end = end,
    .command_buffer_commit = commit, .command_buffer_wait_until_completed = wait_done,
    .command_buffer_status = status,
};
static TKPStatus openDevice(size_t index, TKPMetalDevice *device) {
    if (index) return kTKPStatusUnavailable;
    ++opens;
    *device = (TKPMetalDevice){kTKPMetalNative, &ops, allocate(1)};
    return kTKPStatusSuccess;
}
static const void *extension(const char *key, uint32_t version) {
    static const TKPMetalInterface metal = {sizeof metal, 1, openDevice};
    return !strcmp(key, kTKPMetalExtension) && version == 1 ? &metal : NULL;
}
const TKPInterface *TKPGetInterface(uint32_t version) {
    static const TKPInterface platform = {.extension = extension};
    return &platform;
}
void verify(void) { assert(opens == 1 && commits == 3 && ends == 2 && live == 0); }
