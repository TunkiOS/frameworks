#import <UIKit/UIKit.h>

// Written here: the count is declared as NSUInteger and taken as a signed number, as the system's
// UIKit takes it (the method's type encoding there is @24@0:8q16), and Swift writes a method's
// encoding from its declared type.
#pragma clang diagnostic push
#pragma clang diagnostic ignored "-Wmismatched-parameter-types"
@implementation UIBarButtonItemBadge (UIBarButtonItemBadgeCount)

+ (instancetype)badgeWithCount:(NSInteger)count {
    return [self _compatBadgeWithSignedCount:count];
}

@end
#pragma clang diagnostic pop
