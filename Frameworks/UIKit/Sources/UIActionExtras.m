#import <UIKit/UIKit.h>
#import <objc/message.h>

@implementation UIAction (UIActionTextCapture)

// QUIRK: the action is titled "Scan Text"; observed on Mac Catalyst 27.0,
// pinned by testActionExtras.
+ (instancetype)captureTextFromCameraActionForResponder:(UIResponder<UIKeyInput> *)responder identifier:(UIActionIdentifier)identifier {
    __weak UIResponder *weakResponder = responder;
    return [self actionWithTitle:@"Scan Text"
                           image:[UIImage systemImageNamed:@"text.viewfinder"]
                      identifier:identifier
                         handler:^(__kindof UIAction *action) {
        UIResponder *target = weakResponder;
        SEL capture = NSSelectorFromString(@"captureTextFromCamera:");
        if ([target respondsToSelector:capture]) {
            ((void (*)(id, SEL, id))objc_msgSend)(target, capture, action);
        }
    }];
}

@end

@implementation UIBarButtonItem (UIBarButtonItemSymbolEffects)

- (void)addSymbolEffect:(NSSymbolEffect *)symbolEffect {}
- (void)addSymbolEffect:(NSSymbolEffect *)symbolEffect options:(NSSymbolEffectOptions *)options {}
- (void)addSymbolEffect:(NSSymbolEffect *)symbolEffect options:(NSSymbolEffectOptions *)options animated:(BOOL)animated {}
- (void)removeSymbolEffectOfType:(NSSymbolEffect *)symbolEffect {}
- (void)removeSymbolEffectOfType:(NSSymbolEffect *)symbolEffect options:(NSSymbolEffectOptions *)options {}
- (void)removeSymbolEffectOfType:(NSSymbolEffect *)symbolEffect options:(NSSymbolEffectOptions *)options animated:(BOOL)animated {}
- (void)removeAllSymbolEffects {}
- (void)removeAllSymbolEffectsWithOptions:(NSSymbolEffectOptions *)options {}
- (void)removeAllSymbolEffectsWithOptions:(NSSymbolEffectOptions *)options animated:(BOOL)animated {}

- (void)setSymbolImage:(UIImage *)symbolImage withContentTransition:(NSSymbolContentTransition *)transition {
    self.image = symbolImage;
}

- (void)setSymbolImage:(UIImage *)symbolImage withContentTransition:(NSSymbolContentTransition *)transition options:(NSSymbolEffectOptions *)options {
    self.image = symbolImage;
}

@end
