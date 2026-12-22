// Placeholder bodies for what Help declares and this repository has not written yet.
// Written by Scripts/scaffold-framework.py.
#import <Help/Help.h>

// The frameworks the headers build on.
__asm__(".linker_option \"-framework\", \"CoreFoundation\"");
__asm__(".linker_option \"-framework\", \"CoreServices\"");

#include <stdio.h>
#include <stdlib.h>

__attribute__((noreturn, unused)) static void Stop(const char *name) {
    fprintf(stderr, "Help: %s is not implemented\n", name);
    abort();
}

OSStatus AHGotoMainTOC(AHTOCType toctype) { Stop(__func__); }
OSStatus AHGotoPage(CFStringRef bookname, CFStringRef path, CFStringRef anchor) { Stop(__func__); }
OSStatus AHLookupAnchor(CFStringRef bookname, CFStringRef anchor) { Stop(__func__); }
OSStatus AHRegisterHelpBook(const FSRef *appBundleRef) { Stop(__func__); }
OSStatus AHRegisterHelpBookWithURL(const CFURLRef applicationURL) { Stop(__func__); }
OSStatus AHSearch(CFStringRef bookname, CFStringRef query) { Stop(__func__); }
