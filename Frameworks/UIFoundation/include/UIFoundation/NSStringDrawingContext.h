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

/// What the system's class has below its public interface, by which SwiftUICore asks a measuring for more
/// and reads it back. The names and types are the system's; no measuring here fills the results in yet.
@interface NSStringDrawingContext (UIFoundationRequests)
/// Whether text that is cut short is wrapped first.
@property (nonatomic) BOOL wrapsForTruncationMode;
/// Whether a measuring is asked for its baselines.
@property (nonatomic) BOOL wantsBaselineOffset;
/// Whether a measuring is asked for the line height of shrunk text.
@property (nonatomic) BOOL wantsScaledLineHeight;
/// Whether a measuring is asked for the baseline of shrunk text.
@property (nonatomic) BOOL wantsScaledBaselineOffset;
/// Whether a measuring is asked how many lines it made.
@property (nonatomic) BOOL wantsNumberOfLineFragments;
/// Whether a measuring leaves what it laid out in `layout`, for the next one.
@property (nonatomic) BOOL cachesLayout;
/// The most lines a measuring may make; 0 for any number.
@property (nonatomic) NSUInteger maximumNumberOfLines;
/// The ways of laying text out that a measuring may use, as bits.
@property (nonatomic) NSUInteger activeRenderers;
/// What a measuring laid out, kept for the next one.
@property (nonatomic, strong, nullable) id layout;
/// A block asked for the attributes of links; kept and handed back.
@property (nonatomic, copy, nullable) void (^linkTextAttributesProvider)(void);
/// From the top of the text to its last baseline.
@property (nonatomic) CGFloat baselineOffset;
/// From the top of the text to its first baseline.
@property (nonatomic) CGFloat firstBaselineOffset;
/// The line height of shrunk text; 0 when nothing shrank.
@property (nonatomic) CGFloat scaledLineHeight;
/// The baseline of shrunk text; 0 when nothing shrank.
@property (nonatomic) CGFloat scaledBaselineOffset;
/// How many lines the last measuring made.
@property (nonatomic) NSUInteger numberOfLineFragments;
/// Whether the last measuring cut text short.
@property (nonatomic) BOOL hasTruncatedRanges;
@end

NS_ASSUME_NONNULL_END
