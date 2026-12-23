#import <Foundation/Foundation.h>
#import <CoreGraphics/CoreGraphics.h>
#import <UIKit/NSLayoutManager.h>

NS_ASSUME_NONNULL_BEGIN

@class UIImage;

/// Draws a range of laid-out text as the picture shown while it is dragged, with the rectangles of its first line,
/// its whole middle lines and its last line, measured from the picture's top left corner. Text on one line has only
/// a middle rectangle; text on two lines has no middle rectangle.
API_UNAVAILABLE(watchos, tvos) NS_SWIFT_UI_ACTOR
@interface UITextDragPreviewRenderer : NSObject
/// A renderer of a character range, its rectangles left apart.
- (instancetype)initWithLayoutManager:(NSLayoutManager *)layoutManager range:(NSRange)range;
/// A renderer of a character range; unifying the rectangles makes the first and last line rectangles reach a point
/// into the middle one.
- (instancetype)initWithLayoutManager:(NSLayoutManager *)layoutManager range:(NSRange)range unifyRects:(BOOL)unifyRects NS_DESIGNATED_INITIALIZER;
+ (instancetype)new NS_UNAVAILABLE;
- (instancetype)init NS_UNAVAILABLE;
/// The layout manager the text was laid out by.
@property (nonatomic, readonly) NSLayoutManager *layoutManager;
/// The picture of the text, its size rounded up to whole pixels.
@property (nonatomic, readonly) UIImage *image;
/// The part of the first line in the range, when the range covers more than one line.
@property (nonatomic, readonly) CGRect firstLineRect;
/// The lines between the first and the last, or the one line of a range on a single line.
@property (nonatomic, readonly) CGRect bodyRect;
/// The part of the last line in the range, when the range covers more than one line.
@property (nonatomic, readonly) CGRect lastLineRect;
/// Lets a subclass change the rectangles for text drawn at an origin; this one leaves them as they are.
- (void)adjustFirstLineRect:(inout CGRect *)firstLineRect bodyRect:(inout CGRect *)bodyRect lastLineRect:(inout CGRect *)lastLineRect textOrigin:(CGPoint)origin NS_SWIFT_NAME(adjust(firstLineRect:bodyRect:lastLineRect:textOrigin:));
@end

NS_ASSUME_NONNULL_END
