/* How far work has come, on its own or as a part of more. See NSProgress in
 * Apple's Foundation documentation. */
#ifndef _SYSROOT_NS_PROGRESS_H
#define _SYSROOT_NS_PROGRESS_H

#include <Foundation/NSDictionary.h>
#include <Foundation/NSObject.h>

@class NSNumber, NSString, NSURL;

NS_ASSUME_NONNULL_BEGIN

typedef NSString *NSProgressKind NS_TYPED_EXTENSIBLE_ENUM NS_SWIFT_NAME(ProgressKind);
typedef NSString *NSProgressUserInfoKey NS_TYPED_EXTENSIBLE_ENUM NS_SWIFT_NAME(ProgressUserInfoKey);

typedef NSString *NSProgressFileOperationKind NS_TYPED_EXTENSIBLE_ENUM NS_SWIFT_NAME(Progress.FileOperationKind);

/* Work on files: what is done, to which, and how many of how many. */
FOUNDATION_EXPORT const NSProgressKind NSProgressKindFile;
FOUNDATION_EXPORT const NSProgressUserInfoKey NSProgressFileOperationKindKey;
FOUNDATION_EXPORT const NSProgressFileOperationKind NSProgressFileOperationKindDownloading;
FOUNDATION_EXPORT const NSProgressFileOperationKind NSProgressFileOperationKindDecompressingAfterDownloading;
FOUNDATION_EXPORT const NSProgressFileOperationKind NSProgressFileOperationKindReceiving;
FOUNDATION_EXPORT const NSProgressFileOperationKind NSProgressFileOperationKindUploading;
FOUNDATION_EXPORT const NSProgressFileOperationKind NSProgressFileOperationKindCopying;
FOUNDATION_EXPORT const NSProgressFileOperationKind NSProgressFileOperationKindDuplicating;
FOUNDATION_EXPORT const NSProgressUserInfoKey NSProgressFileURLKey;
FOUNDATION_EXPORT const NSProgressUserInfoKey NSProgressFileTotalCountKey;
FOUNDATION_EXPORT const NSProgressUserInfoKey NSProgressFileCompletedCountKey;

/* What any work can say. */
FOUNDATION_EXPORT const NSProgressUserInfoKey NSProgressEstimatedTimeRemainingKey;
FOUNDATION_EXPORT const NSProgressUserInfoKey NSProgressThroughputKey;

@class NSProgress;
typedef void (NS_SWIFT_SENDABLE ^NSProgressUnpublishingHandler)(void) NS_SWIFT_NAME(Progress.UnpublishingHandler);
typedef _Nullable NSProgressUnpublishingHandler (NS_SWIFT_SENDABLE ^NSProgressPublishingHandler)(NSProgress *progress) NS_SWIFT_NAME(Progress.PublishingHandler);

FOUNDATION_EXPORT NS_SWIFT_SENDABLE NS_SWIFT_NAME(Progress)
@interface NSProgress : NSObject

- (instancetype)initWithParent:(nullable NSProgress *)parent
                      userInfo:(nullable NSDictionary<NSProgressUserInfoKey, id> *)userInfo NS_DESIGNATED_INITIALIZER;
+ (NSProgress *)progressWithTotalUnitCount:(int64_t)count;
+ (NSProgress *)discreteProgressWithTotalUnitCount:(int64_t)count NS_SWIFT_NAME(discreteProgress(totalUnitCount:));
+ (NSProgress *)progressWithTotalUnitCount:(int64_t)count
                                    parent:(NSProgress *)parent
                          pendingUnitCount:(int64_t)pending;

/* Progress made while another is the thread's current one counts towards
 * as many of its units as it was given. */
+ (nullable NSProgress *)currentProgress;
- (void)becomeCurrentWithPendingUnitCount:(int64_t)count;
- (void)performAsCurrentWithPendingUnitCount:(int64_t)count usingBlock:(void (NS_NOESCAPE ^)(void))work NS_REFINED_FOR_SWIFT;
- (void)resignCurrent;
- (void)addChild:(NSProgress *)child withPendingUnitCount:(int64_t)count;

/* Units are whatever the work is counted in; a negative count is unknown. */
@property int64_t totalUnitCount;
@property int64_t completedUnitCount;
@property (readonly) double fractionCompleted;
@property (readonly, getter=isIndeterminate) BOOL indeterminate;
@property (readonly, getter=isFinished) BOOL finished;

/* In words. */
@property (null_resettable, copy) NSString *localizedDescription;
@property (null_resettable, copy) NSString *localizedAdditionalDescription;

/* What the person may do, and what they did: the work looks at the state,
 * or gives a block. */
@property (getter=isCancellable) BOOL cancellable;
@property (getter=isPausable) BOOL pausable;
@property (readonly, getter=isCancelled) BOOL cancelled;
@property (readonly, getter=isPaused) BOOL paused;
- (void)cancel;
- (void)pause;
- (void)resume;
@property (nullable, copy) void (NS_SWIFT_SENDABLE ^cancellationHandler)(void);
@property (nullable, copy) void (NS_SWIFT_SENDABLE ^pausingHandler)(void);
@property (nullable, copy) void (NS_SWIFT_SENDABLE ^resumingHandler)(void);

@property (nullable, copy) NSProgressKind kind;
@property (readonly, copy) NSDictionary<NSProgressUserInfoKey, id> *userInfo;
- (void)setUserInfoObject:(nullable id)object forKey:(NSProgressUserInfoKey)key;
@property (nullable, copy) NSNumber *estimatedTimeRemaining NS_REFINED_FOR_SWIFT;
@property (nullable, copy) NSNumber *throughput NS_REFINED_FOR_SWIFT;

/* The same as the keys for files. */
@property (nullable, copy) NSProgressFileOperationKind fileOperationKind;
@property (nullable, copy) NSURL *fileURL;
@property (nullable, copy) NSNumber *fileTotalCount NS_REFINED_FOR_SWIFT;
@property (nullable, copy) NSNumber *fileCompletedCount NS_REFINED_FOR_SWIFT;

/* Showing it to other processes, */
- (void)publish;
- (void)unpublish;
/* and seeing theirs, for a file. The block may give one to call when the
 * progress is no longer published. */
+ (id)addSubscriberForFileURL:(NSURL *)url withPublishingHandler:(NSProgressPublishingHandler)handler;
+ (void)removeSubscriber:(id)subscriber;
@property (readonly, getter=isOld) BOOL old;

@end

/* What can say how far it has come. */
NS_SWIFT_NAME(ProgressReporting)
@protocol NSProgressReporting <NSObject>
@property (readonly) NSProgress *progress;
@end

NS_ASSUME_NONNULL_END

#endif
