/* The allocator's zones, sizes and statistics: malloc_size(3),
 * malloc_good_size(3), malloc_zone_malloc(3). malloc itself is in
 * <stdlib.h>. */
#ifndef _SYSROOT_MALLOC_MALLOC_H
#define _SYSROOT_MALLOC_MALLOC_H

#include <_darwin/types.h>
#include <stdbool.h>
#include <stdint.h>
#include <stdlib.h>

typedef uintptr_t vm_size_t;

/* A zone, whose own functions and state are not declared here. */
typedef struct _malloc_zone_t malloc_zone_t;

typedef struct malloc_statistics_t {
    unsigned blocks_in_use;
    size_t size_in_use;
    size_t max_size_in_use; /* the most there has been */
    size_t size_allocated;  /* taken from the system */
} malloc_statistics_t;

/* The type a block is for, as malloc_type_malloc and the others of
 * <stdlib.h> take it: a hash of the type and what the type has in it, in
 * one number. A program that has only bytes to store says so with
 * contains_generic_data and leaves the hash zero. */
typedef enum {
    MALLOC_TYPE_CALLSITE_FLAGS_V0_NONE = 0,
    MALLOC_TYPE_CALLSITE_FLAGS_V0_FIXED_SIZE = 1,
    MALLOC_TYPE_CALLSITE_FLAGS_V0_ARRAY = 2
} malloc_type_callsite_flags_v0_t;

typedef enum {
    MALLOC_TYPE_KIND_V0_OTHER = 0,
    MALLOC_TYPE_KIND_V0_OBJC = 1,
    MALLOC_TYPE_KIND_V0_SWIFT = 2,
    MALLOC_TYPE_KIND_V0_CXX = 3
} malloc_type_kind_v0_t;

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

typedef struct {
    uint32_t version : 4;
    uint32_t reserved_0 : 2;
    malloc_type_callsite_flags_v0_t callsite_flags : 4;
    malloc_type_kind_v0_t type_kind : 2;
    uint32_t reserved_1 : 4;
    malloc_type_layout_semantics_v0_t layout_semantics;
} malloc_type_summary_v0_t;

typedef union {
    struct {
        uint32_t hash;
        malloc_type_summary_v0_t summary;
    };
    malloc_type_id_t type_id;
} malloc_type_descriptor_v0_t;

__BEGIN_DECLS

/* The size of a block, and the size a request would be rounded up to. */
size_t malloc_size(const void *block);
size_t malloc_good_size(size_t size);

/* Zones. */
malloc_zone_t *malloc_default_zone(void);
malloc_zone_t *malloc_create_zone(vm_size_t size, unsigned flags);
void malloc_destroy_zone(malloc_zone_t *zone);
malloc_zone_t *malloc_zone_from_ptr(const void *block);
void malloc_set_zone_name(malloc_zone_t *zone, const char *name);
const char *malloc_get_zone_name(malloc_zone_t *zone);
/* A null zone stands for them all. */
void malloc_zone_statistics(malloc_zone_t *zone, malloc_statistics_t *result);

/* malloc, calloc and the others, in a zone. */
void *malloc_zone_malloc(malloc_zone_t *zone, size_t size) __result_use_check;
void *malloc_zone_calloc(malloc_zone_t *zone, size_t count, size_t size) __result_use_check;
void *malloc_zone_valloc(malloc_zone_t *zone, size_t size) __result_use_check;
void *malloc_zone_memalign(malloc_zone_t *zone, size_t alignment, size_t size) __result_use_check;
void *malloc_zone_realloc(malloc_zone_t *zone, void *block, size_t size) __result_use_check;
void malloc_zone_free(malloc_zone_t *zone, void *block);

__END_DECLS

#endif
