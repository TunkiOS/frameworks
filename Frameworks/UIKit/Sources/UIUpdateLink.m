#import <UIKit/UIKit.h>

// The update link factories, written in Objective-C so that Swift sees them
// as initializers, as it does the system's. Each makes a disabled link
// through the Swift body behind the private selector declared here; the
// convenience forms add their action at the phase before the commit.

NS_ASSUME_NONNULL_BEGIN

@interface UIUpdateLink (FactoryBodies)
- (instancetype)_compatInitWithView:(nullable UIView *)view windowScene:(nullable UIWindowScene *)windowScene;
@end

@implementation UIUpdateLink (UIUpdateLinkFactories)

+ (UIUpdateLink *)updateLinkForWindowScene:(UIWindowScene *)windowScene {
    return [[self alloc] _compatInitWithView:nil windowScene:windowScene];
}

+ (UIUpdateLink *)updateLinkForView:(UIView *)view {
    return [[self alloc] _compatInitWithView:view windowScene:nil];
}

@end

@implementation UIUpdateLink (Convenience)

- (void)addActionWithHandler:(void (^)(UIUpdateLink *updateLink, UIUpdateInfo *updateInfo))handler {
    [self addActionToPhase:UIUpdateActionPhase.beforeCATransactionCommit handler:handler];
}

- (void)addActionWithTarget:(id)target selector:(SEL)selector {
    [self addActionToPhase:UIUpdateActionPhase.beforeCATransactionCommit target:target selector:selector];
}

+ (UIUpdateLink *)updateLinkForWindowScene:(UIWindowScene *)windowScene actionHandler:(void (^)(UIUpdateLink *updateLink, UIUpdateInfo *updateInfo))handler {
    UIUpdateLink *link = [self updateLinkForWindowScene:windowScene];
    [link addActionWithHandler:handler];
    return link;
}

+ (UIUpdateLink *)updateLinkForWindowScene:(UIWindowScene *)windowScene actionTarget:(id)target selector:(SEL)selector {
    UIUpdateLink *link = [self updateLinkForWindowScene:windowScene];
    [link addActionWithTarget:target selector:selector];
    return link;
}

+ (UIUpdateLink *)updateLinkForView:(UIView *)view actionHandler:(void (^)(UIUpdateLink *updateLink, UIUpdateInfo *updateInfo))handler {
    UIUpdateLink *link = [self updateLinkForView:view];
    [link addActionWithHandler:handler];
    return link;
}

+ (UIUpdateLink *)updateLinkForView:(UIView *)view actionTarget:(id)target selector:(SEL)selector {
    UIUpdateLink *link = [self updateLinkForView:view];
    [link addActionWithTarget:target selector:selector];
    return link;
}

@end

NS_ASSUME_NONNULL_END
