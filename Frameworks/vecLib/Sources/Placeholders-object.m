// Placeholder bodies for what vecLib declares and this repository has not written yet.
// Written by Scripts/scaffold-framework.py.
#import <vecLib/vecLib.h>
#include <stdio.h>
#include <stdlib.h>

__attribute__((noreturn, unused)) static void Stop(const char *name) {
    fprintf(stderr, "vecLib: %s is not implemented\n", name);
    abort();
}

void la_add_attributes(la_object_t _Nonnull object, la_attribute_t attributes) { Stop(__func__); }
void la_release(la_object_t _Nonnull object) { Stop(__func__); }
void la_remove_attributes(la_object_t _Nonnull object, la_attribute_t attributes) { Stop(__func__); }
la_object_t _Nonnull la_retain(la_object_t _Nonnull object) { Stop(__func__); }
la_status_t la_status(la_object_t _Nonnull object) { Stop(__func__); }
