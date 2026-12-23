#import <Foundation/Foundation.h>
#import <CoreGraphics/CoreGraphics.h>
#import <UIKit/UIResponder.h>
#import <UIKit/UIAccessibilityConstants.h>

NS_ASSUME_NONNULL_BEGIN

/// An accessibility element that stands for part of a container that has no
/// view of its own, such as text or an icon a view draws.
API_AVAILABLE(ios(3.0)) API_UNAVAILABLE(watchos) NS_SWIFT_UI_ACTOR
@interface UIAccessibilityElement : UIResponder

/// Makes an element of a container, which is also its next responder.
- (instancetype)initWithAccessibilityContainer:(id)container;

/// The view or element that holds this one; not retained.
@property (nullable, nonatomic, weak) id accessibilityContainer;
/// Whether assistive technologies see the element: YES at first.
@property (nonatomic, assign) BOOL isAccessibilityElement;
/// A short name for the element.
@property (nullable, nonatomic, strong) NSString *accessibilityLabel;
/// What happens when the element is used.
@property (nullable, nonatomic, strong) NSString *accessibilityHint;
/// The element's current value.
@property (nullable, nonatomic, strong) NSString *accessibilityValue;
/// The element's frame in screen coordinates. While a frame in the
/// container's space is set, it is worked out from that one.
@property (nonatomic, assign) CGRect accessibilityFrame;
/// What the element is and how it behaves.
@property (nonatomic, assign) UIAccessibilityTraits accessibilityTraits;
/// The element's frame in its container view's coordinates; the null
/// rectangle when not set. Setting the screen frame clears it.
@property (nonatomic, assign) CGRect accessibilityFrameInContainerSpace API_AVAILABLE(ios(10.0)) API_UNAVAILABLE(watchos);

@end

NS_ASSUME_NONNULL_END
