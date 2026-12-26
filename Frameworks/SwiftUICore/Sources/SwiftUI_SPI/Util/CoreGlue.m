//
//  CoreGlue.m
//  SwiftUI_SPI
//
//  Audited for 6.0.87
//  Status: Complete

#include "CoreGlue.h"
#include <dlfcn.h>
#include <TargetConditionals.h>

#if SWIFTUI_TARGET_OS_DARWIN

void abort_report_np(const char*, ...);

void* SwiftUILibrary();
void * getSwiftUIGlueClassSymbolLoc();
void * getSwiftUIGlue2ClassSymbolLoc();

id _initializeCoreGlue() {
    void *location = getSwiftUIGlueClassSymbolLoc();
    Class (*classFunc)(void) = (Class (*)(void))location;
    Class glueClass = classFunc();
    return [[glueClass alloc] init];
}

id _initializeCoreGlue2() {
    void *location = getSwiftUIGlue2ClassSymbolLoc();
    Class (*classFunc)(void) = (Class (*)(void))location;
    Class glue2Class = classFunc();
    return [[glue2Class alloc] init];
}

void *getSwiftUIGlueClassSymbolLoc() {
    static void *ptr;
    if (ptr == NULL) {
        @try {
            ptr = dlsym(SwiftUILibrary(), "SwiftUIGlueClass");
        } @finally {
        }
    }
    if (ptr == NULL) {
        const char *error = dlerror();
        abort_report_np("%s", error);
    }
    return ptr;
}

void *getSwiftUIGlue2ClassSymbolLoc() {
    static void *ptr;
    if (ptr == NULL) {
        @try {
            ptr = dlsym(SwiftUILibrary(), "SwiftUIGlue2Class");
        } @finally {
        }
    }
    if (ptr == NULL) {
        const char *error = dlerror();
        abort_report_np("%s", error);
    }
    return ptr;
}


// SwiftUI is over this library, which does not link it. It is loaded, by its
// install name, when something here first needs what only SwiftUI has: the
// environment's defaults, say.
//
// QUIRK: The system's SwiftUICore does so too on Mac Catalyst: a program
// linked to it alone has no SwiftUI or UIKit loaded until it makes an
// EnvironmentValues (observed on Mac Catalyst 27.0; pinned by
// Tests/CoreClient.swift). On macOS 27.0 the system's makes one without
// SwiftUI, and this one does not yet.
void* SwiftUILibrary() {
#if TARGET_OS_MACCATALYST
    const char *path = "/System/iOSSupport/System/Library/Frameworks/SwiftUI.framework/Versions/A/SwiftUI";
#elif TARGET_OS_OSX
    const char *path = "/System/Library/Frameworks/SwiftUI.framework/Versions/A/SwiftUI";
#else
    const char *path = "/System/Library/Frameworks/SwiftUI.framework/SwiftUI";
#endif
    void *library = dlopen(path, RTLD_LAZY);
    if (library == NULL) {
        abort_report_np("%s", dlerror());
    }
    return library;
}

#endif
