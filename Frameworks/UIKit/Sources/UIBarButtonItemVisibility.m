// The visibility priority of bar button items. The constants' values were
// read from the system's library on Mac Catalyst 27.0 (Constants.tsv).

#import <UIKit/UIKit.h>
#import <objc/runtime.h>

const UIBarButtonItemVisibilityPriority UIBarButtonItemVisibilityPriorityStandard = 0;
const UIBarButtonItemVisibilityPriority UIBarButtonItemVisibilityPriorityLow = -250;
const UIBarButtonItemVisibilityPriority UIBarButtonItemVisibilityPriorityHigh = 250;

static const char UIBarButtonItemVisibilityPriorityKey;

@implementation UIBarButtonItem (UIBarButtonItemVisibility)

- (UIBarButtonItemVisibilityPriority)visibilityPriority {
    NSNumber *kept = objc_getAssociatedObject(self, &UIBarButtonItemVisibilityPriorityKey);
    return kept ? kept.integerValue : UIBarButtonItemVisibilityPriorityStandard;
}

- (void)setVisibilityPriority:(UIBarButtonItemVisibilityPriority)visibilityPriority {
    objc_setAssociatedObject(self, &UIBarButtonItemVisibilityPriorityKey, @(visibilityPriority), OBJC_ASSOCIATION_RETAIN_NONATOMIC);
    // A bar that has the item lays its items out again.
    self.hidden = self.hidden;
}

@end
