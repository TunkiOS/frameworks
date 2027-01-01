// The accessibility functions that take Objective-C objects, and the
// informal accessibility protocols' defaults on NSObject, which are in
// Objective-C because NSObject is not this framework's class.
//
// No assistive technology runs over this UIKit, so notifications go
// nowhere, nothing is ever focused, and the defaults decline every action,
// as the system's own do for an element that overrides none of them.

#import <UIKit/UIKit.h>
#import <objc/runtime.h>

/// The keys the basic description is kept under, one per property.
static const char UIAccessibilityIsElementKey, UIAccessibilityLabelKey, UIAccessibilityHintKey, UIAccessibilityValueKey,
    UIAccessibilityTraitsKey, UIAccessibilityFrameKey, UIAccessibilityUserInputLabelsKey;

@implementation NSObject (UIAccessibility)

- (BOOL)isAccessibilityElement {
    return [objc_getAssociatedObject(self, &UIAccessibilityIsElementKey) boolValue];
}

- (void)setIsAccessibilityElement:(BOOL)isElement {
    objc_setAssociatedObject(self, &UIAccessibilityIsElementKey, @(isElement), OBJC_ASSOCIATION_RETAIN_NONATOMIC);
}

- (NSArray<NSString *> *)accessibilityUserInputLabels {
    return objc_getAssociatedObject(self, &UIAccessibilityUserInputLabelsKey) ?: @[];
}

- (void)setAccessibilityUserInputLabels:(NSArray<NSString *> *)labels {
    objc_setAssociatedObject(self, &UIAccessibilityUserInputLabelsKey, labels, OBJC_ASSOCIATION_COPY_NONATOMIC);
}

- (NSString *)accessibilityLabel {
    return objc_getAssociatedObject(self, &UIAccessibilityLabelKey);
}

- (void)setAccessibilityLabel:(NSString *)label {
    objc_setAssociatedObject(self, &UIAccessibilityLabelKey, label, OBJC_ASSOCIATION_COPY_NONATOMIC);
}

- (NSString *)accessibilityHint {
    return objc_getAssociatedObject(self, &UIAccessibilityHintKey);
}

- (void)setAccessibilityHint:(NSString *)hint {
    objc_setAssociatedObject(self, &UIAccessibilityHintKey, hint, OBJC_ASSOCIATION_COPY_NONATOMIC);
}

- (NSString *)accessibilityValue {
    return objc_getAssociatedObject(self, &UIAccessibilityValueKey);
}

- (void)setAccessibilityValue:(NSString *)value {
    objc_setAssociatedObject(self, &UIAccessibilityValueKey, value, OBJC_ASSOCIATION_COPY_NONATOMIC);
}

- (UIAccessibilityTraits)accessibilityTraits {
    return [objc_getAssociatedObject(self, &UIAccessibilityTraitsKey) unsignedLongLongValue];
}

- (void)setAccessibilityTraits:(UIAccessibilityTraits)traits {
    objc_setAssociatedObject(self, &UIAccessibilityTraitsKey, @(traits), OBJC_ASSOCIATION_RETAIN_NONATOMIC);
}

- (CGRect)accessibilityFrame {
    NSValue *frame = objc_getAssociatedObject(self, &UIAccessibilityFrameKey);
    return frame ? frame.CGRectValue : CGRectZero;
}

- (void)setAccessibilityFrame:(CGRect)frame {
    objc_setAssociatedObject(self, &UIAccessibilityFrameKey, [NSValue valueWithCGRect:frame], OBJC_ASSOCIATION_RETAIN_NONATOMIC);
}

@end

@implementation NSObject (UIAccessibilityFocus)

- (void)accessibilityElementDidBecomeFocused {
}

- (void)accessibilityElementDidLoseFocus {
}

- (BOOL)accessibilityElementIsFocused {
    return NO;
}

- (NSSet<UIAccessibilityAssistiveTechnologyIdentifier> *)accessibilityAssistiveTechnologyFocusedIdentifiers {
    return nil;
}

@end

// QUIRK: the defaults decline even when the matching block property
// (accessibilityActivateBlock and the others) is set, and the container
// methods count no elements even when accessibilityElements is set: the
// blocks and the list are for an assistive technology to read. Observed
// through the public methods on Mac Catalyst 27.0, pinned by
// runAccessibilityTests in Tests/AccessibilityTests.swift.
@implementation NSObject (UIAccessibilityAction)

- (BOOL)accessibilityActivate {
    return NO;
}

- (void)accessibilityIncrement {
}

- (void)accessibilityDecrement {
}

- (BOOL)accessibilityZoomInAtPoint:(CGPoint)point {
    return NO;
}

- (BOOL)accessibilityZoomOutAtPoint:(CGPoint)point {
    return NO;
}

- (BOOL)accessibilityScroll:(UIAccessibilityScrollDirection)direction {
    return NO;
}

- (BOOL)accessibilityPerformEscape {
    return NO;
}

- (BOOL)accessibilityPerformMagicTap {
    return NO;
}

@end

@implementation NSObject (UIAccessibilityHitTest)

- (id)accessibilityHitTest:(CGPoint)point withEvent:(UIEvent *)event {
    return nil;
}

@end

@implementation NSObject (UIAccessibilityContainer)

- (NSInteger)accessibilityElementCount {
    return 0;
}

- (id)accessibilityElementAtIndex:(NSInteger)index {
    return nil;
}

- (NSInteger)indexOfAccessibilityElement:(id)element {
    return NSNotFound;
}

@end

/// Where a point of a view is on the screen: through its window, then by
/// the window's place. A view in no window is taken to be at the screen's
/// origin.
static CGPoint UIAccessibilityScreenPoint(CGPoint point, UIView *view) {
    UIWindow *window = view.window;
    CGPoint inWindow = [view convertPoint:point toView:nil];
    return CGPointMake(inWindow.x + window.frame.origin.x, inWindow.y + window.frame.origin.y);
}

/// The affine map from a view's coordinates to the screen's, read off the
/// images of three points.
static CGAffineTransform UIAccessibilityScreenTransform(UIView *view) {
    CGPoint origin = UIAccessibilityScreenPoint(CGPointZero, view);
    CGPoint x = UIAccessibilityScreenPoint(CGPointMake(1, 0), view);
    CGPoint y = UIAccessibilityScreenPoint(CGPointMake(0, 1), view);
    return CGAffineTransformMake(x.x - origin.x, x.y - origin.y, y.x - origin.x, y.y - origin.y, origin.x, origin.y);
}

// QUIRK: a view in no window leaves the rectangle as it is and gives back
// the same path;
// observed with UIAccessibilityConvertFrameToScreenCoordinates and
// UIAccessibilityConvertPathToScreenCoordinates on Mac Catalyst 27.0,
// pinned by runAccessibilityTests.
CGRect UIAccessibilityConvertFrameToScreenCoordinates(CGRect rect, UIView *view) {
    if (view.window == nil) return rect;
    return CGRectApplyAffineTransform(rect, UIAccessibilityScreenTransform(view));
}

UIBezierPath *UIAccessibilityConvertPathToScreenCoordinates(UIBezierPath *path, UIView *view) {
    if (view.window == nil) return path;
    UIBezierPath *converted = [path copy];
    [converted applyTransform:UIAccessibilityScreenTransform(view)];
    return converted;
}

id UIAccessibilityFocusedElement(UIAccessibilityAssistiveTechnologyIdentifier assistiveTechnologyIdentifier) {
    return nil;
}

void UIAccessibilityPostNotification(UIAccessibilityNotifications notification, id argument) {
}

void UIAccessibilityRequestGuidedAccessSession(BOOL enable, void (^completionHandler)(BOOL didSucceed)) {
    // QUIRK: the handler is called after the function returns, on the main
    // queue; observed on Mac Catalyst 27.0, pinned by runAccessibilityTests.
    void (^handler)(BOOL) = [completionHandler copy];
    dispatch_async(dispatch_get_main_queue(), ^{
        if (handler) handler(NO);
    });
}

void UIGuidedAccessConfigureAccessibilityFeatures(UIGuidedAccessAccessibilityFeature features, BOOL enabled,
                                                  void (^completion)(BOOL success, NSError *error)) {
    // QUIRK: the handler hears a permission error later, on the main queue;
    // observed on Mac Catalyst 27.0, pinned by runAccessibilityTests.
    void (^handler)(BOOL, NSError *) = [completion copy];
    dispatch_async(dispatch_get_main_queue(), ^{
        NSDictionary *info = @{NSLocalizedDescriptionKey: @"The application is not locked into Single App Mode."};
        if (handler) handler(NO, [NSError errorWithDomain:UIGuidedAccessErrorDomain code:UIGuidedAccessErrorPermissionDenied userInfo:info]);
    });
}

UIGuidedAccessRestrictionState UIGuidedAccessRestrictionStateForIdentifier(NSString *restrictionIdentifier) {
    return UIGuidedAccessRestrictionStateAllow;
}

void UIAccessibilityZoomFocusChanged(UIAccessibilityZoomType type, CGRect frame, UIView *view) {
}

void UIAccessibilityRegisterGestureConflictWithZoom(void) {
}
