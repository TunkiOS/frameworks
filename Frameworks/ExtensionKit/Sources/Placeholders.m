// Placeholder bodies for what ExtensionKit declares and this repository has not written yet.
// Written by Scripts/scaffold-framework.py.
#import <ExtensionKit/ExtensionKit.h>

// The frameworks the headers build on.
__asm__(".linker_option \"-framework\", \"AppKit\"");
__asm__(".linker_option \"-framework\", \"ExtensionFoundation\"");
__asm__(".linker_option \"-framework\", \"Foundation\"");

#include <stdio.h>
#include <stdlib.h>

__attribute__((noreturn, unused)) static void Stop(const char *name) {
    fprintf(stderr, "ExtensionKit: %s is not implemented\n", name);
    abort();
}


@implementation EXAppExtensionBrowserViewController
@end

@implementation EXHostViewController
- (id<EXHostViewControllerDelegate>)delegate { Stop(__func__); }
- (void)setDelegate:(id<EXHostViewControllerDelegate>)value { Stop(__func__); }
- (NSView *)placeholderView { Stop(__func__); }
- (void)setPlaceholderView:(NSView *)value { Stop(__func__); }
- (nullable NSXPCConnection *)makeXPCConnectionWithError:(NSError * _Nullable * _Nullable)error { Stop(__func__); }
@end
