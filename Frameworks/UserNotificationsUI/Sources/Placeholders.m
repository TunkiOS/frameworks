// Placeholder bodies for what UserNotificationsUI declares and this repository has not written yet.
// Written by Scripts/scaffold-framework.py.
#import <UserNotificationsUI/UserNotificationsUI.h>

// The frameworks the headers build on.
__asm__(".linker_option \"-framework\", \"AppKit\"");
__asm__(".linker_option \"-framework\", \"Foundation\"");

#include <stdio.h>
#include <stdlib.h>

__attribute__((noreturn, unused)) static void Stop(const char *name) {
    fprintf(stderr, "UserNotificationsUI: %s is not implemented\n", name);
    abort();
}
