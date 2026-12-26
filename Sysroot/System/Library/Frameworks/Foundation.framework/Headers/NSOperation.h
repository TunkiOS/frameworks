/* Work as objects, and queues that run them. See NSOperation,
 * NSBlockOperation and NSOperationQueue in Apple's Foundation
 * documentation. */
#ifndef _SYSROOT_NS_OPERATION_H
#define _SYSROOT_NS_OPERATION_H

#include <Foundation/NSObject.h>
#include <Foundation/NSProgress.h>
#include <dispatch/dispatch.h>

@class NSArray<ObjectType>, NSString;

NS_ASSUME_NONNULL_BEGIN

/* Which of the operations that are ready goes first. */
typedef NS_ENUM(NSInteger, NSOperationQueuePriority) {
    NSOperationQueuePriorityVeryLow = -8L,
    NSOperationQueuePriorityLow = -4L,
    NSOperationQueuePriorityNormal = 0,
    NSOperationQueuePriorityHigh = 4,
    NSOperationQueuePriorityVeryHigh = 8
} NS_SWIFT_NAME(Operation.QueuePriority);

FOUNDATION_EXPORT NS_SWIFT_SENDABLE NS_SWIFT_NAME(Operation)
@interface NSOperation : NSObject

/* A subclass gives -main; one that goes on after it returns gives -start
 * and the states too, and tells their observers. */
- (void)start;
- (void)main;
@property (readonly, getter=isAsynchronous) BOOL asynchronous;
@property (readonly, getter=isConcurrent) BOOL concurrent;

@property (readonly, getter=isReady) BOOL ready;
@property (readonly, getter=isExecuting) BOOL executing;
@property (readonly, getter=isFinished) BOOL finished;
@property (readonly, getter=isCancelled) BOOL cancelled;
- (void)cancel;
- (void)waitUntilFinished;
@property (nullable, copy) void (NS_SWIFT_SENDABLE ^completionBlock)(void);

/* It is not ready until these have finished. */
@property (readonly, copy) NSArray<NSOperation *> *dependencies;
- (void)addDependency:(NSOperation *)operation;
- (void)removeDependency:(NSOperation *)operation;

@property NSOperationQueuePriority queuePriority;
@property NSQualityOfService qualityOfService;
@property (nullable, copy) NSString *name;

@end

/* Blocks, run together. */
FOUNDATION_EXPORT NS_SWIFT_SENDABLE NS_SWIFT_NAME(BlockOperation)
@interface NSBlockOperation : NSOperation
+ (instancetype)blockOperationWithBlock:(void (NS_SWIFT_SENDABLE ^)(void))block;
- (void)addExecutionBlock:(void (NS_SWIFT_SENDABLE ^)(void))block;
@property (readonly, copy) NSArray<void (NS_SWIFT_SENDABLE ^)(void)> *executionBlocks;
@end

/* As many at a time as the system thinks best. */
static const NSInteger NSOperationQueueDefaultMaxConcurrentOperationCount NS_SWIFT_NAME(OperationQueue.defaultMaxConcurrentOperationCount) = -1;

FOUNDATION_EXPORT NS_SWIFT_SENDABLE NS_SWIFT_NAME(OperationQueue)
@interface NSOperationQueue : NSObject <NSProgressReporting>

/* The main thread's, and the one running the caller. */
@property (class, readonly, strong) NSOperationQueue *mainQueue __attribute__((__swift_name__("main")));
@property (class, nullable, readonly, strong) NSOperationQueue *currentQueue __attribute__((__swift_name__("current")));

- (void)addOperation:(NSOperation *)operation;
- (void)addOperations:(NSArray<NSOperation *> *)operations waitUntilFinished:(BOOL)wait;
- (void)addOperationWithBlock:(void (NS_SWIFT_SENDABLE ^)(void))block NS_SWIFT_DISABLE_ASYNC;
/* Runs alone, after all that were added before it. */
- (void)addBarrierBlock:(void (NS_SWIFT_SENDABLE ^)(void))block;

@property NSInteger maxConcurrentOperationCount;
@property (getter=isSuspended) BOOL suspended;
@property NSQualityOfService qualityOfService;
@property (nullable, copy) NSString *name;
@property (nullable, assign) dispatch_queue_t underlyingQueue;
@property (readonly, strong) NSProgress *progress;

- (void)cancelAllOperations;
- (void)waitUntilAllOperationsAreFinished;

@end

/* A snapshot, out of date as soon as it is taken. */
@interface NSOperationQueue (NSDeprecated)
@property (readonly, copy) NSArray<__kindof NSOperation *> *operations;
@property (readonly) NSUInteger operationCount;
@end

NS_ASSUME_NONNULL_END

#endif
