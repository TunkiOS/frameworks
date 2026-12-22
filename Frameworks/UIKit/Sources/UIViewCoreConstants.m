#import <UIKit/UIKit.h>

// Values of the layout and transition constants the hand-written headers declare; the
// numbers and strings are those the system library exports.

const CGFloat UIViewNoIntrinsicMetric = -1;
const CGSize UILayoutFittingCompressedSize = {0, 0};
const CGSize UILayoutFittingExpandedSize = {10000, 10000};

UITransitionContextViewControllerKey const UITransitionContextFromViewControllerKey = @"UITransitionContextFromViewController";
UITransitionContextViewControllerKey const UITransitionContextToViewControllerKey = @"UITransitionContextToViewController";
UITransitionContextViewKey const UITransitionContextFromViewKey = @"UITransitionContextFromView";
UITransitionContextViewKey const UITransitionContextToViewKey = @"UITransitionContextToView";
