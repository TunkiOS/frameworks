#import <UIKit/UIImageView.h>

// Symbol effects are not animated: there is nothing to add or remove, so each
// call only finishes at once, and a content transition shows the new image.
@implementation UIImageView (UIImageViewSymbolEffects)

- (void)addSymbolEffect:(id)symbolEffect { [self addSymbolEffect:symbolEffect options:nil animated:YES completion:nil]; }
- (void)addSymbolEffect:(id)symbolEffect options:(id)options { [self addSymbolEffect:symbolEffect options:options animated:YES completion:nil]; }
- (void)addSymbolEffect:(id)symbolEffect options:(id)options animated:(BOOL)animated { [self addSymbolEffect:symbolEffect options:options animated:animated completion:nil]; }
- (void)addSymbolEffect:(id)symbolEffect options:(id)options animated:(BOOL)animated completion:(void (^)(void))completionHandler {
    if (completionHandler != nil) completionHandler();
}

- (void)removeSymbolEffectOfType:(id)symbolEffect { [self removeSymbolEffectOfType:symbolEffect options:nil animated:YES completion:nil]; }
- (void)removeSymbolEffectOfType:(id)symbolEffect options:(id)options { [self removeSymbolEffectOfType:symbolEffect options:options animated:YES completion:nil]; }
- (void)removeSymbolEffectOfType:(id)symbolEffect options:(id)options animated:(BOOL)animated { [self removeSymbolEffectOfType:symbolEffect options:options animated:animated completion:nil]; }
- (void)removeSymbolEffectOfType:(id)symbolEffect options:(id)options animated:(BOOL)animated completion:(void (^)(void))completionHandler {
    if (completionHandler != nil) completionHandler();
}

- (void)removeAllSymbolEffects {}
- (void)removeAllSymbolEffectsWithOptions:(id)options {}
- (void)removeAllSymbolEffectsWithOptions:(id)options animated:(BOOL)animated {}

- (void)setSymbolImage:(UIImage *)symbolImage withContentTransition:(id)transition { [self setSymbolImage:symbolImage withContentTransition:transition options:nil completion:nil]; }
- (void)setSymbolImage:(UIImage *)symbolImage withContentTransition:(id)transition options:(id)options { [self setSymbolImage:symbolImage withContentTransition:transition options:options completion:nil]; }
- (void)setSymbolImage:(UIImage *)symbolImage withContentTransition:(id)transition options:(id)options completion:(void (^)(void))completionHandler {
    self.image = symbolImage;
    if (completionHandler != nil) completionHandler();
}

@end
