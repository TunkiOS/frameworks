#import <Foundation/Foundation.h>

NS_ASSUME_NONNULL_BEGIN

/// The group a set of layer changes belongs to. Transactions nest: begin
/// starts one inside the current, commit ends the innermost. Changes made
/// outside any explicit transaction fall into an implicit one that ends
/// when the run loop's current turn does. A transaction carries settings
/// (whether implicit animations are off, their duration) that changes
/// made within it read, and a block to run when it is done.
/// The key of the setting that turns off the actions for changes made in the transaction.
static NSString * const kCATransactionDisableActions = @"disableActions";
/// The key of the duration the transaction gives the animations that changes in it start.
static NSString * const kCATransactionAnimationDuration = @"animationDuration";
/// The key of the timing function the transaction gives the animations that changes in it start.
static NSString * const kCATransactionAnimationTimingFunction = @"animationTimingFunction";
/// The key of the block that runs once the transaction's animations are done.
static NSString * const kCATransactionCompletionBlock = @"completionBlock";

NS_SWIFT_NAME(CATransaction)
@interface CATransaction : NSObject

/// Starts a transaction inside the current one.
+ (void)begin;
/// Ends the innermost explicit transaction and runs its completion block;
/// does nothing when there is none.
+ (void)commit;
/// Applies pending changes; nothing is deferred here, so this does nothing.
+ (void)flush;
/// Takes the lock that guards the layer tree; there is one thread's worth, so this does nothing.
+ (void)lock;
/// Releases that lock; does nothing.
+ (void)unlock;

/// Whether changes in the transaction skip their implicit animations.
@property (class, nonatomic) BOOL disableActions;
/// How long implicit animations in the transaction take, in seconds; a quarter second unless set.
@property (class, nonatomic) CFTimeInterval animationDuration;
/// A block run once the transaction commits, after the animations
/// started in it have ended; with none, as soon as the turn allows.
@property (class, nonatomic, copy, nullable) void (^completionBlock)(void);

/// The value stored in the current transaction under the key, or nil.
+ (nullable id)valueForKey:(NSString *)key NS_SWIFT_NAME(value(forKey:));
/// Stores a value in the current transaction under the key.
+ (void)setValue:(nullable id)value forKey:(NSString *)key NS_SWIFT_NAME(setValue(_:forKey:));

@end

NS_ASSUME_NONNULL_END
