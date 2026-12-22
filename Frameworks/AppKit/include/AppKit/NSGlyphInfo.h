#import <Foundation/Foundation.h>
#import <AppKit/AppKitPlaceholderTypes.h>

@class NSFont;

NS_ASSUME_NONNULL_BEGIN

/// Names the glyph a run of text is to be drawn with, in place of the glyphs
/// its characters would map to. It is kept as the value of the glyph info
/// attribute over the characters of its base string.
API_UNAVAILABLE(macCatalyst) @interface NSGlyphInfo : NSObject <NSCopying, NSSecureCoding>
/// The glyph's index in its font.
/// QUIRK: reads 0 for every glyph info, as the system's does.
@property(readonly) CGGlyph glyphID API_UNAVAILABLE(macCatalyst);
/// The characters the glyph stands for.
@property(readonly, copy) NSString * _Nonnull baseString API_UNAVAILABLE(macCatalyst);
@end

/// The older ways of naming a glyph: by its name in the font, by its number, or by a character identifier of a collection.
@interface NSGlyphInfo (NSGlyphInfo_Deprecated)
/// The glyph's name, for a glyph info made from one; nil otherwise.
@property(readonly, copy, nullable) NSString *glyphName API_UNAVAILABLE(macCatalyst);
/// The character identifier, for a glyph info made from one; 0 otherwise.
@property(readonly) NSUInteger characterIdentifier API_UNAVAILABLE(macCatalyst);
/// The character collection, for a glyph info made from a character identifier; the identity mapping otherwise.
@property(readonly) NSCharacterCollection characterCollection API_UNAVAILABLE(macCatalyst);
@end

/// The factories, written in Objective-C so that Swift sees them as
/// initializers, as it does the system's.
@interface NSGlyphInfo (NSGlyphInfoFactories)
/// The glyph of the font for the base string, or nil when the font has no glyph with that index.
+ (nullable NSGlyphInfo *)glyphInfoWithCGGlyph:(CGGlyph)glyph forFont:(nonnull NSFont *)font baseString:(nonnull NSString *)string API_UNAVAILABLE(macCatalyst);
/// The glyph with the name in the font, or nil when the font has none.
+ (nullable NSGlyphInfo *)glyphInfoWithGlyphName:(nonnull NSString *)glyphName forFont:(nonnull NSFont *)font baseString:(nonnull NSString *)string API_UNAVAILABLE(macCatalyst);
/// The glyph with the number in the font, or nil when the font has none.
+ (nullable NSGlyphInfo *)glyphInfoWithGlyph:(NSGlyph)glyph forFont:(nonnull NSFont *)font baseString:(nonnull NSString *)string API_UNAVAILABLE(macCatalyst);
/// The glyph a character identifier names in a character collection.
+ (nullable NSGlyphInfo *)glyphInfoWithCharacterIdentifier:(NSUInteger)cid collection:(NSCharacterCollection)characterCollection baseString:(nonnull NSString *)string API_UNAVAILABLE(macCatalyst);
@end

NS_ASSUME_NONNULL_END
