// Placeholder bodies for what vecLib declares and this repository has not written yet.
// Written by Scripts/scaffold-framework.py.
#import <vecLib/vecLib.h>
#include <stdio.h>
#include <stdlib.h>

__attribute__((noreturn, unused)) static void Stop(const char *name) {
    fprintf(stderr, "vecLib: %s is not implemented\n", name);
    abort();
}

enum BLAS_THREADING BLASGetThreading(void) { Stop(__func__); }
int BLASSetThreading(const enum BLAS_THREADING threading) { Stop(__func__); }
