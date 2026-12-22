#import <Foundation/Foundation.h>
#import <CoreGraphics/CoreGraphics.h>
#import <AppKit/NSCell.h>
#import <AppKit/AppKitPlaceholderTypes.h>

@class NSFontDescriptor;
@class NSGraphicsContext;

NS_ASSUME_NONNULL_BEGIN

/// How heavy a font's strokes are, from -1 (thinnest) to 1 (heaviest). The
/// named values below are the ones the system fonts come in.
typedef CGFloat NSFontWeight NS_TYPED_EXTENSIBLE_ENUM NS_SWIFT_NAME(NSFont.Weight);

/// The thinnest weight.
extern const NSFontWeight NSFontWeightUltraLight NS_SWIFT_NAME(ultraLight);
/// A very thin weight.
extern const NSFontWeight NSFontWeightThin NS_SWIFT_NAME(thin);
/// A light weight.
extern const NSFontWeight NSFontWeightLight NS_SWIFT_NAME(light);
/// The normal weight.
extern const NSFontWeight NSFontWeightRegular NS_SWIFT_NAME(regular);
/// A little heavier than regular.
extern const NSFontWeight NSFontWeightMedium NS_SWIFT_NAME(medium);
/// Heavier than medium.
extern const NSFontWeight NSFontWeightSemibold NS_SWIFT_NAME(semibold);
/// The usual bold.
extern const NSFontWeight NSFontWeightBold NS_SWIFT_NAME(bold);
/// Heavier than bold.
extern const NSFontWeight NSFontWeightHeavy NS_SWIFT_NAME(heavy);
/// The heaviest weight.
extern const NSFontWeight NSFontWeightBlack NS_SWIFT_NAME(black);

/// A typeface at a size. This holds the name, the size and the metrics of the
/// font as plain values; it has no glyphs and measures no text. The system
/// fonts and a few well-known ones (Helvetica, Menlo) are known, with the
/// metrics the system reports for them; a name that is not known gives nil.
/// A font never changes after it is made.
NS_SWIFT_UI_ACTOR
@interface NSFont : NSObject <NSCopying>

/// The system font at the size; a size of zero or less gives the standard size.
+ (NSFont *)systemFontOfSize:(CGFloat)fontSize NS_SWIFT_NAME(systemFont(ofSize:));
/// The system font at the size, in the weight that is nearest to the one asked for.
+ (NSFont *)systemFontOfSize:(CGFloat)fontSize weight:(NSFontWeight)weight NS_SWIFT_NAME(systemFont(ofSize:weight:));
/// The bold system font at the size.
+ (NSFont *)boldSystemFontOfSize:(CGFloat)fontSize NS_SWIFT_NAME(boldSystemFont(ofSize:));
/// The system's fixed-width font at the size, in the weight nearest to the one asked for.
+ (NSFont *)monospacedSystemFontOfSize:(CGFloat)fontSize weight:(NSFontWeight)weight NS_SWIFT_NAME(monospacedSystemFont(ofSize:weight:));
/// The system font with digits of equal width. Here its digits are not told apart from the plain system font's.
+ (NSFont *)monospacedDigitSystemFontOfSize:(CGFloat)fontSize weight:(NSFontWeight)weight NS_SWIFT_NAME(monospacedDigitSystemFont(ofSize:weight:));
/// The font of labels; a size of zero or less gives ten points.
+ (NSFont *)labelFontOfSize:(CGFloat)fontSize NS_SWIFT_NAME(labelFont(ofSize:));
/// The font of messages and alerts.
+ (NSFont *)messageFontOfSize:(CGFloat)fontSize NS_SWIFT_NAME(messageFont(ofSize:));
/// The font of menu items.
+ (NSFont *)menuFontOfSize:(CGFloat)fontSize NS_SWIFT_NAME(menuFont(ofSize:));
/// The font of the menu bar.
+ (NSFont *)menuBarFontOfSize:(CGFloat)fontSize NS_SWIFT_NAME(menuBarFont(ofSize:));
/// The font of window title bars.
+ (NSFont *)titleBarFontOfSize:(CGFloat)fontSize NS_SWIFT_NAME(titleBarFont(ofSize:));
/// The font of palette windows; a size of zero or less gives eleven points.
+ (NSFont *)paletteFontOfSize:(CGFloat)fontSize NS_SWIFT_NAME(paletteFont(ofSize:));
/// The font of tool tips; a size of zero or less gives eleven points.
+ (NSFont *)toolTipsFontOfSize:(CGFloat)fontSize NS_SWIFT_NAME(toolTipsFont(ofSize:));
/// The font of the contents of controls such as text fields; a size of zero or less gives twelve points.
+ (NSFont *)controlContentFontOfSize:(CGFloat)fontSize NS_SWIFT_NAME(controlContentFont(ofSize:));
/// The user's chosen font for documents: Helvetica, twelve points unless asked otherwise.
+ (nullable NSFont *)userFontOfSize:(CGFloat)fontSize NS_SWIFT_NAME(userFont(ofSize:));
/// The user's chosen fixed-width font: Menlo, eleven points unless asked otherwise.
+ (nullable NSFont *)userFixedPitchFontOfSize:(CGFloat)fontSize NS_SWIFT_NAME(userFixedPitchFont(ofSize:));
/// The known font with the PostScript name at the size, or nil. A size of zero or less gives twelve points.
+ (nullable NSFont *)fontWithName:(NSString *)fontName size:(CGFloat)fontSize NS_SWIFT_NAME(font(withName:size:));

/// The size of the system font in controls of regular size: 13.
@property (class, readonly) CGFloat systemFontSize;
/// The size of the system font in small controls: 11.
@property (class, readonly) CGFloat smallSystemFontSize;
/// The size of the label font: 10.
@property (class, readonly) CGFloat labelFontSize;
/// The system font size for a control size: 13, 11, 9, and 13 for large.
+ (CGFloat)systemFontSizeForControlSize:(NSControlSize)controlSize NS_SWIFT_NAME(systemFontSize(for:));

/// The same typeface at another size.
- (NSFont *)fontWithSize:(CGFloat)fontSize NS_SWIFT_NAME(withSize(_:));

/// The PostScript name, such as "Helvetica-Bold", or the system font's own name.
@property (readonly, copy) NSString *fontName;
/// The size in points.
@property (readonly) CGFloat pointSize;
/// The name of the family the font is in, or nil.
@property (nullable, readonly, copy) NSString *familyName;
/// The name shown to people, or nil.
@property (nullable, readonly, copy) NSString *displayName;
/// How far glyphs rise above the baseline.
@property (readonly) CGFloat ascender;
/// How far glyphs fall below the baseline; negative.
@property (readonly) CGFloat descender;
/// The extra space between lines.
@property (readonly) CGFloat leading;
/// The height of a capital letter.
@property (readonly) CGFloat capHeight;
/// The height of a small x.
@property (readonly) CGFloat xHeight;
/// The slant of italic text in degrees, 0 for upright.
@property (readonly) CGFloat italicAngle;
/// The distance of an underline from the baseline; negative below it.
@property (readonly) CGFloat underlinePosition;
/// The thickness of an underline.
@property (readonly) CGFloat underlineThickness;
/// Whether every glyph is as wide as the others.
@property (readonly, getter=isFixedPitch) BOOL fixedPitch NS_SWIFT_NAME(isFixedPitch);
/// A rectangle that holds every glyph of the font.
@property (readonly) NSRect boundingRectForFont;
/// The widest advance and tallest of any glyph.
@property (readonly) NSSize maximumAdvancement;

/// A descriptor of the font, made once: the regular and bold system fonts by their use, others by name, with the size.
@property (readonly, strong) NSFontDescriptor *fontDescriptor;
/// The font a descriptor picks out, at the size (the descriptor's, or twelve points, when zero); nil when no known font fits.
+ (nullable NSFont *)fontWithDescriptor:(NSFontDescriptor *)fontDescriptor size:(CGFloat)fontSize NS_SWIFT_NAME(font(descriptor:size:));
/// The font a descriptor picks out, at the size the transform scales to.
+ (nullable NSFont *)fontWithDescriptor:(NSFontDescriptor *)fontDescriptor textTransform:(nullable NSAffineTransform *)textTransform NS_SWIFT_NAME(font(descriptor:textTransform:));

/// Two fonts are equal when their names and sizes are.
- (BOOL)isEqual:(nullable id)object;
/// A hash of the name and the size.
@property (readonly) NSUInteger hash;


/// The characters the font has glyphs for, as CoreText reports them.
@property (readonly, strong) NSCharacterSet *coveredCharacterSet;
/// Makes the font the one text is shown in, in the current graphics context.
- (void)set;
/// Makes the font the one text is shown in, in the context.
- (void)setInContext:(NSGraphicsContext *)graphicsContext NS_SWIFT_NAME(set(in:));
/// The rectangle around the glyph.
- (NSRect)boundingRectForGlyph:(NSGlyph)glyph;
/// How far the glyph moves the pen.
- (NSSize)advancementForGlyph:(NSGlyph)glyph;
/// The font for printing: the font itself.
@property (readonly, copy) NSFont *printerFont;
/// The font for the screen: the font itself, as there are no bitmap screen fonts.
@property (readonly, copy) NSFont *screenFont;
/// The font for the screen in the rendering mode: the font itself.
- (NSFont *)screenFontWithRenderingMode:(NSFontRenderingMode)renderingMode;
/// The antialiased rendering mode.
@property (readonly) NSFontRenderingMode renderingMode;
/// Sets the font the user chose for documents, which userFontOfSize: gives afterwards; nil goes back to the standard one.
+ (void)setUserFont:(nullable NSFont *)font NS_SWIFT_NAME(setUser(_:));
/// Sets the fixed-width font the user chose, which userFixedPitchFontOfSize: gives afterwards; nil goes back to the standard one.
+ (void)setUserFixedPitchFont:(nullable NSFont *)font NS_SWIFT_NAME(setUserFixedPitch(_:));
/// The system font at the size and weight; the width is not applied here.
+ (NSFont *)systemFontOfSize:(CGFloat)fontSize weight:(NSFontWeight)weight width:(NSFontWidth)width API_AVAILABLE(macos(13.0)) NS_SWIFT_NAME(systemFont(ofSize:weight:width:));
/// The six numbers of the font's matrix: the size on the diagonal, unless the font was made with a matrix of its own.
@property (readonly) const CGFloat *matrix NS_RETURNS_INNER_POINTER;
/// The matrix the font was made with, or the identity for a font made at a size.
@property (readonly, copy) NSAffineTransform *textTransform;
/// How many glyphs the face has.
@property (readonly) NSUInteger numberOfGlyphs;
/// The 8-bit encoding the face's glyphs best match.
@property (readonly) NSStringEncoding mostCompatibleStringEncoding;
/// The rectangle around the glyph.
- (NSRect)boundingRectForCGGlyph:(CGGlyph)glyph API_AVAILABLE(macos(10.13));
/// How far the glyph moves the pen.
- (NSSize)advancementForCGGlyph:(CGGlyph)glyph API_AVAILABLE(macos(10.13));
/// The rectangles around each of the glyphs.
- (void)getBoundingRects:(NSRectArray)bounds forCGGlyphs:(const CGGlyph *)glyphs count:(NSUInteger)glyphCount API_AVAILABLE(macos(10.13));
/// How far each of the glyphs moves the pen.
- (void)getAdvancements:(NSSizeArray)advancements forCGGlyphs:(const CGGlyph *)glyphs count:(NSUInteger)glyphCount API_AVAILABLE(macos(10.13));
/// The font for vertical text; here the font itself.
@property (readonly, copy) NSFont *verticalFont API_AVAILABLE(macos(10.7)) NS_SWIFT_NAME(vertical);
/// Whether the font lays glyphs out vertically; never here.
@property (getter=isVertical, readonly) BOOL vertical API_AVAILABLE(macos(10.7));
/// The glyph with the name in the face, or 0.
- (NSGlyph)glyphWithName:(NSString *)name;
/// The rectangles around each of the glyphs.
- (void)getBoundingRects:(NSRectArray)bounds forGlyphs:(const NSGlyph *)glyphs count:(NSUInteger)glyphCount;
/// How far each of the glyphs moves the pen.
- (void)getAdvancements:(NSSizeArray)advancements forGlyphs:(const NSGlyph *)glyphs count:(NSUInteger)glyphCount;
/// How far each glyph moves the pen, the glyphs packed as 16-bit numbers in the machine's byte order; the length is in bytes.
- (void)getAdvancements:(NSSizeArray)advancements forPackedGlyphs:(const void *)packedGlyphs length:(NSUInteger)length;
/// The system font at the size and weight of a text style; other styles get the standard size.
+ (NSFont *)preferredFontForTextStyle:(NSFontTextStyle)style options:(NSDictionary<NSFontTextStyleOptionKey, id> *)options NS_SWIFT_NAME(preferredFont(forTextStyle:options:));
/// Reads a font archived by name and size (NSName, NSSize); the system font when the name is not known.
- (nullable instancetype)initWithCoder:(NSCoder *)coder;
/// Archives the font's name and size, as NSName, NSSize and NSfFlags.
- (void)encodeWithCoder:(NSCoder *)coder;
@end

/// Factories written in Objective-C so that Swift sees them as initializers, as it does the system's.
@interface NSFont (NSFontFactories)
/// The known font with the name, under the matrix: a matrix that only scales gives the font at that size; any other
/// keeps the matrix, the size taken from its vertical scale.
+ (nullable NSFont *)fontWithName:(NSString *)fontName matrix:(const CGFloat *)fontMatrix;
@end

/// Writes each glyph as a native-order 16-bit value, then a zero one, and returns the bytes written; other packings are no longer supported and write nothing.
extern NSInteger NSConvertGlyphsToPackedGlyphs(NSGlyph *glBuf, NSInteger count, NSMultibyteGlyphPacking packing, char *packedGlyphs) API_DEPRECATED("", macos(10.0,10.13)) API_UNAVAILABLE(macCatalyst);

NS_ASSUME_NONNULL_END
