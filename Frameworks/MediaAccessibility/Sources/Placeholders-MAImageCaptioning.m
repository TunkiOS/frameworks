// Placeholder bodies for what MediaAccessibility declares and this repository has not written yet.
// Written by Scripts/scaffold-framework.py.
#import <MediaAccessibility/MediaAccessibility.h>
#include <stdio.h>
#include <stdlib.h>

__attribute__((noreturn, unused)) static void Stop(const char *name) {
    fprintf(stderr, "MediaAccessibility: %s is not implemented\n", name);
    abort();
}

CFStringRef _Nullable MAImageCaptioningCopyCaption(CFURLRef _Nonnull url, CFErrorRef _Nullable *error) { Stop(__func__); }
CFStringRef _Nonnull MAImageCaptioningCopyMetadataTagPath(void) { Stop(__func__); }
bool MAImageCaptioningSetCaption(CFURLRef _Nonnull url, CFStringRef _Nullable string, CFErrorRef _Nullable *error) { Stop(__func__); }
