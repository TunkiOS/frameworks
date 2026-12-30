#import <Foundation/Foundation.h>
#import <CoreGraphics/CoreGraphics.h>
#import <AppKit/AppKitPlaceholderTypes.h>

NS_ASSUME_NONNULL_BEGIN

// Mac Catalyst has these from UIKit's headers, as with the SDK: they are declared here for macOS only.
#if !TARGET_OS_IPHONE

/// One line of a layout fragment: a range of an attributed string and,
/// once laid out by a layout manager, where its glyphs are. A line a
/// program makes itself has no geometry.
@interface NSTextLineFragment : NSObject <NSSecureCoding>
/// Makes a line of the range of the attributed string.
- (instancetype)initWithAttributedString:(NSAttributedString *)attributedString range:(NSRange)range NS_DESIGNATED_INITIALIZER;
/// Reads a line written by encodeWithCoder:.
- (nullable instancetype)initWithCoder:(NSCoder *)aDecoder NS_DESIGNATED_INITIALIZER;
/// Makes a line of the range of the string with the attributes.
- (instancetype)initWithString:(NSString *)string attributes:(NSDictionary<NSAttributedStringKey, id> *)attributes range:(NSRange)range;
- (instancetype)init NS_UNAVAILABLE;
/// The text the line is a range of.
@property (strong, readonly) NSAttributedString *attributedString;
/// The range of the text the line shows.
@property (readonly) NSRange characterRange;
/// The line's rectangle in its layout fragment: zero until laid out.
@property (readonly) CGRect typographicBounds;
/// Where the first glyph starts, at the baseline, from the top left of the line's rectangle: zero until laid out.
@property (readonly) CGPoint glyphOrigin;
/// Draws the glyphs with the top left of the line's rectangle at the point.
- (void)drawAtPoint:(CGPoint)point inContext:(CGContextRef)context;
/// Where the character at the index of the text starts, at the baseline: zero until laid out.
- (CGPoint)locationForCharacterAtIndex:(NSInteger)index;
/// The index in the text of the character at the point: the start of the range until laid out.
- (NSInteger)characterIndexForPoint:(CGPoint)point;
/// How far through its glyph the point is, from 0 to 1.
- (CGFloat)fractionOfDistanceThroughGlyphForPoint:(CGPoint)point;
@end

#endif

NS_ASSUME_NONNULL_END
