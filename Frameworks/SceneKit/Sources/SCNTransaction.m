// Transactions: which changes of properties are animated, and how.
#import "Internal.h"

static NSString *const StackKey = @"SCNXTransactions";
static NSRecursiveLock *Lock(void) {
    static NSRecursiveLock *lock;
    static dispatch_once_t once;
    dispatch_once(&once, ^{ lock = [NSRecursiveLock new]; });
    return lock;
}

static _Thread_local NSInteger Showing;
BOOL SCNXIsShowing(void) { return Showing > 0; }
void SCNXSetShowing(BOOL showing) { Showing += showing ? 1 : -1; }

/// The thread's transactions, the one outside every begin first.
static NSMutableArray<SCNXTransaction *> *Stack(void) {
    NSMutableDictionary *thread = NSThread.currentThread.threadDictionary;
    NSMutableArray *stack = thread[StackKey];
    if (!stack) {
        stack = [NSMutableArray arrayWithObject:[SCNXTransaction new]];
        thread[StackKey] = stack;
    }
    return stack;
}

@implementation SCNXTransaction
+ (SCNXTransaction *)current { return Stack().lastObject; }
- (void)finishOne {
    _pending--;
    [self completeIfOver];
}
- (void)completeIfOver {
    if (!_committed || _pending > 0 || !_completion) return;
    void (^completion)(void) = _completion;
    _completion = nil;
    dispatch_async(dispatch_get_main_queue(), completion);
}
@end

BOOL SCNXAnimatesChanges(void) {
    if (Showing > 0) return NO;
    SCNXTransaction *current = SCNXTransaction.current;
    return current.duration > 0 && !current.disabled;
}

@implementation SCNTransaction
+ (void)begin {
    SCNXTransaction *transaction = [SCNXTransaction new], *outer = SCNXTransaction.current;
    transaction.duration = Stack().count > 1 ? outer.duration : 0.25;
    transaction.timing = outer.timing;
    transaction.disabled = outer.disabled;
    [Stack() addObject:transaction];
}
+ (void)commit {
    NSMutableArray *stack = Stack();
    if (stack.count < 2) return;
    SCNXTransaction *transaction = stack.lastObject;
    [stack removeLastObject];
    transaction.committed = YES;
    [transaction completeIfOver];
    // What isn't in a scene that's shown never moves, and mustn't keep the program waiting.
    if (transaction.completion) dispatch_after(dispatch_time(DISPATCH_TIME_NOW, (int64_t)((transaction.duration + 0.5) * NSEC_PER_SEC)), dispatch_get_main_queue(), ^{
        transaction.pending = 0;
        [transaction completeIfOver];
    });
}
+ (void)flush {
    // Changes apply at once here. The transaction outside every begin starts again.
    NSMutableArray<SCNXTransaction *> *stack = Stack();
    SCNXTransaction *outer = stack[0];
    outer.committed = YES;
    [outer completeIfOver];
    stack[0] = [SCNXTransaction new];
}
+ (void)lock { [Lock() lock]; }
+ (void)unlock { [Lock() unlock]; }
+ (CFTimeInterval)animationDuration { return SCNXTransaction.current.duration; }
+ (void)setAnimationDuration:(CFTimeInterval)duration { SCNXTransaction.current.duration = duration; }
+ (CAMediaTimingFunction *)animationTimingFunction { return SCNXTransaction.current.timing; }
+ (void)setAnimationTimingFunction:(CAMediaTimingFunction *)function { SCNXTransaction.current.timing = function; }
+ (BOOL)disableActions { return SCNXTransaction.current.disabled; }
+ (void)setDisableActions:(BOOL)disable { SCNXTransaction.current.disabled = disable; }
+ (void (^)(void))completionBlock { return SCNXTransaction.current.completion; }
+ (void)setCompletionBlock:(void (^)(void))block { SCNXTransaction.current.completion = block; }
+ (id)valueForKey:(NSString *)key {
    for (SCNXTransaction *transaction in Stack().reverseObjectEnumerator) if (transaction.values[key]) return transaction.values[key];
    return nil;
}
+ (void)setValue:(id)value forKey:(NSString *)key {
    SCNXTransaction *transaction = SCNXTransaction.current;
    if (!transaction.values) transaction.values = [NSMutableDictionary dictionary];
    transaction.values[key] = value;
}
@end
