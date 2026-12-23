#import <QuartzCore/CATransaction.h>

// Parts of the system's QuartzCore that no header declares. The names and types are those the Objective-C runtime lists on macOS 27.0.

#define HIDDEN __attribute__((visibility("hidden")))
extern HIDDEN bool CATransactionAddHandler(int phase, void (^handler)(void));
extern HIDDEN NSInteger CATransactionHold(void);
extern HIDDEN void CATransactionRelease(NSInteger transaction);

@implementation CATransaction (CommitHandlers)

/// Adds a block that is called once, when the outermost transaction is committed, and says whether it was added.
/// QUIRK: the phases come in the order 4, 0, 3, 1, 2, then 5 on another thread. A block added for a phase that has passed waits for the next
/// commit. Phases above 5 and no block give NO, and one below 0 raises. Observed on macOS 27.0; ContextTests pins it.
+ (BOOL)addCommitHandler:(void (^)(void))handler forPhase:(int)phase {
    if (phase < 0) [NSException raise:@"CATransaction" format:@"there is no phase %d to add a handler for", phase];
    return handler && CATransactionAddHandler(phase, handler);
}

@end

/// Keeps the completion block of the transaction it is made in from being called, until it is invalidated or let go.
__attribute__((visibility("default")))
@interface CATransactionCompletionItem : NSObject
@end

@implementation CATransactionCompletionItem {
    NSInteger _transaction;
    BOOL _isHolding;
}

+ (instancetype)completionItem { return [self new]; }

- (instancetype)init {
    if ((self = [super init])) {
        _transaction = CATransactionHold();
        _isHolding = YES;
    }
    return self;
}

- (void)invalidate {
    @synchronized (self) {
        if (_isHolding) CATransactionRelease(_transaction);
        _isHolding = NO;
    }
}

- (void)dealloc { [self invalidate]; }

@end
