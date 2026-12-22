#import <Foundation/Foundation.h>
#import <AppKit/AppKitPlaceholderTypes.h>

NS_ASSUME_NONNULL_BEGIN

/// Turns characters into glyphs for an object that keeps glyphs, such as a
/// layout manager. Each UTF-16 unit of the text gets one glyph: the font's
/// glyph for the character, and the null glyph for the second half of a
/// surrogate pair.
API_UNAVAILABLE(macCatalyst) @interface NSGlyphGenerator : NSObject
/// Makes glyphs for at least the number of characters from the character index, handing them to the storage at the glyph index; both indexes are moved past what was made.
- (void)generateGlyphsForGlyphStorage:(nonnull id<NSGlyphStorage>)glyphStorage desiredNumberOfCharacters:(NSUInteger)nChars glyphIndex:(nullable NSUInteger *)glyphIndex characterIndex:(nullable NSUInteger *)charIndex API_UNAVAILABLE(macCatalyst);
/// The generator every layout manager uses unless given another.
@property(readonly, strong, class) NSGlyphGenerator * _Nonnull sharedGlyphGenerator API_UNAVAILABLE(macCatalyst);
@end

NS_ASSUME_NONNULL_END
