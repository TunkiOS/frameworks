// Placeholder bodies for what FileProviderUI declares and this repository has not written yet.
// Written by Scripts/scaffold-framework.py.
#import <FileProviderUI/FileProviderUI.h>

// The frameworks the headers build on.
__asm__(".linker_option \"-framework\", \"AppKit\"");
__asm__(".linker_option \"-framework\", \"FileProvider\"");
__asm__(".linker_option \"-framework\", \"Foundation\"");

#include <stdio.h>
#include <stdlib.h>

__attribute__((noreturn, unused)) static void Stop(const char *name) {
    fprintf(stderr, "FileProviderUI: %s is not implemented\n", name);
    abort();
}


@implementation FPUIActionExtensionContext
- (NSFileProviderDomainIdentifier)domainIdentifier { Stop(__func__); }
- (void)completeRequest { Stop(__func__); }
- (void)cancelRequestWithError:(nonnull NSError *)error { Stop(__func__); }
@end

@implementation FPUIActionExtensionViewController
- (FPUIActionExtensionContext *)extensionContext { Stop(__func__); }
- (void)prepareForError:(nonnull NSError *)error { Stop(__func__); }
- (void)prepareForActionWithIdentifier:(nonnull NSString *)actionIdentifier itemIdentifiers:(nonnull NSArray<NSFileProviderItemIdentifier> *)itemIdentifiers { Stop(__func__); }
@end
