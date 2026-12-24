#import <Foundation/Foundation.h>
#import <CoreGraphics/CoreGraphics.h>
#import <AppKit/AppKitPlaceholderTypes.h>

NS_ASSUME_NONNULL_BEGIN

// Mac Catalyst has these from UIKit's headers, as with the SDK: they are declared here for macOS only.
#if !TARGET_OS_IPHONE

/// One line of a layout fragment: a range of an attributed string and,
/// once laid out by a layout manager, where its glyphs are. A line a
/// program makes itself has no geometry.
API_UNAVAILABLE(macCatalyst) @interface NSTextLineFragment : NSObject <NSSecureCoding>
/// Makes a line of the range of the attributed string.
- (nonnull instancetype)initWithAttributedString:(nonnull NSAttributedString *)attributedString range:(NSRange)range NS_DESIGNATED_INITIALIZER API_UNAVAILABLE(macCatalyst);
/// Reads a line written by encodeWithCoder:.
- (nullable instancetype)initWithCoder:(nonnull NSCoder *)aDecoder NS_DESIGNATED_INITIALIZER API_UNAVAILABLE(macCatalyst);
/// Makes a line of the range of the string with the attributes.
- (nonnull instancetype)initWithString:(nonnull NSString *)string attributes:(nonnull NSDictionary<NSAttributedStringKey,id> *)attributes range:(NSRange)range API_UNAVAILABLE(macCatalyst);
- (instancetype)init NS_UNAVAILABLE;
/// The text the line is a range of.
@property(readonly, strong) NSAttributedString * _Nonnull attributedString API_UNAVAILABLE(macCatalyst);
/// The range of the text the line shows.
@property(readonly) NSRange characterRange API_UNAVAILABLE(macCatalyst);
/// The line's rectangle in its layout fragment: zero until laid out.
@property(readonly) CGRect typographicBounds API_UNAVAILABLE(macCatalyst);
/// Where the first glyph starts, at the baseline, from the top left of the line's rectangle: zero until laid out.
@property(readonly) CGPoint glyphOrigin API_UNAVAILABLE(macCatalyst);
/// Draws the glyphs with the top left of the line's rectangle at the point.
- (void)drawAtPoint:(CGPoint)point inContext:(nonnull CGContextRef)context API_UNAVAILABLE(macCatalyst);
/// Where the character at the index of the text starts, at the baseline: zero until laid out.
- (CGPoint)locationForCharacterAtIndex:(NSInteger)index API_UNAVAILABLE(macCatalyst);
/// The index in the text of the character at the point: the start of the range until laid out.
- (NSInteger)characterIndexForPoint:(CGPoint)point API_UNAVAILABLE(macCatalyst);
/// How far through its glyph the point is, from 0 to 1.
- (CGFloat)fractionOfDistanceThroughGlyphForPoint:(CGPoint)point API_UNAVAILABLE(macCatalyst);
@end

#endif

NS_ASSUME_NONNULL_END
