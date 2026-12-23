#import <UIKit/UIKit.h>

// A page view controller keeps the shown pages as its children, their views laid side by side in its view, and
// turns pages by asking its data source for the neighbours. Pages change at once; there is no curl or scroll
// animation. Curling pages are turned by a pan or a tap; scrolling ones by the app.

@implementation UIPageViewController {
    UIPageViewControllerTransitionStyle _style;
    UIPageViewControllerNavigationOrientation _orientation;
    UIPageViewControllerSpineLocation _spine;
    NSArray<UIViewController *> *_pages;
    NSArray<UIGestureRecognizer *> *_recognizers;
}

@synthesize delegate = _delegate, dataSource = _dataSource, doubleSided = _doubleSided;

// QUIRK: scrolling pages have no spine and no recognizers; curling ones have their spine at the leading edge
// unless the options say otherwise, are double-sided with it in the middle, and have a pan and a tap
// recognizer; observed on Mac Catalyst 27.0, pinned by testPageViewController.
- (instancetype)initWithTransitionStyle:(UIPageViewControllerTransitionStyle)style navigationOrientation:(UIPageViewControllerNavigationOrientation)navigationOrientation options:(NSDictionary<UIPageViewControllerOptionsKey, id> *)options {
    self = [super initWithNibName:nil bundle:nil];
    if (!self) return nil;
    _style = style;
    _orientation = navigationOrientation;
    _pages = @[];
    if (style == UIPageViewControllerTransitionStylePageCurl) {
        NSNumber *spine = options[UIPageViewControllerOptionSpineLocationKey];
        _spine = spine ? (UIPageViewControllerSpineLocation)spine.integerValue : UIPageViewControllerSpineLocationMin;
        _doubleSided = _spine == UIPageViewControllerSpineLocationMid;
        _recognizers = @[[[UIPanGestureRecognizer alloc] initWithTarget:self action:@selector(turnWithPan:)],
                         [[UITapGestureRecognizer alloc] initWithTarget:self action:@selector(turnWithTap:)]];
    } else {
        _spine = UIPageViewControllerSpineLocationNone;
        _recognizers = @[];
    }
    return self;
}

- (instancetype)initWithCoder:(NSCoder *)coder {
    return [self initWithTransitionStyle:UIPageViewControllerTransitionStyleScroll
                   navigationOrientation:UIPageViewControllerNavigationOrientationHorizontal options:nil];
}

- (instancetype)initWithNibName:(NSString *)nibNameOrNil bundle:(NSBundle *)nibBundleOrNil {
    return [self initWithTransitionStyle:UIPageViewControllerTransitionStyleScroll
                   navigationOrientation:UIPageViewControllerNavigationOrientationHorizontal options:nil];
}

- (UIPageViewControllerTransitionStyle)transitionStyle { return _style; }
- (UIPageViewControllerNavigationOrientation)navigationOrientation { return _orientation; }
- (UIPageViewControllerSpineLocation)spineLocation { return _spine; }
- (NSArray<UIGestureRecognizer *> *)gestureRecognizers { return _recognizers; }
- (NSArray<UIViewController *> *)viewControllers { return _pages; }

// How many pages show at once.
- (NSUInteger)requiredPageCount {
    if (_style == UIPageViewControllerTransitionStyleScroll) return 1;
    return (_spine == UIPageViewControllerSpineLocationMid || _doubleSided) ? 2 : 1;
}

static NSString *SpineName(UIPageViewControllerSpineLocation spine) {
    switch (spine) {
    case UIPageViewControllerSpineLocationNone: return @"UIPageViewControllerSpineLocationNone";
    case UIPageViewControllerSpineLocationMin: return @"UIPageViewControllerSpineLocationMin";
    case UIPageViewControllerSpineLocationMid: return @"UIPageViewControllerSpineLocationMid";
    case UIPageViewControllerSpineLocationMax: return @"UIPageViewControllerSpineLocationMax";
    }
    return @"";
}

// QUIRK: the wrong number of pages raises NSInvalidArgumentException, and the completion runs only once the
// view is loaded; observed on Mac Catalyst 27.0, pinned by testPageViewController.
- (void)setViewControllers:(NSArray<UIViewController *> *)viewControllers direction:(UIPageViewControllerNavigationDirection)direction animated:(BOOL)animated completion:(void (^)(BOOL))completion {
    NSArray<UIViewController *> *pages = viewControllers ?: @[];
    NSUInteger required = [self requiredPageCount];
    if (pages.count != required) {
        if (_style == UIPageViewControllerTransitionStyleScroll) {
            [NSException raise:NSInvalidArgumentException format:@"The number of view controllers provided (%lu) doesn't match the number required (%lu) for the requested transition",
                (unsigned long)pages.count, (unsigned long)required];
        } else {
            [NSException raise:NSInvalidArgumentException format:@"The number of provided view controllers (%lu) doesn't match the number required (%lu) for the requested spine location (%@)",
                (unsigned long)pages.count, (unsigned long)required, SpineName(_spine)];
        }
        return;
    }
    [self showPages:pages];
    if (completion && self.isViewLoaded) completion(YES);
}

- (void)showPages:(NSArray<UIViewController *> *)pages {
    for (UIViewController *old in _pages) {
        if ([pages containsObject:old]) continue;
        [old willMoveToParentViewController:nil];
        if (old.isViewLoaded) [old.view removeFromSuperview];
        [old removeFromParentViewController];
    }
    NSArray<UIViewController *> *previous = _pages;
    _pages = [pages copy];
    for (UIViewController *page in _pages) {
        if (![previous containsObject:page]) {
            [self addChildViewController:page];
            [page didMoveToParentViewController:self];
        }
    }
    if (self.isViewLoaded) [self placePages];
}

// The pages' views share the view's bounds: one fills it, two split it along the spine.
- (void)placePages {
    CGRect bounds = self.view.bounds;
    NSUInteger count = _pages.count;
    [_pages enumerateObjectsUsingBlock:^(UIViewController *page, NSUInteger index, BOOL *stop) {
        CGRect frame = bounds;
        if (count == 2) {
            if (self->_orientation == UIPageViewControllerNavigationOrientationHorizontal) {
                frame.size.width /= 2;
                frame.origin.x += frame.size.width * index;
            } else {
                frame.size.height /= 2;
                frame.origin.y += frame.size.height * index;
            }
        }
        UIView *view = page.view;
        view.frame = frame;
        view.autoresizingMask = UIViewAutoresizingFlexibleWidth | UIViewAutoresizingFlexibleHeight;
        if (view.superview != self.view) [self.view addSubview:view];
    }];
}

- (void)viewDidLoad {
    [super viewDidLoad];
    for (UIGestureRecognizer *recognizer in _recognizers) [self.view addGestureRecognizer:recognizer];
    [self placePages];
}

// Turns a page the way given, asking the data source for the neighbours and telling the delegate.
- (BOOL)turnPage:(UIPageViewControllerNavigationDirection)direction {
    id<UIPageViewControllerDataSource> source = _dataSource;
    NSMutableArray<UIViewController *> *next = [NSMutableArray array];
    if (direction == UIPageViewControllerNavigationDirectionForward) {
        UIViewController *from = _pages.lastObject;
        for (NSUInteger i = 0; i < [self requiredPageCount] && from; i++) {
            from = [source pageViewController:self viewControllerAfterViewController:from];
            if (from) [next addObject:from];
        }
    } else {
        UIViewController *from = _pages.firstObject;
        for (NSUInteger i = 0; i < [self requiredPageCount] && from; i++) {
            from = [source pageViewController:self viewControllerBeforeViewController:from];
            if (from) [next insertObject:from atIndex:0];
        }
    }
    if (next.count != [self requiredPageCount]) return NO;
    id<UIPageViewControllerDelegate> delegate = _delegate;
    if ([delegate respondsToSelector:@selector(pageViewController:willTransitionToViewControllers:)]) {
        [delegate pageViewController:self willTransitionToViewControllers:next];
    }
    NSArray<UIViewController *> *previous = _pages;
    [self showPages:next];
    if ([delegate respondsToSelector:@selector(pageViewController:didFinishAnimating:previousViewControllers:transitionCompleted:)]) {
        [delegate pageViewController:self didFinishAnimating:YES previousViewControllers:previous transitionCompleted:YES];
    }
    return YES;
}

// Whether a point on the view lies in its forward half.
- (BOOL)isForward:(CGPoint)point {
    CGRect bounds = self.view.bounds;
    if (_orientation == UIPageViewControllerNavigationOrientationVertical) return point.y > CGRectGetMidY(bounds);
    BOOL rightToLeft = self.view.effectiveUserInterfaceLayoutDirection == UIUserInterfaceLayoutDirectionRightToLeft;
    return (point.x > CGRectGetMidX(bounds)) != rightToLeft;
}

- (void)turnWithTap:(UITapGestureRecognizer *)tap {
    if (tap.state != UIGestureRecognizerStateEnded) return;
    BOOL forward = [self isForward:[tap locationInView:self.view]];
    [self turnPage:forward ? UIPageViewControllerNavigationDirectionForward : UIPageViewControllerNavigationDirectionReverse];
}

- (void)turnWithPan:(UIPanGestureRecognizer *)pan {
    if (pan.state != UIGestureRecognizerStateEnded) return;
    CGPoint moved = [pan translationInView:self.view];
    CGFloat along = _orientation == UIPageViewControllerNavigationOrientationVertical ? moved.y : moved.x;
    if (_orientation == UIPageViewControllerNavigationOrientationHorizontal
        && self.view.effectiveUserInterfaceLayoutDirection == UIUserInterfaceLayoutDirectionRightToLeft) along = -along;
    if (along == 0) return;
    [self turnPage:along < 0 ? UIPageViewControllerNavigationDirectionForward : UIPageViewControllerNavigationDirectionReverse];
}

@end
