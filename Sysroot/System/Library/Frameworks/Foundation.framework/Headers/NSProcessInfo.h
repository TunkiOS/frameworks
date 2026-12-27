/* The process and the system it runs on. See NSProcessInfo in Apple's
 * Foundation documentation. */
#ifndef _SYSROOT_NS_PROCESSINFO_H
#define _SYSROOT_NS_PROCESSINFO_H

#include <Foundation/NSDate.h>
#include <Foundation/NSNotification.h>
#include <Foundation/NSObject.h>

@class NSArray<ObjectType>, NSDictionary<KeyType, ObjectType>, NSString;

NS_ASSUME_NONNULL_BEGIN

typedef struct {
    NSInteger majorVersion;
    NSInteger minorVersion;
    NSInteger patchVersion;
} NSOperatingSystemVersion NS_SWIFT_NAME(OperatingSystemVersion);

FOUNDATION_EXPORT NS_SWIFT_SENDABLE NS_SWIFT_NAME(ProcessInfo)
@interface NSProcessInfo : NSObject

@property (class, readonly, strong) NSProcessInfo *processInfo;

@property (copy) NSString *processName;
@property (readonly) int processIdentifier;
@property (readonly, copy) NSArray<NSString *> *arguments;
@property (readonly, copy) NSDictionary<NSString *, NSString *> *environment;
@property (readonly, copy) NSString *globallyUniqueString;

@property (readonly, copy) NSString *hostName;
/* For people to read; the numbers are for programs. */
@property (readonly, copy) NSString *operatingSystemVersionString;
@property (readonly) NSOperatingSystemVersion operatingSystemVersion;
- (BOOL)isOperatingSystemAtLeastVersion:(NSOperatingSystemVersion)version NS_SWIFT_NAME(isOperatingSystemAtLeast(_:));

@property (readonly) NSUInteger processorCount;
@property (readonly) NSUInteger activeProcessorCount;
/* In bytes. */
@property (readonly) unsigned long long physicalMemory;
/* Since the system started, without the time it slept. */
@property (readonly) NSTimeInterval systemUptime;

@end

/* What the system may not do while something goes on. */
typedef NS_OPTIONS(uint64_t, NSActivityOptions) {
    NSActivityIdleDisplaySleepDisabled = 1ULL << 40,
    NSActivityIdleSystemSleepDisabled = 1ULL << 20,
    NSActivitySuddenTerminationDisabled = 1ULL << 14,
    NSActivityAutomaticTerminationDisabled = 1ULL << 15,
    NSActivityUserInitiated = 0x00ffffffULL | NSActivityIdleSystemSleepDisabled,
    NSActivityUserInitiatedAllowingIdleSystemSleep = NSActivityUserInitiated & ~NSActivityIdleSystemSleepDisabled,
    NSActivityBackground = 0x000000ffULL,
    NSActivityLatencyCritical = 0xff00000000ULL
} NS_SWIFT_NAME(ProcessInfo.ActivityOptions);

@interface NSProcessInfo (NSProcessInfoActivity)
/* The object returned stands for the activity until it is ended. */
- (id<NSObject>)beginActivityWithOptions:(NSActivityOptions)options reason:(NSString *)reason;
- (void)endActivity:(id<NSObject>)activity;
- (void)performActivityWithOptions:(NSActivityOptions)options reason:(NSString *)reason usingBlock:(void (^)(void))block;
@end

@interface NSProcessInfo (NSUserInformation)
@property (readonly, copy) NSString *userName;
@property (readonly, copy) NSString *fullUserName;
@end

/* How hot the machine is. */
typedef NS_ENUM(NSInteger, NSProcessInfoThermalState) {
    NSProcessInfoThermalStateNominal,
    NSProcessInfoThermalStateFair,
    NSProcessInfoThermalStateSerious,
    NSProcessInfoThermalStateCritical
} NS_SWIFT_NAME(ProcessInfo.ThermalState);

@interface NSProcessInfo (NSProcessInfoThermalState)
@property (readonly) NSProcessInfoThermalState thermalState;
@end

@interface NSProcessInfo (NSProcessInfoPowerState)
@property (readonly, getter=isLowPowerModeEnabled) BOOL lowPowerModeEnabled;
@end

/* Whether an app made for another system runs on this one. */
@interface NSProcessInfo (NSProcessInfoPlatform)
@property (readonly, getter=isMacCatalystApp) BOOL macCatalystApp;
@property (readonly, getter=isiOSAppOnMac) BOOL iOSAppOnMac;
@end

FOUNDATION_EXPORT const NSNotificationName NSProcessInfoThermalStateDidChangeNotification
    __attribute__((__swift_name__("ProcessInfo.thermalStateDidChangeNotification")));
FOUNDATION_EXPORT const NSNotificationName NSProcessInfoPowerStateDidChangeNotification;

NS_ASSUME_NONNULL_END

#endif
