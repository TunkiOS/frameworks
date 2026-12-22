// Placeholder bodies for what DictionaryServices declares and this repository has not written yet.
// Written by Scripts/scaffold-framework.py.
#import <DictionaryServices/DictionaryServices.h>

// The frameworks the headers build on.
__asm__(".linker_option \"-framework\", \"CoreFoundation\"");

#include <stdio.h>
#include <stdlib.h>

__attribute__((noreturn, unused)) static void Stop(const char *name) {
    fprintf(stderr, "DictionaryServices: %s is not implemented\n", name);
    abort();
}

CFStringRef _Nullable DCSCopyTextDefinition(DCSDictionaryRef _Nullable dictionary, CFStringRef _Nonnull textString, CFRange range) { Stop(__func__); }
CFRange DCSGetTermRangeInString(DCSDictionaryRef _Nullable dictionary, CFStringRef _Nonnull textString, CFIndex offset) { Stop(__func__); }
