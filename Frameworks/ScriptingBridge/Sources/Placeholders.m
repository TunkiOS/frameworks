// Placeholder bodies for what ScriptingBridge declares and this repository has not written yet.
// Written by Scripts/scaffold-framework.py.
#import <ScriptingBridge/ScriptingBridge.h>

// The frameworks the headers build on.
__asm__(".linker_option \"-framework\", \"ApplicationServices\"");
__asm__(".linker_option \"-framework\", \"CoreServices\"");
__asm__(".linker_option \"-framework\", \"Foundation\"");

#include <stdio.h>
#include <stdlib.h>

__attribute__((noreturn, unused)) static void Stop(const char *name) {
    fprintf(stderr, "ScriptingBridge: %s is not implemented\n", name);
    abort();
}


@implementation SBApplication
- (nullable __kindof SBApplication *)initWithBundleIdentifier:(nonnull NSString *)ident { Stop(__func__); }
- (nullable __kindof SBApplication *)initWithURL:(nonnull NSURL *)url { Stop(__func__); }
- (nullable __kindof SBApplication *)initWithProcessIdentifier:(pid_t)pid { Stop(__func__); }
+ (nullable __kindof SBApplication *)applicationWithBundleIdentifier:(nonnull NSString *)ident { Stop(__func__); }
+ (nullable __kindof SBApplication *)applicationWithURL:(nonnull NSURL *)url { Stop(__func__); }
+ (nullable __kindof SBApplication *)applicationWithProcessIdentifier:(pid_t)pid { Stop(__func__); }
- (nullable Class)classForScriptingClass:(nonnull NSString *)className { Stop(__func__); }
- (BOOL)isRunning { Stop(__func__); }
- (void)activate { Stop(__func__); }
- (id<SBApplicationDelegate>)delegate { Stop(__func__); }
- (void)setDelegate:(id<SBApplicationDelegate>)value { Stop(__func__); }
- (LSLaunchFlags)launchFlags { Stop(__func__); }
- (void)setLaunchFlags:(LSLaunchFlags)value { Stop(__func__); }
- (AESendMode)sendMode { Stop(__func__); }
- (void)setSendMode:(AESendMode)value { Stop(__func__); }
- (long)timeout { Stop(__func__); }
- (void)setTimeout:(long)value { Stop(__func__); }
@end

@implementation SBElementArray
- (nonnull id)objectWithName:(nonnull NSString *)name { Stop(__func__); }
- (nonnull id)objectWithID:(nonnull id)identifier { Stop(__func__); }
- (nonnull id)objectAtLocation:(nonnull id)location { Stop(__func__); }
- (nonnull NSArray<id> *)arrayByApplyingSelector:(nonnull SEL)selector { Stop(__func__); }
- (nonnull NSArray<id> *)arrayByApplyingSelector:(nonnull SEL)aSelector withObject:(nonnull id)argument { Stop(__func__); }
- (nullable NSArray<id> *)get { Stop(__func__); }
@end

@implementation SBObject
- (nonnull instancetype)init { Stop(__func__); }
- (nonnull instancetype)initWithProperties:(nonnull NSDictionary *)properties { Stop(__func__); }
- (nonnull instancetype)initWithData:(nonnull id)data { Stop(__func__); }
- (nullable id)get { Stop(__func__); }
- (nullable NSError *)lastError { Stop(__func__); }
- (nonnull instancetype)initWithElementCode:(DescType)code properties:(nullable NSDictionary<NSString *,id> *)properties data:(nullable id)data { Stop(__func__); }
- (nonnull SBObject *)propertyWithCode:(AEKeyword)code { Stop(__func__); }
- (nonnull SBObject *)propertyWithClass:(nonnull Class)cls code:(AEKeyword)code { Stop(__func__); }
- (nonnull SBElementArray *)elementArrayWithCode:(DescType)code { Stop(__func__); }
- (nonnull id)sendEvent:(AEEventClass)eventClass id:(AEEventID)eventID parameters:(DescType)firstParamCode, ... { Stop(__func__); }
- (void)setTo:(nullable id)value { Stop(__func__); }
- (void)encodeWithCoder:(nonnull NSCoder *)coder { Stop(__func__); }
- (nullable instancetype)initWithCoder:(nonnull NSCoder *)coder { Stop(__func__); }
@end
