// The constants OSAKit exports, with the values the installed library holds.
// Written by Scripts/scaffold-framework.py.
#import <OSAKit/OSAKit.h>

// The frameworks the headers build on.
__asm__(".linker_option \"-framework\", \"AppKit\"");
__asm__(".linker_option \"-framework\", \"Carbon\"");
__asm__(".linker_option \"-framework\", \"Cocoa\"");
__asm__(".linker_option \"-framework\", \"Foundation\"");

NSString *const _Nonnull OSAScriptErrorAppAddressKey = @"OSAScriptErrorAppAddressKey";
NSString *const _Nonnull OSAScriptErrorAppName = @"OSAScriptErrorAppNameKey";
NSString *const _Nonnull OSAScriptErrorAppNameKey = @"OSAScriptErrorAppNameKey";
NSString *const _Nonnull OSAScriptErrorBriefMessage = @"OSAScriptErrorBriefMessageKey";
NSString *const _Nonnull OSAScriptErrorBriefMessageKey = @"OSAScriptErrorBriefMessageKey";
NSString *const _Nonnull OSAScriptErrorExpectedTypeKey = @"OSAScriptErrorExpectedTypeKey";
NSString *const _Nonnull OSAScriptErrorMessage = @"OSAScriptErrorMessageKey";
NSString *const _Nonnull OSAScriptErrorMessageKey = @"OSAScriptErrorMessageKey";
NSString *const _Nonnull OSAScriptErrorNumber = @"OSAScriptErrorNumberKey";
NSString *const _Nonnull OSAScriptErrorNumberKey = @"OSAScriptErrorNumberKey";
NSString *const _Nonnull OSAScriptErrorOffendingObjectKey = @"OSAScriptErrorOffendingObjectKey";
NSString *const _Nonnull OSAScriptErrorPartialResultKey = @"OSAScriptErrorPartialResultKey";
NSString *const _Nonnull OSAScriptErrorRange = @"OSAScriptErrorRangeKey";
NSString *const _Nonnull OSAScriptErrorRangeKey = @"OSAScriptErrorRangeKey";
NSString *const _Nonnull OSAStorageApplicationBundleType = @"application bundle";
NSString *const _Nonnull OSAStorageApplicationType = @"application";
NSString *const _Nonnull OSAStorageScriptBundleType = @"script bundle";
NSString *const _Nonnull OSAStorageScriptType = @"script";
NSString *const _Nonnull OSAStorageTextType = @"text";
