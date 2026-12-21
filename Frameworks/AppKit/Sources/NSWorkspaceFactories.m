#import <TargetConditionals.h>
#if TARGET_OS_OSX
#import <AppKit/AppKit.h>

NS_ASSUME_NONNULL_BEGIN

@interface NSRunningApplication (AppKitFactoryEntry)
+ (nullable NSRunningApplication *)_appKitRunningApplicationWithProcessIdentifier:(pid_t)pid;
@end

@implementation NSRunningApplication (NSRunningApplicationFactory)

+ (nullable instancetype)runningApplicationWithProcessIdentifier:(pid_t)pid {
    return (id)[self _appKitRunningApplicationWithProcessIdentifier:pid];
}

@end

@implementation NSWorkspaceOpenConfiguration (NSWorkspaceOpenConfigurationFactory)

+ (instancetype)configuration {
    return [[self alloc] init];
}

@end

NS_ASSUME_NONNULL_END
#endif
