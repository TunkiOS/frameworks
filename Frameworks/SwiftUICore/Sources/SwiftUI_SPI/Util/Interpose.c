//
//  Interpose.c
//  SwiftUI_SPI

#include "SwiftUIBase.h"

#if SWIFTUI_TARGET_OS_DARWIN

#include <stdbool.h>
#include <stdint.h>

// MARK: - kdebug_is_enabled

extern bool kdebug_is_enabled(uint32_t debugid);

static bool my_kdebug_is_enabled(uint32_t debugid) {
    return true;
}


// MARK: - Interpose Registration

typedef struct interpose_s {
    const void *replacement;
    const void *original;
} interpose_t;

__attribute__((used)) static const interpose_t interposers[]
    __attribute__((section("__DATA, __interpose"))) = {
    // Interpose kdebug_is_enabled to always return true to perform Signpost testing with Instruments
    { (const void *)my_kdebug_is_enabled, (const void *)kdebug_is_enabled },
};

#endif /* SWIFTUI_TARGET_OS_DARWIN */
