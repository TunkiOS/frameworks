#import <Foundation/Foundation.h>
#import <CoreGraphics/CoreGraphics.h>

NS_ASSUME_NONNULL_BEGIN

@class UIView;

/// What moved, for Zoom to follow.
typedef NS_ENUM(NSInteger, UIAccessibilityZoomType) {
    /// The text insertion point.
    UIAccessibilityZoomTypeInsertionPoint,
} API_AVAILABLE(ios(5.0)) API_UNAVAILABLE(watchos) NS_SWIFT_NAME(UIAccessibility.ZoomType);

/// Tells Zoom that something it should follow moved to a frame in a view;
/// Zoom is not running here, so it is not told.
extern void UIAccessibilityZoomFocusChanged(UIAccessibilityZoomType type, CGRect frame, UIView *_Nonnull view) API_AVAILABLE(ios(5.0)) API_UNAVAILABLE(watchos) NS_SWIFT_UI_ACTOR NS_SWIFT_NAME(UIAccessibility.zoomFocusChanged(zoomType:toFrame:in:));
/// Asks for the user to be warned that the program's gestures clash with
/// Zoom's; Zoom is not running here, so there is nothing to warn of.
extern void UIAccessibilityRegisterGestureConflictWithZoom(void) API_AVAILABLE(ios(5.0)) API_UNAVAILABLE(watchos) NS_SWIFT_UI_ACTOR NS_SWIFT_NAME(UIAccessibility.registerGestureConflictWithZoom());

NS_ASSUME_NONNULL_END
