#import <Foundation/Foundation.h>
@class CAMediaTimingFunction;

NS_ASSUME_NONNULL_BEGIN

/// The group a set of layer changes belongs to. Transactions nest: begin
/// starts one inside the current, commit ends the innermost. Changes made
/// outside any explicit transaction fall into an implicit one that ends
/// when the run loop's current turn does. A transaction carries settings
/// (whether implicit animations are off, their duration) that changes
/// made within it read, and a block to run when it is done.
/// The key of the setting that turns off the actions for changes made in the transaction.
extern NSString * const kCATransactionDisableActions API_AVAILABLE(macos(10.5), ios(2.0), macCatalyst(13.1));
/// The key of the duration the transaction gives the animations that changes in it start.
extern NSString * const kCATransactionAnimationDuration API_AVAILABLE(macos(10.5), ios(2.0), macCatalyst(13.1));
/// The key of the timing function the transaction gives the animations that changes in it start.
extern NSString * const kCATransactionAnimationTimingFunction API_AVAILABLE(macos(10.6), ios(3.0), macCatalyst(13.1));
/// The key of the block that runs once the transaction's animations are done.
extern NSString * const kCATransactionCompletionBlock API_AVAILABLE(macos(10.6), ios(4.0), macCatalyst(13.1));

NS_SWIFT_NAME(CATransaction)
API_AVAILABLE(macos(10.5), ios(2.0), macCatalyst(13.1))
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

/// Returns the implicit-animation duration for the current transaction.
+ (CFTimeInterval)animationDuration;
/// Sets the implicit-animation duration for the current transaction.
+ (void)setAnimationDuration:(CFTimeInterval)duration;
/// Returns the current transaction's animation timing function.
+ (nullable CAMediaTimingFunction *)animationTimingFunction;
/// Sets the current transaction's animation timing function.
+ (void)setAnimationTimingFunction:(nullable CAMediaTimingFunction *)function;
/// Returns whether implicit actions are disabled.
+ (BOOL)disableActions;
/// Sets whether implicit actions are disabled.
+ (void)setDisableActions:(BOOL)flag;
/// Returns the transaction's completion block.
+ (nullable void (^)(void))completionBlock;
/// Sets the transaction's completion block.
+ (void)setCompletionBlock:(nullable void (^)(void))block;

/// The value stored in the current transaction under the key, or nil.
+ (nullable id)valueForKey:(NSString *)key NS_SWIFT_NAME(value(forKey:));
/// Stores a value in the current transaction under the key.
+ (void)setValue:(nullable id)value forKey:(NSString *)key NS_SWIFT_NAME(setValue(_:forKey:));

@end

NS_ASSUME_NONNULL_END
