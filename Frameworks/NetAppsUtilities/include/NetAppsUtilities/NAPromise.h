// Written for this project: Apple publishes no header for these. The names and types are those the Objective-C runtime lists on
// macOS 27.0.
#import <Foundation/Foundation.h>

NS_ASSUME_NONNULL_BEGIN

@class NAFuture;

/// Something that gets a result or an error once. The methods that finish it say whether they did.
@protocol NAPromise <NSObject>
/// A name for descriptions.
@property (nonatomic, copy, nullable) NSString *descriptor;
/// Finishes it with a result.
- (BOOL)finishWithResult:(nullable id)result;
/// Finishes it with an error.
- (BOOL)finishWithError:(nullable NSError *)error;
/// Finishes it with NSNull as its result.
- (BOOL)finishWithNoResult;
/// Finishes it with both.
- (BOOL)finishWithResult:(nullable id)result error:(nullable NSError *)error;
/// A block that finishes it with what it gets.
- (void (^)(id _Nullable result, NSError *_Nullable error))completionHandlerAdapter;
/// A block that finishes it with an error, or without a result if there is none.
- (void (^)(NSError *_Nullable error))errorOnlyCompletionHandlerAdapter;
@end

/// The side of a future that finishes it.
@interface NAPromise : NSObject <NAPromise>

/// The promise of a new future.
- (instancetype)init;
/// The promise of a future.
- (instancetype)initWithFuture:(NAFuture *)future NS_DESIGNATED_INITIALIZER;

/// The future.
@property (readonly) NAFuture *future;

@end

NS_ASSUME_NONNULL_END
