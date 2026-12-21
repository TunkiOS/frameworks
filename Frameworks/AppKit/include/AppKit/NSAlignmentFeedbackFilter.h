#import <Foundation/Foundation.h>
#import <AppKit/AppKitPlaceholderTypes.h>
#import <AppKit/NSEvent.h>

NS_ASSUME_NONNULL_BEGIN

@class NSPanGestureRecognizer;
@class NSView;

/// A moment when something being dragged snapped into alignment, to be felt.
@protocol NSAlignmentFeedbackToken <NSObject>
@end

/// Decides when snapping something into alignment during a drag should be felt on the trackpad,
/// from the drag's events.
API_AVAILABLE(macos(10.11))
@interface NSAlignmentFeedbackFilter : NSObject
/// The kinds of events the filter wants to see.
@property (class, readonly) NSEventMask inputEventMask;
/// Takes an event of the drag.
- (void)updateWithEvent:(NSEvent *)event;
/// Takes the state of a pan recognizer that runs the drag.
- (void)updateWithPanRecognizer:(NSPanGestureRecognizer *)panRecognizer;
/// A token when the aligned point is near enough the point the drag would have reached, else nil.
- (nullable id<NSAlignmentFeedbackToken>)alignmentFeedbackTokenForMovementInView:(nullable NSView *)view previousPoint:(NSPoint)previousPoint alignedPoint:(NSPoint)alignedPoint defaultPoint:(NSPoint)defaultPoint;
/// A token when the aligned position is near enough the one the drag would have reached, else nil.
- (nullable id<NSAlignmentFeedbackToken>)alignmentFeedbackTokenForHorizontalMovementInView:(nullable NSView *)view previousX:(CGFloat)previousX alignedX:(CGFloat)alignedX defaultX:(CGFloat)defaultX;
/// A token when the aligned position is near enough the one the drag would have reached, else nil.
- (nullable id<NSAlignmentFeedbackToken>)alignmentFeedbackTokenForVerticalMovementInView:(nullable NSView *)view previousY:(CGFloat)previousY alignedY:(CGFloat)alignedY defaultY:(CGFloat)defaultY;
/// Plays the alignment pattern once for the tokens.
- (void)performFeedback:(NSArray<id<NSAlignmentFeedbackToken>> *)alignmentFeedbackTokens performanceTime:(NSHapticFeedbackPerformanceTime)performanceTime;
@end

NS_ASSUME_NONNULL_END
