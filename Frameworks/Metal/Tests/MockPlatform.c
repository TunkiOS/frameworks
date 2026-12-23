/*
 * A platform library for the tests: a device whose buffers and textures are plain memory. It copies and fills when it is told
 * to, clears the first colour attachment of a pass, and writes down everything else that an encoder is given. The work of a
 * command buffer counts as done a moment after it is committed, on another thread.
 */
#include <pthread.h>
#include <stdatomic.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <unistd.h>
#include "TKP.h"
#include "TKPMetal.h"

static _Atomic int live;
static char notes[8192];
static _Atomic bool failsCommit;

/* The objects that were made and not released. */
int mockLiveObjects(void) { return live; }
void mockFailNextCommit(void) { failsCommit = true; }
/* What was written down since the last time. */
const char *mockNotes(void) {
    static char given[sizeof notes];
    strcpy(given, notes);
    notes[0] = 0;
    return given;
}
#define NOTE(...) do { size_t used = strlen(notes); snprintf(notes + used, sizeof notes - used, __VA_ARGS__); } while (0)

typedef struct {
    char kind;
    TKPMetal_texture_descriptor texture;
    uint64_t length, options, offset;
    uint8_t *bytes;
    char name[32];
    uint32_t type, status;
    struct { TKPMetal_handler function; void *context; } handlers[2];
} Object;

static Object *make(char kind) {
    Object *object = calloc(1, sizeof *object);
    object->kind = kind;
    live++;
    return object;
}
static void drop(void *handle) {
    Object *object = handle;
    if (!object || !object->kind) abort();
    object->kind = 0;
    if (object->bytes) free(object->bytes);
    free(object);
    live--;
}
static void *failure(char **error, const char *text) {
    *error = strdup(text);
    return NULL;
}
static void stringFree(char *string) { free(string); }

#pragma mark Device

static const char *deviceName(void *device) { return "Mock"; }
static void properties(void *device, TKPMetal_device_properties *values) {
    *values = (TKPMetal_device_properties){
        .registry_id = 77, .max_buffer_length = 1 << 20, .max_threads_per_threadgroup = {64, 32, 16}, .max_threadgroup_memory_length = 4096,
        .kind = 1, .has_unified_memory = true, .argument_buffers_support = 1, .read_write_texture_support = 2};
}
static bool supportsFamily(void *device, int64_t family) { return family == 2001; }
static int supportsSamples(void *device, uint64_t count) { return count == 1 || count == 4; }

static void *newBuffer(void *device, const void *bytes, uint64_t length, uint64_t options, char **error) {
    if (length > 1 << 20) return failure(error, "the buffer is too long");
    Object *buffer = make('b');
    buffer->length = length;
    buffer->options = options;
    buffer->bytes = calloc(1, length);
    if (bytes) memcpy(buffer->bytes, bytes, length);
    return buffer;
}
static uint64_t bufferLength(void *buffer) { return ((Object *)buffer)->length; }
static void *bufferContents(void *buffer) { return ((Object *)buffer)->bytes; }
static bool didModify(void *buffer, uint64_t location, uint64_t length, char **error) { NOTE("modified %llu+%llu;", location, length); return true; }
static uint64_t bufferAddress(void *buffer) { return 0x1000; }

/* Textures have four bytes for each texel and only their first level and slice. */
static void *newTexture(void *device, const TKPMetal_texture_descriptor *descriptor, char **error) {
    if (!descriptor->pixel_format) return failure(error, "there is no pixel format");
    Object *texture = make('t');
    texture->texture = *descriptor;
    texture->length = descriptor->width * descriptor->height * 4;
    texture->bytes = calloc(1, texture->length);
    return texture;
}
static void textureDescriptor(void *texture, TKPMetal_texture_descriptor *descriptor) { *descriptor = ((Object *)texture)->texture; }
static void rows(Object *texture, uint8_t *bytes, uint64_t bytesPerRow, TKPMetalOrigin origin, TKPMetalSize size, bool isRead) {
    for (uint64_t row = 0; row < size.height; row++) {
        uint8_t *own = texture->bytes + ((origin.y + row) * texture->texture.width + origin.x) * 4;
        if (isRead) memcpy(bytes + row * bytesPerRow, own, size.width * 4);
        else memcpy(own, bytes + row * bytesPerRow, size.width * 4);
    }
}
static bool replaceRegion(void *texture, TKPMetalRegion region, uint64_t level, uint64_t slice, const void *bytes, size_t length,
                          uint64_t bytesPerRow, uint64_t bytesPerImage, char **error) {
    NOTE("replace %zu;", length);
    rows(texture, (uint8_t *)bytes, bytesPerRow, region.origin, region.size, false);
    return true;
}
static bool getBytes(void *texture, void *bytes, size_t length, uint64_t bytesPerRow, uint64_t bytesPerImage, TKPMetalRegion region,
                     uint64_t level, uint64_t slice, char **error) {
    rows(texture, bytes, bytesPerRow, region.origin, region.size, true);
    return true;
}
static void *newView(void *texture, uint32_t format, uint32_t type, uint64_t level, uint64_t levels, uint64_t slice, uint64_t slices, char **error) {
    TKPMetal_texture_descriptor descriptor = ((Object *)texture)->texture;
    descriptor.pixel_format = format;
    descriptor.texture_type = type;
    descriptor.mipmap_level_count = levels;
    descriptor.array_length = slices;
    return newTexture(NULL, &descriptor, error);
}
static uint64_t resourceID(void *object) { return 0x2000; }

static void *newSampler(void *device, const TKPMetal_sampler_descriptor *descriptor, char **error) {
    NOTE("sampler %u %u %g;", descriptor->min_filter, descriptor->s_address_mode, descriptor->lod_max_clamp > 1000 ? -1.0 : descriptor->lod_max_clamp);
    return make('s');
}
static void *newDepthStencil(void *device, const TKPMetal_depth_stencil_descriptor *descriptor, char **error) {
    NOTE("depth %u %d %x;", descriptor->depth_compare_function, descriptor->depth_write_enabled, descriptor->back_face_stencil.write_mask);
    return make('d');
}

#pragma mark Libraries

/* A library is text: the names of its functions, each after a letter for its kind. */
static void *newLibrary(void *device, const void *bytes, size_t length, char **error) {
    if (length < 4 || memcmp(bytes, "MOCK", 4)) return failure(error, "this is not a library");
    Object *library = make('l');
    library->bytes = calloc(1, length + 1);
    memcpy(library->bytes, bytes, length);
    return library;
}
static size_t functionNames(void *library, char ***names) {
    size_t count = 0;
    *names = calloc(16, sizeof **names);
    char *copy = strdup((char *)((Object *)library)->bytes + 4), *rest = copy, *word;
    while ((word = strsep(&rest, " "))) if (*word) (*names)[count++] = strdup(word + 1);
    free(copy);
    return count;
}
static void stringsFree(char **strings, size_t count) {
    for (size_t index = 0; index < count; index++) free(strings[index]);
    free(strings);
}
static void *newFunction(void *library, const char *name, char **error) {
    const char *found = strstr((char *)((Object *)library)->bytes, name);
    if (!found) return failure(error, "no such function");
    Object *function = make('f');
    strlcpy(function->name, name, sizeof function->name);
    function->type = found[-1] == 'v' ? 1 : found[-1] == 'f' ? 2 : 3;
    return function;
}
static void *newFunctionWithConstants(void *library, const char *name, const TKPMetal_function_constant_value *values, size_t count, char **error) {
    for (size_t index = 0; index < count; index++) {
        NOTE("constant %s %u %u:", values[index].name ? values[index].name : "-", values[index].name ? 0 : values[index].index, values[index].data_type);
        for (size_t byte = 0; byte < values[index].length; byte++) NOTE("%02x", values[index].bytes[byte]);
        NOTE(";");
    }
    return newFunction(library, name, error);
}
static const char *functionName(void *function) { return ((Object *)function)->name; }
static uint32_t functionType(void *function) { return ((Object *)function)->type; }
static int64_t vertexAttributes(void *function, TKPMetal_attribute **list) {
    if (((Object *)function)->type != 1) return -1;
    *list = calloc(1, sizeof **list);
    **list = (TKPMetal_attribute){.name = strdup("position"), .attribute_index = 2, .attribute_type = 5, .active = true};
    return 1;
}
static void attributesFree(TKPMetal_attribute *list, size_t count) {
    for (size_t index = 0; index < count; index++) free(list[index].name);
    free(list);
}

static void *newComputePipeline(void *device, void *function, char **error) {
    return ((Object *)function)->type == 3 ? make('c') : failure(error, "the function is not a kernel");
}
static uint32_t maxThreads(void *pipeline) { return 512; }
static uint32_t executionWidth(void *pipeline) { return 32; }
static uint32_t staticMemory(void *pipeline) { return 48; }

static void *newRenderPipeline(void *device, const TKPMetal_render_pipeline_descriptor *descriptor, char **error) {
    if (!descriptor->fragment_function) return failure(error, "there is no fragment function");
    TKPMetal_color_attachment color = descriptor->color_attachments[0];
    NOTE("pipeline %u %d %u %x %u;", color.pixel_format, color.blending_enabled, color.source_rgb_blend_factor, color.write_mask, descriptor->raster_sample_count);
    if (descriptor->has_vertex_descriptor) {
        NOTE("vertex %u %u %u %u %u %u;", descriptor->attributes[1].format, descriptor->attributes[1].offset, descriptor->attributes[1].buffer_index,
             descriptor->layouts[3].stride, descriptor->layouts[3].step_function, descriptor->layouts[3].step_rate);
    }
    return make('p');
}

/* The first buffer is a struct of a matrix and an array of three structs that have a float. */
static bool renderReflection(void *pipeline, TKPMetal_reflection *tables, char **error) {
    tables->vertex = calloc(1, sizeof *tables->vertex);
    tables->vertex_count = 1;
    tables->vertex[0] = (TKPMetal_argument){
        .name = strdup("uniforms"), .binding_type = 0, .index = 4, .access = 0, .active = true, .is_argument = true,
        .buffer_alignment = 16, .buffer_data_size = 112, .buffer_data_type = 1, .buffer_struct = 0, .array_length = 1};
    tables->fragment = calloc(1, sizeof *tables->fragment);
    tables->fragment_count = 1;
    tables->fragment[0] = (TKPMetal_argument){
        .name = strdup("picture"), .binding_type = 2, .index = 1, .active = true, .is_argument = true, .buffer_struct = -1,
        .texture_type = 2, .texture_data_type = 3, .array_length = 1};
    tables->structs = calloc(2, sizeof *tables->structs);
    tables->struct_count = 2;
    tables->structs[0] = (TKPMetal_struct){0, 2};
    tables->structs[1] = (TKPMetal_struct){2, 1};
    tables->members = calloc(3, sizeof *tables->members);
    tables->member_count = 3;
    tables->members[0] = (TKPMetal_struct_member){strdup("matrix"), 0, 15, 0, -1, -1};
    tables->members[1] = (TKPMetal_struct_member){strdup("lights"), 64, 2, 0, -1, 0};
    tables->members[2] = (TKPMetal_struct_member){strdup("power"), 0, 3, 0, -1, -1};
    tables->arrays = calloc(1, sizeof *tables->arrays);
    tables->array_count = 1;
    tables->arrays[0] = (TKPMetal_array_type){1, 3, 16, 0, 1, -1};
    return true;
}
static bool computeReflection(void *pipeline, TKPMetal_reflection *tables, char **error) {
    *error = strdup("nothing is known of it");
    return false;
}
static void reflectionFree(TKPMetal_reflection *tables) {
    for (size_t index = 0; index < tables->vertex_count; index++) free(tables->vertex[index].name);
    for (size_t index = 0; index < tables->fragment_count; index++) free(tables->fragment[index].name);
    for (size_t index = 0; index < tables->member_count; index++) free(tables->members[index].name);
    free(tables->vertex);
    free(tables->fragment);
    free(tables->structs);
    free(tables->members);
    free(tables->arrays);
}

#pragma mark Commands

static void *newQueue(void *device, char **error) { return make('q'); }
static void *newCommandBuffer(void *queue, char **error) { return make('C'); }
static bool addHandler(Object *buffer, int which, TKPMetal_handler function, void *context) {
    buffer->handlers[which].function = function;
    buffer->handlers[which].context = context;
    return true;
}
static bool addScheduled(void *buffer, TKPMetal_handler function, void *context, char **error) { return addHandler(buffer, 0, function, context); }
static bool addCompleted(void *buffer, TKPMetal_handler function, void *context, char **error) { return addHandler(buffer, 1, function, context); }
static _Atomic uint32_t *statusOf(Object *buffer) { return (_Atomic uint32_t *)&buffer->status; }
static void *run(void *handle) {
    Object *buffer = handle;
    TKPMetal_handler scheduled = buffer->handlers[0].function, completed = buffer->handlers[1].function;
    void *contexts[2] = {buffer->handlers[0].context, buffer->handlers[1].context};
    usleep(20000);
    *statusOf(buffer) = 3;
    scheduled(contexts[0]);
    usleep(20000);
    *statusOf(buffer) = 4;
    completed(contexts[1]);
    return NULL;
}
static bool commit(void *handle, char **error) {
    Object *buffer = handle;
    if (failsCommit) {
        failsCommit = false;
        *error = strdup("the device was lost");
        return false;
    }
    *statusOf(buffer) = 2;
    pthread_t thread;
    pthread_create(&thread, NULL, run, buffer);
    pthread_detach(thread);
    return true;
}
static bool waitScheduled(void *buffer, char **error) {
    while (*statusOf(buffer) < 3) usleep(1000);
    return true;
}
static bool waitCompleted(void *buffer, char **error) {
    while (*statusOf(buffer) < 4) usleep(1000);
    return true;
}
static uint32_t commandStatus(void *buffer) { return *statusOf(buffer); }
static char *commandError(void *buffer) { return NULL; }

static void *newEncoder(void *buffer, char **error) { return make('e'); }
static bool end(void *encoder, char **error) {
    NOTE("end;");
    drop(encoder);
    return true;
}
static char kindOf(void *object) { return object ? ((Object *)object)->kind : '-'; }

static bool computeSetPipeline(void *encoder, void *pipeline, char **error) { NOTE("pipeline %c;", kindOf(pipeline)); return true; }
static bool setBuffer(void *encoder, void *buffer, uint64_t offset, uint32_t index, char **error) { NOTE("buffer %c %llu %u;", kindOf(buffer), offset, index); return true; }
static bool setBufferOffset(void *encoder, uint64_t offset, uint32_t index, char **error) { NOTE("offset %llu %u;", offset, index); return true; }
static bool setBytes(void *encoder, const void *bytes, size_t length, uint32_t index, char **error) { NOTE("bytes %zu %u;", length, index); return true; }
static bool setTexture(void *encoder, void *texture, uint32_t index, char **error) { NOTE("texture %c %u;", kindOf(texture), index); return true; }
static bool setSampler(void *encoder, void *sampler, uint32_t index, char **error) { NOTE("sampler %c %u;", kindOf(sampler), index); return true; }
static bool setMemory(void *encoder, uint32_t length, uint32_t index, char **error) { NOTE("memory %u %u;", length, index); return true; }
static bool barrier(void *encoder, uint64_t scope, char **error) { NOTE("barrier %llu;", scope); return true; }
static bool dispatch(void *encoder, TKPMetalSize count, TKPMetalSize size, char **error) {
    NOTE("dispatch %llu %llu %llu of %llu %llu %llu;", count.width, count.height, count.depth, size.width, size.height, size.depth);
    return true;
}

static void *renderEncoder(void *buffer, const TKPMetal_render_pass_descriptor *pass, char **error) {
    TKPMetal_pass_attachment color = pass->color_attachments[0];
    if (!color.texture) return failure(error, "there is nothing to draw into");
    Object *texture = color.texture;
    if (color.load_action == 2) {
        for (uint64_t index = 0; index < texture->length; index++) texture->bytes[index] = color.clear[index % 4] * 255;
    }
    NOTE("pass %llu %llu %g;", color.load_action, color.store_action, pass->depth_attachment.clear[0]);
    return make('e');
}
static bool viewport(void *encoder, TKPMetalViewport view, char **error) { NOTE("viewport %g %g;", view.width, view.zfar); return true; }
static bool scissor(void *encoder, uint64_t x, uint64_t y, uint64_t width, uint64_t height, char **error) { NOTE("scissor %llu %llu %llu %llu;", x, y, width, height); return true; }
static bool cullMode(void *encoder, uint32_t mode, char **error) { NOTE("cull %u;", mode); return true; }
static bool stencilReference(void *encoder, uint32_t front, uint32_t back, char **error) { NOTE("stencil %u %u;", front, back); return true; }
static bool draw(void *encoder, uint64_t type, uint32_t start, uint32_t count, uint32_t instances, uint32_t base, char **error) {
    NOTE("draw %llu %u %u %u %u;", type, start, count, instances, base);
    return true;
}
static bool drawIndexed(void *encoder, uint64_t type, uint32_t count, uint32_t indexType, void *indices, uint64_t offset, uint32_t instances,
                        int32_t baseVertex, uint32_t baseInstance, char **error) {
    if (!indices) return failure(error, "there are no indices");
    NOTE("indexed %llu %u %u %llu %u %d %u;", type, count, indexType, offset, instances, baseVertex, baseInstance);
    return true;
}

static bool copyBuffer(void *encoder, void *source, uint64_t from, void *destination, uint64_t to, uint64_t size, char **error) {
    memmove(((Object *)destination)->bytes + to, ((Object *)source)->bytes + from, size);
    return true;
}
static bool fillBuffer(void *encoder, void *buffer, uint64_t location, uint64_t length, uint8_t value, char **error) {
    memset(((Object *)buffer)->bytes + location, value, length);
    return true;
}
static bool copyToTexture(void *encoder, void *source, uint64_t offset, uint64_t bytesPerRow, uint64_t bytesPerImage, TKPMetalSize size,
                          void *texture, uint64_t slice, uint64_t level, TKPMetalOrigin origin, uint64_t options, char **error) {
    rows(texture, ((Object *)source)->bytes + offset, bytesPerRow, origin, size, false);
    return true;
}
static bool copyFromTexture(void *encoder, void *texture, uint64_t slice, uint64_t level, TKPMetalOrigin origin, TKPMetalSize size, void *buffer,
                            uint64_t offset, uint64_t bytesPerRow, uint64_t bytesPerImage, uint64_t options, char **error) {
    rows(texture, ((Object *)buffer)->bytes + offset, bytesPerRow, origin, size, true);
    return true;
}
static bool copyTexture(void *encoder, void *source, uint64_t slice, uint64_t level, TKPMetalOrigin origin, TKPMetalSize size, void *destination,
                        uint64_t toSlice, uint64_t toLevel, TKPMetalOrigin to, char **error) {
    NOTE("copy %llu.%llu to %llu.%llu %llux%llu;", slice, level, toSlice, toLevel, size.width, size.height);
    return true;
}
static bool synchronize(void *encoder, void *buffer, void *texture, char **error) { NOTE("synchronize %c %c;", kindOf(buffer), kindOf(texture)); return true; }

static const TKPMetalOperations operations = {
    .string_free = stringFree, .device_release = drop, .device_name = deviceName, .device_properties_get = properties,
    .device_supports_family = supportsFamily, .device_supports_texture_sample_count = supportsSamples,
    .device_new_buffer = newBuffer, .buffer_release = drop, .buffer_length = bufferLength, .buffer_contents = bufferContents,
    .buffer_did_modify_range = didModify, .buffer_gpu_address = bufferAddress,
    .device_new_texture = newTexture, .texture_release = drop, .texture_descriptor_get = textureDescriptor,
    .texture_replace_region = replaceRegion, .texture_get_bytes = getBytes, .texture_new_view = newView, .texture_gpu_resource_id = resourceID,
    .device_new_sampler_state = newSampler, .sampler_state_release = drop,
    .device_new_depth_stencil_state = newDepthStencil, .depth_stencil_state_release = drop,
    .device_new_library_with_data = newLibrary, .library_release = drop, .library_function_names = functionNames, .strings_free = stringsFree,
    .library_new_function_with_name = newFunction, .library_new_function_with_constant_values = newFunctionWithConstants,
    .function_release = drop, .function_name = functionName, .function_type = functionType,
    .function_vertex_attributes = vertexAttributes, .attributes_free = attributesFree,
    .device_new_compute_pipeline_state_with_function = newComputePipeline, .compute_pipeline_release = drop,
    .compute_pipeline_max_total_threads_per_threadgroup = maxThreads, .compute_pipeline_thread_execution_width = executionWidth,
    .compute_pipeline_static_threadgroup_memory_length = staticMemory, .compute_pipeline_reflection = computeReflection,
    .device_new_render_pipeline_state = newRenderPipeline, .render_pipeline_release = drop, .render_pipeline_reflection = renderReflection,
    .reflection_free = reflectionFree,
    .device_new_command_queue = newQueue, .command_queue_release = drop, .command_queue_command_buffer = newCommandBuffer, .command_buffer_release = drop,
    .command_buffer_commit = commit, .command_buffer_wait_until_scheduled = waitScheduled, .command_buffer_wait_until_completed = waitCompleted,
    .command_buffer_status = commandStatus, .command_buffer_error = commandError,
    .command_buffer_add_scheduled_handler = addScheduled, .command_buffer_add_completed_handler = addCompleted,
    .command_buffer_compute_command_encoder = newEncoder, .compute_encoder_release = drop, .compute_encoder_end = end,
    .compute_encoder_set_compute_pipeline_state = computeSetPipeline, .compute_encoder_set_buffer = setBuffer,
    .compute_encoder_set_buffer_offset = setBufferOffset, .compute_encoder_set_bytes = setBytes, .compute_encoder_set_texture = setTexture,
    .compute_encoder_set_sampler_state = setSampler, .compute_encoder_set_threadgroup_memory_length = setMemory,
    .compute_encoder_dispatch_threads = dispatch, .compute_encoder_dispatch_threadgroups = dispatch, .compute_encoder_memory_barrier = barrier,
    .command_buffer_render_command_encoder = renderEncoder, .render_encoder_release = drop, .render_encoder_end = end,
    .render_encoder_set_render_pipeline_state = computeSetPipeline,
    .render_encoder_set_vertex_buffer = setBuffer, .render_encoder_set_vertex_buffer_offset = setBufferOffset, .render_encoder_set_vertex_bytes = setBytes,
    .render_encoder_set_vertex_texture = setTexture, .render_encoder_set_fragment_texture = setTexture, .render_encoder_set_fragment_sampler_state = setSampler,
    .render_encoder_set_viewport = viewport, .render_encoder_set_scissor_rect = scissor, .render_encoder_set_cull_mode = cullMode,
    .render_encoder_set_stencil_reference_values = stencilReference,
    .render_encoder_draw_primitives = draw, .render_encoder_draw_indexed_primitives = drawIndexed,
    .command_buffer_blit_command_encoder = newEncoder, .blit_encoder_release = drop, .blit_encoder_end = end,
    .blit_encoder_copy_buffer_to_buffer = copyBuffer, .blit_encoder_fill_buffer = fillBuffer, .blit_encoder_copy_buffer_to_texture = copyToTexture,
    .blit_encoder_copy_texture_to_buffer = copyFromTexture, .blit_encoder_copy_texture_to_texture = copyTexture,
    .blit_encoder_synchronize_resource = synchronize,
};

static TKPStatus openDevice(size_t index, TKPMetalDevice *device) {
    if (index) return kTKPStatusUnavailable;
    *device = (TKPMetalDevice){kTKPMetalNative, &operations, make('D')};
    return kTKPStatusSuccess;
}
static const void *extension(const char *name, uint32_t version) {
    static const TKPMetalInterface metal = {sizeof metal, kTKPMetalVersion, openDevice};
    return strcmp(name, kTKPMetalExtension) == 0 ? &metal : NULL;
}
const TKPInterface *TKPGetInterface(uint32_t version) {
    static const TKPInterface table = {.size = sizeof table, .version = kTKPVersion, .name = "mock", .extension = extension};
    return &table;
}
