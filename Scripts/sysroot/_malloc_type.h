/*
 * <malloc/_malloc_type.h> for a sysroot whose malloc headers lack typed
 * allocation (Scripts/darwin-sysroot.sh installs it there and names it in
 * the Darwin module). It declares the allocation functions that take a
 * type identifier, which swift-foundation's Data storage calls, and the
 * descriptor that composes such an identifier, with the names, types and
 * layout of the macOS SDK's declarations. On macOS they are exported by
 * /usr/lib/system/libsystem_malloc.dylib, which libSystem re-exports;
 * PureDarwin's libsystem_malloc exports them too.
 */
#ifndef _MALLOC_TYPE_SYSROOT_H
#define _MALLOC_TYPE_SYSROOT_H

#include <stdbool.h>
#include <stddef.h>
#include <stdint.h>

#ifdef __cplusplus
extern "C" {
#endif

/* An opaque 64-bit value that describes the type being allocated. */
typedef unsigned long long malloc_type_id_t;

/* How an allocation's size was given at its call site. */
typedef enum {
    MALLOC_TYPE_CALLSITE_FLAGS_V0_NONE = 0,
    MALLOC_TYPE_CALLSITE_FLAGS_V0_FIXED_SIZE = 1 << 0,
    MALLOC_TYPE_CALLSITE_FLAGS_V0_ARRAY = 1 << 1,
} malloc_type_callsite_flags_v0_t;

/* The language the allocated type comes from. */
typedef enum {
    MALLOC_TYPE_KIND_V0_OTHER = 0,
    MALLOC_TYPE_KIND_V0_OBJC = 1,
    MALLOC_TYPE_KIND_V0_SWIFT = 2,
    MALLOC_TYPE_KIND_V0_CXX = 3
} malloc_type_kind_v0_t;

/* What kinds of pointers and data the allocated memory holds. */
typedef struct {
    bool contains_data_pointer : 1;
    bool contains_struct_pointer : 1;
    bool contains_immutable_pointer : 1;
    bool contains_anonymous_pointer : 1;
    bool is_reference_counted : 1;
    uint16_t reserved_0 : 3;
    bool contains_generic_data : 1;
    uint16_t reserved_1 : 7;
} malloc_type_layout_semantics_v0_t;

/* The descriptor's fields other than its hash. */
typedef struct {
    uint32_t version : 4;
    uint32_t reserved_0 : 2;
    malloc_type_callsite_flags_v0_t callsite_flags : 4;
    malloc_type_kind_v0_t type_kind : 2;
    uint32_t reserved_1 : 4;
    malloc_type_layout_semantics_v0_t layout_semantics;
} malloc_type_summary_v0_t;

/* A type identifier, seen either whole or as its hash and summary. */
typedef union {
    struct {
        uint32_t hash;
        malloc_type_summary_v0_t summary;
    };
    malloc_type_id_t type_id;
} malloc_type_descriptor_v0_t;

/* The allocation functions of <stdlib.h>, each with a type identifier. */
void *malloc_type_malloc(size_t size, malloc_type_id_t type_id)
    __attribute__((warn_unused_result, alloc_size(1)));
void *malloc_type_calloc(size_t count, size_t size, malloc_type_id_t type_id)
    __attribute__((warn_unused_result, alloc_size(1, 2)));
void malloc_type_free(void *ptr, malloc_type_id_t type_id);
void *malloc_type_realloc(void *ptr, size_t size, malloc_type_id_t type_id)
    __attribute__((warn_unused_result, alloc_size(2)));
void *malloc_type_valloc(size_t size, malloc_type_id_t type_id)
    __attribute__((warn_unused_result, alloc_size(1)));
void *malloc_type_aligned_alloc(size_t alignment, size_t size, malloc_type_id_t type_id)
    __attribute__((warn_unused_result, alloc_align(1), alloc_size(2)));
int malloc_type_posix_memalign(void **memptr, size_t alignment, size_t size, malloc_type_id_t type_id);

#ifdef __cplusplus
}
#endif

#endif
