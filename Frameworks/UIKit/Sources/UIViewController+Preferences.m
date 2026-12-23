#import <UIKit/UIKit.h>
#import <objc/runtime.h>

// The members of a controller that answer protocols it adopts (UIContentContainer, NSCoding and UIStateRestoring),
// written in Objective-C, where they are matched to the protocols more simply, beside the rest in
// UIViewController+Preferences.swift.

// The registration's own initializer, in UISceneAccessory.m.
@interface UISceneAccessoryRegistration (UIKitMaking)
- (instancetype)initForAccessory;
@end

@implementation UIViewController (UIKitProtocolAnswers)

- (void)viewWillTransitionToSize:(CGSize)size withTransitionCoordinator:(id<UIViewControllerTransitionCoordinator>)coordinator {
    for (UIViewController *child in self.childViewControllers) {
        [child viewWillTransitionToSize:[self sizeForChildContentContainer:child withParentContainerSize:size]
              withTransitionCoordinator:coordinator];
    }
}

- (void)willTransitionToTraitCollection:(UITraitCollection *)newCollection withTransitionCoordinator:(id<UIViewControllerTransitionCoordinator>)coordinator {
    for (UIViewController *child in self.childViewControllers) {
        [child willTransitionToTraitCollection:newCollection withTransitionCoordinator:coordinator];
    }
}

// QUIRK: the keys are the system's: UITitle, UIRestorationIdentifier, UIModalPresentationStyle,
// UIModalTransitionStyle, UIKeyAutomaticallyAdjustsScrollViewInsets and UIAutoresizesArchivedViewToFullSize;
// observed by archiving a controller on Mac Catalyst 27.0, pinned by testControllerArchiving.
- (void)encodeWithCoder:(NSCoder *)coder {
    if (self.title) [coder encodeObject:self.title forKey:@"UITitle"];
    if (self.restorationIdentifier) [coder encodeObject:self.restorationIdentifier forKey:@"UIRestorationIdentifier"];
    if (self.nibName) [coder encodeObject:self.nibName forKey:@"UINibName"];
    [coder encodeInteger:self.modalPresentationStyle forKey:@"UIModalPresentationStyle"];
    [coder encodeInteger:self.modalTransitionStyle forKey:@"UIModalTransitionStyle"];
    [coder encodeBool:self.automaticallyAdjustsScrollViewInsets forKey:@"UIKeyAutomaticallyAdjustsScrollViewInsets"];
    [coder encodeBool:YES forKey:@"UIAutoresizesArchivedViewToFullSize"];
}

- (void)applicationFinishedRestoringState {}

@end

#pragma clang diagnostic push
#pragma clang diagnostic ignored "-Wdeprecated-implementations"
#pragma clang diagnostic ignored "-Wdeprecated-declarations"

static char UIKitPopoverContentSizeKey;
static char UIKitFullScreenLayoutKey;

// Members from before iOS 7. Mac Catalyst does not offer them to Swift, so they are written here.
@implementation UIViewController (UIKitLegacyMembers)

// QUIRK: only portrait is accepted, though every orientation is supported; observed on Mac Catalyst 27.0,
// pinned by testControllerPreferences.
- (BOOL)shouldAutorotateToInterfaceOrientation:(UIInterfaceOrientation)toInterfaceOrientation {
    return toInterfaceOrientation == UIInterfaceOrientationPortrait;
}

- (void)willAnimateFirstHalfOfRotationToInterfaceOrientation:(UIInterfaceOrientation)toInterfaceOrientation duration:(NSTimeInterval)duration {}
- (void)didAnimateFirstHalfOfRotationToInterfaceOrientation:(UIInterfaceOrientation)toInterfaceOrientation {}
- (void)willAnimateSecondHalfOfRotationFromInterfaceOrientation:(UIInterfaceOrientation)fromInterfaceOrientation duration:(NSTimeInterval)duration {}
- (BOOL)automaticallyForwardAppearanceAndRotationMethodsToChildViewControllers { return YES; }

- (CGSize)contentSizeForViewInPopover {
    CGSize size = CGSizeZero;
    [objc_getAssociatedObject(self, &UIKitPopoverContentSizeKey) getValue:&size size:sizeof size];
    return size;
}

- (void)setContentSizeForViewInPopover:(CGSize)size {
    objc_setAssociatedObject(self, &UIKitPopoverContentSizeKey, [NSValue valueWithBytes:&size objCType:@encode(CGSize)], OBJC_ASSOCIATION_RETAIN_NONATOMIC);
}

- (UIViewController *)modalViewController { return self.presentedViewController; }

- (void)presentModalViewController:(UIViewController *)modalViewController animated:(BOOL)animated {
    [self presentViewController:modalViewController animated:animated completion:nil];
}

- (void)dismissModalViewControllerAnimated:(BOOL)animated {
    [self dismissViewControllerAnimated:animated completion:nil];
}

- (BOOL)wantsFullScreenLayout {
    return [objc_getAssociatedObject(self, &UIKitFullScreenLayoutKey) boolValue];
}

- (void)setWantsFullScreenLayout:(BOOL)wantsFullScreenLayout {
    objc_setAssociatedObject(self, &UIKitFullScreenLayoutKey, @(wantsFullScreenLayout), OBJC_ASSOCIATION_RETAIN_NONATOMIC);
}

- (void)viewWillUnload {}
- (void)viewDidUnload {}

@end

#pragma clang diagnostic pop

// A previewing registration that never previews: there is no pressure-sensitive touch here.
@interface UIKitInertPreviewingContext : NSObject <UIViewControllerPreviewing>
@property (nonatomic) CGRect sourceRect;
@property (nonatomic, readonly) UIGestureRecognizer *previewingGestureRecognizerForFailureRelationship;
@property (nonatomic, readonly) UIView *sourceView;
@property (nonatomic, readonly, weak) id<UIViewControllerPreviewingDelegate> delegate;
@end

@implementation UIKitInertPreviewingContext

// QUIRK: the context keeps the delegate and source view, has a null source rectangle, and offers a plain
// recognizer on no view; observed on Mac Catalyst 27.0, pinned by testControllerServices.
- (instancetype)initWithDelegate:(id<UIViewControllerPreviewingDelegate>)delegate sourceView:(UIView *)sourceView {
    self = [super init];
    if (self) {
        _delegate = delegate;
        _sourceView = sourceView;
        _sourceRect = CGRectNull;
        _previewingGestureRecognizerForFailureRelationship = [[UIGestureRecognizer alloc] initWithTarget:nil action:NULL];
    }
    return self;
}

@end

static char UIKitKeyCommandsKey;
static char UIKitFocusGroupKey;
static char UIKitRestoresFocusKey;
static char UIKitTrackingNameKey;
static char UIKitUnavailableConfigurationKey;
static char UIKitPropertiesUpdatedKey;
static char UIKitPropertiesNeededKey;
static char UIKitAlertSpringLoadedKey;
static char UIKitActionIdentifierKey;

@implementation UIViewController (UIKitControllerServices)

// QUIRK: a controller prefers its view for focus once the view is loaded, and nothing before; observed on Mac
// Catalyst 27.0, pinned by testControllerServices.
- (NSArray<id<UIFocusEnvironment>> *)preferredFocusEnvironments {
    UIView *view = self.viewIfLoaded;
    return view ? @[(id<UIFocusEnvironment>)view] : @[];
}

- (id<UIFocusEnvironment>)parentFocusEnvironment { return (id<UIFocusEnvironment>)self.viewIfLoaded.superview; }

- (id<UIFocusItemContainer>)focusItemContainer {
    UIView *view = self.viewIfLoaded;
    return [view respondsToSelector:@selector(focusItemContainer)] ? [(id)view focusItemContainer] : nil;
}

- (NSString *)focusGroupIdentifier { return objc_getAssociatedObject(self, &UIKitFocusGroupKey); }
- (void)setFocusGroupIdentifier:(NSString *)identifier { objc_setAssociatedObject(self, &UIKitFocusGroupKey, identifier, OBJC_ASSOCIATION_COPY_NONATOMIC); }

// QUIRK: a controller does not restore focus after transitions until told to; observed on Mac Catalyst 27.0,
// pinned by testControllerServices.
- (BOOL)restoresFocusAfterTransition { return [objc_getAssociatedObject(self, &UIKitRestoresFocusKey) boolValue]; }
- (void)setRestoresFocusAfterTransition:(BOOL)restores { objc_setAssociatedObject(self, &UIKitRestoresFocusKey, @(restores), OBJC_ASSOCIATION_RETAIN_NONATOMIC); }

- (void)setNeedsFocusUpdate {}
- (void)updateFocusIfNeeded {}
- (BOOL)shouldUpdateFocusInContext:(UIFocusUpdateContext *)context { return YES; }
- (void)didUpdateFocusInContext:(UIFocusUpdateContext *)context withAnimationCoordinator:(UIFocusAnimationCoordinator *)coordinator {}

// QUIRK: adding a command always appends it, even again, and removing takes away one equal command; there are
// none until one is added. Observed on Mac Catalyst 27.0, pinned by testControllerServices.
- (NSArray<UIKeyCommand *> *)keyCommands {
    NSArray *commands = objc_getAssociatedObject(self, &UIKitKeyCommandsKey);
    return commands ? [commands copy] : nil;
}

- (void)addKeyCommand:(UIKeyCommand *)keyCommand {
    NSMutableArray *commands = objc_getAssociatedObject(self, &UIKitKeyCommandsKey);
    if (!commands) {
        commands = [NSMutableArray array];
        objc_setAssociatedObject(self, &UIKitKeyCommandsKey, commands, OBJC_ASSOCIATION_RETAIN_NONATOMIC);
    }
    if (keyCommand) [commands addObject:keyCommand];
}

- (void)removeKeyCommand:(UIKeyCommand *)keyCommand {
    NSMutableArray *commands = objc_getAssociatedObject(self, &UIKitKeyCommandsKey);
    NSUInteger index = keyCommand ? [commands indexOfObject:keyCommand] : NSNotFound;
    if (index != NSNotFound) [commands removeObjectAtIndex:index];
}

- (NSString *)interactionActivityTrackingBaseName { return objc_getAssociatedObject(self, &UIKitTrackingNameKey); }
- (void)setInteractionActivityTrackingBaseName:(NSString *)name { objc_setAssociatedObject(self, &UIKitTrackingNameKey, name, OBJC_ASSOCIATION_COPY_NONATOMIC); }

- (NSExtensionContext *)extensionContext { return nil; }

- (UISearchDisplayController *)searchDisplayController { return nil; }

- (id<UIViewControllerPreviewing>)registerForPreviewingWithDelegate:(id<UIViewControllerPreviewingDelegate>)delegate sourceView:(UIView *)sourceView {
    return [[UIKitInertPreviewingContext alloc] initWithDelegate:delegate sourceView:sourceView];
}

- (void)unregisterForPreviewingWithContext:(id<UIViewControllerPreviewing>)previewing {}

- (NSArray<id<UIPreviewActionItem>> *)previewActionItems { return @[]; }

- (id<UIContentConfiguration>)contentUnavailableConfiguration { return objc_getAssociatedObject(self, &UIKitUnavailableConfigurationKey); }

// QUIRK: setting the configuration does not ask for an update; observed on Mac Catalyst 27.0, pinned by
// testControllerServices.
- (void)setContentUnavailableConfiguration:(id<UIContentConfiguration>)configuration {
    objc_setAssociatedObject(self, &UIKitUnavailableConfigurationKey, [(id)configuration copy], OBJC_ASSOCIATION_RETAIN_NONATOMIC);
}

- (UIContentUnavailableConfigurationState *)contentUnavailableConfigurationState {
    return [[UIContentUnavailableConfigurationState alloc] initWithTraitCollection:self.traitCollection];
}

- (void)setNeedsUpdateContentUnavailableConfiguration {
    [self updateContentUnavailableConfigurationUsingState:self.contentUnavailableConfigurationState];
}

- (void)updateContentUnavailableConfigurationUsingState:(UIContentUnavailableConfigurationState *)state {}

- (void)setNeedsUpdateProperties { objc_setAssociatedObject(self, &UIKitPropertiesNeededKey, @YES, OBJC_ASSOCIATION_RETAIN_NONATOMIC); }

- (void)updateProperties {}

// QUIRK: the first call updates even when nothing was asked for; observed on Mac Catalyst 27.0, pinned by
// testControllerServices.
- (void)updatePropertiesIfNeeded {
    BOOL never = objc_getAssociatedObject(self, &UIKitPropertiesUpdatedKey) == nil;
    BOOL asked = [objc_getAssociatedObject(self, &UIKitPropertiesNeededKey) boolValue];
    if (!never && !asked) return;
    objc_setAssociatedObject(self, &UIKitPropertiesUpdatedKey, @YES, OBJC_ASSOCIATION_RETAIN_NONATOMIC);
    objc_setAssociatedObject(self, &UIKitPropertiesNeededKey, nil, OBJC_ASSOCIATION_RETAIN_NONATOMIC);
    [self updateProperties];
}

- (UIViewController *)childViewControllerForTouchBar { return nil; }

- (void)setNeedsTouchBarUpdate {}

- (UISceneAccessoryRegistration *)registerSceneAccessory:(UISceneAccessory *)accessory {
    return [[UISceneAccessoryRegistration alloc] initForAccessory];
}

- (void)unregisterSceneAccessory:(UISceneAccessoryRegistration *)registration {}

@end

// A presentation controller's focus answers: it prefers the controller it presents.
@implementation UIPresentationController (UIKitPresentationFocus)

// QUIRK: a presentation controller prefers its presented controller for focus; observed on Mac Catalyst 27.0,
// pinned by testControllerServices.
- (NSArray<id<UIFocusEnvironment>> *)preferredFocusEnvironments {
    UIViewController *presented = self.presentedViewController;
    return presented ? @[(id<UIFocusEnvironment>)presented] : @[];
}

- (id<UIFocusEnvironment>)parentFocusEnvironment { return (id<UIFocusEnvironment>)self.containerView.superview; }
- (id<UIFocusItemContainer>)focusItemContainer { return nil; }
- (void)setNeedsFocusUpdate {}
- (void)updateFocusIfNeeded {}
- (BOOL)shouldUpdateFocusInContext:(UIFocusUpdateContext *)context { return YES; }
- (void)didUpdateFocusInContext:(UIFocusUpdateContext *)context withAnimationCoordinator:(UIFocusAnimationCoordinator *)coordinator {}

@end

// The search controller's own transition answers, for when it presents itself.
@implementation UISearchController (UIKitSearchTransition)

// QUIRK: the search controller's own transition takes no time; observed on Mac Catalyst 27.0, pinned by
// testControllerServices.
- (NSTimeInterval)transitionDuration:(id<UIViewControllerContextTransitioning>)transitionContext { return 0; }

- (void)animateTransition:(id<UIViewControllerContextTransitioning>)transitionContext {
    UIView *to = [transitionContext viewForKey:UITransitionContextToViewKey];
    UIViewController *toController = [transitionContext viewControllerForKey:UITransitionContextToViewControllerKey];
    if (to) {
        to.frame = toController ? [transitionContext finalFrameForViewController:toController] : transitionContext.containerView.bounds;
        [transitionContext.containerView addSubview:to];
    }
    [transitionContext completeTransition:!transitionContext.transitionWasCancelled];
}

@end

// Alerts and actions as spring-loading and accessibility see them.
@implementation UIAlertController (UIKitSpringLoading)

- (BOOL)isSpringLoaded { return [objc_getAssociatedObject(self, &UIKitAlertSpringLoadedKey) boolValue]; }
- (void)setSpringLoaded:(BOOL)springLoaded { objc_setAssociatedObject(self, &UIKitAlertSpringLoadedKey, @(springLoaded), OBJC_ASSOCIATION_RETAIN_NONATOMIC); }

@end

@implementation UIAlertAction (UIKitAccessibilityIdentification)

// QUIRK: a copy of an action does not carry its identifier; observed on Mac Catalyst 27.0, pinned by
// testControllerServices.
- (NSString *)accessibilityIdentifier { return objc_getAssociatedObject(self, &UIKitActionIdentifierKey); }
- (void)setAccessibilityIdentifier:(NSString *)identifier { objc_setAssociatedObject(self, &UIKitActionIdentifierKey, identifier, OBJC_ASSOCIATION_COPY_NONATOMIC); }

@end
