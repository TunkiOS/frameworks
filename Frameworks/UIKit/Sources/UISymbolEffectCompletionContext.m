#import <UIKit/UIKit.h>

// The record a completion handler gets. It is made only inside UIKit, through
// the initializer below, and never changes afterwards.
@interface UISymbolEffectCompletionContext ()
- (instancetype)_initFinished:(BOOL)finished sender:(nullable id)sender effect:(nullable NSSymbolEffect *)effect contentTransition:(nullable NSSymbolContentTransition *)contentTransition;
@end

@implementation UISymbolEffectCompletionContext {
    BOOL _finished;
    __weak id _sender;
    NSSymbolEffect *_effect;
    NSSymbolContentTransition *_contentTransition;
}

- (instancetype)_initFinished:(BOOL)finished sender:(id)sender effect:(NSSymbolEffect *)effect contentTransition:(NSSymbolContentTransition *)contentTransition {
    if ((self = [super init])) {
        _finished = finished;
        _sender = sender;
        _effect = effect;
        _contentTransition = contentTransition;
    }
    return self;
}

- (BOOL)isFinished { return _finished; }
- (id)sender { return _sender; }
- (NSSymbolEffect *)effect { return _effect; }
- (NSSymbolContentTransition *)contentTransition { return _contentTransition; }

@end
