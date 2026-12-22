// Placeholder bodies for what LDAP declares and this repository has not written yet.
// Written by Scripts/scaffold-framework.py.
#import <LDAP/lber.h>
#import <LDAP/ldap.h>

// The frameworks the headers build on.
__asm__(".linker_option \"-framework\", \"CoreFoundation\"");

#include <stdio.h>
#include <stdlib.h>

__attribute__((noreturn, unused)) static void Stop(const char *name) {
    fprintf(stderr, "LDAP: %s is not implemented\n", name);
    abort();
}
