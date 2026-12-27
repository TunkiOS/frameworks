#import <UIKit/UIKit.h>

// `init`, or `initWithFrame:`, for the classes that make something other than an empty view with it. Every other view has UIView's, which
// asks for an empty frame, and every other controller UIViewController's, which asks for no nib. Each of them goes
// through the class's own initializer, so that a subclass which overrides that one is set up by `init` too.
//
// These are in Objective-C because a Swift class cannot override a convenience initializer.

@implementation UISlider (Making)

// QUIRK: a slider made with no frame is 100 by 34 points; observed on Mac Catalyst 27.0, pinned by
// runValueControlTests.
- (instancetype)init {
    return [self initWithFrame:CGRectMake(0, 0, 100, 34)];
}

@end

@implementation UIRefreshControl (Making)

// QUIRK: a new refresh control is 320 by 60 points, and a subclass's `initWithFrame:` has no part in it; observed on
// Mac Catalyst 27.0, pinned by runRefreshControlTests and runMadeViewTests.
- (instancetype)init {
    typedef id (*Initializer)(__attribute__((ns_consumed)) id, SEL, CGRect) __attribute__((ns_returns_retained));
    Initializer initializer = (Initializer)[UIRefreshControl instanceMethodForSelector:@selector(initWithFrame:)];
    return initializer(self, @selector(initWithFrame:), CGRectMake(0, 0, 320, 60));
}

@end

@implementation UITableViewCell (Making)

// QUIRK: a cell made with no style is asked for 320 by 44 points; observed on Mac Catalyst 27.0, pinned by
// runMadeViewTests.
- (instancetype)init {
    return [self initWithFrame:CGRectMake(0, 0, 320, 44)];
}

@end

@implementation UITableViewController (Making)

- (instancetype)init {
    return [self initWithStyle:UITableViewStylePlain];
}

@end

@implementation UICollectionView (Making)

// QUIRK: a collection view made with a frame only asks its own initializer for one with a nil layout, which raises
// unless a subclass gives a layout there; observed with a subclass on Mac Catalyst 27.0, pinned by runMadeViewTests and
// runMadeRaiseTests.
- (instancetype)initWithFrame:(CGRect)frame {
    UICollectionViewLayout *_Nullable none = nil;
    return [self initWithFrame:frame collectionViewLayout:(UICollectionViewLayout *_Nonnull)none];
}

@end

@implementation UIWindow (Making)

// A window made with no frame is as large as the screen.
- (instancetype)init {
    return [self initWithFrame:UIScreen.mainScreen.bounds];
}

@end

@implementation UICollectionViewDropProposal (Making)

// QUIRK: a list's proposal cannot be made without an operation; init raises NSInternalInconsistencyException, observed
// on Mac Catalyst 27.0, pinned by runMadeRaiseTests.
- (instancetype)init {
    [NSException raise:NSInternalInconsistencyException format:@"UICollectionViewDropProposal cannot be made with init; use initWithDropOperation:intent:."];
    return [self initWithDropOperation:UIDropOperationCancel];
}

@end

@implementation UITableViewDropProposal (Making)

// QUIRK: a list's proposal cannot be made without an operation; init raises NSInternalInconsistencyException, observed
// on Mac Catalyst 27.0, pinned by runMadeRaiseTests.
- (instancetype)init {
    [NSException raise:NSInternalInconsistencyException format:@"UITableViewDropProposal cannot be made with init; use initWithDropOperation:intent:."];
    return [self initWithDropOperation:UIDropOperationCancel];
}

@end
