/* Running another program. See Process in Apple's Foundation
 * documentation. */
#ifndef _SYSROOT_NS_TASK_H
#define _SYSROOT_NS_TASK_H

#include <Foundation/NSNotification.h>
#include <Foundation/NSObject.h>

@class NSArray<ObjectType>, NSData, NSDictionary<KeyType, ObjectType>, NSError, NSString, NSURL;

NS_ASSUME_NONNULL_BEGIN

typedef NS_ENUM(NSInteger, NSTaskTerminationReason) {
    NSTaskTerminationReasonExit = 1,
    NSTaskTerminationReasonUncaughtSignal = 2
} NS_SWIFT_NAME(Process.TerminationReason);

FOUNDATION_EXPORT NS_SWIFT_SENDABLE NS_SWIFT_NAME(Process)
@interface NSTask : NSObject

- (instancetype)init NS_DESIGNATED_INITIALIZER;

/* What to run. Null leaves the program what this one has. */
@property (nullable, copy) NSURL *executableURL;
@property (nullable, copy) NSArray<NSString *> *arguments;
@property (nullable, copy) NSDictionary<NSString *, NSString *> *environment;
@property (nullable, copy) NSURL *currentDirectoryURL;
@property NSQualityOfService qualityOfService;
/* What the program's signature has to say for it to start. */
@property (nullable, copy) NSData *launchRequirementData;

/* Each a file handle or a pipe. */
@property (nullable, retain) id standardInput;
@property (nullable, retain) id standardOutput;
@property (nullable, retain) id standardError;

- (BOOL)launchAndReturnError:(NSError **)error NS_SWIFT_NAME(run());

/* While it runs: SIGINT, SIGTERM, and SIGSTOP and SIGCONT, which nest. */
@property (readonly) int processIdentifier;
@property (readonly, getter=isRunning) BOOL running;
- (void)interrupt;
- (void)terminate;
- (BOOL)suspend;
- (BOOL)resume;

/* When it is done: its exit status, or the signal. */
@property (readonly) int terminationStatus;
@property (readonly) NSTaskTerminationReason terminationReason;
@property (nullable, copy) void (NS_SWIFT_SENDABLE ^terminationHandler)(NSTask *task);

@end

@interface NSTask (NSTaskConveniences)
+ (nullable NSTask *)launchedTaskWithExecutableURL:(NSURL *)url
                                         arguments:(NSArray<NSString *> *)arguments
                                             error:(NSError **)error
                                terminationHandler:(void (NS_SWIFT_SENDABLE ^_Nullable)(NSTask *task))done
    NS_SWIFT_NAME(run(_:arguments:terminationHandler:));
/* The run loop runs meanwhile. */
- (void)waitUntilExit;
@end

/* With paths, and an exception where the methods above have an error. */
@interface NSTask (NSDeprecated)
@property (nullable, copy) NSString *launchPath;
@property (copy) NSString *currentDirectoryPath;
- (void)launch;
+ (NSTask *)launchedTaskWithLaunchPath:(NSString *)path arguments:(NSArray<NSString *> *)arguments
    NS_SWIFT_NAME(launchedProcess(launchPath:arguments:));
@end

FOUNDATION_EXPORT const NSNotificationName NSTaskDidTerminateNotification
    __attribute__((__swift_name__("Process.didTerminateNotification")));

NS_ASSUME_NONNULL_END

#endif
