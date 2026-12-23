// Written for this project: Apple publishes no header for these. The names and types are those the Objective-C runtime lists on
// macOS 27.0.
#import <Foundation/Foundation.h>
#import <NetAppsUtilities/NAPromise.h>
#import <NetAppsUtilities/NAScheduler.h>

NS_ASSUME_NONNULL_BEGIN

/// A result that is there now or later.
///
/// Blocks run where it is finished, in the order they were added, or at once if it already is.
@interface NAFuture : NSObject <NAPromise>

/// One that isn't finished.
- (instancetype)init NS_DESIGNATED_INITIALIZER;
/// One that is finished.
- (instancetype)initWithResult:(nullable id)result error:(nullable NSError *)error;
/// One with a result.
+ (instancetype)futureWithResult:(nullable id)result NS_SWIFT_NAME(future(withResult:));
/// One with NSNull as its result.
+ (instancetype)futureWithNoResult;
/// One with an error.
+ (instancetype)futureWithError:(nullable NSError *)error NS_SWIFT_NAME(future(withError:));

/// One that a block finishes. The block runs at once.
+ (instancetype)futureWithBlock:(void (^)(id<NAPromise> promise))block NS_SWIFT_NAME(future(with:));
/// One that a block finishes, run by a scheduler.
+ (instancetype)futureWithBlock:(void (^)(id<NAPromise> promise))block scheduler:(id<NAScheduler>)scheduler NS_SWIFT_NAME(future(with:scheduler:));
/// One that a block finishes. The block runs when somebody first wants to know the result.
+ (instancetype)lazyFutureWithBlock:(void (^)(id<NAPromise> promise))block NS_SWIFT_NAME(lazyFuture(with:));
/// The same, with the block run by a scheduler.
+ (instancetype)lazyFutureWithBlock:(void (^)(id<NAPromise> promise))block scheduler:(id<NAScheduler>)scheduler NS_SWIFT_NAME(lazyFuture(with:scheduler:));
/// One that is finished through a completion handler, which the block gets.
+ (instancetype)futureWithCompletionHandlerAdapterBlock:(void (^)(void (^handler)(id _Nullable result, NSError *_Nullable error)))block
    NS_SWIFT_NAME(future(withCompletionHandlerAdapterBlock:));
/// The same, for a completion handler that only gets an error.
+ (instancetype)futureWithErrorOnlyHandlerAdapterBlock:(void (^)(void (^handler)(NSError *_Nullable error)))block
    NS_SWIFT_NAME(future(withErrorOnlyHandlerAdapterBlock:));

/// Waits for futures one after the other, and has the last one's result, or the first error.
+ (NAFuture *)chainFutures:(NSArray<NAFuture *> *)futures;
/// Waits for futures, and has all of their results, or the first error.
+ (NAFuture *)combineAllFutures:(NSArray<NAFuture *> *)futures;
/// The same, finished by a scheduler.
+ (NAFuture *)combineAllFutures:(NSArray<NAFuture *> *)futures scheduler:(id<NAScheduler>)scheduler;
/// The same. If errors are ignored, they are among the results.
+ (NAFuture *)combineAllFutures:(NSArray<NAFuture *> *)futures ignoringErrors:(BOOL)ignoringErrors scheduler:(id<NAScheduler>)scheduler;

/// Whether it has a result or an error, or was canceled.
@property (nonatomic, readonly, getter=isFinished) BOOL finished;
/// Whether it was canceled.
@property (nonatomic, readonly, getter=isCancelled) BOOL cancelled;
/// Finishes it with the error of a canceled operation. Says whether it did.
- (BOOL)cancel;

/// Adds a block that gets the result or the error.
- (NAFuture *)addCompletionBlock:(void (^_Nullable)(id _Nullable result, NSError *_Nullable error))block;
/// Adds a block that gets the result.
- (NAFuture *)addSuccessBlock:(void (^_Nullable)(id _Nullable result))block;
/// Adds a block that gets the error.
- (NAFuture *)addFailureBlock:(void (^_Nullable)(NSError *error))block;

/// One with the result of the future that a block makes of this one's result.
- (NAFuture *)flatMap:(NAFuture *_Nullable (^)(id _Nullable result))block;
/// One with this one's result, or that of the future that a block makes of its error.
- (NAFuture *)recover:(NAFuture *_Nullable (^)(NSError *error))block;
/// One with this one's result, or NSNull in place of an error.
- (NAFuture *)recoverIgnoringError;
/// One that a scheduler finishes as this one.
- (NAFuture *)reschedule:(id<NAScheduler>)scheduler;

@end

/// The domain of the framework's own errors.
FOUNDATION_EXPORT NSErrorDomain const NAErrorDomain;

NS_ASSUME_NONNULL_END
