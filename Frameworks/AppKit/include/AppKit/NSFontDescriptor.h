#import <Foundation/Foundation.h>
#import <AppKit/AppKitPlaceholderTypes.h>

NS_ASSUME_NONNULL_BEGIN

/// A font described by attributes (name, family, face, size, traits, matrix)
/// rather than loaded. A descriptor never changes; the methods that alter it
/// give a new one. Matching asks the system's font catalog for the fonts
/// that fit the attributes.
@interface NSFontDescriptor : NSObject <NSCopying, NSSecureCoding>

/// The PostScript name, or nil.
@property (readonly, copy, nullable) NSString *postscriptName;
/// The size in points; zero when none is set.
@property (readonly) CGFloat pointSize;
/// The transform of the glyphs, or nil.
@property (readonly, copy, nullable) NSAffineTransform *matrix;
/// The style bits: the ones of the traits attribute, or what the name says.
@property (readonly) NSFontDescriptorSymbolicTraits symbolicTraits;
/// Whether the font must be downloaded first. Never here.
@property (readonly) BOOL requiresFontAssetRequest;
/// The value of one attribute, or nil.
- (nullable id)objectForKey:(NSFontDescriptorAttributeName)attribute NS_SWIFT_NAME(object(forKey:));
/// Every attribute.
@property (readonly, copy) NSDictionary<NSFontDescriptorAttributeName, id> *fontAttributes;

/// A descriptor with the attributes.
+ (NSFontDescriptor *)fontDescriptorWithFontAttributes:(nullable NSDictionary<NSFontDescriptorAttributeName, id> *)attributes NS_SWIFT_NAME(fontDescriptor(withFontAttributes:));
/// A descriptor for the named font at the size.
+ (NSFontDescriptor *)fontDescriptorWithName:(NSString *)fontName size:(CGFloat)size NS_SWIFT_NAME(fontDescriptor(withName:size:));
/// A descriptor for the named font with the matrix.
+ (NSFontDescriptor *)fontDescriptorWithName:(NSString *)fontName matrix:(NSAffineTransform *)matrix NS_SWIFT_NAME(fontDescriptor(withName:matrix:));
/// A descriptor with the attributes.
- (instancetype)initWithFontAttributes:(nullable NSDictionary<NSFontDescriptorAttributeName, id> *)attributes NS_DESIGNATED_INITIALIZER;
- (instancetype)initWithCoder:(NSCoder *)coder NS_DESIGNATED_INITIALIZER;
- (instancetype)init;

/// The descriptors of installed fonts that have every attribute named in the keys (all of this one's if the keys are nil).
- (NSArray<NSFontDescriptor *> *)matchingFontDescriptorsWithMandatoryKeys:(nullable NSSet<NSFontDescriptorAttributeName> *)mandatoryKeys NS_SWIFT_NAME(matchingFontDescriptors(withMandatoryKeys:));
/// The first of those, or nil.
- (nullable NSFontDescriptor *)matchingFontDescriptorWithMandatoryKeys:(nullable NSSet<NSFontDescriptorAttributeName> *)mandatoryKeys NS_SWIFT_NAME(matchingFontDescriptor(withMandatoryKeys:));
/// A descriptor with these attributes added to (and replacing) this one's.
- (NSFontDescriptor *)fontDescriptorByAddingAttributes:(NSDictionary<NSFontDescriptorAttributeName, id> *)attributes NS_SWIFT_NAME(addingAttributes(_:));
/// A descriptor of the size.
- (NSFontDescriptor *)fontDescriptorWithSize:(CGFloat)newPointSize NS_SWIFT_NAME(withSize(_:));
/// A descriptor with the matrix.
- (NSFontDescriptor *)fontDescriptorWithMatrix:(NSAffineTransform *)matrix NS_SWIFT_NAME(withMatrix(_:));
/// A descriptor of the face, such as "Bold".
- (NSFontDescriptor *)fontDescriptorWithFace:(NSString *)newFace NS_SWIFT_NAME(withFace(_:));
/// A descriptor of the family.
- (NSFontDescriptor *)fontDescriptorWithFamily:(NSString *)newFamily NS_SWIFT_NAME(withFamily(_:));
/// The descriptor of the system font in the design, or nil for a descriptor of another font.
- (nullable NSFontDescriptor *)fontDescriptorWithDesign:(NSFontDescriptorSystemDesign)design NS_SWIFT_NAME(withDesign(_:));

/// The descriptor of the system font for the text style: that of the font preferredFontForTextStyle:options: gives.
+ (NSFontDescriptor *)preferredFontDescriptorForTextStyle:(NSFontTextStyle)style options:(NSDictionary<NSFontTextStyleOptionKey, id> *)options API_AVAILABLE(macos(11.0));

/// Two descriptors are equal when their attributes are.
- (BOOL)isEqual:(nullable id)object;
/// A hash of the attributes.
@property (readonly) NSUInteger hash;

@end

/// The look-up of a face by its style bits, written in Objective-C because
/// the system answers nil where its header promises a descriptor.
@interface NSFontDescriptor (NSFontDescriptorSymbolicTraits)
/// The descriptor of the font with the style bits among the faces of the font these attributes pick out.
- (NSFontDescriptor *)fontDescriptorWithSymbolicTraits:(NSFontDescriptorSymbolicTraits)symbolicTraits NS_SWIFT_NAME(withSymbolicTraits(_:));
@end

/// The name of an attribute of a font descriptor.
/// The family of the font, such as "Helvetica".
extern const NSFontDescriptorAttributeName NSFontFamilyAttribute NS_SWIFT_NAME(family);
/// The PostScript name of the font.
extern const NSFontDescriptorAttributeName NSFontNameAttribute NS_SWIFT_NAME(name);
/// The face within the family, such as "Bold".
extern const NSFontDescriptorAttributeName NSFontFaceAttribute NS_SWIFT_NAME(face);
/// The size in points, as a number.
extern const NSFontDescriptorAttributeName NSFontSizeAttribute NS_SWIFT_NAME(size);
/// The name shown to people.
extern const NSFontDescriptorAttributeName NSFontVisibleNameAttribute NS_SWIFT_NAME(visibleName);
/// The transform of the glyphs, an affine transform.
extern const NSFontDescriptorAttributeName NSFontMatrixAttribute NS_SWIFT_NAME(matrix);
/// The values of the variation axes of the font.
extern const NSFontDescriptorAttributeName NSFontVariationAttribute NS_SWIFT_NAME(variation);
/// The characters the font must have, a character set.
extern const NSFontDescriptorAttributeName NSFontCharacterSetAttribute NS_SWIFT_NAME(characterSet);
/// The fonts to fall back on, an array of descriptors.
extern const NSFontDescriptorAttributeName NSFontCascadeListAttribute NS_SWIFT_NAME(cascadeList);
/// A dictionary of traits, keyed by the trait keys below.
extern const NSFontDescriptorAttributeName NSFontTraitsAttribute NS_SWIFT_NAME(traits);
/// A fixed advance for every glyph, as a number.
extern const NSFontDescriptorAttributeName NSFontFixedAdvanceAttribute NS_SWIFT_NAME(fixedAdvance);
/// The font features turned on or off, an array of dictionaries.
extern const NSFontDescriptorAttributeName NSFontFeatureSettingsAttribute NS_SWIFT_NAME(featureSettings);

/// The style bits, in the traits dictionary.
extern const NSFontDescriptorTraitKey NSFontSymbolicTrait NS_SWIFT_NAME(symbolic);
/// The weight from -1 to 1, in the traits dictionary.
extern const NSFontDescriptorTraitKey NSFontWeightTrait NS_SWIFT_NAME(weight);
/// The width from -1 to 1, in the traits dictionary.
extern const NSFontDescriptorTraitKey NSFontWidthTrait NS_SWIFT_NAME(width);
/// The slant from -1 to 1, in the traits dictionary.
extern const NSFontDescriptorTraitKey NSFontSlantTrait NS_SWIFT_NAME(slant);

/// The default design of the system font.
extern const NSFontDescriptorSystemDesign NSFontDescriptorSystemDesignDefault NS_SWIFT_NAME(default);
/// The serif design of the system font.
extern const NSFontDescriptorSystemDesign NSFontDescriptorSystemDesignSerif NS_SWIFT_NAME(serif);
/// The fixed-width design of the system font.
extern const NSFontDescriptorSystemDesign NSFontDescriptorSystemDesignMonospaced NS_SWIFT_NAME(monospaced);
/// The rounded design of the system font.
extern const NSFontDescriptorSystemDesign NSFontDescriptorSystemDesignRounded NS_SWIFT_NAME(rounded);

NS_ASSUME_NONNULL_END
