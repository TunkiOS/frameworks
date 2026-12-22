#import <Foundation/Foundation.h>
#import <CoreGraphics/CoreGraphics.h>

NS_ASSUME_NONNULL_BEGIN

@class NSTextLineFragment;

/// A line of TextKit 2: a range of text and where it sits in its layout fragment.
API_AVAILABLE(macos(12.0), ios(15.0), tvos(15.0), visionos(1.0)) API_UNAVAILABLE(watchos)
@interface NSTextLineFragment : NSObject <NSSecureCoding>
/// Makes a line over a range of attributed text.
- (instancetype)initWithAttributedString:(NSAttributedString *)attributedString range:(NSRange)range NS_DESIGNATED_INITIALIZER;
/// Reads a line from an archive.
- (nullable instancetype)initWithCoder:(NSCoder *)aDecoder NS_DESIGNATED_INITIALIZER;
/// Makes a line over a range of a string with the attributes given.
- (instancetype)initWithString:(NSString *)string attributes:(NSDictionary<NSAttributedStringKey, id> *)attributes range:(NSRange)range;
/// The text the line comes from.
@property (strong, readonly) NSAttributedString *attributedString;
/// The range of that text the line shows.
@property (readonly) NSRange characterRange;
/// The line's typographic box in its layout fragment.
@property (readonly) CGRect typographicBounds;
/// Where the first glyph is drawn, relative to the bounds.
@property (readonly) CGPoint glyphOrigin;
/// Draws the line at the point.
- (void)drawAtPoint:(CGPoint)point inContext:(CGContextRef)context;
/// Where the character at an index begins along the line.
- (CGPoint)locationForCharacterAtIndex:(NSInteger)index;
/// The index of the character under the point.
- (NSInteger)characterIndexForPoint:(CGPoint)point;
/// How far through its glyph the point lies, from 0 to 1.
- (CGFloat)fractionOfDistanceThroughGlyphForPoint:(CGPoint)point;
@end

NS_ASSUME_NONNULL_END
