// Written for this project: Apple publishes no header for this class. The names and types are those the Objective-C runtime
// lists on macOS 27.0.
#import <Foundation/Foundation.h>

@class RBSTarget, RBSAttribute;

NS_ASSUME_NONNULL_BEGIN

/// A request that the system keep a process in some state, such as running, for as long as the assertion is held. It is taken
/// once and ended once: after it has ended, or was refused, it can't be taken again.
__attribute__((visibility("default")))
@interface RBSAssertion : NSObject

/// Raises an exception: an assertion needs an explanation and a target.
- (instancetype)init;
/// An assertion that isn't taken yet. The explanation says to people why it is needed. Without an explanation or a target it
/// raises an exception.
- (instancetype)initWithExplanation:(nullable NSString *)explanation target:(nullable RBSTarget *)target attributes:(nullable NSArray<RBSAttribute *> *)attributes;

/// Why the assertion is needed.
@property (nonatomic, readonly, copy) NSString *explanation;
/// What it is about.
@property (nonatomic, readonly) RBSTarget *target;
/// What it asks for.
@property (nonatomic, readonly, copy, nullable) NSArray<RBSAttribute *> *attributes;
/// Whether it is held now.
@property (nonatomic, readonly, getter=isValid) BOOL valid;

/// Takes the assertion. It gives NO and an error if the assertion has ended, asks for nothing, or is refused; a refused
/// assertion has ended.
- (BOOL)acquireWithError:(out NSError *_Nullable *_Nullable)error;
/// Ends the assertion.
- (void)invalidate;
/// Ends the assertion and says whether that worked. Ending one that isn't held works too.
- (BOOL)invalidateWithError:(out NSError *_Nullable *_Nullable)error;

@end

NS_ASSUME_NONNULL_END
