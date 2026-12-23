//
//  assert.cpp
//  RenderBox

#include "assert.hpp"
#include "log.hpp"

static char* error_message = nullptr;

namespace ORB {
void precondition_failure(const char *format, ...) {
    char* s = nullptr;
    va_list va;
    va_start(va, format);
    vasprintf(&s, format, va);
    va_end(va);
    if (s != nullptr) {
        #if RB_TARGET_OS_DARWIN
        os_log_error(error_log(), "precondition failure: %s", s);
        #endif /* RB_TARGET_OS_DARWIN */
        if (error_message == nullptr) {
            asprintf(&error_message, "RenderBox precondition failure: %s.\n", s);
        }
        free(s);
    }
    abort();
}

void non_fatal_precondition_failure(const char *format, ...) {
    char* s = nullptr;
    va_list va;
    va_start(va, format);
    vasprintf(&s, format, va);
    va_end(va);
    if (s != nullptr) {
        #if RB_TARGET_OS_DARWIN
        os_log_fault(error_log(), "precondition failure: %s", s);
        #endif /* RB_TARGET_OS_DARWIN */
        free(s);
    }
    return;
}
} /* ORB */
