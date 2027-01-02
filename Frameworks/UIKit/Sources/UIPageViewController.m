#import <UIKit/UIKit.h>

// A page view controller keeps the shown pages as its children, their views laid side by side in its view, and
// turns pages by asking its data source for the neighbours. Pages change at once, or slide over when the change is
// animated, curling ones too. Curling pages are turned by a pan or a tap; scrolling ones by the app.

@implementation UIPageViewController {
    UIPageViewControllerTransitionStyle _style;
    UIPageViewControllerNavigationOrientation _orientation;
    UIPageViewControllerSpineLocation _spine;
    NSArray<UIViewController *> *_pages;
    NSArray<UIGestureRecognizer *> *_recognizers;
    CGFloat _spacing;
    /// Ends the animated change that goes on, saying whether it came to its end, and what waits for that.
    void (^_turning)(BOOL finished);
    /// The changes that wait, each of which starts or is told that it does not.
    NSMutableArray<void (^)(BOOL starts)> *_waiting;
    /// Whether a change is being ended for another one.
    BOOL _interrupts;
    /// Whether the pages are to hear of an animated change as the run loop goes on.
    BOOL _pending;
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
    _spacing = [options[UIPageViewControllerOptionInterPageSpacingKey] doubleValue];
    [self setUpStyle:style spine:options[UIPageViewControllerOptionSpineLocationKey]];
    return self;
}

- (void)setUpStyle:(UIPageViewControllerTransitionStyle)style spine:(NSNumber *)spine {
    if (style == UIPageViewControllerTransitionStylePageCurl) {
        _spine = spine ? (UIPageViewControllerSpineLocation)spine.integerValue : UIPageViewControllerSpineLocationMin;
        _doubleSided = _spine == UIPageViewControllerSpineLocationMid;
        _recognizers = @[[[UIPanGestureRecognizer alloc] initWithTarget:self action:@selector(turnWithPan:)],
                         [[UITapGestureRecognizer alloc] initWithTarget:self action:@selector(turnWithTap:)]];
    } else {
        _spine = UIPageViewControllerSpineLocationNone;
        _recognizers = @[];
    }
}

// QUIRK: the keys, which are not documented, and that a missing style is the curl with its spine at the leading edge;
// observed by archiving page view controllers and by reading one from a coder of the test's own on Mac Catalyst 27.0,
// pinned by runPageControllerDefaultTests.
- (instancetype)initWithCoder:(NSCoder *)coder {
    self = [super initWithCoder:coder];
    if (!self) return nil;
    _style = (UIPageViewControllerTransitionStyle)[coder decodeIntegerForKey:@"UITransitionStyle"];
    _orientation = (UIPageViewControllerNavigationOrientation)[coder decodeIntegerForKey:@"UINavigationOrientation"];
    NSNumber *spine = [coder containsValueForKey:@"UISpineLocation"] ? @([coder decodeIntegerForKey:@"UISpineLocation"]) : nil;
    [self setUpStyle:_style spine:spine];
    if ([coder containsValueForKey:@"UIDoubleSided"]) _doubleSided = [coder decodeBoolForKey:@"UIDoubleSided"];
    _spacing = [coder decodeIntegerForKey:@"UIPageSpacing"];
    NSArray *pages = [coder decodeObjectForKey:@"UIViewControllers"];
    _pages = [pages isKindOfClass:NSArray.class] ? [pages copy] : @[];
    for (UIViewController *page in _pages) {
        if (![self.childViewControllers containsObject:page]) [self addChildViewController:page];
    }
    return self;
}

- (void)encodeWithCoder:(NSCoder *)coder {
    [super encodeWithCoder:coder];
    [coder encodeInteger:_style forKey:@"UITransitionStyle"];
    [coder encodeInteger:_orientation forKey:@"UINavigationOrientation"];
    [coder encodeInteger:_spine forKey:@"UISpineLocation"];
    [coder encodeBool:_doubleSided forKey:@"UIDoubleSided"];
    [coder encodeInteger:(NSInteger)_spacing forKey:@"UIPageSpacing"];
    [coder encodeObject:_pages forKey:@"UIViewControllers"];
}

// QUIRK: made with no style, by init or for a nib, a page view controller curls; observed on Mac Catalyst 27.0, pinned
// by runPageControllerDefaultTests.
- (instancetype)initWithNibName:(NSString *)nibNameOrNil bundle:(NSBundle *)nibBundleOrNil {
    return [self initWithTransitionStyle:UIPageViewControllerTransitionStylePageCurl
                   navigationOrientation:UIPageViewControllerNavigationOrientationHorizontal options:nil];
}

- (UIPageViewControllerTransitionStyle)transitionStyle { return _style; }
- (UIPageViewControllerNavigationOrientation)navigationOrientation { return _orientation; }
- (UIPageViewControllerSpineLocation)spineLocation { return _spine; }
- (NSArray<UIGestureRecognizer *> *)gestureRecognizers { return _recognizers; }
- (NSArray<UIViewController *> *)viewControllers { return _pages; }

// QUIRK: the pages get their appearance callbacks from this controller, which says it does not forward its own; observed
// on Mac Catalyst 27.0, pinned by runPageControllerDefaultTests. They appear and disappear with it (the children below),
// and with a page turned while it is on screen (showPages:animated:tells:).
//
// QUIRK: pages that are to scroll and have not begun to hear nothing as this controller goes: the old one hears that it
// disappears once the change is over, and the new one that it appears as this controller is back; observed on Mac Catalyst
// 27.0, pinned by runInterruptedPageTests.
- (BOOL)shouldAutomaticallyForwardAppearanceMethods { return NO; }
- (NSArray<UIViewController *> *)_compatAppearingChildren { return _pending ? @[] : self.childViewControllers; }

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
    [self turnToPages:pages direction:direction animated:animated completion:completion];
}

// How long a curl and a scroll take.
static const NSTimeInterval curlDuration = 0.4, scrollDuration = 0.3;

// Shows other pages, sliding them in when the change is animated and seen. A change that comes meanwhile ends the one that
// goes on, whose completion hears that it did not finish.
//
// QUIRK: an animated change of curling pages waits for the one that goes on instead; observed on Mac Catalyst 27.0, pinned
// by runPageTurnTests. One that is not animated ends it, and those that wait are not made, which their completions hear; the
// system has those begin and end in the call, and tells one of them that it finished.
- (void)turnToPages:(NSArray<UIViewController *> *)pages direction:(UIPageViewControllerNavigationDirection)direction animated:(BOOL)animated completion:(void (^)(BOOL))completion {
    BOOL curls = _style == UIPageViewControllerTransitionStylePageCurl;
    // What a completion asks for as its change is ended is shown at once: the change that ended it comes after.
    if (_interrupts) animated = NO;
    if (_turning && curls && animated) {
        if (!_waiting) _waiting = [NSMutableArray array];
        __weak UIPageViewController *weakSelf = self;
        [_waiting addObject:^(BOOL starts) {
            UIPageViewController *me = weakSelf;
            if (me && starts && [me _compatIsShown]) return [me turnToPages:pages direction:direction animated:YES completion:completion];
            // Off screen the page is there as this controller is back, and appears with it.
            if (starts) [me showPages:pages animated:NO tells:NO];
            if (completion) completion(NO);
        }];
        return;
    }
    if (_turning) {
        NSArray<void (^)(BOOL)> *waiting = _waiting;
        _waiting = nil;
        _interrupts = YES;
        _turning(NO);
        for (void (^change)(BOOL) in waiting) change(NO);
        _interrupts = NO;
    }
    if (!animated || ![self _compatIsShown] || _pages.count == 0 || [_pages isEqualToArray:pages]) {
        [self showPages:pages animated:animated tells:YES];
        if (completion && self.isViewLoaded) completion(YES);
        return;
    }
    [self slideToPages:pages direction:direction completion:completion];
}

// Slides other pages in beside the ones that show, which go along and leave.
//
// QUIRK: the list of pages changes in the call. Curling, both hear then that they will appear and disappear, and that they
// move once it is over. Scrolling, the one that leaves hears that it will move, and the other that it did, in the call, and
// of their appearance as the run loop goes on. The completion is called after the appearance, and before a scrolling page
// has moved out. A curl that ends out of the window did not finish, whatever its time, and a scroll did. Observed on Mac
// Catalyst 27.0, pinned by runPageTurnTests and runInterruptedPageTests.
- (void)slideToPages:(NSArray<UIViewController *> *)pages direction:(UIPageViewControllerNavigationDirection)direction completion:(void (^)(BOOL))completion {
    BOOL curls = _style == UIPageViewControllerTransitionStylePageCurl;
    NSArray<UIViewController *> *old = _pages;
    NSPredicate *isNew = [NSPredicate predicateWithBlock:^BOOL(id page, NSDictionary *bindings) { return ![old containsObject:page]; }];
    NSPredicate *isGone = [NSPredicate predicateWithBlock:^BOOL(id page, NSDictionary *bindings) { return ![pages containsObject:page]; }];
    NSArray<UIViewController *> *arriving = [pages filteredArrayUsingPredicate:isNew], *leaving = [old filteredArrayUsingPredicate:isGone];
    _pages = [pages copy];
    if (!curls) for (UIViewController *page in leaving) [page willMoveToParentViewController:nil];
    for (UIViewController *page in arriving) {
        if (curls) [page beginAppearanceTransition:YES animated:YES];
        [self addChildViewController:page];
        [page didMoveToParentViewController:self];
        [page loadViewIfNeeded];
    }
    if (curls) for (UIViewController *page in leaving) [page beginAppearanceTransition:NO animated:YES];
    BOOL vertical = _orientation == UIPageViewControllerNavigationOrientationVertical;
    BOOL rightToLeft = self.view.effectiveUserInterfaceLayoutDirection == UIUserInterfaceLayoutDirectionRightToLeft;
    CGFloat way = (direction == UIPageViewControllerNavigationDirectionForward) != (rightToLeft && !vertical) ? 1 : -1;
    CGSize size = self.view.bounds.size;
    CGAffineTransform away = vertical ? CGAffineTransformMakeTranslation(0, way * (size.height + _spacing)) : CGAffineTransformMakeTranslation(way * (size.width + _spacing), 0);
    __weak UIPageViewController *weakSelf = self;
    __block BOOL began = NO, unseen = NO;
    _pending = !curls;
    dispatch_block_t begin = ^{
        if (began) return;
        began = YES;
        UIPageViewController *me = weakSelf;
        if (!me) return;
        me->_pending = NO;
        unseen = !curls && ![me _compatIsShown];
        if (!curls && !unseen) {
            for (UIViewController *page in arriving) [page beginAppearanceTransition:YES animated:YES];
            for (UIViewController *page in leaving) [page beginAppearanceTransition:NO animated:YES];
        }
        [UIView performWithoutAnimation:^{
            for (UIViewController *page in arriving) {
                [me placePage:page];
                page.view.transform = away;
            }
        }];
        [UIView animateWithDuration:curls ? curlDuration : scrollDuration animations:^{
            for (UIViewController *page in arriving) page.view.transform = CGAffineTransformIdentity;
            for (UIViewController *page in leaving) page.view.transform = CGAffineTransformInvert(away);
        }];
    };
    __block BOOL ended = NO;
    void (^end)(BOOL) = ^(BOOL finished) {
        if (ended) return;
        ended = YES;
        UIPageViewController *me = weakSelf;
        if (!me) return;
        begin();
        me->_turning = nil;
        if (curls && !me.viewIfLoaded.window) finished = NO;
        dispatch_block_t clear = ^{
            for (UIViewController *page in leaving) {
                [page.viewIfLoaded removeFromSuperview];
                page.viewIfLoaded.transform = CGAffineTransformIdentity;
            }
        };
        if (curls) {
            clear();
            for (UIViewController *page in leaving) {
                [page willMoveToParentViewController:nil];
                [page endAppearanceTransition];
                [page removeFromParentViewController];
            }
            for (UIViewController *page in arriving) [page endAppearanceTransition];
            if (completion) completion(finished);
        } else {
            if (unseen) for (UIViewController *page in leaving) if ([page _compatIsShown]) [page beginAppearanceTransition:NO animated:YES];
            for (UIViewController *page in arriving) [page endAppearanceTransition];
            for (UIViewController *page in leaving) [page endAppearanceTransition];
            clear();
            if (completion) completion(finished);
            // QUIRK: one that leaves hears once more that it will; observed on Mac Catalyst 27.0, pinned by runPageTurnTests.
            for (UIViewController *page in leaving) {
                [page willMoveToParentViewController:nil];
                [page removeFromParentViewController];
            }
        }
        if (me->_waiting.count > 0 && !me->_turning) {
            void (^next)(BOOL) = me->_waiting.firstObject;
            [me->_waiting removeObjectAtIndex:0];
            next(YES);
        }
    };
    _turning = end;
    if (curls) begin(); else CFRunLoopPerformBlock(CFRunLoopGetMain(), kCFRunLoopCommonModes, ^{
        // QUIRK: a presentation that the program asked for after the change is there before the pages hear of it; observed on
        // Mac Catalyst 27.0, pinned by runInterruptedPageTests.
        dispatch_async(dispatch_get_main_queue(), ^{ dispatch_async(dispatch_get_main_queue(), ^{ dispatch_async(dispatch_get_main_queue(), begin); }); });
    });
    dispatch_after(dispatch_time(DISPATCH_TIME_NOW, (int64_t)((curls ? curlDuration : scrollDuration) * NSEC_PER_SEC)), dispatch_get_main_queue(), ^{ end(YES); });
}

// Shows the pages given in place of those shown, telling each page that comes or goes, and no other, that it appears or
// disappears when this controller is on screen; otherwise a scrolling page hears it when the controller itself appears.
//
// QUIRK: a curling page hears that it appears as it is set, and that it disappears as it is replaced, also while the
// controller is not on screen, where its view is loaded for it; observed on Mac Catalyst 27.0, pinned by
// runParentMoveTests.
//
// QUIRK: curling, a page is gone before the next comes, which appears between its move to this controller's being
// announced and made; scrolling, the next one is a child already and has been told it will appear before the last one
// goes, which hears before all that it will move, and then once more; observed on Mac Catalyst 27.0, pinned by
// runPageControllerDefaultTests.
- (void)showPages:(NSArray<UIViewController *> *)pages animated:(BOOL)animated tells:(BOOL)tells {
    NSArray<UIViewController *> *previous = _pages;
    BOOL scrolls = _style == UIPageViewControllerTransitionStyleScroll, shown = tells && (!scrolls || [self _compatIsShown]);
    NSMutableArray<UIViewController *> *arriving = [NSMutableArray array];
    for (UIViewController *page in pages) {
        if (![previous containsObject:page]) [arriving addObject:page];
    }
    _pages = [pages copy];
    if (scrolls) {
        for (UIViewController *old in previous) {
            if (shown && ![pages containsObject:old]) [old willMoveToParentViewController:nil];
        }
        for (UIViewController *page in arriving) {
            [self addChildViewController:page];
            [page didMoveToParentViewController:self];
            [page loadViewIfNeeded];
            if (shown) [page beginAppearanceTransition:YES animated:animated];
        }
    }
    for (UIViewController *old in previous) {
        if (![pages containsObject:old]) [self removePage:old animated:animated];
    }
    for (UIViewController *page in arriving) {
        if (!scrolls) {
            [self addChildViewController:page];
            if (shown) [page beginAppearanceTransition:YES animated:animated];
        }
        if (self.isViewLoaded || !scrolls) [self placePage:page];
        if (shown) [page endAppearanceTransition];
        // A page that sets other pages as it appears has left already.
        if (!scrolls && page.parentViewController == self) [page didMoveToParentViewController:self];
    }
    if (self.isViewLoaded) [self placePages];
}

// Takes a page out, with its disappearance around its view's leaving when it had appeared.
- (void)removePage:(UIViewController *)page animated:(BOOL)animated {
    BOOL appeared = [page _compatIsShown], goesFirst = appeared && _style == UIPageViewControllerTransitionStyleScroll;
    if (!goesFirst) [page willMoveToParentViewController:nil];
    if (appeared) [page beginAppearanceTransition:NO animated:animated];
    if (page.isViewLoaded) [page.view removeFromSuperview];
    if (appeared) [page endAppearanceTransition];
    if (goesFirst) [page willMoveToParentViewController:nil];
    [page removeFromParentViewController];
}

- (void)placePages {
    for (UIViewController *page in _pages) [self placePage:page];
}

// The pages' views share the view's bounds: one fills it, two split it along the spine.
- (void)placePage:(UIViewController *)page {
    NSUInteger index = [_pages indexOfObjectIdenticalTo:page];
    if (index == NSNotFound) return;
    CGRect frame = self.view.bounds;
    if (_pages.count == 2) {
        if (_orientation == UIPageViewControllerNavigationOrientationHorizontal) {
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
    __weak UIPageViewController *weakSelf = self;
    [self turnToPages:next direction:direction animated:YES completion:^(BOOL finished) {
        UIPageViewController *me = weakSelf;
        if (me && [delegate respondsToSelector:@selector(pageViewController:didFinishAnimating:previousViewControllers:transitionCompleted:)]) {
            [delegate pageViewController:me didFinishAnimating:finished previousViewControllers:previous transitionCompleted:YES];
        }
    }];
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
