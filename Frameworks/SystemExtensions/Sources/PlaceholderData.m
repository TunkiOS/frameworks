// The constants SystemExtensions exports, with the values the installed library holds.
// Written by Scripts/scaffold-framework.py.
#import <SystemExtensions/SystemExtensions.h>

// The frameworks the headers build on.
__asm__(".linker_option \"-framework\", \"Foundation\"");

NSString *const _Nonnull NSSystemExtensionUsageDescriptionKey = @"NSSystemExtensionUsageDescription";
NSString *const _Nonnull OSBundleUsageDescriptionKey = @"OSBundleUsageDescription";
NSString *const _Nonnull OSRelatedKernelExtensionKey = @"OSRelatedKernelExtension";
const NSErrorDomain _Nonnull OSSystemExtensionErrorDomain = @"OSSystemExtensionErrorDomain";
