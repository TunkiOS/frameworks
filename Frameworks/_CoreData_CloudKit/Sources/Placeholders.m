// Placeholder bodies for what _CoreData_CloudKit declares and this repository has not written yet.
// Written by Scripts/scaffold-framework.py.
#import <_CoreData_CloudKit/_CoreData_CloudKit.h>

// The frameworks the headers build on.
__asm__(".linker_option \"-framework\", \"CoreData\"");
__asm__(".linker_option \"-framework\", \"CoreFoundation\"");

#include <stdio.h>
#include <stdlib.h>

__attribute__((noreturn, unused)) static void Stop(const char *name) {
    fprintf(stderr, "_CoreData_CloudKit: %s is not implemented\n", name);
    abort();
}
