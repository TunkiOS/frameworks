// Written for this project: Apple publishes no header for these. The names and types are those the Objective-C runtime lists on
// macOS 27.0.
#import <Foundation/Foundation.h>

NS_ASSUME_NONNULL_BEGIN

/// Something that can be called off.
@protocol NACancelable <NSObject>
/// Calls it off.
- (void)cancel;
@end

/// Calls off whatever was added to it.
@interface NACancelationToken : NSObject <NACancelable>

/// A token that runs a block when it is canceled.
+ (instancetype)tokenWithCancelationBlock:(void (^)(void))block NS_SWIFT_NAME(token(withCancelationBlock:));
/// A token that cancels something else with it.
+ (instancetype)tokenWrappingCancelable:(id<NACancelable>)cancelable NS_SWIFT_NAME(token(wrapping:));

/// Whether it was canceled.
@property (nonatomic, readonly) BOOL isCanceled;
/// Adds a block to run when it is canceled. If it already is, the block runs at once.
- (void)addCancelationBlock:(void (^)(void))block;
/// Adds something to cancel with it. If it already is canceled, that is canceled at once.
- (void)addCancelable:(id<NACancelable>)cancelable;

@end

NS_ASSUME_NONNULL_END
