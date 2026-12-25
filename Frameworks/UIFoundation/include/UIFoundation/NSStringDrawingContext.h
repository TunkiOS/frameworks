#import <Foundation/Foundation.h>
#import <CoreGraphics/CoreGraphics.h>

NS_ASSUME_NONNULL_BEGIN

/// What one measuring or drawing of a string is told and reports back: how far
/// its fonts may shrink, the scale that was used, and the rectangle the text took.
@interface NSStringDrawingContext : NSObject
/// The smallest scale the fonts may shrink to for the text to fit; 0 lets nothing shrink.
@property (nonatomic) CGFloat minimumScaleFactor;
/// The scale the text was last measured or drawn at; 0 until then.
@property (nonatomic, readonly) CGFloat actualScaleFactor;
/// The rectangle the text took when last measured or drawn.
@property (nonatomic, readonly) CGRect totalBounds;
@end

/// What AppKit's and UIKit's string drawing write into a context.
@interface NSStringDrawingContext (UIFoundationResults)
/// Records the scale and the rectangle of a measuring or drawing.
- (void)_compatRecordScaleFactor:(CGFloat)scaleFactor totalBounds:(CGRect)totalBounds;
@end

NS_ASSUME_NONNULL_END
