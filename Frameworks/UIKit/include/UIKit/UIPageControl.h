#import <UIKit/UIControl.h>

NS_ASSUME_NONNULL_BEGIN

@class UIColor, UIImage, UIPageControlProgress;

/// How the user last changed a page control's page.
typedef NS_ENUM(NSInteger, UIPageControlInteractionState) {
    /// Not changed by the user.
    UIPageControlInteractionStateNone        = 0,
    /// Changed by a single tap.
    UIPageControlInteractionStateDiscrete    = 1,
    /// Changed by a drag along the dots.
    UIPageControlInteractionStateContinuous  = 2,
} API_AVAILABLE(ios(14.0)) API_UNAVAILABLE(watchos) NS_SWIFT_NAME(UIPageControl.InteractionState);

/// The background behind a page control's dots.
typedef NS_ENUM(NSInteger, UIPageControlBackgroundStyle) {
    /// Shown while the user interacts.
    UIPageControlBackgroundStyleAutomatic  = 0,
    /// Always shown.
    UIPageControlBackgroundStyleProminent  = 1,
    /// Never more than a minimal one.
    UIPageControlBackgroundStyleMinimal    = 2,
} API_AVAILABLE(ios(14.0)) API_UNAVAILABLE(watchos) NS_SWIFT_NAME(UIPageControl.BackgroundStyle);

/// The order of a page control's dots.
typedef NS_ENUM(NSInteger, UIPageControlDirection) {
    /// The direction text runs in.
    UIPageControlDirectionNatural          = 0,
    /// Left to right.
    UIPageControlDirectionLeftToRight      = 1,
    /// Right to left.
    UIPageControlDirectionRightToLeft      = 2,
    /// Top to bottom.
    UIPageControlDirectionTopToBottom      = 3,
    /// Bottom to top.
    UIPageControlDirectionBottomToTop      = 4,
} API_AVAILABLE(ios(16.0)) API_UNAVAILABLE(watchos) NS_SWIFT_NAME(UIPageControl.Direction);

/// A row of dots, one for each page, with the current page's dot highlighted; a tap moves one page.
API_AVAILABLE(ios(2.0)) API_UNAVAILABLE(watchos) NS_SWIFT_UI_ACTOR
@interface UIPageControl : UIControl

- (instancetype)init NS_DESIGNATED_INITIALIZER;
/// Makes a page control with a frame, which the number of pages does not change.
- (instancetype)initWithFrame:(CGRect)frame NS_DESIGNATED_INITIALIZER;
/// Reading a page control from an archive is not written yet.
- (nullable instancetype)initWithCoder:(NSCoder *)coder NS_DESIGNATED_INITIALIZER;

/// How many pages there are; never negative.
@property (nonatomic, assign) NSInteger numberOfPages;
/// The page shown, kept within the pages.
@property (nonatomic, assign) NSInteger currentPage;
/// Whether the control hides itself when there is at most one page.
@property (nonatomic) BOOL hidesForSinglePage;
/// The progress toward the next page; kept, not shown.
@property (nonatomic, strong, nullable) UIPageControlProgress *progress API_AVAILABLE(ios(17.0), tvos(17.0)) API_UNAVAILABLE(watchos);
/// The color of the other pages' dots; nil for the default.
@property (nullable, nonatomic, strong) UIColor *pageIndicatorTintColor API_AVAILABLE(ios(6.0));
/// The color of the current page's dot; nil for the default.
@property (nullable, nonatomic, strong) UIColor *currentPageIndicatorTintColor API_AVAILABLE(ios(6.0));
/// The background behind the dots.
@property (nonatomic, assign) UIPageControlBackgroundStyle backgroundStyle API_AVAILABLE(ios(14.0)) API_UNAVAILABLE(watchos);
/// The order of the dots.
@property (nonatomic, assign) UIPageControlDirection direction API_AVAILABLE(ios(16.0)) API_UNAVAILABLE(watchos);
/// How the user last changed the page.
@property (nonatomic, assign, readonly) UIPageControlInteractionState interactionState API_AVAILABLE(ios(14.0)) API_UNAVAILABLE(watchos);
/// Whether a drag along the dots changes the page; kept, as only taps do.
@property (nonatomic, assign) BOOL allowsContinuousInteraction API_AVAILABLE(ios(14.0)) API_UNAVAILABLE(watchos);
/// The image of every dot without an image of its own; nil for a plain dot.
@property (nonatomic, strong, nullable) UIImage *preferredIndicatorImage API_AVAILABLE(ios(14.0)) API_UNAVAILABLE(watchos);

/// The image set for one page's dot, or nil; raises for a page outside the pages.
- (nullable UIImage *)indicatorImageForPage:(NSInteger)page API_AVAILABLE(ios(14.0)) API_UNAVAILABLE(watchos);
/// Sets one page's dot image, nil for the default; raises for a page outside the pages.
- (void)setIndicatorImage:(nullable UIImage *)image forPage:(NSInteger)page API_AVAILABLE(ios(14.0)) API_UNAVAILABLE(watchos);

/// The image of the current page's dot when it has none of its own.
@property (nonatomic, strong, nullable) UIImage *preferredCurrentPageIndicatorImage API_AVAILABLE(ios(16.0)) API_UNAVAILABLE(watchos);

/// The image set for one page's dot while it is current, or nil; raises for a page outside the pages.
- (nullable UIImage *)currentPageIndicatorImageForPage:(NSInteger)page API_AVAILABLE(ios(16.0)) API_UNAVAILABLE(watchos);
/// Sets one page's dot image for while it is current; raises for a page outside the pages.
- (void)setCurrentPageIndicatorImage:(nullable UIImage *)image forPage:(NSInteger)page API_AVAILABLE(ios(16.0)) API_UNAVAILABLE(watchos);

/// The size the dots of a number of pages take.
- (CGSize)sizeForNumberOfPages:(NSInteger)pageCount NS_SWIFT_NAME(size(forNumberOfPages:));

/// Kept; it changes nothing.
@property (nonatomic) BOOL defersCurrentPageDisplay API_DEPRECATED("defersCurrentPageDisplay no longer does anything reasonable with the new interaction mode.", ios(2.0, 14.0), visionos(1.0, 1.0)) API_UNAVAILABLE(watchos);
/// Does nothing.
- (void)updateCurrentPageDisplay API_DEPRECATED("updateCurrentPageDisplay no longer does anything reasonable with the new interaction mode.", ios(2.0, 14.0), visionos(1.0, 1.0)) API_UNAVAILABLE(watchos);

@end

NS_ASSUME_NONNULL_END
