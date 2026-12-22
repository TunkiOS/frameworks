// Placeholder bodies for what vecLib declares and this repository has not written yet.
// Written by Scripts/scaffold-framework.py.
#import <vecLib/vecLib.h>
#include <stdio.h>
#include <stdlib.h>

__attribute__((noreturn, unused)) static void Stop(const char *name) {
    fprintf(stderr, "vecLib: %s is not implemented\n", name);
    abort();
}

la_count_t la_vector_length(la_object_t _Nonnull vector) { Stop(__func__); }
la_object_t _Nonnull la_vector_slice(la_object_t _Nonnull vector, la_index_t vector_first, la_index_t vector_stride, la_count_t slice_length) { Stop(__func__); }
la_status_t la_vector_to_double_buffer(double * _Nonnull buffer, la_index_t buffer_stride, la_object_t _Nonnull vector) { Stop(__func__); }
la_status_t la_vector_to_float_buffer(float * _Nonnull buffer, la_index_t buffer_stride, la_object_t _Nonnull vector) { Stop(__func__); }
