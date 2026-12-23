#import <Foundation/Foundation.h>
#import <CoreGraphics/CoreGraphics.h>

NS_ASSUME_NONNULL_BEGIN

@class UITraitCollection, UIFont, UIFontDescriptor;

/// The name of a text style, a role for text whose size follows the person's chosen text size.
typedef NSString * UIFontTextStyle NS_TYPED_ENUM NS_SWIFT_NAME(UIFont.TextStyle);
/// The name of an attribute of a font descriptor.
typedef NSString * UIFontDescriptorAttributeName NS_TYPED_ENUM NS_SWIFT_NAME(UIFontDescriptor.AttributeName);
/// The name of an entry in a font descriptor's traits dictionary.
typedef NSString * UIFontDescriptorTraitKey NS_TYPED_ENUM NS_SWIFT_NAME(UIFontDescriptor.TraitKey);
/// The name of a design of the system font: default, rounded, serif or monospaced.
typedef NSString * UIFontDescriptorSystemDesign NS_TYPED_ENUM NS_SWIFT_NAME(UIFontDescriptor.SystemDesign);
/// How wide a system font is, from -1 (narrowest) to 1 (widest); 0 is standard.
typedef CGFloat UIFontWidth NS_TYPED_EXTENSIBLE_ENUM NS_SWIFT_NAME(UIFont.Width);
/// How heavy a system font is, from -1 (lightest) to 1 (heaviest); 0 is regular.
typedef CGFloat UIFontWeight NS_TYPED_EXTENSIBLE_ENUM NS_SWIFT_NAME(UIFont.Weight);
/// The design class of a font, as kept in the top four bits of its symbolic traits.
typedef NSUInteger UIFontDescriptorClass NS_SWIFT_NAME(UIFontDescriptor.Class) API_AVAILABLE(watchos(2.0));
/// A key of a font feature setting: the feature's type or its selector.
typedef NSString * UIFontDescriptorFeatureKey NS_TYPED_EXTENSIBLE_ENUM NS_SWIFT_NAME(UIFontDescriptor.FeatureKey) API_AVAILABLE(watchos(4.0));

/// Traits of a font: style bits in the low half, and its design class in the top four bits.
typedef NS_OPTIONS(uint32_t, UIFontDescriptorSymbolicTraits) {
    /// Slanted.
    UIFontDescriptorTraitItalic = 1u << 0,
    /// Heavier than regular.
    UIFontDescriptorTraitBold = 1u << 1,
    /// Wider than standard.
    UIFontDescriptorTraitExpanded = 1u << 5,
    /// Narrower than standard.
    UIFontDescriptorTraitCondensed = 1u << 6,
    /// Every glyph has the same advance.
    UIFontDescriptorTraitMonoSpace = 1u << 10,
    /// Made for vertical text.
    UIFontDescriptorTraitVertical = 1u << 11,
    /// Tuned for user interfaces.
    UIFontDescriptorTraitUIOptimized = 1u << 12,
    /// Set with tighter line spacing than usual.
    UIFontDescriptorTraitTightLeading = 1u << 15,
    /// Set with looser line spacing than usual.
    UIFontDescriptorTraitLooseLeading = 1u << 16,
    /// The bits that hold the design class.
    UIFontDescriptorClassMask = 0xF0000000,
    /// No known design class.
    UIFontDescriptorClassUnknown = 0u << 28,
    /// Old-style serifs.
    UIFontDescriptorClassOldStyleSerifs = 1u << 28,
    /// Transitional serifs.
    UIFontDescriptorClassTransitionalSerifs = 2u << 28,
    /// Modern serifs.
    UIFontDescriptorClassModernSerifs = 3u << 28,
    /// Clarendon serifs.
    UIFontDescriptorClassClarendonSerifs = 4u << 28,
    /// Slab serifs.
    UIFontDescriptorClassSlabSerifs = 5u << 28,
    /// Freeform serifs.
    UIFontDescriptorClassFreeformSerifs = 7u << 28,
    /// No serifs.
    UIFontDescriptorClassSansSerif = 8u << 28,
    /// Ornamental letters.
    UIFontDescriptorClassOrnamentals = 9u << 28,
    /// Script letters.
    UIFontDescriptorClassScripts = 10u << 28,
    /// Symbols.
    UIFontDescriptorClassSymbolic = 12u << 28,
} NS_SWIFT_NAME(UIFontDescriptor.SymbolicTraits) API_AVAILABLE(ios(7.0), watchos(2.0));

/// A description of a font by its attributes (name, family, face, size, traits, text style), from which a font can be made.
NS_SWIFT_SENDABLE
API_AVAILABLE(ios(7.0), watchos(2.0))
@interface UIFontDescriptor : NSObject <NSCopying, NSSecureCoding>

/// A descriptor with no attributes.
- (instancetype)init NS_DESIGNATED_INITIALIZER;
/// Reads a descriptor's attributes from an archive.
- (nullable instancetype)initWithCoder:(NSCoder *)coder NS_DESIGNATED_INITIALIZER;
/// A descriptor with the attributes.
- (instancetype)initWithFontAttributes:(NSDictionary<UIFontDescriptorAttributeName, id> *)attributes NS_DESIGNATED_INITIALIZER;

/// The descriptor of a text style's font at the person's text size.
+ (UIFontDescriptor *)preferredFontDescriptorWithTextStyle:(UIFontTextStyle)style;
/// The descriptor of a text style's font at the text size of a trait collection.
+ (UIFontDescriptor *)preferredFontDescriptorWithTextStyle:(UIFontTextStyle)style compatibleWithTraitCollection:(nullable UITraitCollection *)traitCollection API_AVAILABLE(ios(10.0)) API_UNAVAILABLE(watchos);

/// The PostScript name of the font the descriptor matches.
@property (nonatomic, readonly) NSString *postscriptName;
/// The size, 0 when the descriptor names none.
@property (nonatomic, readonly) CGFloat pointSize;
/// The transform of the glyphs, the identity when none is named.
@property (nonatomic, readonly) CGAffineTransform matrix;
/// The traits of the font the descriptor matches.
@property (nonatomic, readonly) UIFontDescriptorSymbolicTraits symbolicTraits;
/// The attributes.
@property (nonatomic, readonly) NSDictionary<UIFontDescriptorAttributeName, id> *fontAttributes;

/// The value of an attribute; the name and size are those of the matched font when the attributes do not hold them.
- (nullable id)objectForKey:(UIFontDescriptorAttributeName)anAttribute;
/// The descriptors of the installed fonts that match on these attributes (all of them when nil).
- (NSArray<UIFontDescriptor *> *)matchingFontDescriptorsWithMandatoryKeys:(nullable NSSet<UIFontDescriptorAttributeName> *)mandatoryKeys;

/// A copy with more attributes, replacing those of the same names.
- (UIFontDescriptor *)fontDescriptorByAddingAttributes:(NSDictionary<UIFontDescriptorAttributeName, id> *)attributes;
/// A copy at another size.
- (UIFontDescriptor *)fontDescriptorWithSize:(CGFloat)newPointSize;
/// A copy with another matrix.
- (UIFontDescriptor *)fontDescriptorWithMatrix:(CGAffineTransform)matrix;
/// A copy of another face, such as Bold, with the name dropped.
- (UIFontDescriptor *)fontDescriptorWithFace:(NSString *)newFace;
/// A copy of another family, with the name dropped.
- (UIFontDescriptor *)fontDescriptorWithFamily:(NSString *)newFamily;
/// A copy whose font has the traits, or nil if none can.
- (nullable UIFontDescriptor *)fontDescriptorWithSymbolicTraits:(UIFontDescriptorSymbolicTraits)symbolicTraits;
/// A copy of a system font in another design, or nil for a font that is not the system's.
- (nullable UIFontDescriptor *)fontDescriptorWithDesign:(UIFontDescriptorSystemDesign)design API_AVAILABLE(ios(13.0), watchos(5.2), tvos(13.0));

@end

/// Descriptors made from attributes or a name, for the class they are sent to.
API_AVAILABLE(ios(7.0), watchos(2.0))
@interface UIFontDescriptor (UIFontDescriptorFactories)
/// A descriptor with the attributes.
+ (UIFontDescriptor *)fontDescriptorWithFontAttributes:(NSDictionary<UIFontDescriptorAttributeName, id> *)attributes;
/// A descriptor of a font by name and size.
+ (UIFontDescriptor *)fontDescriptorWithName:(NSString *)fontName size:(CGFloat)size;
/// A descriptor of a font by name, transformed by a matrix.
+ (UIFontDescriptor *)fontDescriptorWithName:(NSString *)fontName matrix:(CGAffineTransform)matrix;
@end

/// The largest title, above the others.
extern UIFontTextStyle const UIFontTextStyleLargeTitle API_AVAILABLE(ios(11.0), macCatalyst(13.1));
/// An extra large title.
extern UIFontTextStyle const UIFontTextStyleExtraLargeTitle API_AVAILABLE(ios(17.0), macCatalyst(17.0));
/// A second extra large title, smaller than the first.
extern UIFontTextStyle const UIFontTextStyleExtraLargeTitle2 API_AVAILABLE(ios(17.0), macCatalyst(17.0));
/// The first level of title.
extern UIFontTextStyle const UIFontTextStyleTitle1 API_AVAILABLE(ios(9.0), macCatalyst(13.1));
/// The second level of title.
extern UIFontTextStyle const UIFontTextStyleTitle2 API_AVAILABLE(ios(9.0), macCatalyst(13.1));
/// The third level of title.
extern UIFontTextStyle const UIFontTextStyleTitle3 API_AVAILABLE(ios(9.0), macCatalyst(13.1));
/// Headings.
extern UIFontTextStyle const UIFontTextStyleHeadline API_AVAILABLE(ios(7.0), macCatalyst(13.1));
/// Text under headings.
extern UIFontTextStyle const UIFontTextStyleSubheadline API_AVAILABLE(ios(7.0), macCatalyst(13.1));
/// Body text.
extern UIFontTextStyle const UIFontTextStyleBody API_AVAILABLE(ios(7.0), macCatalyst(13.1));
/// Callouts.
extern UIFontTextStyle const UIFontTextStyleCallout API_AVAILABLE(ios(9.0), macCatalyst(13.1));
/// Footnotes.
extern UIFontTextStyle const UIFontTextStyleFootnote API_AVAILABLE(ios(7.0), macCatalyst(13.1));
/// Captions.
extern UIFontTextStyle const UIFontTextStyleCaption1 API_AVAILABLE(ios(7.0), macCatalyst(13.1));
/// Secondary captions.
extern UIFontTextStyle const UIFontTextStyleCaption2 API_AVAILABLE(ios(7.0), macCatalyst(13.1));

NS_ASSUME_NONNULL_END
