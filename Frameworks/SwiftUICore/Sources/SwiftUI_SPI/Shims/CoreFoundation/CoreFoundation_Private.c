//
//  CoreFoundation_Private.c
//  SwiftUI_SPI

#include "CoreFoundation_Private.h"

bool _SwiftUICFMZEnabled(void) {
    #if SWIFTUI_TARGET_OS_OSX || SWIFTUI_TARGET_OS_MACCATALYST
    // dyld's platform for this process: 2 is iOS and 6 Mac Catalyst, as in
    // Mach-O's LC_BUILD_VERSION.
    extern uint32_t dyld_get_active_platform(void);
    uint32_t platform = dyld_get_active_platform();
    return platform == 6 || platform == 2;
    #else
    return false;
    #endif
}
