#import <TargetConditionals.h>
#if TARGET_OS_OSX
#import <AppKit/AppKit.h>

// The names of the attributes, traits and designs of a font descriptor. A
// descriptor archives these strings, so they are the system's.
const NSFontDescriptorAttributeName NSFontFamilyAttribute = @"NSFontFamilyAttribute";
const NSFontDescriptorAttributeName NSFontNameAttribute = @"NSFontNameAttribute";
const NSFontDescriptorAttributeName NSFontFaceAttribute = @"NSFontFaceAttribute";
const NSFontDescriptorAttributeName NSFontSizeAttribute = @"NSFontSizeAttribute";
const NSFontDescriptorAttributeName NSFontVisibleNameAttribute = @"NSFontVisibleNameAttribute";
const NSFontDescriptorAttributeName NSFontMatrixAttribute = @"NSFontMatrixAttribute";
const NSFontDescriptorAttributeName NSFontVariationAttribute = @"NSCTFontVariationAttribute";
const NSFontDescriptorAttributeName NSFontCharacterSetAttribute = @"NSCTFontCharacterSetAttribute";
const NSFontDescriptorAttributeName NSFontCascadeListAttribute = @"NSCTFontCascadeListAttribute";
const NSFontDescriptorAttributeName NSFontTraitsAttribute = @"NSCTFontTraitsAttribute";
const NSFontDescriptorAttributeName NSFontFixedAdvanceAttribute = @"NSCTFontFixedAdvanceAttribute";
const NSFontDescriptorAttributeName NSFontFeatureSettingsAttribute = @"NSCTFontFeatureSettingsAttribute";
const NSFontDescriptorTraitKey NSFontSymbolicTrait = @"NSCTFontSymbolicTrait";
const NSFontDescriptorTraitKey NSFontWeightTrait = @"NSCTFontWeightTrait";
const NSFontDescriptorTraitKey NSFontWidthTrait = @"NSCTFontProportionTrait";
const NSFontDescriptorTraitKey NSFontSlantTrait = @"NSCTFontSlantTrait";
const NSFontDescriptorSystemDesign NSFontDescriptorSystemDesignDefault = @"NSCTFontUIFontDesignDefault";
const NSFontDescriptorSystemDesign NSFontDescriptorSystemDesignSerif = @"NSCTFontUIFontDesignSerif";
const NSFontDescriptorSystemDesign NSFontDescriptorSystemDesignMonospaced = @"NSCTFontUIFontDesignMonospaced";
const NSFontDescriptorSystemDesign NSFontDescriptorSystemDesignRounded = @"NSCTFontUIFontDesignRounded";
#endif
