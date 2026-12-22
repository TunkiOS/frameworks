#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <CoreServices/CoreServices.h>
#import <ScriptingBridge/SBObject.h>

@protocol SBApplicationDelegate;

#ifdef __cplusplus
extern "C" {
#endif

API_AVAILABLE(macos(10.5), macCatalyst(13.0))
@interface SBApplication : SBObject <NSCoding>
- (nullable __kindof SBApplication *)initWithBundleIdentifier:(nonnull NSString *)ident;
- (nullable __kindof SBApplication *)initWithURL:(nonnull NSURL *)url;
- (nullable __kindof SBApplication *)initWithProcessIdentifier:(pid_t)pid;
+ (nullable __kindof SBApplication *)applicationWithBundleIdentifier:(nonnull NSString *)ident;
+ (nullable __kindof SBApplication *)applicationWithURL:(nonnull NSURL *)url;
+ (nullable __kindof SBApplication *)applicationWithProcessIdentifier:(pid_t)pid;
- (nullable Class)classForScriptingClass:(nonnull NSString *)className;
@property (readonly, getter=isRunning) BOOL running;
- (void)activate;
@property (strong, nullable) id<SBApplicationDelegate> delegate;
@property LSLaunchFlags launchFlags;
@property AESendMode sendMode;
@property long timeout;
@end

API_AVAILABLE(macCatalyst(13.0), macos(10.5))
@protocol SBApplicationDelegate
- (nullable id)eventDidFail:(nonnull const AppleEvent *)event withError:(nonnull NSError *)error;
@end

#ifdef __cplusplus
}
#endif
