#import <UIKit/UIKit.h>

// The names of the sheet detents and the sheet's special values, as the system's library exports them.
NSString *const UISheetPresentationControllerDetentIdentifierMedium = @"com.apple.UIKit.medium";
NSString *const UISheetPresentationControllerDetentIdentifierLarge = @"com.apple.UIKit.large";
const CGFloat UISheetPresentationControllerDetentInactive = CGFLOAT_MAX;
const CGFloat UISheetPresentationControllerAutomaticDimension = CGFLOAT_MAX;

// A presentation controller's answers as a content container. Written here, beside the controller's own in
// NSLayoutAnchor.m, as the protocol's members are matched more simply in Objective-C.
@implementation UIPresentationController (UIKitPresentationContentContainer)

// QUIRK: zero, whatever the presented controller prefers; observed on Mac Catalyst 27.0, pinned by
// testPresentationKinds.
- (CGSize)preferredContentSize {
    return CGSizeZero;
}

- (void)preferredContentSizeDidChangeForChildContentContainer:(id<UIContentContainer>)container {}

- (void)systemLayoutFittingSizeDidChangeForChildContentContainer:(id<UIContentContainer>)container {}

- (CGSize)sizeForChildContentContainer:(id<UIContentContainer>)container withParentContainerSize:(CGSize)parentSize {
    return parentSize;
}

- (void)viewWillTransitionToSize:(CGSize)size withTransitionCoordinator:(id<UIViewControllerTransitionCoordinator>)coordinator {
    UIViewController *presented = self.presentedViewController;
    [presented viewWillTransitionToSize:[self sizeForChildContentContainer:presented withParentContainerSize:size]
              withTransitionCoordinator:coordinator];
}

- (void)willTransitionToTraitCollection:(UITraitCollection *)newCollection withTransitionCoordinator:(id<UIViewControllerTransitionCoordinator>)coordinator {
    [self.presentedViewController willTransitionToTraitCollection:newCollection withTransitionCoordinator:coordinator];
}

@end
