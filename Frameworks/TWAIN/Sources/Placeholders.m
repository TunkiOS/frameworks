// Placeholder bodies for what TWAIN declares and this repository has not written yet.
// Written by Scripts/scaffold-framework.py.
#import <TWAIN/TWAIN.h>

// The frameworks the headers build on.
__asm__(".linker_option \"-framework\", \"CoreFoundation\"");

#include <stdio.h>
#include <stdlib.h>

__attribute__((noreturn, unused)) static void Stop(const char *name) {
    fprintf(stderr, "TWAIN: %s is not implemented\n", name);
    abort();
}

TW_UINT16 DSM_Entry(pTW_IDENTITY pOrigin, pTW_IDENTITY pDest, TW_UINT32 DG, TW_UINT16 DAT, TW_UINT16 MSG, TW_MEMREF pData) { Stop(__func__); }
